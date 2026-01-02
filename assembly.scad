// assembly.scad

include <config.scad>
include <bottom.scad>
include <top.scad>
include <wheel.scad>

show_bottom = true;
show_top = true;
show_wheels = true;

bottom_z = 0;
top_z = 0;

if (show_bottom) {
    color("Yellow")
        translate([0, 0, bottom_z])
            bottom();
}

if (show_top) {
    color("DarkSlateGray")
        translate([0, 0, top_z])
            top();
}

if (show_wheels) {
    wheel_z = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT/2;
    
    // Right wheel
    color("Gray")
        translate([WHEEL_POS_X, WHEEL_POS_Y, wheel_z])
            rotate([0, 90, 0])
                wheel();
    
    // Left wheel (mirrored along x axis)
    color("Gray")
        translate([-WHEEL_POS_X, WHEEL_POS_Y, wheel_z])
            rotate([0, 90, 0])
                wheel();
}
