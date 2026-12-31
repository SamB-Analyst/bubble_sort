# Little Loops Lab: kit concepts

> **⚠ WARNING: CHOKING HAZARD – Small parts. Not for children under 3 years.** For ages 6+, with adult supervision.

First-draft 3D models for the kits after Swap Squad. They're for pictures and
test prints only: none has been printed, timed or weighed yet.

![The six concept kits](renders/concepts.png)

| Kit | Teaches | Parts in `concepts.scad` |
|---|---|---|
| Binary Flip Cards | Binary numbers | `flip_tile` (n = 1, 2, 4, 8), `flip_stand` |
| Guess My Tower | Binary search | `cup` (n = 1–8 sets the letter A–H); uses the Swap Squad towers and tray |
| Split & Merge | Merge sort | `half_tray` ×2; uses the Swap Squad towers and tray |
| Bot Commands + Loop Tiles | Sequencing, loops, debugging | `program_tray`, `pawn` (logo robot), `start_tile`, `end_tile`, `arrow_tile` (n: 0 forward, 1 left, 2 right), `loop_tile` (n = repeats), `grid` (optional mat) |
| If-Then Sorter | Conditionals | `token_round`, `token_square`, `bin` (n: 0 yes, 1 no); flowchart is paper |
| Tower Puzzle | Rules and recursion (ages 8–10) | `puzzle_base`, `disc` (n = 1–5) |

Ready-to-print STL files for every part are in `stl/` (Guess My Tower cups as `cup_A`–`cup_H`,
Bot Commands as `arrow_*`, `loop_x2`, `loop_x3` and `bot_pawn`). Two-colour parts are also in
`stl/ams/` as `_base` and `_top` pairs for printing with the AMS. The flowchart and the lesson
cards are paper; the grid mat can be paper or `grid_mat.stl`. For printing on the Bambu P2S, see
[`../swap-squad-kit/README.md`](../swap-squad-kit/README.md#printing-on-the-bambu-lab-p2s).

Export a part yourself:

```sh
openscad -D 'part="arrow_tile"' -D n=1 -o arrow_left.stl concepts.scad
```

Render a scene picture:

```sh
openscad -D 'scene="bot"' --imgsize=1400,900 --viewall --autocenter -o bot.png concepts.scad
```

Notes for test printing:

- Arrow tiles: cream tile with a coloured arrow (green forward, purple turns). With the AMS, import the `stl/ams/` pair as one object and give each part a slot; without it, pause at 4 mm and swap filament.
- Guess My Tower cups export upside down, ready to print with the open side down. No supports needed.
- The tower and tray sizes match `../swap-squad-kit/swap_squad.scad`. Keep the two files in step.

## Licence

CC BY-NC 4.0: free to print, change and share, but not to sell. See [`LICENSE.md`](LICENSE.md).
