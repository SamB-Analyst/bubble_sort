# Bot Commands (sequencing and debugging)

Everything to print for one set.

| File | How many | Colour |
|---|---|---|
| `program_tray.stl` (248 × 52 mm, steps 1–8) | 1 | Cream |
| `bot_pawn.stl` (the logo robot, prints lying face up) | 1 | Cream head, navy face, coral cheeks and ear, yellow ear and antenna |
| `start_tile.stl`, `end_tile.stl` | 1 of each | Cream tile, navy face and text, yellow star |
| `arrow_forward.stl` | 8–10 | Cream tile, green arrow |
| `arrow_left.stl`, `arrow_right.stl` | 3–4 of each | Cream tile, purple arrow |
| `grid_mat.stl` (156 × 156 mm, optional) | 1 | Cream |

Kids put the **Start** and **End** tiles on the grid, plan a path between them, then line up arrow
tiles in the **program tray**, left to right, then move the robot one step at a
time. The tray is 248 mm long, so place it straight along the plate on the P2S (256 mm); don't
rotate it. A Loop Tile bracket fits in the tray too.

The **grid mat** is optional: a paper grid with 30 mm squares works just as well.

**With the AMS:** use the pairs in `ams/`. In Bambu Studio choose **File → Import**, select the
`_base` and `_top` file of one part together, and answer **Yes** to *"Load these files as a single
object with multiple parts?"*. Then give the top part its own filament slot.
**Without the AMS:** use the one-piece files and add a **Pause** at 4 mm in the slicer preview to swap filament.

*First draft: not test-printed yet. Print one of each part and check the fit before a full set.*

**The robot in four colours with the AMS:** load cream, navy, yellow and coral (the logo colours).
Import all four `ams/bot_pawn_*.stl` files at once and answer **Yes** to *"single object with
multiple parts"*, then give each part its slot: `_base` cream, `_navy` navy, `_yellow` yellow,
`_coral` coral. The Start and End tiles work the same way with their `_base`, `_navy` and
`_yellow` files.
