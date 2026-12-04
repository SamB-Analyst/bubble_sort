# Little Loops Lab: kit concepts

First-draft 3D models for the kits after Swap Squad. They're for pictures and
test prints only: none has been printed, timed or weighed yet.

![The six concept kits](renders/concepts.png)

| Kit | Teaches | Parts in `concepts.scad` |
|---|---|---|
| Binary Flip Cards | Binary numbers | `flip_tile` (n = 1, 2, 4, 8), `flip_stand` |
| Guess My Tower | Binary search | `cup` (n = 1–8 sets the letter A–H); uses the Swap Squad towers and tray |
| Split & Merge | Merge sort | `half_tray` ×2; uses the Swap Squad towers and tray |
| Bot Commands + Loop Tiles | Sequencing, loops, debugging | `pawn`, `arrow_tile` (n: 0 forward, 1 left, 2 right), `loop_tile` (n = repeats), `grid` |
| If-Then Sorter | Conditionals | `token_round`, `token_square`, `bin` (n: 0 yes, 1 no); flowchart is paper |
| Tower Puzzle | Rules and recursion (ages 8–10) | `puzzle_base`, `disc` (n = 1–5) |

Export a part:

```sh
openscad -D 'part="arrow_tile"' -D n=1 -o arrow_left.stl concepts.scad
```

Render a scene picture:

```sh
openscad -D 'scene="bot"' --imgsize=1400,900 --viewall --autocenter -o bot.png concepts.scad
```

Notes for test printing:

- Arrow tiles look best with a filament change at 4 mm, so the arrow comes out white.
- Guess My Tower cups export upside down, ready to print open side down.
- The tower and tray sizes match `../swap-squad-kit/swap_squad.scad`. Keep the two files in step.
