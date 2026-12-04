# Swap Squad: a hands-on sorting kit

Product #1 for Little Loops Lab. Eight number towers, a tray and a "swap window"
for teaching bubble sort (and later merge sort) to kids aged 6–10, no screen needed.

![Assembled kit](renders/kit.jpg)

## What prints

| File | What it is | Size (mm) |
|---|---|---|
| `stl/towers.stl` | All 8 towers on one plate | 104 × 48 × 52 |
| `stl/tower_1.stl` … `tower_8.stl` | One tower each, for printing by colour | 20 × 20 × 10–52 |
| `stl/tray.stl` | Tray with 8 pockets and finger notches | 201 × 30 × 5 |
| `stl/window.stl` | Swap window that frames two towers | 52 × 39 × 6 |

Tower *n* is *n* steps tall (6 mm per step) and has *n* counting dots on the front,
so kids can compare by number, height or touch.

## Print settings

- PLA, 0.2 mm layers, 15% infill, 3 walls, no supports
- The tray needs a bed at least 205 mm long
- About 70 g of filament and 4–6 hours per kit (estimate; check your slicer)
- Print by colour: e.g. ten copies of `tower_1.stl` in red, then ten of `tower_2.stl` in orange

Suggested colours (as rendered): 1 red, 2 orange, 3 yellow, 4 green, 5 teal, 6 blue, 7 purple, 8 pink.

## Changing the design

Everything is parametric in `swap_squad.scad` (OpenSCAD). Common tweaks:

- Towers stick in the tray: raise `clear` from `0.3` to `0.4`
- Bigger or smaller towers: change `side`, `base_h` and `unit`

Export a part from the command line:

```sh
openscad -D 'part="tower"' -D n=5 -o tower_5.stl swap_squad.scad
openscad -D 'part="tray"' -o tray.stl swap_squad.scad
```
