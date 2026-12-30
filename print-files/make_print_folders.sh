#!/usr/bin/env bash
# Rebuild print-files/: one folder per toy with every STL it needs, plus a ZIP of each.
# The source files live in swap-squad-kit/stl and kit-concepts/stl; run this after changing them.
set -euo pipefail
cd "$(dirname "$0")"
SS=../swap-squad-kit/stl
KC=../kit-concepts/stl
rm -rf 1-swap-squad 2-binary-flip-cards 3-guess-my-tower 4-split-and-merge \
       5-bot-commands 6-loop-tiles 7-if-then-sorter 8-tower-puzzle zips
mkdir -p zips

swap_squad() {  # $1 = destination folder
  mkdir -p "$1"
  cp $SS/tower_{1..8}.stl $SS/tray.stl $SS/window.stl "$1"/
}

# 1 Swap Squad
swap_squad 1-swap-squad

# 2 Binary Flip Cards
mkdir -p 2-binary-flip-cards/ams
cp $KC/flip_tile_{1,2,4,8}.stl $KC/flip_stand.stl 2-binary-flip-cards/
cp $KC/ams/flip_tile_*_{base,top}.stl 2-binary-flip-cards/ams/

# 3 Guess My Tower (needs a Swap Squad set)
mkdir -p 3-guess-my-tower
cp $KC/cup_{A..H}.stl $KC/guess_tray.stl 3-guess-my-tower/
mkdir -p 3-guess-my-tower/swap-squad-parts
cp $SS/tower_{1..8}.stl 3-guess-my-tower/swap-squad-parts/

# 4 Split & Merge (needs a Swap Squad set)
mkdir -p 4-split-and-merge
cp $KC/half_tray.stl 4-split-and-merge/
swap_squad 4-split-and-merge/swap-squad-parts

# 5 Bot Commands
mkdir -p 5-bot-commands/ams
cp $KC/bot_pawn.stl $KC/{start,end,wall,gem}_tile.stl $KC/arrow_{forward,left,right}.stl $KC/program_tray.stl $KC/grid_mat.stl 5-bot-commands/
cp $KC/ams/arrow_*_{base,top}.stl $KC/ams/bot_pawn_*.stl $KC/ams/{start,end,wall,gem}_tile_*.stl $KC/ams/grid_mat_*.stl 5-bot-commands/ams/

# 6 Loop Tiles (add-on for Bot Commands)
mkdir -p 6-loop-tiles/ams
cp $KC/loop_x2.stl $KC/loop_x3.stl 6-loop-tiles/
cp $KC/ams/loop_x*_{base,top}.stl 6-loop-tiles/ams/

# 7 If-Then Sorter
mkdir -p 7-if-then-sorter
cp $KC/token_round.stl $KC/token_square.stl $KC/bin_yes.stl $KC/bin_no.stl 7-if-then-sorter/

# 8 Tower Puzzle
mkdir -p 8-tower-puzzle
cp $KC/puzzle_base.stl $KC/disc_{1..5}.stl 8-tower-puzzle/

# Each toy's how-to-print notes come from notes/<folder>.md
for d in [1-8]-*/; do
  d=${d%/}
  cp "notes/$d.md" "$d/README.md"
  cp LICENSE.md "$d/LICENSE.md"
  (rm -f "zips/$d.zip"; zip -qr -X "zips/$d.zip" "$d")
done
echo "Rebuilt $(ls -d [1-8]-*/ | wc -l) toy folders and $(ls zips | wc -l) zips."
