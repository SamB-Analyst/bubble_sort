# Swap Squad: a hands-on sorting kit

> **⚠ WARNING: CHOKING HAZARD – Small parts. Not for children under 3 years.** For ages 6+, with adult supervision.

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

## Printing on the Bambu Lab P2S

1. Install **Bambu Studio** (free) and sign in, so it can send prints to the printer over Wi-Fi.
2. Pick the printer **Bambu Lab P2S**, plate **Textured PEI** and filament **Bambu PLA Basic**
   (or the generic PLA profile for other brands), with the **0.20 mm Standard** process.
3. Drag the STL files onto the plate and press **Arrange** (A). The whole kit fits on one
   256 × 256 mm plate, and so do about 60 towers of one colour.
4. **Slice plate**, check the preview, then **Print plate**.

**One colour per plate.** With the AMS you *can* give each tower its own colour on one plate, but
then the printer swaps filament on almost every layer, which wastes plastic and time. Print a
plate of red #1 towers, then a plate of orange #2s.

### Using the AMS

Load up to four spools. Bambu filament is recognised automatically; for other brands, tap the
slot on the printer screen and set the type and colour. In Bambu Studio, click the **sync** icon
next to *Filament* so the slots match what is loaded.

**Single-colour parts** (towers, trays, cups, discs): select the object and pick its filament
slot in the list on the left. Load four tower colours at once and print one colour per plate
without swapping spools by hand.

**Two-colour parts** use the files in `../kit-concepts/stl/ams/`, which come in pairs:
`…_base.stl` (the tile) and `…_top.stl` (the raised arrow, dots or label).

1. **File → Import** and select *both* files of a pair at once
   (for example `arrow_left_base.stl` and `arrow_left_top.stl`).
2. When Bambu Studio asks *"Load these files as a single object with multiple parts?"*,
   click **Yes**. The top sits exactly on the tile.
3. In the object list, click the top part and choose its filament slot.
4. Copy and paste the object to fill the plate, then **Slice plate** and **Print plate**.
   Bambu Studio adds a small *prime tower* for colour changes; leave it on.

Suggested AMS loading for the tiles: slot 1 cream (tiles), slot 2 green (forward arrows),
slot 3 purple (turn arrows), slot 4 white (dots and numbers on the Binary Flip Cards).
The Loop Tiles need black and yellow, so print them on a separate plate.

**Without the AMS** use the one-piece files in `../kit-concepts/stl/`: in the preview, drag the
layer slider to the first layer above 4 mm (3 mm for Loop Tiles), click **+**, choose **Pause**,
swap filament when the printer stops, then resume.

## Changing the design

Everything is parametric in `swap_squad.scad` (OpenSCAD). Common tweaks:

- Towers stick in the tray: raise `clear` from `0.3` to `0.4`
- Bigger or smaller towers: change `side`, `base_h` and `unit`

Export a part from the command line:

```sh
openscad -D 'part="tower"' -D n=5 -o tower_5.stl swap_squad.scad
openscad -D 'part="tray"' -o tray.stl swap_squad.scad
```

## Licence

The designs and files in this folder are licensed under CC BY-NC 4.0: free to print, change and
share, but not to sell. See [`LICENSE.md`](LICENSE.md).
