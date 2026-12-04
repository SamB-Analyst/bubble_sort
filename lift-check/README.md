# Lift Check toolkit

The engine behind Lift Check: fixed-price ad tests that tell small online brands
what their ads actually add, instead of what the ad platform reports.

```sh
python lift_check.py plan --orders 50 --aov 80 --expected 0.15 --spend 400   # size a test
python lift_check.py onoff sample_onoff.csv --margin 0.5                       # read out an on/off test
python lift_check.py geo your_geo_test.csv --margin 0.5                        # read out a geo holdout
python lift_check.py sample > sample_onoff.csv                                 # regenerate the sample
```

Needs Python 3.9+ and numpy.

## The two test designs

- **On/off (switchback):** pause the channel in alternating whole weeks. Works for brands
  too small for geo tests. Analysed with a log-revenue regression on ads on/off, weekday
  and trend.
- **Geo holdout:** switch the channel off in some regions and compare them with the rest,
  calibrated on the weeks before. Better from a few hundred orders a day.

Both give a 95% range from a block bootstrap (whole blocks or weeks resampled), so
day-to-day correlation doesn't make the result look more certain than it is.

## Sample readout

`sample_onoff.csv` is **synthetic**: 8 weeks, 50 orders a day at $80, ads switched on in
alternate weeks, built with a true 15% lift and a platform claiming about 3× ROAS. The readout
estimates a 13.1% lift (95% range 3.6% to 22.6%) and an incremental ROAS of 1.09×,
below the 2.0× break-even at a 50% margin.

## Files

- `lift_check.py`: planner, readouts and sample generator
- `sample_onoff.csv`: synthetic example data
- `templates/intake.md`: client intake questions and working agreement
- `site/index.html`: the one-page website with the sizing tool (self-contained, deploy as-is)
