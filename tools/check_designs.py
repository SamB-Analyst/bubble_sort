#!/usr/bin/env python3
"""Check every exported STL against the rules in DESIGN_RULES.md that a file can show.

Run:  python3 tools/check_designs.py
- fits the printable area (240 x 240 mm, leaving room on the 256 mm P2S bed)
- sits flat: lowest point at z = 0, and a first layer of at least 40 mm² (or the part's whole footprint)
- closed mesh: every edge shared by exactly two triangles (no holes, prints as a solid)
- small parts: flags parts that fit the US small-parts cylinder (31.7 mm wide), which is why kits are labelled 6+
Exits with an error if a rule fails; the small-parts note is information only.
"""
import glob, os, struct, sys
from collections import Counter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAX_XY, MAX_Z = 240.0, 240.0


def load(path):
    data = open(path, 'rb').read()
    tris = []
    if data[:5] == b'solid' and b'facet' in data[:400]:
        v = [tuple(map(float, l.split()[1:4])) for l in data.decode().splitlines() if l.strip().startswith('vertex')]
        tris = [v[i:i + 3] for i in range(0, len(v), 3)]
    else:
        count = struct.unpack('<I', data[80:84])[0]
        for i in range(count):
            o = 84 + i * 50 + 12
            tris.append([struct.unpack('<3f', data[o + k * 12:o + k * 12 + 12]) for k in range(3)])
    return tris


def check(path):
    tris = load(path)
    pts = [p for t in tris for p in t]
    lo = [min(p[i] for p in pts) for i in range(3)]
    hi = [max(p[i] for p in pts) for i in range(3)]
    size = [hi[i] - lo[i] for i in range(3)]
    problems, notes = [], []
    if size[0] > MAX_XY or size[1] > MAX_XY or size[2] > MAX_Z:
        problems.append(f'too big for the plate: {size[0]:.0f} x {size[1]:.0f} x {size[2]:.0f} mm')
    if abs(lo[2]) > 0.01:
        problems.append(f'lowest point at z = {lo[2]:.2f}, not 0')
    # first-layer area: triangles lying flat on z = 0
    area = 0.0
    for a, b, c in tris:
        if max(a[2], b[2], c[2]) - lo[2] < 0.01:
            area += abs((b[0] - a[0]) * (c[1] - a[1]) - (c[0] - a[0]) * (b[1] - a[1])) / 2
    if area < min(40.0, 0.5 * size[0] * size[1]):
        problems.append(f'only {area:.0f} mm² touches the plate')
    key = lambda p: tuple(round(x, 4) for x in p)
    edges = Counter()
    for t in tris:
        k = [key(p) for p in t]
        for i in range(3):
            edges[tuple(sorted((k[i], k[(i + 1) % 3])))] += 1
    open_edges = sum(1 for c in edges.values() if c != 2)
    if open_edges:
        problems.append(f'mesh not closed ({open_edges} open edges)')
    a, b, c = sorted(size)
    if (a*a + b*b) ** 0.5 <= 31.7 and c <= 57.1:
        notes.append('small part (fits the 31.7 mm small-parts cylinder): keep the 6+ age label')
    return size, area, problems, notes


files = sorted(glob.glob(os.path.join(ROOT, 'swap-squad-kit/stl/*.stl')) +
               glob.glob(os.path.join(ROOT, 'kit-concepts/stl/*.stl')))
pieces = sorted(glob.glob(os.path.join(ROOT, 'kit-concepts/stl/ams/*.stl')))
failed = 0
for f in files:
    size, area, problems, notes = check(f)
    status = 'FAIL' if problems else 'ok  '
    failed += bool(problems)
    print(f'{status} {os.path.relpath(f, ROOT):44s} {size[0]:6.1f} x {size[1]:6.1f} x {size[2]:5.1f} mm  '
          + '; '.join(problems + notes))
# AMS colour parts only need to be closed and line up with their one-piece file
for f in pieces:
    tris = load(f)
    key = lambda p: tuple(round(x, 4) for x in p)
    edges = Counter()
    for t in tris:
        k = [key(p) for p in t]
        for i in range(3):
            edges[tuple(sorted((k[i], k[(i + 1) % 3])))] += 1
    bad = sum(1 for c in edges.values() if c != 2)
    if bad:
        failed += 1
        print(f'FAIL {os.path.relpath(f, ROOT)}: mesh not closed ({bad} open edges)')
print(f'\n{len(files)} parts and {len(pieces)} AMS colour files checked, {failed} with problems.')
sys.exit(1 if failed else 0)
