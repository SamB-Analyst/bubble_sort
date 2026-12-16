"""Lift Check: size and read out ad incrementality tests for small online brands.

Three jobs, one file, numpy only:

  plan    How small a lift can a test detect, and how long should it run?
  onoff   Read out an on/off (switchback) test from a daily CSV.
  geo     Read out a geo holdout test from a daily CSV.
  sample  Write a synthetic on/off dataset to try the readout on.

Examples:
  python lift_check.py plan --orders 50 --aov 80 --expected 0.15 --spend 500
  python lift_check.py sample > sample_onoff.csv
  python lift_check.py onoff sample_onoff.csv --margin 0.5

On/off CSV columns: date, revenue, ads_on (1/0), spend, platform_revenue (optional)
Geo CSV columns:    date, period (pre/test), test_revenue, control_revenue, spend
  In a geo holdout, ads are switched OFF in the test regions during the test period,
  and spend is what those regions would have spent (the money saved).
"""
import argparse
import csv
import datetime as dt
import math
import sys

import numpy as np

Z = 1.96 + 0.84  # 95% confidence, 80% power


# ---------- planning ----------

def mde_onoff(orders, swing, days):
    """Smallest detectable lift for half the days on, half off."""
    noise = math.sqrt(1 / orders + swing ** 2)
    return Z * noise * 2 / math.sqrt(days)


def mde_geo(orders, regional_swing, days, test_share=0.5, pre_days=None):
    """Smallest detectable change in test regions vs control, calibrated on a pre-period
    (default: as many days of history as the test runs, at least 8 weeks).
    Shared demand swings cancel between regions; only order-count noise and regional swings remain."""
    pre_days = pre_days or max(56, days)
    noise = math.sqrt(1 / (test_share * orders) + 1 / ((1 - test_share) * orders) + 2 * regional_swing ** 2)
    return Z * noise * math.sqrt(1 / days + 1 / pre_days)


def cmd_plan(a):
    rev = a.orders * a.aov
    print(f"Daily revenue about ${rev:,.0f}, expected lift from ads {a.expected:.0%}\n")
    print("weeks  on/off MDE  geo MDE")
    best = {}
    for w in range(2, 17):
        d = w * 7
        on, geo = mde_onoff(a.orders, a.swing, d), mde_geo(a.orders, a.regional_swing, d)
        print(f"{w:5d}  {on:10.1%}  {geo:7.1%}")
        for k, v in (("onoff", on), ("geo", geo)):
            if k not in best and v <= a.expected:
                best[k] = w
    print()
    for k, label in (("onoff", "On/off"), ("geo", "Geo holdout")):
        if k in best:
            d = best[k] * 7
            share = 0.5  # half the days off (on/off), or half the regions dark (geo)
            paused = d * share * rev * a.expected / (1 + a.expected)
            saved = d * share * a.spend
            net = saved - paused * a.margin
            effect = f"gains about ${net:,.0f}" if net >= 0 else f"costs about ${-net:,.0f}"
            print(f"{label}: {best[k]} weeks. Revenue paused about ${paused:,.0f}, ad spend saved about ${saved:,.0f}; "
                  f"if ads lift sales {a.expected:.0%}, the test {effect} in gross profit.")
        else:
            print(f"{label}: can't detect a {a.expected:.0%} lift within 16 weeks. Sell the audit instead.")


# ---------- readouts ----------

def read_rows(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def runs(flags):
    """Label consecutive runs of equal values: [1,1,0,0,1] -> [0,0,1,1,2]."""
    out, b = [], 0
    for i, v in enumerate(flags):
        if i and v != flags[i - 1]:
            b += 1
        out.append(b)
    return np.array(out)


def fit_onoff(y, ads, dow, t):
    X = np.column_stack([np.ones_like(y), ads, t] + [(dow == k).astype(float) for k in range(1, 7)])
    beta = np.linalg.lstsq(X, y, rcond=None)[0]
    return math.exp(beta[1]) - 1


def cmd_onoff(a):
    rows = read_rows(a.csv)
    dates = [dt.date.fromisoformat(r["date"]) for r in rows]
    rev = np.array([float(r["revenue"]) for r in rows])
    if (rev <= 0).any():
        sys.exit("Every day needs revenue above zero.")
    ads = np.array([float(r["ads_on"]) for r in rows])
    spend = np.array([float(r.get("spend") or 0) for r in rows])
    plat = np.array([float(r.get("platform_revenue") or 0) for r in rows])
    dow = np.array([d.weekday() for d in dates])
    t = np.array([(d - dates[0]).days / 7 for d in dates])
    y = np.log(rev)
    lift = fit_onoff(y, ads, dow, t)

    blocks = runs(list(ads))
    on_b = [b for b in set(blocks) if ads[blocks == b][0] == 1]
    off_b = [b for b in set(blocks) if ads[blocks == b][0] == 0]
    if len(on_b) < 2 or len(off_b) < 2:
        sys.exit("Need at least two on blocks and two off blocks.")
    rng = np.random.default_rng(a.seed)
    boots = []
    for _ in range(a.reps):
        pick = list(rng.choice(on_b, len(on_b))) + list(rng.choice(off_b, len(off_b)))
        idx = np.concatenate([np.flatnonzero(blocks == b) for b in pick])
        boots.append(fit_onoff(y[idx], ads[idx], dow[idx], t[idx]))
    lo, hi = np.percentile(boots, [2.5, 97.5])

    on = ads == 1
    on_rev, on_spend = rev[on].sum(), spend[on].sum()
    inc = lambda l: on_rev * (1 - 1 / (1 + l))
    iroas = lambda l: inc(l) / on_spend if on_spend else float("nan")
    report(a, f"{len(rows)} days, {len(on_b)} on blocks and {len(off_b)} off blocks",
           lift, lo, hi, inc(lift), inc(lo), inc(hi), on_spend, iroas(lift), iroas(lo), iroas(hi),
           plat[on].sum() / on_spend if on_spend and plat.any() else None)


def cmd_geo(a):
    rows = read_rows(a.csv)
    dates = [dt.date.fromisoformat(r["date"]) for r in rows]
    per = np.array([r["period"].strip().lower() for r in rows])
    tr = np.array([float(r["test_revenue"]) for r in rows])
    cr = np.array([float(r["control_revenue"]) for r in rows])
    spend = np.array([float(r.get("spend") or 0) for r in rows])
    r = np.log(tr / cr)
    week = np.array([d.isocalendar()[1] + 100 * d.isocalendar()[0] for d in dates])
    pre, test = per == "pre", per == "test"
    delta = lambda p, q: math.exp(r[q].mean() - r[p].mean()) - 1
    change = delta(pre, test)
    rng = np.random.default_rng(a.seed)
    wp, wt = np.unique(week[pre]), np.unique(week[test])
    boots = []
    for _ in range(a.reps):
        ip = np.concatenate([np.flatnonzero(pre & (week == w)) for w in rng.choice(wp, len(wp))])
        it = np.concatenate([np.flatnonzero(test & (week == w)) for w in rng.choice(wt, len(wt))])
        boots.append(math.exp(r[it].mean() - r[ip].mean()) - 1)
    lo, hi = np.percentile(boots, [2.5, 97.5])
    # Ads were switched off in test regions: the lift ads provide is the drop, flipped.
    lift = lambda c: 1 / (1 + c) - 1
    actual, saved = tr[test].sum(), spend[test].sum()
    inc = lambda c: actual / (1 + c) - actual
    iroas = lambda c: inc(c) / saved if saved else float("nan")
    report(a, f"{pre.sum()} pre-period days and {test.sum()} test days",
           lift(change), lift(hi), lift(lo), inc(change), inc(hi), inc(lo), saved,
           iroas(change), iroas(hi), iroas(lo), None)


def report(a, scope, lift, lo, hi, inc, inc_lo, inc_hi, spend, ir, ir_lo, ir_hi, plat_roas):
    be = 1 / a.margin
    if lo > 0:
        verdict = "Ads clearly add sales."
        if ir_hi < be:
            verdict += f" But even the best case ({ir_hi:.1f}x) is below your break-even ROAS of {be:.1f}x: they cost more profit than they make."
        elif ir_lo > be:
            verdict += f" Even the worst case ({ir_lo:.1f}x) beats your break-even ROAS of {be:.1f}x: there is room to spend more."
        else:
            verdict += f" Whether they pay for themselves is close: the range straddles your break-even ROAS of {be:.1f}x."
    elif hi < 0:
        verdict = "Sales were lower with ads on. Check the test log for promotions or tracking changes before acting."
    else:
        verdict = "Inconclusive: any effect is smaller than this test could detect. A longer test or a bigger contrast would tell."
    print(f"# Lift Check readout: {a.name}\n")
    print(f"**{verdict}**\n")
    print(f"Data: {scope}.\n")
    print("| Measure | Estimate | 95% range |")
    print("|---|---:|---:|")
    print(f"| Lift in sales from ads | {lift:.1%} | {lo:.1%} to {hi:.1%} |")
    print(f"| Incremental revenue | ${inc:,.0f} | ${inc_lo:,.0f} to ${inc_hi:,.0f} |")
    print(f"| Ad spend | ${spend:,.0f} | |")
    print(f"| Incremental ROAS | {ir:.2f}x | {ir_lo:.2f}x to {ir_hi:.2f}x |")
    if plat_roas is not None:
        print(f"| Platform-reported ROAS | {plat_roas:.2f}x | |")
    print(f"| Break-even ROAS at {a.margin:.0%} gross margin | {be:.2f}x | |")
    print("\nRange from a block bootstrap: whole on/off blocks (or weeks) resampled "
          f"{a.reps:,} times, so day-to-day correlation is respected.")


# ---------- sample data ----------

def cmd_sample(a):
    """Eight weeks, alternating ads on/off by week, 50 orders/day at $80, ads lift sales 15%."""
    rng = np.random.default_rng(a.seed)
    start = dt.date(2026, 9, 7)  # a Monday
    dow_mult = [0.95, 0.92, 0.95, 1.0, 1.08, 1.12, 0.98]
    w = csv.writer(sys.stdout)
    w.writerow(["date", "revenue", "ads_on", "spend", "platform_revenue"])
    for i in range(56):
        d = start + dt.timedelta(days=i)
        on = (i // 7) % 2 == 0
        mean_orders = 50 * dow_mult[d.weekday()] * (1 + 0.002 * i) * (1.15 if on else 1) * math.exp(rng.normal(0, 0.10))
        orders = rng.poisson(mean_orders)
        revenue = orders * 80 * math.exp(rng.normal(0, 0.03))
        spend = 500 * math.exp(rng.normal(0, 0.05)) if on else 0
        platform = spend * 3.1 * math.exp(rng.normal(0, 0.08)) if on else 0
        w.writerow([d.isoformat(), round(revenue, 2), int(on), round(spend, 2), round(platform, 2)])


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pl = sub.add_parser("plan")
    pl.add_argument("--orders", type=float, required=True, help="average orders per day")
    pl.add_argument("--aov", type=float, default=80, help="average order value ($)")
    pl.add_argument("--swing", type=float, default=0.10, help="everyday demand swings beyond order-count noise")
    pl.add_argument("--regional-swing", type=float, default=0.04, help="swings one region has that the others don't")
    pl.add_argument("--expected", type=float, default=0.15, help="lift you expect ads to give")
    pl.add_argument("--spend", type=float, default=500, help="ad spend per day ($)")
    pl.add_argument("--margin", type=float, default=0.5, help="gross margin")
    for name in ("onoff", "geo"):
        s = sub.add_parser(name)
        s.add_argument("csv")
        s.add_argument("--name", default="sample brand")
        s.add_argument("--margin", type=float, default=0.5, help="gross margin, sets break-even ROAS")
        s.add_argument("--reps", type=int, default=2000)
        s.add_argument("--seed", type=int, default=7)
    sm = sub.add_parser("sample")
    sm.add_argument("--seed", type=int, default=2026)
    a = p.parse_args()
    {"plan": cmd_plan, "onoff": cmd_onoff, "geo": cmd_geo, "sample": cmd_sample}[a.cmd](a)


if __name__ == "__main__":
    main()
