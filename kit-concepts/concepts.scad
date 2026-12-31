// Little Loops Lab: models for the kits after Swap Squad.
// First drafts for pictures and test prints; nothing here has been printed yet.
// Design rules: ../DESIGN_RULES.md. Check exports with ../tools/check_designs.py.
//
// Preview one kit:  openscad -D 'scene="flip"' -o flip.png concepts.scad
// Export one part:  openscad -D 'part="flip_tile"' -D n=4 -o flip_tile_4.stl concepts.scad
// Export one colour of a part (AMS):  add -D 'piece="navy"' (or base, top, yellow, coral)
//
// Scenes: "flip", "guess", "merge", "bot", "ifthen", "puzzle"
// Parts:  "flip_tile" (n = 1, 2, 4 or 8), "flip_stand", "cup" (n = 1..8 for the letter),
//         "guess_tray", "half_tray", "pawn", "start_tile", "end_tile", "wall_tile",
//         "gem_tile", "arrow_tile" (n: 0 forward, 1 left, 2 right), "loop_tile" (n = repeats),
//         "grid", "program_tray", "token_round", "token_square", "bin" (n: 0 yes, 1 no),
//         "puzzle_base", "disc" (n = 1..5)

use <../swap-squad-kit/swap_squad.scad>
use <../fonts/Fredoka-Bold.ttf>

scene = "flip";
part  = "";
piece = "all";   // colour parts for the AMS: "base", "top", "navy", "yellow", "coral" or "all"
n     = 1;

font  = "Fredoka Light:style=Bold";   // rounded brand lettering (Fredoka, SIL Open Font Licence)
brand = "LITTLE LOOPS LAB";
$fn   = 48;

// ---- Little Loops Lab colours: also the four AMS slots
l_cream = "#f7f4ec"; l_navy = "#232d49"; l_yellow = "#f8b134"; l_coral = "#e96c59";
l_orange = "#ebaa5a"; l_teal = "#2a9d8f";
rainbow = ["#e63946","#f4a261","#f2c84b","#7cc66b","#2a9d8f","#3a86ff","#8a5cf5","#ff70a6"];  // tower colours

module colour_part(name, c) { if (piece == "all" || piece == name) color(c) children(); }
module rr2(w, h, r) offset(r) offset(-r) square([w, h], center=true);
module rbox(l, w, h, r) linear_extrude(h) rr2(l, w, r);

// Rounded box with a 0.6 mm chamfer on the top edges and 0.4 mm at the bottom (no sharp edges,
// no elephant's foot). Used for everything kids hold.
module cbox(l, w, h, r, c=0.6, cb=0.4) hull() {
    linear_extrude(0.01) rr2(l - 2*cb, w - 2*cb, max(r - cb, 0.5));
    translate([0,0,cb]) linear_extrude(h - c - cb) rr2(l, w, r);
    translate([0,0,h - 0.01]) linear_extrude(0.01) rr2(l - 2*c, w - 2*c, max(r - c, 0.5));
}
// "LITTLE LOOPS LAB" pressed 0.6 mm into the underside, mirrored so it reads from below.
module brand_under(size=5) translate([0,0,-0.01]) linear_extrude(0.61) mirror([1,0,0])
    text(brand, size=size, font=font, halign="center", valign="center");
module label(s, size) text(s, size=size, font=font, halign="center", valign="center");

// ---------------------------------------------------------------- Swap Squad (copied sizes)
side = 20; base_h = 10; unit = 6; pitch = 24; tray_t = 5; pocket_dep = 2.5;
function th(k) = base_h + (k-1)*unit;

// ---------------------------------------------------------------- Binary Flip Cards
// Four cards with 1, 2, 4 and 8 raised dots and the number at the top; the back is blank.
// Face forward = "on", turned round = "off". The stand's slots are labelled 8 4 2 1.
fl_w = 34; fl_h = 46; fl_t = 4; fl_dot = 5.5;
module flip_tile(v) {
    colour_part("base", l_navy) cbox(fl_w, fl_h, fl_t, 4);
    cols = v >= 4 ? 2 : 1;
    rows = v / cols;
    colour_part("top", l_cream) translate([0,0,fl_t - 0.01]) linear_extrude(1.2) {
        for (c = [0:cols-1], r = [0:rows-1])
            translate([(c - (cols-1)/2)*11, (r - (rows-1)/2)*7.5 + 1]) circle(d=fl_dot);
        translate([0, fl_h/2 - 6]) label(str(v), 6.5);
    }
}
fl_gap = 40; fl_sd = 28; fl_sh = 12; fl_slot = 9;
module flip_stand() difference() {
    cbox(4*fl_gap + 8, fl_sd, fl_sh, 5);
    for (i = [0:3]) translate([(i-1.5)*fl_gap, 0, fl_sh - fl_slot + fl_slot/2 + 0.5])
        cube([fl_w + 1.2, fl_t + 0.8, fl_slot + 1], center=true);
    for (i = [0:3]) translate([(i-1.5)*fl_gap, -fl_sd/2 + 6, fl_sh - 0.6]) linear_extrude(1)
        label(str([8,4,2,1][i]), 6.5);
    brand_under(6);
}
module scene_flip() {
    on = [1,1,0,1];   // 8 4 2 1 -> 1101 = 13
    color(l_cream) flip_stand();
    for (i = [0:3])
        translate([(i-1.5)*fl_gap, 0, fl_sh - fl_slot + fl_h/2])
            rotate([90,0,on[i] ? 0 : 180]) translate([0,0,-fl_t/2]) flip_tile([8,4,2,1][i]);
    color(l_navy) translate([0,-34,0]) cbox(46, 16, 2, 3);
    color(l_yellow) translate([0,-34,1.99]) linear_extrude(1) label("= 13", 8);
}

// ---------------------------------------------------------------- Guess My Tower
// Eight lettered cups hide the sorted towers. Kids learn to lift the middle cup first.
// The cups are wider than the Swap Squad pocket spacing, so they get their own tray.
cup_wall = 2; cup_in = side + 1.6; cup_o = cup_in + 2*cup_wall; cup_h = th(8) + 4.4;
module cup(k) difference() {
    cbox(cup_o, cup_o, cup_h, 4);
    translate([0,0,-0.1]) rbox(cup_in, cup_in, cup_h - 2.4 + 0.1, 3);
    translate([0,0,cup_h - 0.6]) linear_extrude(1) label("?", 13);
    translate([0, -cup_o/2 + 0.6, cup_h/2 + 4]) rotate([90,0,0]) linear_extrude(1) label(chr(64 + k), 11);
}
gt_pitch = 28;
module guess_tray() difference() {
    l = 7*gt_pitch + side + 16;
    cbox(l, 32, tray_t, 4);
    for (i = [0:7]) translate([(i-3.5)*gt_pitch, 0, tray_t - pocket_dep])
        rbox(side + 0.6, side + 0.6, pocket_dep + 0.1, 2.5);
    brand_under(5);
}
module scene_guess() {
    color(l_cream) guess_tray();
    for (i = [0:7]) {
        x = (i-3.5)*gt_pitch;
        if (i == 3 || i == 5) color(rainbow[i]) translate([x,0,tray_t - pocket_dep]) tower(i+1);
        lifted = (i == 3);
        if (i != 5) color(lifted ? l_yellow : l_navy)
            translate([x, lifted ? -36 : 0, lifted ? tray_t + 44 : tray_t - pocket_dep]) cup(i+1);
    }
    color(l_navy) translate([0,-46,0]) cbox(78, 16, 2, 3);
    color(l_yellow) translate([0,-46,1.99]) linear_extrude(1) label("higher or lower?", 6);
}

// ---------------------------------------------------------------- Split & Merge
module half_tray() difference() {
    cbox(4*pitch + 8, 30, tray_t, 4);
    for (i = [0:3]) translate([(i-1.5)*pitch, 0, tray_t - pocket_dep])
        rbox(side + 0.6, side + 0.6, pocket_dep + 0.1, 2.5);
    brand_under(4.2);
}
module scene_merge() {
    left = [2,5,7,8]; right = [1,3,4,6];
    for (s = [0:1]) {
        set = s == 0 ? left : right;
        translate([(s == 0 ? -1 : 1)*(2*pitch + 14), 48, 0]) {
            color(s == 0 ? l_yellow : l_coral) half_tray();
            for (i = [0:3]) if (!(s == 1 && i == 0) && !(s == 0 && i == 0) && !(s == 1 && i == 1))
                color(rainbow[set[i]-1]) translate([(i-1.5)*pitch, 0, tray_t - pocket_dep]) tower(set[i]);
        }
    }
    color(l_cream) tray();
    for (i = [0:2]) color(rainbow[i]) translate([-3.5*pitch + i*pitch, 0, tray_t - pocket_dep]) tower(i+1);
}

// ---------------------------------------------------------------- Bot Commands + Loop Tiles
cell = 30; tile = 26; tile_t = 4;

module arrow2d(kind) offset(r=0.6) offset(delta=-0.6) {      // rounded tips, no sharp points
    if (kind == 0) {
        translate([-2.2,-9]) square([4.4,12]);
        polygon([[-7.5,2],[7.5,2],[0,10.5]]);
    } else mirror([kind == 2 ? 1 : 0, 0]) {
        translate([1.8,-9]) square([4.4,9.2]);
        translate([-2,0]) intersection() { difference() { circle(r=8.2); circle(r=3.8); } square([9,9]); }
        polygon([[-2,0.6],[-2,11.4],[-9.5,6]]);
    }
}
module arrow_tile(kind) {
    colour_part("base", l_cream) cbox(tile, tile, tile_t, 3);
    colour_part("top", kind == 0 ? l_teal : l_coral) translate([0,0,tile_t - 0.01]) linear_extrude(1.2) arrow2d(kind);
}
module loop_tile(times, slots=2) {
    inner = slots*(tile + 2) + 1;
    colour_part("base", l_navy) difference() {
        union() {
            cbox(inner + 8, tile + 8, 3.2, 4);
            translate([-(inner + 8)/2 - 9, 0, 0]) cbox(22, tile + 8, 3.2, 4);
        }
        translate([0,0,1.6]) rbox(inner, tile + 1, 3, 2);
    }
    colour_part("top", l_yellow) translate([-(inner + 8)/2 - 9, 0, 3.19]) linear_extrude(1.2) {
        label(str("x", times), 8);
    }
}

// Robot pawn drawn from the Little Loops Lab logo: navy outline and face screen with top and
// bottom panels, big eyes with highlights, coral cheeks, yellow ear on its right, coral ear on its
// left, yellow cap and stem, and an infinity-loop antenna, yellow and coral. The face points +y.
// Exported lying on its back: ears, cap and antenna reach the back so everything sits flat.
rb_w = 22; rb_h = 19; rb_d = 15; rb_r = 6; rb_f = 0.8;
module on_front(h=rb_f) translate([0, rb_d/2 + h, 0]) rotate([90,0,0]) linear_extrude(h) children();
module pawn_head() translate([0, rb_d/2, rb_h/2]) rotate([90,0,0]) linear_extrude(rb_d) rr2(rb_w, rb_h, rb_r);
sc_w = 14; sc_h = 9.6; sc_z = rb_h/2 - 0.3;                     // face screen
module pawn_navy2d() {
    translate([0, rb_h/2]) difference() { rr2(rb_w, rb_h, rb_r); rr2(rb_w - 2.4, rb_h - 2.4, rb_r - 1.2); }  // outline
    translate([0, sc_z]) difference() { rr2(sc_w, sc_h, 3); rr2(sc_w - 2, sc_h - 2, 2); }                   // screen
    for (sx = [-1, 1]) {
        translate([sx*5, sc_z + sc_h/2 + 1.1]) square([1, 2.4], center=true);   // top panel sides
        translate([sx*5, sc_z - sc_h/2 - 1.1]) square([1, 2.4], center=true);   // bottom panel sides
        translate([sx*(sc_w/2 + 1.1), sc_z]) square([2.4, 1], center=true);    // side bars
        translate([sx*3, sc_z + 0.9]) difference() {                            // eyes with highlights
            circle(d=3.6);
            translate([0.6, 0.6]) circle(d=1.2);
        }
    }
    translate([-3.2, rb_h - 2.6]) circle(d=1.2);                                // dot on the top panel
    translate([2, 2.6]) circle(d=1.2);                                          // dot on the bottom panel
    translate([0, sc_z - 1.1]) intersection() {                                // smile
        difference() { circle(r=2.1); circle(r=1.1); }
        translate([-4, -4]) square([8, 3.6]);
    }
}
module pawn_coral_front2d() {
    for (sx = [-1, 1]) translate([sx*4.4, sc_z - 1.5]) scale([1.3, 0.75]) circle(d=2.2);  // cheeks
    translate([3.8, 2.6]) circle(d=1.2);                                                  // second dot
}
// infinity loop: a lemniscate, one solid yellow piece with stem and cap (no colour seam through
// it), sized to pass a 67 N push (ASTM F963 tension load, ages 3-8) at a factor of 2.15 of 2.
lem_a = 10;     // lobe size: wider so the loop keeps open holes at the thicker stroke
lem_w = 5;      // loop stroke: 3.6 mm reached only 1.97 of 2 at a 67 N push
function lem(t) = let(s = sin(t), c = cos(t)) [lem_a*c/(1 + s*s), lem_a*s*c/(1 + s*s)];
module lemniscate2d() for (i = [0:71]) hull() {
    translate(lem(i*5)) circle(d=lem_w, $fn=20);
    translate(lem(i*5 + 5)) circle(d=lem_w, $fn=20);
}
ant_z = rb_h + 10;      // centre of the loop
ant_t = 9;              // antenna depth (front to back): 5.5 mm failed a 67 N push (factor 1.09 of 2)
ant_s = 9;              // stem width (was 6)
module lemniscate_at() translate([0, ant_z]) lemniscate2d();
module back_slab(t) translate([0, -rb_d/2 + t, 0]) rotate([90,0,0]) linear_extrude(t) children();
module ear3d(sx) translate([sx*(rb_w/2 + 1.1), -rb_d/2 + 11, rb_h/2]) rotate([90,0,0]) {
    linear_extrude(11) rr2(3.4, 11, 1.6);                                          // ear, from the back
    translate([sx*2.3, 0, 0]) linear_extrude(7) rr2(2.4, 4.2, 1.1);                // knob
}
module pawn_yellow() {
    ear3d(1);
    translate([0, rb_d/2, 0]) rotate([90,0,0]) linear_extrude(rb_d)            // cap, full depth
        polygon([[-5.5, rb_h - 0.6], [5.5, rb_h - 0.6], [4, rb_h + 2.4], [-4, rb_h + 2.4]]);
    back_slab(ant_t) polygon([[-6.5, rb_h + 2], [6.5, rb_h + 2], [ant_s/2, rb_h + 5],    // stem, widened where it
        [ant_s/2, ant_z], [-ant_s/2, ant_z], [-ant_s/2, rb_h + 5]]);                // meets the cap
    back_slab(ant_t) lemniscate_at();                                           // whole loop, one solid colour
}
module pawn_coral() difference() {
    union() {
        on_front() pawn_coral_front2d();
        ear3d(-1);
        // coral as a 1 mm layer on the front of the right-hand lobe only: no colour seam through the loop
        translate([0, -rb_d/2 + ant_t + 1, 0]) rotate([90,0,0]) linear_extrude(1.01)
            intersection() { offset(-0.6) lemniscate_at(); translate([-20, ant_z - 10]) square([19.4, 20]); }
    }
    pawn_yellow();
}
module pawn() {
    colour_part("base", l_cream) difference() { pawn_head(); pawn_yellow(); pawn_coral(); }
    colour_part("navy", l_navy) difference() { on_front() pawn_navy2d(); pawn_coral(); }
    colour_part("yellow", l_yellow) pawn_yellow();
    colour_part("coral", l_coral) pawn_coral();
}

// Challenge tiles: an adult lays out Start, End, walls and gems on the grid to set a challenge.
gt = 28; gt_t = 3; gt_top = 1;
module gtile() colour_part("base", l_cream) cbox(gt, gt, gt_t, 3);
module on_tile(h=gt_top) translate([0,0,gt_t - 0.01]) linear_extrude(h) children();
module start_tile() {
    gtile();
    colour_part("navy", l_navy) on_tile() {
        translate([0, 4.6]) {
            difference() { rr2(15, 11, 3.5); rr2(12.6, 8.6, 2.4); }
            for (x = [-3, 3]) translate([x, 0.8]) circle(d=2.8);
            translate([0, -1]) intersection() { difference() { circle(r=2.2); circle(r=1.2); } translate([-4, -4]) square([8, 3.4]); }
        }
        translate([0, -7.6]) label("START", 4.8);
    }
}
module star2d(ro=8, ri=4) offset(r=0.6) offset(delta=-0.6)
    polygon([for (a = [0:9]) let(r = a%2 ? ri : ro) [r*sin(a*36), r*cos(a*36)]]);
module end_tile() {
    gtile();
    colour_part("navy", l_navy) on_tile() {
        translate([0, 3.6]) difference() { offset(1.25) star2d(); offset(0.15) star2d(); }
        translate([0, -8.2]) label("END", 5.2);
    }
    colour_part("yellow", l_yellow) translate([0, 3.6, 0]) on_tile(1.6) star2d();
}
module wall_tile() {       // robot can't pass: a low coral wall with brick lines
    gtile();
    colour_part("coral", l_coral) translate([0,0,gt_t - 0.01]) difference() {
        cbox(24, 10, 8, 2.5);
        for (z = [2.6, 5.4]) translate([0, -5, z]) cube([30, 1.2, 0.6], center=true);
        for (x = [-6, 6]) translate([x, -5, 1.3]) cube([0.6, 1.2, 2.4], center=true);
        translate([0, -5, 4]) cube([0.6, 1.2, 2.4], center=true);
    }
}
module gem2d() offset(r=0.5) offset(delta=-0.5) polygon([[-7,2],[-4,6],[4,6],[7,2],[0,-7]]);
module gem_tile() {         // collect it on the way
    gtile();
    colour_part("navy", l_navy) on_tile() difference() { offset(1.25) gem2d(); offset(0.15) gem2d(); };
    colour_part("yellow", l_yellow) on_tile(1.6) gem2d();
}

grid_t = 2;     // mat thickness: 1.5 mm left only 0.9 mm under the lettering
module grid(cells=5) {
    colour_part("base", l_cream) difference() {
        translate([0,0,-grid_t]) cbox(cells*cell + 6, cells*cell + 6, grid_t, 4, 0.4, 0.3);
        translate([0,0,-grid_t]) brand_under(6);       // leaves 1.4 mm under the lettering
    }
    colour_part("navy", l_navy) translate([0,0,-0.01]) linear_extrude(0.6) for (i = [0:cells]) {
        translate([-cells*cell/2 + i*cell, 0]) square([1.2, cells*cell + 1.2], center=true);
        translate([0, -cells*cell/2 + i*cell]) square([cells*cell + 1.2, 1.2], center=true);
    }
}

// Program tray: arrow tiles and Loop Tiles line up left to right; steps 1-8 on the front lip.
// 29 mm pitch keeps the tray at 240 mm, inside the P2S bed with room for a skirt.
pt_slots = 8; pt_pitch = 29; pt_in_w = 36; pt_floor = 2; pt_h = 6; pt_wall = 4; pt_lip = 12;
pt_in_l = pt_slots*pt_pitch;
module program_tray() difference() {
    ow = pt_wall + pt_in_w + pt_lip;
    translate([0, (pt_wall - pt_lip)/2, 0]) cbox(pt_in_l + 2*pt_wall, ow, pt_h, 4);
    translate([0,0,pt_floor]) rbox(pt_in_l, pt_in_w, pt_h, 2);
    for (i = [0:pt_slots-1]) translate([-pt_in_l/2 + (i + .5)*pt_pitch, -pt_in_w/2 - pt_lip/2, pt_h - .6])
        linear_extrude(1) label(str(i+1), 7);
    translate([0, (pt_wall - pt_lip)/2, 0]) brand_under(7);
}
function pt_x(i) = -pt_in_l/2 + (i + .5)*pt_pitch;

module scene_bot() {
    translate([0,50,0]) {
        grid();
        translate([-2*cell, -2*cell, 0]) { start_tile(); translate([0,0,gt_t]) rotate([0,0,-90]) pawn(); }
        translate([0, 2*cell, 0]) end_tile();
        translate([-1*cell, 0, 0]) wall_tile();
        translate([1*cell, 1*cell, 0]) gem_tile();
    }
    translate([0, -86, 0]) {
        color(l_cream) program_tray();
        seq = [0,0,1];
        for (i = [0:2]) translate([pt_x(i), 0, pt_floor]) arrow_tile(seq[i]);
        translate([pt_x(3) - 14.5 + 52.5 + 1, 0, pt_floor]) {
            loop_tile(2);
            for (i = [0:1]) translate([-14 + i*(tile+2) + 0.5, 0, 1.6]) arrow_tile(0);
        }
    }
}

// ---------------------------------------------------------------- If-Then Sorter
tok_t = 5;
module token_round()  hull() { cylinder(d=23.2, h=0.4); translate([0,0,0.4]) cylinder(d=24, h=tok_t - 1); cylinder(d=22.8, h=tok_t); }
module token_square() cbox(22, 22, tok_t, 3);
module bin(yes) difference() {
    cbox(70, 50, 14, 6);
    translate([0,0,2.4]) rbox(64, 44, 14, 4);
    translate([0,-25 + 0.6,7.4]) rotate([90,0,0]) linear_extrude(1) label(yes ? "YES" : "NO", 7.5);
    brand_under(5);
}
module scene_ifthen() {
    color("#ffffff") translate([0,40,0]) rbox(150, 46, 1, 4);
    color(l_yellow) translate([0,48,1]) rotate([0,0,45]) linear_extrude(1) rr2(22, 22, 2);
    color(l_navy) translate([0,48,2]) linear_extrude(.6) label("round?", 5);
    color(l_navy) translate([-45,28,1]) linear_extrude(.6) label("yes", 6);
    color(l_navy) translate([45,28,1]) linear_extrude(.6) label("no", 6);
    color(l_teal) translate([-45,-20,0]) bin(true);
    color(l_coral) translate([45,-20,0]) bin(false);
    color(l_navy) translate([-56,-24,2.4]) token_round();
    color(l_yellow) translate([-32,-16,2.4]) token_round();
    color(l_yellow) translate([42,-20,2.4]) token_square();
    color(l_navy) translate([0,-68,0]) token_square();
    color(l_yellow) translate([30,-70,0]) token_round();
    color(l_navy) translate([-30,-72,0]) token_round();
}

// ---------------------------------------------------------------- Tower Puzzle
// Pegs are 12 mm thick with a wide fillet at the base and a rounded top. A stress test of a
// 30 N sideways pull on a 10 mm peg failed where the layers meet the fillet (factor 1.83 of 2).
pz_gap = 62; pz_peg = 15; pz_hole = 16.6;   // 12 mm pegs failed a 67 N sideways pull (factor 1.32 of 2)
module puzzle_base() difference() {
    union() {
        cbox(3*pz_gap + 14, 56, 6, 6);
        for (i = [-1:1]) translate([i*pz_gap, 0, 5.9]) {
            cylinder(d1=pz_peg + 8, d2=pz_peg, h=4);
            cylinder(d=pz_peg, h=40);
            translate([0,0,40]) scale([1,1,0.6]) sphere(d=pz_peg);
        }
    }
    brand_under(6);
}
module disc(k) {
    d = 24 + k*9;
    difference() {
        hull() { cylinder(d=d - 1.2, h=7, $fn=96); translate([0,0,0.6]) cylinder(d=d, h=5.8, $fn=96); }
        translate([0,0,-1]) cylinder(d=pz_hole, h=9);
        translate([0,0,-0.01]) cylinder(d1=pz_hole + 2, d2=pz_hole, h=1);       // chamfered hole
        translate([0,0,6.01]) cylinder(d1=pz_hole, d2=pz_hole + 2, h=1);
    }
}
module scene_puzzle() {
    color(l_cream) puzzle_base();
    pegs = [[5,4],[1],[3,2]];
    cols = [l_coral, l_yellow, l_teal, l_orange, l_navy];
    for (p = [0:2]) for (j = [0:len(pegs[p])-1])
        color(cols[pegs[p][j]-1]) translate([(p-1)*pz_gap, 0, 8.2 + j*7]) disc(pegs[p][j]);
}

// ---------------------------------------------------------------- dispatch
if (part == "") {
    if (scene == "flip")   scene_flip();
    if (scene == "guess")  scene_guess();
    if (scene == "merge")  scene_merge();
    if (scene == "bot")    scene_bot();
    if (scene == "ifthen") scene_ifthen();
    if (scene == "puzzle") scene_puzzle();
}
if (part == "flip_tile")    flip_tile(n);
if (part == "flip_stand")   flip_stand();
if (part == "cup")          translate([0,0,cup_h]) rotate([180,0,0]) cup(n);
if (part == "guess_tray")   guess_tray();
if (part == "half_tray")    half_tray();
if (part == "pawn")         translate([0,0,rb_d/2]) rotate([90,0,0]) pawn();
if (part == "start_tile")   start_tile();
if (part == "end_tile")     end_tile();
if (part == "wall_tile")    wall_tile();
if (part == "gem_tile")     gem_tile();
if (part == "arrow_tile")   arrow_tile(n);
if (part == "loop_tile")    loop_tile(n);
if (part == "grid")         translate([0,0,grid_t]) grid();
if (part == "program_tray") program_tray();
if (part == "token_round")  token_round();
if (part == "token_square") token_square();
if (part == "bin")          bin(n == 0);
if (part == "puzzle_base")  puzzle_base();
if (part == "disc")         disc(n);
