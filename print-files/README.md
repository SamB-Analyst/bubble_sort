# Little Loops Lab: print files

> **⚠ WARNING: CHOKING HAZARD – Small parts. Not for children under 3 years.** For ages 6+, with adult supervision.

One folder per toy, holding every STL file you need to print one set. Each folder has a
README that says how many of each part to print and in which colour.

| Toy | Teaches | Download everything | Browse |
|---|---|---|---|
| 1 Swap Squad | Bubble sort | [1-swap-squad.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/1-swap-squad.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/1-swap-squad) |
| 2 Binary Flip Cards | Binary numbers | [2-binary-flip-cards.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/2-binary-flip-cards.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/2-binary-flip-cards) |
| 3 Guess My Tower | Binary search | [3-guess-my-tower.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/3-guess-my-tower.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/3-guess-my-tower) |
| 4 Split & Merge | Merge sort | [4-split-and-merge.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/4-split-and-merge.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/4-split-and-merge) |
| 5 Bot Commands | Sequencing, debugging | [5-bot-commands.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/5-bot-commands.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/5-bot-commands) |
| 6 Loop Tiles | Loops (add-on for 5) | [6-loop-tiles.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/6-loop-tiles.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/6-loop-tiles) |
| 7 If-Then Sorter | Conditionals | [7-if-then-sorter.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/7-if-then-sorter.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/7-if-then-sorter) |
| 8 Tower Puzzle | Rules, recursion | [8-tower-puzzle.zip](https://github.com/SamB-Analyst/bubble_sort/raw/claude/lucid-babbage-fddu18/print-files/zips/8-tower-puzzle.zip) | [folder](https://github.com/SamB-Analyst/bubble_sort/tree/claude/lucid-babbage-fddu18/print-files/8-tower-puzzle) |

Guess My Tower and Split & Merge use the Swap Squad towers and tray. Their folders include
those files in `swap-squad-parts/`, so skip that folder if you already have a Swap Squad set.

Folders with an `ams/` subfolder have two-colour parts split into `_base` and `_top` files
for the AMS. Printing steps for the Bambu P2S are in
[`../swap-squad-kit/README.md`](../swap-squad-kit/README.md#printing-on-the-bambu-lab-p2s).

Swap Squad is the finished design. Toys 2–8 are first drafts that haven't been test-printed.

## Keeping the folders up to date

The source files live in `swap-squad-kit/stl/` and `kit-concepts/stl/`, and the per-toy notes in
`notes/`. After changing any of them, run `./make_print_folders.sh` to rebuild the folders and ZIPs.

## Licence

CC BY-NC 4.0: free to print for yourself, your classroom or troop, change and share, but not to
sell. Each toy folder and ZIP includes a copy of [`LICENSE.md`](LICENSE.md).
