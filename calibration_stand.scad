// calibration_stand.scad
// Simple cross-shaped calibration stand.
// - Two perpendicular horizontal rectangles (arms) form a cross.
// - Each arm length is 2*radius.
// - At each of the 4 arm tips, add a 0.5mm tall vertical extrusion (end cap).

include <config.scad>

module calibration_stand(
    radius=BASE_RADIUS,       // mm (from config.scad)
    arm_width=2,              // mm (width of each arm)
    base_height=1.0,          // mm (thickness of the horizontal cross)
    end_extrusion_height=1, // mm (vertical bump height at tips)
    end_cap_length=2          // mm (length of each tip bump along the arm)
) {
    arm_offset = 10;
    arm_length = 2 * radius - end_cap_length - arm_offset; // Adjust arm length to accommodate end caps

    union() {
        // Base cross (sits on Z=0 plane)
        translate([0, 0, base_height/2]) {
            cube([arm_length, arm_width, base_height], center=true);
            cube([arm_width, arm_length, base_height], center=true);
        }

        // Tip extrusions (4 ends)
        // X arm ends
        translate([ arm_length/2 - end_cap_length/2, 0, base_height + end_extrusion_height/2])
            cube([end_cap_length, arm_width, end_extrusion_height], center=true);
        translate([-arm_length/2 + end_cap_length/2, 0, base_height + end_extrusion_height/2])
            cube([end_cap_length, arm_width, end_extrusion_height], center=true);

        // Y arm ends
        translate([0,  arm_length/2 - end_cap_length/2, base_height + end_extrusion_height/2])
            cube([arm_width, end_cap_length, end_extrusion_height], center=true);
        translate([0, -arm_length/2 + end_cap_length/2, base_height + end_extrusion_height/2])
            cube([arm_width, end_cap_length, end_extrusion_height], center=true);
    }
}

// Default preview
calibration_stand();
