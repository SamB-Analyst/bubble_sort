# CLAUDE.md

This repository holds the design files for **Little Loops Lab**, a small business making
screen-free coding lessons and 3D-printed kits for children aged 6–10. The `lift-check/` folder
belongs to a separate business: leave it alone unless the task is about Lift Check.

Work on the branch `claude/lucid-babbage-fddu18`. The repository is **public**.

## Layout

| Path | What it is |
|---|---|
| `swap-squad-kit/` | Kit #1, Swap Squad (bubble sort): `swap_squad.scad`, `stl/`, `renders/`, printing guide in `README.md` |
| `kit-concepts/` | Draft kits (Binary Flip Cards, Guess My Tower, Split & Merge, Bot Commands, Loop Tiles, If-Then Sorter, Tower Puzzle): `concepts.scad`, `stl/`, `stl/ams/`, `renders/` |
| `print-files/` | One folder and ZIP per toy for people to download. **Generated:** don't edit the toy folders or `zips/` by hand |
| `print-files/notes/` | The per-toy README text copied into each toy folder |
| `tools/` | `export_all.py` re-exports every STL and rebuilds `print-files/`; `check_designs.py` checks them |
| `fonts/` | Fredoka Bold, the brand font used in the designs (SIL Open Font Licence) |
| `DESIGN_RULES.md` | Sturdiness, kid-safety, printing and brand rules for every part |
| `sorting_algorithms.py` | Sorting algorithms in Python (MIT) |

## Rules

- **Edit the `.scad` design files, never the STLs.** Export STLs with OpenSCAD, e.g.
  `openscad -D 'part="arrow_tile"' -D n=1 -o kit-concepts/stl/arrow_left.stl kit-concepts/concepts.scad`.
  Renders need a virtual display: prefix `xvfb-run -a`.
- **After changing a design, run `python3 tools/export_all.py`** (exports every STL and rebuilds the
  toy folders and ZIPs), then **`python3 tools/check_designs.py`**, which must report 0 problems.
  After changing only a note, `print-files/make_print_folders.sh` is enough.
- **Follow `DESIGN_RULES.md`** for wall thickness, smallest features, rounded edges, text size and colours.
- **Two-colour parts** for the AMS come as separate files in `stl/ams/`: `_base` and `_top` pairs, or
  `_base`, `_navy`, `_yellow`, `_coral` for the robot and Start/End tiles. Parts in a set must not
  overlap. Also export a one-piece version in `stl/`.
- **Printer:** Bambu Lab P2S with AMS (4 slots), 256 × 256 mm bed. Parts lie flat with no supports;
  check each export's size and that it sits on z = 0.
- **Swap Squad sizes are shared:** `concepts.scad` copies the tower and tray sizes from
  `swap_squad.scad` (towers 20 mm, pitch 24 mm). Keep them in step.
- **Brand colours:** navy `#232d49`, yellow `#f8b134`, coral `#e96c59`, cream `#f7f4ec`.
- **The logo is private.** Never add the logo files to this repository.
- **Licences:** designs, STLs, renders and instructions are CC BY-NC 4.0 (`LICENSE.md` in each
  folder); code is MIT (`LICENSE-CODE`). See `LICENSING.md`.
- **Children's product:** kits are for ages 6+. Avoid sharp points and thin breakable parts; keep the
  smallest printed feature about 1 mm or more.
- Don't put "Girl Scouts", badge names or "Hour of Code" in file names, READMEs or renders.
- Nothing here has been test-printed yet; say so when describing sizes, weights or print times.
