// Swap Squad sorting kit — Little Loops Lab, product #1
// Eight number towers, a sorting tray and a "swap window".
// Tower n is n stacked units tall and has n counting dots,
// so kids who can't read numbers yet can still compare by height or by counting.
//
// Render one part:  openscad -D 'part="tower"' -D n=5 -o tower_5.stl swap_squad.scad
// Parts: "tower", "towers", "tray", "window", "kit" (assembled preview)

part   = "kit";
n      = 1;          // which tower, for part="tower"
count  = 8;          // towers per kit (8 halves cleanly for merge sort: 8-4-2-1)

// --- dimensions (mm) ---
side    = 20;        // tower footprint
corner  = 2.5;       // rounded vertical edges
base_h  = 10;        // height of tower 1
unit    = 6;         // height added per step; also dot spacing
dot_d   = 3.6;       // counting dot diameter
dot_dep = 1.0;
num_dep = 1.0;       // top number deboss depth
font    = "Fredoka Light:style=Bold";   // brand lettering (Fredoka, SIL Open Font Licence)

clear   = 0.3;       // fit clearance per side
pocket  = side + 2*clear;
pitch   = 24;        // centre-to-centre spacing in the tray
tray_t  = 5;         // tray thickness
pocket_dep = 2.5;
tray_w  = 30;
tray_end = 6;
tray_l  = count*pitch + 2*tray_end - (pitch - pocket);

win_wall = 3;
win_h    = 6;
win_in_l = pitch + pocket + 1.4;
win_in_w = pocket + 2.4;

colours = ["#e63946","#f4a261","#f2c84b","#7cc66b","#2a9d8f","#3a86ff","#8a5cf5","#ff70a6"];

use <../fonts/Fredoka-Bold.ttf>

$fn = 48;

function tower_h(k) = base_h + (k-1)*unit;

module rounded_box(l, w, h, r) {
    linear_extrude(h) offset(r) offset(-r) square([l, w], center=true);
}

module tower(k) {
    h = tower_h(k);
    difference() {
        translate([0,0,0]) rounded_box(side, side, h, corner);
        // number on top
        translate([0,0,h-num_dep])
            linear_extrude(num_dep+0.1)
                text(str(k), size = k < 10 ? 11 : 8, font=font, halign="center", valign="center");
        // one counting dot per unit on the front face
        for (i = [0:k-1])
            translate([0, -side/2, base_h/2 + i*unit])
                scale([1,dot_dep*2/dot_d,1]) sphere(d=dot_d);
    }
}

module towers_plate() {
    // two rows of four, ready to print on one plate
    for (i = [0:count-1])
        translate([(i%4)*(side+8), floor(i/4)*(side+8), 0]) tower(i+1);
}

module tray() {
    difference() {
        rounded_box(tray_l, tray_w, tray_t, 4);
        for (i = [0:count-1])
            translate([-(count-1)*pitch/2 + i*pitch, 0, tray_t - pocket_dep])
                rounded_box(pocket, pocket, pocket_dep + 0.1, corner);
        // finger notch on the front edge under each pocket, to slide towers out
        for (i = [0:count-1])
            translate([-(count-1)*pitch/2 + i*pitch, -tray_w/2, tray_t])
                rotate([0,90,0]) cylinder(d=5, h=10, center=true);
        // brand name pressed 0.6 mm into the underside, mirrored so it reads from below
        translate([0,0,-0.01]) linear_extrude(0.61) mirror([1,0,0])
            text("LITTLE LOOPS LAB", size=6, font=font, halign="center", valign="center");
    }
}

module window() {
    ol = win_in_l + 2*win_wall;
    ow = win_in_w + 2*win_wall;
    difference() {
        union() {
            rounded_box(ol, ow, win_h, 4);
            // handle tab on the front, marked "?" — "should these two swap?"
            translate([0, -ow/2 - 4, 0]) rounded_box(16, 12, win_h, 3);
        }
        translate([0,0,-0.1]) rounded_box(win_in_l, win_in_w, win_h + 0.2, 2);
        translate([0, -ow/2 - 6, win_h - 1])
            linear_extrude(1.1) text("?", size=7, font=font, halign="center", valign="center");
    }
}

module kit(order = [5,2,8,1,7,3,6,4]) {
    color("#f7f4ec") tray();
    for (i = [0:count-1]) {
        k = order[i];
        color(colours[k-1])
            translate([-(count-1)*pitch/2 + i*pitch, 0, tray_t - pocket_dep]) tower(k);
    }
    color("#222222") translate([-(count-1)*pitch/2 + pitch/2, 0, tray_t]) window();
}

if (part == "tower")  tower(n);
if (part == "towers") towers_plate();
if (part == "tray")   tray();
if (part == "window") window();
if (part == "kit")    kit();
