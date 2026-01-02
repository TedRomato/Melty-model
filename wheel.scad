// wheel.scad
// Wheel design for the robot

include <common.scad>

module wheel() {
    difference() {
        union() {
            // Outer ring and inner hub assembly
            difference() {
                // Base cylinder (outer wheel)
                cylinder(h = WHEEL_HEIGHT, r = WHEEL_RADIUS, center = true);
                
                // Remove inner part to leave outer ring
                cylinder(h = WHEEL_HEIGHT + EPSILON, r = WHEEL_RADIUS - WHEEL_OUTER_WIDTH, center = true);
            }
            
            // Inner hub cylinder
            cylinder(h = WHEEL_HEIGHT, r = WHEEL_INNER_RADIUS, center = true);
            
            // Three spokes connecting inner hub to outer ring
            MAGIC_NUMBER = 0.5; // Small offset to combat gap caused by the curvature
            for (angle = [0:120:240]) {
                rotate([0, 0, angle])
                translate([(WHEEL_INNER_RADIUS + WHEEL_RADIUS - WHEEL_OUTER_WIDTH - MAGIC_NUMBER) / 2, 0, 0])
                cube([
                    WHEEL_RADIUS - WHEEL_OUTER_WIDTH - WHEEL_INNER_RADIUS + MAGIC_NUMBER, 
                    WHEEL_SPOKE_WIDTH, 
                    WHEEL_HEIGHT
                ], center = true);
            }
        }
        
        // Motor shaft hole in the center
        cylinder(h = WHEEL_HEIGHT + EPSILON * 2, r = WHEEL_MOTOR_SHAFT_RADIUS + SNUG_FIT_OFFSET, center = true);

        // Tyre recess: subtract an annular tube from the wheel.
        // Height is TYRE_WIDTH, outer radius is WHEEL_RADIUS,
        // inner radius is WHEEL_RADIUS - TYRE_HEIGHT.
        tube(outer_radius=WHEEL_RADIUS + EPSILON, wall=TYRE_HEIGHT, height=TYRE_WIDTH, center=true);
    }
}

// Render the wheel
wheel();
