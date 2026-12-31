#!/usr/bin/env python3
"""Re-export every Little Loops Lab STL from the .scad design files, then rebuild print-files/.

Run from anywhere:  python3 tools/export_all.py
Needs OpenSCAD and xvfb-run. One-piece files go to stl/, AMS colour parts to stl/ams/.
"""
import os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SS = os.path.join(ROOT, 'swap-squad-kit')
KC = os.path.join(ROOT, 'kit-concepts')

jobs = []  # (scad, output, {variable: value})

def add(scad, out, **v):
    jobs.append((scad, out, v))

# Swap Squad
for k in range(1, 9):
    add('swap_squad.scad', f'swap-squad-kit/stl/tower_{k}.stl', part='"tower"', n=k)
add('swap_squad.scad', 'swap-squad-kit/stl/towers.stl', part='"towers"')
add('swap_squad.scad', 'swap-squad-kit/stl/tray.stl', part='"tray"')
add('swap_squad.scad', 'swap-squad-kit/stl/window.stl', part='"window"')

# Draft kits: one-colour parts
single = [('flip_stand', 'flip_stand', 1), ('guess_tray', 'guess_tray', 1), ('half_tray', 'half_tray', 1),
          ('program_tray', 'program_tray', 1), ('token_round', 'token_round', 1),
          ('token_square', 'token_square', 1), ('bin', 'bin_yes', 0), ('bin', 'bin_no', 1),
          ('puzzle_base', 'puzzle_base', 1)]
single += [('cup', f'cup_{chr(64 + k)}', k) for k in range(1, 9)]
single += [('disc', f'disc_{k}', k) for k in range(1, 6)]
for part, name, n in single:
    add('concepts.scad', f'kit-concepts/stl/{name}.stl', part=f'"{part}"', n=n)

# Draft kits: colour parts (one-piece file plus one file per AMS colour)
multi = [('flip_tile', f'flip_tile_{v}', v, ['base', 'top']) for v in (1, 2, 4, 8)]
multi += [('arrow_tile', f'arrow_{d}', i, ['base', 'top']) for i, d in enumerate(['forward', 'left', 'right'])]
multi += [('loop_tile', f'loop_x{t}', t, ['base', 'top']) for t in (2, 3)]
multi += [('grid', 'grid_mat', 1, ['base', 'navy']),
          ('pawn', 'bot_pawn', 1, ['base', 'navy', 'yellow', 'coral']),
          ('start_tile', 'start_tile', 1, ['base', 'navy']),
          ('end_tile', 'end_tile', 1, ['base', 'navy', 'yellow']),
          ('wall_tile', 'wall_tile', 1, ['base', 'coral']),
          ('gem_tile', 'gem_tile', 1, ['base', 'navy', 'yellow'])]
for part, name, n, pieces in multi:
    add('concepts.scad', f'kit-concepts/stl/{name}.stl', part=f'"{part}"', n=n)
    for pc in pieces:
        add('concepts.scad', f'kit-concepts/stl/ams/{name}_{pc}.stl', part=f'"{part}"', n=n, piece=f'"{pc}"')


def run(job):
    scad, out, v = job
    folder = SS if scad == 'swap_squad.scad' else KC
    args = ['xvfb-run', '-a', 'openscad', '--export-format', 'binstl', '-o', os.path.join(ROOT, out)]
    for k, val in v.items():
        args += ['-D', f'{k}={val}']
    args.append(os.path.join(folder, scad))
    r = subprocess.run(args, capture_output=True, text=True)
    bad = r.returncode != 0 or 'WARNING' in r.stderr or 'ERROR' in r.stderr
    return out, bad, r.stderr


os.makedirs(os.path.join(KC, 'stl', 'ams'), exist_ok=True)
failed = []
with ThreadPoolExecutor(max_workers=8) as ex:
    for out, bad, err in ex.map(run, jobs):
        if bad:
            failed.append(out)
            print('FAILED', out, '\n', err[-600:])
print(f'Exported {len(jobs) - len(failed)} of {len(jobs)} files.')
if failed:
    sys.exit(1)
subprocess.run([os.path.join(ROOT, 'print-files', 'make_print_folders.sh')], check=True)
