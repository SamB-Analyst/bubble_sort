# Little Loops Lab design rules

Every printed part follows these rules. `tools/check_designs.py` checks the ones a file can
show; the rest are checked by eye in the renders. Nothing has been test-printed yet: confirm the
numbers marked *test* on the first prints.

## Sturdy

| Rule | Value |
|---|---|
| Walls kids squeeze or lift (cups, bins) | 2 mm or more |
| Other walls and floors | 1.6 mm or more |
| Smallest printed feature (lines, dots, eye highlights) | 1 mm or more |
| Uprights (pegs) | 15 mm or more across, with a wide fillet at the base (stress-tested at 67 N) |
| Raised colour details | 0.8–1.6 mm tall |
| Pressed-in details | 0.6 mm deep, never more than a third of the wall |
| Thin parts that hang out (robot ears, antenna) | reach down to the print plate, so nothing is printed in mid-air |

## Kid-friendly

- Ages 6+. Many parts fit the small-parts test cylinder, so every kit, README, listing and
  package carries: "⚠ WARNING: CHOKING HAZARD – Small parts. Not for children under 3 years." The checker lists those parts.
- No sharp edges: vertical corners rounded 2 mm or more, top edges chamfered 0.6 mm, bottom
  edges 0.4 mm (also stops "elephant's foot" on the first layer).
- No sharp points: arrow tips, stars and gems are rounded 0.5–0.6 mm.
- Text 4.5 mm tall or more, in the rounded brand font (Fredoka Bold).
- Pieces that fit together: 0.3 mm clearance on each side (*test*); slots 0.4 mm on each side.
- Every piece a child handles has one clear job, and its colour or shape says what it is: teal
  arrows go forward, coral arrows turn, coral walls block, yellow gems are collected.

## Printable on the Bambu P2S

- Largest part 240 × 240 mm (bed 256 mm, room for a skirt).
- Flat bottom on z = 0, no supports, overhangs within 45°.
- Each part is modelled in its printing position. The robot prints lying on its back, face up.
- Colours: up to four per part, from the AMS slots below. Colour parts come as separate files in
  `stl/ams/` that don't overlap, plus a one-piece file in `stl/`.

## Brand

| AMS slot | Colour | Used for |
|---|---|---|
| 1 | Cream `#f7f4ec` | tiles, trays, robot head |
| 2 | Navy `#232d49` | outlines, faces, text, Loop Tiles |
| 3 | Yellow `#f8b134` | stars, gems, labels, robot ear and antenna |
| 4 | Coral `#e96c59` | walls, turn arrows, cheeks, robot ear and antenna |

Also used: teal `#2a9d8f` (forward arrows, YES bin) and the eight rainbow tower colours, which
belong to Swap Squad.

- Large parts carry "LITTLE LOOPS LAB" pressed into the underside, mirrored so it reads from below.
- The logo artwork is private and never goes in this repository. The robot pawn is drawn after
  the logo but is a product design.
