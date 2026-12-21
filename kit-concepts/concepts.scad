// Little Loops Lab: concept models for the kits after Swap Squad.
// These are first drafts for pictures and test prints, not final products.
//
// Preview one kit:  openscad -D 'scene="flip"' -o flip.png concepts.scad
// Export one part:  openscad -D 'part="flip_tile"' -D n=4 -o flip_tile_4.stl concepts.scad
//
// Scenes: "flip", "guess", "merge", "bot", "ifthen", "puzzle"
// Parts:  "flip_tile" (n = 1, 2, 4 or 8), "flip_stand", "cup" (n = 1..8 for the letter),
//         "half_tray", "pawn", "start_tile", "end_tile", "arrow_tile" (n: 0 forward, 1 left, 2 right),
//         "loop_tile" (n = repeat count), "grid", "program_tray", "token_round", "token_square",
//         "bin" (n: 0 yes, 1 no), "puzzle_base", "disc" (n = 1..5)

use <../swap-squad-kit/swap_squad.scad>

scene = "flip";
part  = "";
piece = "all";   // two-colour parts: "base", "top" (the raised colour) or "all"
n     = 1;

font  = "Liberation Sans:style=Bold";
$fn   = 48;

rainbow = ["#e63946","#f4a261","#f2c84b","#7cc66b","#2a9d8f","#3a86ff","#8a5cf5","#ff70a6"];
cream   = "#f7f4ec";
ink     = "#222222";
sun     = "#ffcf3a";

module rbox(l, w, h, r) {
    linear_extrude(h) offset(r) offset(-r) square([l, w], center=true);
}

// ---------------------------------------------------------------- Swap Squad (copied sizes)
side = 20; base_h = 10; unit = 6; pitch = 24; tray_t = 5; pocket_dep = 2.5;
function th(k) = base_h + (k-1)*unit;

// ---------------------------------------------------------------- Binary Flip Cards
// Four tiles with 1, 2, 4 and 8 raised dots on the front and a blank back.
// Stand a tile face-forward to "turn it on", flip it round to "turn it off".
fl_w = 34; fl_h = 46; fl_t = 4; fl_dot = 6;

module flip_tile(v) {
    if (piece != "top") rbox(fl_w, fl_h, fl_t, 4);
    // dots: 1 -> 1x1, 2 -> 1x2, 4 -> 2x2, 8 -> 2x4; with the AMS, print dots and number in white
    cols = v >= 4 ? 2 : 1;
    rows = v / cols;
    if (piece != "base") {
        for (c = [0:cols-1], r = [0:rows-1])
            translate([(c - (cols-1)/2)*11, (r - (rows-1)/2)*9 + 3, fl_t])
                cylinder(d=fl_dot, h=1.2);
        translate([0, -fl_h/2 + 5, fl_t])
            linear_extrude(1) text(str(v), size=6, font=font, halign="center", valign="center");
    }
}

fl_gap = 40;
module flip_stand() {
    difference() {
        rbox(4*fl_gap + 6, 22, 8, 4);
        for (i = [0:3]) translate([(i-1.5)*fl_gap, 0, 3]) cube([fl_w + 1, fl_t + 0.8, 10], center=true);
    }
}

module scene_flip() {
    on = [1,1,0,1];   // 8 4 2 1 -> 1101 = 13
    vals = [8,4,2,1];
    color(cream) flip_stand();
    for (i = [0:3])
        translate([(i-1.5)*fl_gap, 0, 3 + fl_h/2])
            rotate([90,0,on[i] ? 0 : 180]) translate([0,0,-fl_t/2])
                color(on[i] ? rainbow[[7,5,2,0][i]] : "#d9d6cc") flip_tile(vals[i]);
    // answer card
    color(ink) translate([0,-28,0]) rbox(46, 18, 2, 3);
    color(sun) translate([0,-28,2]) linear_extrude(1)
        text("= 13", size=9, font=font, halign="center", valign="center");
}

// ---------------------------------------------------------------- Guess My Tower
// Eight cups hide the sorted towers. Kids guess which cup hides the target and
// learn to always lift the middle one.
cup_in = side + 1.6; cup_wall = 1.6; cup_h = th(8) + 3;
module cup(k) {
    o = cup_in + 2*cup_wall;
    difference() {
        rbox(o, o, cup_h, 3);
        translate([0,0,-0.1]) rbox(cup_in, cup_in, cup_h - 1.6 + 0.1, 2);
        translate([0,0,cup_h - 0.8]) linear_extrude(1)
            text("?", size=12, font=font, halign="center", valign="center");
        // letter on the front so kids can call out their guess
        translate([0, -o/2 + 0.6, cup_h/2]) rotate([90,0,0]) linear_extrude(1)
            text(chr(64 + k), size=10, font=font, halign="center", valign="center");
    }
}

module scene_guess() {
    // tray with sorted towers; cups over all but the middle one, which is lifted
    color(cream) translate([0,0,0]) tray();
    for (i = [0:7]) {
        x = -3.5*pitch + i*pitch;
        if (i == 3 || i == 5)
            color(rainbow[i]) translate([x,0,tray_t - pocket_dep]) tower(i+1);
        lifted = (i == 3);
        if (i != 5)
            color(lifted ? sun : "#3d4150")
                translate([x, lifted ? -34 : 0, lifted ? tray_t + 40 : tray_t - pocket_dep]) cup(i+1);
    }
    // the "higher or lower" card
    color(ink) translate([0,-42,0]) rbox(70, 18, 2, 3);
    color(sun) translate([0,-42,2]) linear_extrude(1)
        text("higher or lower?", size=6, font=font, halign="center", valign="center");
}

// ---------------------------------------------------------------- Split & Merge
// Two 4-pocket half trays. Sort each half, then merge them into the full tray.
module half_tray() {
    l = 4*pitch + 8;
    difference() {
        rbox(l, 30, tray_t, 4);
        for (i = [0:3]) translate([(i-1.5)*pitch, 0, tray_t - pocket_dep])
            rbox(side + 0.6, side + 0.6, pocket_dep + 0.1, 2.5);
    }
}

module scene_merge() {
    left = [2,5,7,8]; right = [1,3,4,6];
    for (s = [0:1]) {
        set = s == 0 ? left : right;
        translate([(s == 0 ? -1 : 1)*(2*pitch + 14), 48, 0]) {
            color(s == 0 ? "#cfe8f3" : "#f6dfe6") half_tray();
            for (i = [0:3]) if (!(s == 1 && i == 0) && !(s == 0 && i == 0) && !(s == 1 && i == 1))
                color(rainbow[set[i]-1]) translate([(i-1.5)*pitch, 0, tray_t - pocket_dep]) tower(set[i]);
        }
    }
    // full tray being filled from the two halves: 1, 2, 3 so far
    color(cream) tray();
    for (i = [0:2]) color(rainbow[i])
        translate([-3.5*pitch + i*pitch, 0, tray_t - pocket_dep]) tower(i+1);
}

// ---------------------------------------------------------------- Bot Commands + Loop Tiles
cell = 30; tile = 26; tile_t = 4;

module arrow2d(kind) {
    if (kind == 0) {                               // forward
        translate([-2,-9]) square([4,12]);
        polygon([[-7,2],[7,2],[0,10]]);
    } else {                                       // turn left (1) or right (2)
        mirror([kind == 2 ? 1 : 0, 0]) {
            translate([2,-9]) square([4,9]);       // shaft up the right side
            translate([-2,0]) intersection() {     // quarter ring turning left
                difference() { circle(r=8); circle(r=4); }
                square([9,9]);
            }
            polygon([[-2,1],[-2,11],[-9,6]]);      // head pointing left
        }
    }
}
// Print the raised arrow in a second colour: AMS, or a filament change at 4 mm.
// Tile and arrow colours are only for pictures; pick the real ones in the slicer.
module arrow_tile(kind, c=cream, a="#7cc66b") {
    if (piece != "top") color(c) rbox(tile, tile, tile_t, 3);
    if (piece != "base") color(a) translate([0,0,tile_t]) linear_extrude(1.2) arrow2d(kind);
}

module loop_tile(times, slots=2, c=ink) {
    // a bracket that wraps `slots` arrow tiles; the tab says how many times to repeat
    inner = slots*(tile + 2) + 1;
    if (piece != "top") color(c) difference() {
        union() {
            rbox(inner + 8, tile + 8, 3, 4);
            translate([-(inner + 8)/2 - 9, 0, 0]) rbox(22, tile + 8, 3, 4);
        }
        translate([0,0,1.6]) rbox(inner, tile + 1, 3, 2);
    }
    if (piece != "base") color(sun) translate([-(inner + 8)/2 - 9, 0, 3]) linear_extrude(1.2)
        text(str("x", times), size=8, font=font, halign="center", valign="center");
}

// ---- Little Loops Lab logo colours (also the four AMS slots for the robot and Start/End tiles)
l_cream = "#f7f4ec"; l_navy = "#232d49"; l_yellow = "#f8b134"; l_coral = "#e96c59";
module colour_part(name, c) { if (piece == "all" || piece == name) color(c) children(); }

// Robot pawn in the style of the logo: rounded head, face screen, yellow and coral ears,
// infinity-loop antenna. The face points +y, so it shows which way the robot is facing.
// Exported lying on its back (face up), so the face colours print in the top layers only.
rb_w = 22; rb_h = 19; rb_d = 15; rb_r = 6; rb_f = 0.8;   // head size, corner radius, face relief
module on_front(h=rb_f) translate([0, rb_d/2 + h, 0]) rotate([90,0,0]) linear_extrude(h) children();
module rr2(w, h, r) offset(r) offset(-r) square([w, h], center=true);

module pawn_head() translate([0, rb_d/2, rb_h/2]) rotate([90,0,0]) linear_extrude(rb_d) rr2(rb_w, rb_h, rb_r);
module pawn_navy() on_front() {          // face screen outline, eyes and smile
    translate([0, rb_h/2]) difference() { rr2(16, 12, 3.5); rr2(13.6, 9.6, 2.4); }
    for (x = [-3.4, 3.4]) translate([x, rb_h/2 + 1.2]) circle(d=3.2);
    translate([0, rb_h/2 - 0.6]) intersection() {
        difference() { circle(r=2.6); circle(r=1.6); }
        translate([-4, -4]) square([8, 3.6]);
    }
}
module ear(side) {
    translate([side*(rb_w/2 + 0.6), 0, rb_h/2]) cube([2.6, 9, 9], center=true);
    translate([side*(rb_w/2 + 2.6), 0, rb_h/2]) cube([2, 3, 3], center=true);
}
module ring(x) translate([x, -rb_d/2 + 3, rb_h + 9.5]) rotate([90,0,0]) linear_extrude(3) difference() { circle(d=8.6); circle(d=4.4); }
// ears: yellow on the left, coral on the right as you look at the face, like the logo
module pawn_yellow() {
    ear(1);
    translate([0, 0, rb_h - 0.5]) linear_extrude(2.3) rr2(9, rb_d, 1.2);      // antenna cap
    translate([-1.75, -rb_d/2, rb_h + 1.5]) cube([3.5, 3, 6.5]);             // stem reaches into the loop
    ring(3.4);
}
module pawn_coral() difference() {
    union() {
        on_front() for (x = [-4.6, 4.6]) translate([x, rb_h/2 - 2]) scale([1.4, 0.8]) circle(d=2.2);  // cheeks
        ear(-1);
        ring(-3.4);
    }
    pawn_yellow();
}
// The parts don't overlap, so each one can take its own AMS slot in the slicer.
module pawn() {
    colour_part("base", l_cream) difference() { pawn_head(); pawn_yellow(); pawn_coral(); }
    colour_part("navy", l_navy) pawn_navy();
    colour_part("yellow", l_yellow) pawn_yellow();
    colour_part("coral", l_coral) pawn_coral();
}

// Start and End tiles go on the grid: place them first, then plan the path between them.
gt = 28; gt_t = 3; gt_top = 1;
module start_tile() {
    colour_part("base", l_cream) rbox(gt, gt, gt_t, 3);
    colour_part("navy", l_navy) translate([0,0,gt_t]) linear_extrude(gt_top) {
        translate([0, 4.5]) {                                  // little robot face from the logo
            difference() { rr2(15, 11, 3.5); rr2(12.4, 8.4, 2.4); }
            for (x = [-3, 3]) translate([x, 1]) circle(d=2.6);
            translate([0, -0.8]) intersection() {
                difference() { circle(r=2.3); circle(r=1.3); }
                translate([-4, -4]) square([8, 3.4]);
            }
        }
        translate([0, -8]) text("START", size=4.2, font=font, halign="center", valign="center");
    }
}
module star2d(ro=8, ri=3.8) polygon([for (a = [0:9]) let(r = a%2 ? ri : ro) [r*sin(a*36), r*cos(a*36)]]);
module end_tile() {
    colour_part("base", l_cream) rbox(gt, gt, gt_t, 3);
    colour_part("navy", l_navy) translate([0,0,gt_t]) linear_extrude(gt_top) {
        translate([0, 3.5]) difference() { offset(1) star2d(); star2d(); }
        translate([0, -8.5]) text("END", size=4.6, font=font, halign="center", valign="center");
    }
    colour_part("yellow", l_yellow) translate([0, 3.5, gt_t]) linear_extrude(gt_top) star2d();
}

module grid(cells=5) {
    color(cream) translate([0,0,-1.5]) rbox(cells*cell + 6, cells*cell + 6, 1.5, 4);
    color("#c9c5b9") for (i = [0:cells]) {
        translate([-cells*cell/2 + i*cell, 0, 0]) cube([1, cells*cell, 0.6], center=true);
        translate([0, -cells*cell/2 + i*cell, 0]) cube([cells*cell, 1, 0.6], center=true);
    }
}

// Program tray: kids line up arrow tiles (and Loop Tiles) left to right, then run the program.
// The channel is wide enough for a Loop Tile bracket; numbers 1-8 on the front lip mark the steps.
pt_slots = 8; pt_pitch = 30; pt_in_w = 36; pt_floor = 2; pt_h = 6; pt_wall = 4; pt_lip = 12;
pt_in_l = pt_slots*pt_pitch;
module program_tray() {
    ow = pt_wall + pt_in_w + pt_lip;
    difference() {
        translate([0, (pt_wall - pt_lip)/2, 0]) rbox(pt_in_l + 2*pt_wall, ow, pt_h, 4);
        translate([0,0,pt_floor]) rbox(pt_in_l, pt_in_w, pt_h, 2);
        for (i = [0:pt_slots-1])
            translate([-pt_in_l/2 + (i + .5)*pt_pitch, -pt_in_w/2 - pt_lip/2, pt_h - .8])
                linear_extrude(1) text(str(i+1), size=7, font=font, halign="center", valign="center");
    }
}
function pt_x(i) = -pt_in_l/2 + (i + .5)*pt_pitch;

module scene_bot() {
    translate([0,50,0]) {
        grid();
        translate([-2*cell, -2*cell, 0]) { start_tile(); translate([0,0,gt_t]) rotate([0,0,-90]) pawn(); }
        translate([0, 2*cell, 0]) end_tile();
    }
    // program in the tray: forward, forward, left, [forward forward] x2 reaches the star
    y = -86;
    translate([0, y, 0]) {
        color(cream) program_tray();
        seq = [0,0,1];
        for (i = [0:2])
            translate([pt_x(i), 0, pt_floor]) arrow_tile(seq[i], cream, rainbow[[3,3,6][i]]);
        lx = pt_x(3) - 15 + 52.5 + 1;     // bracket starts just after step 3
        translate([lx, 0, pt_floor]) {
            loop_tile(2);
            for (i = [0:1]) translate([-14 + i*(tile+2) + 0.5, 0, 1.6]) arrow_tile(0);
        }
    }
}

// ---------------------------------------------------------------- If-Then Sorter
// Tokens in 2 shapes x 2 colours, and two bins. A paper flowchart asks
// "Is it round?" then "Is it blue?"; kids follow the arrows to the right bin.
tok_t = 5;
module token_round()  cylinder(d=24, h=tok_t);
module token_square() rbox(22, 22, tok_t, 3);

module bin(yes) {
    difference() {
        rbox(70, 50, 14, 6);
        translate([0,0,2]) rbox(64, 44, 14, 4);
    }
    translate([0,-25.6,7]) rotate([90,0,0]) linear_extrude(1)
        text(yes ? "YES" : "NO", size=7, font=font, halign="center", valign="center");
}

module scene_ifthen() {
    // flowchart card
    color("#ffffff") translate([0,40,0]) rbox(150, 46, 1, 4);
    color(sun) translate([0,48,1]) rotate([0,0,45]) linear_extrude(1) square(22, center=true);
    color(ink) translate([0,48,2]) linear_extrude(.6) text("round?", size=5, font=font, halign="center", valign="center");
    color(ink) translate([-45,26,1]) linear_extrude(.6) text("yes", size=6, font=font, halign="center");
    color(ink) translate([45,26,1]) linear_extrude(.6) text("no", size=6, font=font, halign="center");
    color(rainbow[5]) translate([-45,-20,0]) bin(true);
    color(rainbow[0]) translate([45,-20,0]) bin(false);
    // sorted and unsorted tokens
    color("#3a86ff") translate([-56,-24,2]) token_round();
    color("#f2c84b") translate([-32,-16,2]) token_round();
    color("#f2c84b") translate([42,-20,2]) token_square();
    color("#3a86ff") translate([0,-68,0]) token_square();
    color("#f2c84b") translate([30,-70,0]) token_round();
    color("#3a86ff") translate([-30,-72,0]) token_round();
}

// ---------------------------------------------------------------- Tower Puzzle
// Move the whole stack to another peg, one disc at a time, never a big one on a small one.
pz_gap = 62;
module puzzle_base() {
    rbox(3*pz_gap + 14, 56, 6, 6);
    for (i = [-1:1]) translate([i*pz_gap, 0, 6]) cylinder(d=8, h=46);
}
module disc(k) {
    d = 22 + k*9;
    difference() { cylinder(d=d, h=7, $fn=72); translate([0,0,-1]) cylinder(d=9.4, h=9); }
}
module scene_puzzle() {
    color(cream) puzzle_base();
    // mid-game: discs 5,4 on peg A, 1 on peg B, 3,2 on peg C
    pegs = [[5,4],[1],[3,2]];
    for (p = [0:2]) for (j = [0:len(pegs[p])-1])
        color(rainbow[[0,1,3,5,6][pegs[p][j]-1]])
            translate([(p-1)*pz_gap, 0, 6 + j*7]) disc(pegs[p][j]);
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
if (part == "half_tray")    half_tray();
if (part == "pawn")         translate([0,0,rb_d/2]) rotate([90,0,0]) pawn();
if (part == "start_tile")   start_tile();
if (part == "end_tile")     end_tile();
if (part == "arrow_tile")   arrow_tile(n);
if (part == "loop_tile")    loop_tile(n);
if (part == "grid")         translate([0,0,1.5]) grid();
if (part == "program_tray") program_tray();
if (part == "token_round")  token_round();
if (part == "token_square") token_square();
if (part == "bin")          bin(n == 0);
if (part == "puzzle_base")  puzzle_base();
if (part == "disc")         disc(n);
