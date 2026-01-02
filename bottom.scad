// bottom.scad
// Compose bottom part from shell + insides.

include <config.scad>
use <common.scad>
use <bottom_shell.scad>
use <bottom_insides.scad>

module bottom() {
    difference() {
        union() {
            // Shell
            cylinder(h=BOTTOM_SHELL_HEIGHT, r=BASE_RADIUS);

            translate([0, 0, BOTTOM_SHELL_HEIGHT])
                squashed_tube(
                    outer_radius = BASE_RADIUS - TOP_WALL_WIDTH - SNUG_FIT_OFFSET,
                    wall = BOTTOM_WALL_WIDTH,
                    height = WALL_HEIGHT,
                    cutout_size = SQUASHED_REGION_SIZE,
                    eps = EPSILON
                );

            connector_columns(
                tube_outer_radius = BASE_RADIUS - TOP_WALL_WIDTH,
                tube_wall = BOTTOM_WALL_WIDTH,
                connector_column_size = CONNECTOR_COLUMN_SIZE,
                column_height = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT
            );

            connector_column_gussets(
                tube_outer_radius = BASE_RADIUS - TOP_WALL_WIDTH,
                tube_wall = BOTTOM_WALL_WIDTH,
                connector_column_size = CONNECTOR_COLUMN_SIZE,
                column_height = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT
            );

            circular_triangle_columns(
                radius = BASE_RADIUS - TOP_WALL_WIDTH - EPSILON - SNUG_FIT_OFFSET,
                tri_size = OUTER_TRI_COLUMN_SIZE,
                count = OUTER_TRI_COLUMN_COUNT,
                height = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT,
                start_angle = 22.5
            );

            // Insides
            battery_socket_assembly();
            electronics_sockets();
            wheel_holes_assembly();
            
            // LED padding tube
            led_padding(z_start=BOTTOM_SHELL_HEIGHT, height=LED_PADDING_HEIGHT-BOTTOM_SHELL_HEIGHT);
        }

        // Cutouts
        // Wheel holes: exact same function/shape as top; only Z differs
        wheel_cutouts(
            z_center = BOTTOM_SHELL_HEIGHT/2,
            cutout_height = BOTTOM_SHELL_HEIGHT + 2*EPSILON,
            tube_outer_radius = BASE_RADIUS - TOP_WALL_WIDTH,
            tube_wall = BOTTOM_WALL_WIDTH,
            squashed_region_size = SQUASHED_REGION_SIZE,
            hole_width = WHEEL_HOLE_WIDTH,
            hole_length = WHEEL_HOLE_LENGTH
        );

        side_motor_mounts(
            base_radius = BASE_RADIUS,
            top_wall_width = TOP_WALL_WIDTH,
            bottom_wall_width = BOTTOM_WALL_WIDTH,
            bottom_shell_height = BOTTOM_SHELL_HEIGHT,
            wall_height = WALL_HEIGHT,
            side_hole_depth = 10,
            eps = EPSILON
        );

        connector_column_holes(
            tube_outer_radius = BASE_RADIUS - TOP_WALL_WIDTH,
            tube_wall = BOTTOM_WALL_WIDTH,
            connector_column_size = CONNECTOR_COLUMN_SIZE,
            column_height = BOTTOM_SHELL_HEIGHT + WALL_HEIGHT,
            eps = EPSILON
        );

        led_through_hole(z_start=0, height=BOTTOM_SHELL_HEIGHT);
    }
}

bottom();

