/*

 CageMaker PRCG - The Parametric Rack Cage Generator v. 0.74 (19 Dec 2026)
 --------------------------------------------------------------------------------
 Copyright © 2025-2027 by WebMaka - this file is licensed under CC BY-NC-SA 4.0.
 To view a copy of this license, visit
   https://creativecommons.org/licenses/by-nc-sa/4.0/

 Quickly create a 3D-printable object file for a rack cage for any device
 of a given size. Simply provide the device's dimensions, and optionally
 tweak a few settings, then press F6 then F7 to generate and save a STL
 file.


 For the latest version of this file, report bugs, etc., please visit my
 Github repo:

   https://github.com/WebMaka/CageMakerPRCG


 If this is useful to you, please consider donating and/or subscribing to my
 Patreon. I fund my projects entirely out-of-pocket, and any additional
 funding will help.

   https://ko-fi.com/webmaka
   https://thanks.dev/webmaka
   https://patreon.com/webmaka

*/



/*

    Ventilation Grid Generators

*/



// Ventilation hole generator routing - call this module with parameters and the appropriate
// module to generate the selected ventilation grid will be invoked. This allows for much
// easier additions of new grid types without having to change large swaths of code - just
// add a new generator module and a new if-then here to call it.
module create_ventilation_grid(vent_hole_pattern, grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_hole_based_grid_generate_full_holes_only=false)
{
    if ((vent_hole_pattern != "None") && (vent_hole_pattern != ""))
    {
        if (vent_hole_pattern == "Hex")
            hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 6, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

        if (vent_hole_pattern == "Round")
            hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 32, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

        if (vent_hole_pattern == "Staggered")
            hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 4, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

        if (vent_hole_pattern == "Grid")
            square_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 4, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset);

        if (vent_hole_pattern == "Isometric")
            isometric_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 4, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset);

        if (vent_hole_pattern == "Triangle")
            triangular_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 4, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset);

        if (vent_hole_pattern == "Octagon")
            hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 8, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);


        if (vent_hole_pattern == "DoubleRound")
            double_hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 32, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

        if (vent_hole_pattern == "DoubleHex")
            double_hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 6, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);


        if (vent_hole_pattern == "Worley")
            worley_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);


        if (vent_hole_pattern == "Shippo")
            shippo_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, 4, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset);


        if (vent_hole_pattern == "Skadis")
			skadis_grid(grid_width, grid_height, plate_thickness, vent_grid_angle, vent_grid_horizontal_offset,vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

        if (vent_hole_pattern == "Pegboard")
			pegboard_grid(grid_width, grid_height, plate_thickness, vent_grid_angle, vent_grid_horizontal_offset,vent_grid_vertical_offset, vent_grid_angle == 0 ? vent_hole_based_grid_generate_full_holes_only : false);

    }
}

// Create a square grid, for use as a ventilation grid.
module square_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0)
{
    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

        // This process is rather simple: draw two lines at 45 and 135 degrees,
        // and rotate the result 45 degrees to make it a square grid.
        translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
            rotate([0, 0, 45 + vent_grid_angle])
                union()            
                {
                    for (x = [0: (vent_hole_size * 2) + vent_wall_thickness + (vent_wall_thickness / 2): grid_width * 2])
                    {
                        translate([x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 45])
                                cube([vent_wall_thickness, grid_width * 2.66, plate_thickness + 2], center=true);
                            rotate([0, 0, 135])
                                cube([vent_wall_thickness, grid_width * 2.66, plate_thickness + 2], center=true);
                        }
                        translate([0 - x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 45])
                                cube([vent_wall_thickness, grid_width * 2.66, plate_thickness + 2], center=true);
                            rotate([0, 0, 135])
                                cube([vent_wall_thickness, grid_width * 2.66, plate_thickness + 2], center=true);
                        }
                    }
                }
    }
}

// Create an isometric grid, for use as a ventilation grid.
module isometric_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0)
{
    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

        // This process is rather simple: draw two lines at 60 and 120 degrees.
        translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
            rotate([0, 0, 90 + vent_grid_angle])
                union()            
                {
                    for (x = [0: (vent_hole_size * (8/3)) + (vent_wall_thickness / 2): grid_width * 2])
                    {
                        translate([x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 60])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                            rotate([0, 0, 120])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                        }
                        translate([0 - x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 60])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                            rotate([0, 0, 120])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                        }
                    }
                }
    }
}

// Create a triangular grid, for use as a ventilation grid.
module triangular_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0)
{
    // Perform some math for the triangle grid.
    triangle_width = (vent_hole_size * 3.5) + (vent_wall_thickness);

    // Split the difference between 30 and 60 degrees to calculate the triangle height.
    triangle_height = triangle_width * tan(45);

    // Since we're creating a grid of essentially two triangles merged into a rhombus
    // shape, we divide them in half to split them into two triangles. For this, we
    // need that distance.
    half_height = triangle_height / 2; 

    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

        // Draw the grid from the center out in both axes, first at 60 and 120
        // degrees to define the rhomboids, then horizontally to cut the rhomboids
        // into equilateral triangles. Center-out for both axes keeps everything
        // aligned regardless of hole size and wall thickness.
        translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
            rotate([0, 0, vent_grid_angle])
                union()            
                {
                    for (x = [0: triangle_width : grid_width * 2])
                    {
                        translate([x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 60])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                            rotate([0, 0, 120])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                        }
                        translate([0-x, 0, (plate_thickness / 2) - 1])
                        {
                            rotate([0, 0, 60])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                            rotate([0, 0, 120])
                                cube([vent_wall_thickness, grid_width * 3, plate_thickness + 2], center=true);
                        }
                    }
                    for (y = [0: half_height : grid_width * 2])
                    {
                        translate([y, 0, 0])
                            rotate([0, 0, 90])
                                cube([grid_width * 2, vent_wall_thickness, plate_thickness + 3], center=true);
                        translate([0 - y, 0, 0])
                            rotate([0, 0, 90])
                                cube([grid_width * 2, vent_wall_thickness, plate_thickness + 3], center=true);
                    }
                }
    }
}

// Create a hexagonal grid of holes based on the cylinder primitive, for use as a ventilation
// grid.
//
// Hat Tip: Heavily modified from a code snippet from Thingiverse user "M_D_K", aka Marty Kell.
// Originally posted at: https://www.thingiverse.com/thing:3645932
// Licensed under the Creative Commons - Attribution license.
//
// NOTE: The value used for "vent_hole_facet_count" sets the hole geometry. 3 = triangle, 4 = square, 
// 6 = hexagon, 8 = octagon, 16+ = round.
module hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0, vent_hole_based_grid_generate_full_holes_only=false)
{
    // Step size - vertical is a cosine of horizontal for hexagonally (30°) staggered holes
    sx = (vent_hole_size * 2) + vent_wall_thickness;
    sy = sx * cos(30); // We can also use "0.8660254" or "sqrt(3) / 2" here as they're functionally identical. 

    // Row/column count, which is based on the wider size of the desired grid.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);
    rows = round(larger_size / ((vent_hole_size * 2) + vent_wall_thickness)) * 1.666;

    // Plate size - this is set to be deliberately oversized so it can be trimmed and inserted
    // into another component via intersection/union operations.
    plate_size = ((vent_hole_size + vent_wall_thickness) * rows) * 1.666;

    // Rotation angle for faceted holes - different facet counts call for different 
    // rotation angles for best results.
    rotation_angle = vent_hole_facet_count == 3 ? 90 : vent_hole_facet_count == 4 ? 45 : vent_hole_facet_count == 6 ? 90 : vent_hole_facet_count == 8 ? 20 : 0;

    intersection()
    {
        // Create a cuboid the desired size of the grid - this will be used to trim
        // the excess grid size down to fit as the grid has to be generated oversized
        // so that variable angles won't result in incomplete grids.
        cube([grid_width, grid_height, plate_thickness], center=true);

        difference() 
        {
            // Create a cuboid to hole-punch.
            cube([plate_size, plate_size, plate_thickness], center=true);

            // Note that we're effectively placing the holes from the center out so that
            // the array can be symmetrical and centered relative to the world coords
            // of OpenSCAD. The resulting grid should be translated into place afterward
            // and trimmed/shaped to fit.
            translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
                rotate([0, 0, vent_grid_angle])
                    union()
                        for(y = [0  : rows / 2 + 1])
                            for(x = [0 : rows / 2 + 1])
                            {
                                // +X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, y * 2 * sy, 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), y * 2 * sy + sy, 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);

                                // -X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), y * 2 * sy, 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), y * 2 * sy + sy, 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);

                                // +X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, 0 - (y * 2 * sy), 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), 0 - (y * 2 * sy + sy), 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);

                                // -X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), 0 - (y * 2 * sy), 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), 0 - (y * 2 * sy + sy), 0])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=plate_thickness + 2, center=true, $fn=vent_hole_facet_count);
                            }
        }
    }
}


// Create two hexagonal grids of holes based on the cylinder primitive, for use as a ventilation
// grid, layered against each other.
//
// Hat Tip: Heavily modified from a code snippet from Thingiverse user "M_D_K", aka Marty Kell.
// Originally posted at: https://www.thingiverse.com/thing:3645932
// Licensed under the Creative Commons - Attribution license.
//
// NOTE: The value used for "vent_hole_facet_count" sets the hole geometry. 3 = triangle, 4 = square, 
// 6 = hexagon, 8 = octagon, 16+ = round.
module double_hexagonal_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0, vent_hole_based_grid_generate_full_holes_only=false)
{
    // Step size - vertical is a cosine of horizontal for hexagonally (30°) staggered holes
    sx = (vent_hole_size * 2) + vent_wall_thickness;
    sy = sx * cos(30); // We can also use "0.8660254" or "sqrt(3) / 2" here as they're functionally identical. 

    // Row/column count, which is based on the wider size of the desired grid.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);
    rows = round(larger_size / ((vent_hole_size * 2) + vent_wall_thickness)) * 1.666;

    // Plate size - this is set to be deliberately oversized so it can be trimmed and inserted
    // into another component via intersection/union operations.
    plate_size = ((vent_hole_size + vent_wall_thickness) * rows) * 1.666;

    // Rotation angle for faceted holes - different facet counts call for different 
    // rotation angles for best results.
    rotation_angle = vent_hole_facet_count == 3 ? 90 : vent_hole_facet_count == 4 ? 45 : vent_hole_facet_count == 6 ? 90 : vent_hole_facet_count == 8 ? 20 : 0;

    intersection()
    {
        // Create a cuboid the desired size of the grid - this will be used to trim
        // the excess grid size down to fit as the grid has to be generated oversized
        // so that variable angles won't result in incomplete grids.
        cube([grid_width, grid_height, plate_thickness], center=true);

        difference() 
        {
            // Create a cuboid to hole-punch.
            cube([plate_size, plate_size, plate_thickness], center=true);

            // Note that we're effectively placing the holes from the center out so that
            // the array can be symmetrical and centered relative to the world coords
            // of OpenSCAD. The resulting grid should be translated into place afterward
            // and trimmed/shaped to fit.
			//
			// Note that we're punching in from the front but only halfway through the\
			// cuboid.
            translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
                rotate([0, 0, vent_grid_angle])
                    union()
                        for(y = [0  : rows / 2 + 1])
                            for(x = [0 : rows / 2 + 1])
                            {
                                // +X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, y * 2 * sy, plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), y * 2 * sy + sy, plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);

                                // -X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), y * 2 * sy, plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), y * 2 * sy + sy, plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);

                                // +X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, 0 - (y * 2 * sy), plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), 0 - (y * 2 * sy + sy), plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);

                                // -X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), 0 - (y * 2 * sy), plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), 0 - (y * 2 * sy + sy), plate_thickness / 2])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1, center=true, $fn=vent_hole_facet_count);
                            }

            // Now we do it again, this time from the back but offset by half of a row's height.
            translate([vent_grid_horizontal_offset, (sy / 2) + (vent_wall_thickness / 2) + vent_grid_vertical_offset,0])
                rotate([0, 0, vent_grid_angle])
                    union()
                        for(y = [0  : rows / 2 + 1])
                            for(x = [0 : rows / 2 + 1])
                            {
                                // +X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, y * 2 * sy, -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), y * 2 * sy + sy, -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);

                                // -X/+Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), y * 2 * sy, -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), y * 2 * sy + sy, -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);

                                // +X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([sx * x, 0 - (y * 2 * sy), -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([(sx * x) + (sx / 2), 0 - (y * 2 * sy + sy), -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);

                                // -X/-Y quadrant
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - (sx * x), 0 - (y * 2 * sy), -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);
								if ((((sx * x) + (sx / 2) + vent_hole_size < grid_width / 2) && (y * 2 * sy + sy + vent_hole_size< grid_height / 2)) || (!vent_hole_based_grid_generate_full_holes_only))
									translate([0 - ((sx * x) + (sx / 2)), 0 - (y * 2 * sy + sy), -1])
										rotate([0, 0, rotation_angle])
											cylinder(r=vent_hole_size, h=(plate_thickness / 2) + 1.001, center=true, $fn=vent_hole_facet_count);
                            }

        }
    }
}


// Create a shippo grid, for use as a ventilation grid.
module shippo_grid(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_hole_facet_count=32, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0)
{
    // Determine which dimension of the grid is larger.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);

    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

        // This process is rather simple: draw two grids of rings on staggered centers.
        translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
            rotate([0, 0, 0 + vent_grid_angle])
                union()            
                {
					for (x = [0:vent_hole_size + (vent_wall_thickness / 2):larger_size / 2])
						for (y = [0:vent_hole_size + (vent_wall_thickness / 2):larger_size / 2])
						{
							translate([x, y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([-x, y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([x, -y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([-x, -y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
						}
							
					for (x = [(vent_hole_size + (vent_wall_thickness / 2)) / 2:vent_hole_size + (vent_wall_thickness / 2):larger_size / 2])
						for (y = [(vent_hole_size + (vent_wall_thickness / 2)) / 2:vent_hole_size + (vent_wall_thickness / 2):larger_size / 2])
						{
							translate([x, y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([-x, y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([x, -y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
							translate([-x, -y, 0])
								difference()
								{
									cylinder(d=vent_hole_size + vent_wall_thickness, h=plate_thickness, center=true, $fn=this_fn);
									cylinder(d=vent_hole_size, h=plate_thickness + 2, center=true, $fn=this_fn);
								}
						}
                }
    }
}


// Create a IKEA Skadis pegboard grid.
// This helper creates a 5x15mm slot.
module skadis_slot()
{
	hull()
	{
		translate([0, 5, 0])
			cylinder(d=5, h=plate_thickness + 2, center=true, $fn=this_fn);
		translate([0, -5, 0])
			cylinder(d=5, h=plate_thickness + 2, center=true, $fn=this_fn);
	}
}

// And the actual grid creator code follows.
module skadis_grid(grid_width, grid_height, plate_thickness, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0, vent_hole_based_grid_generate_full_holes_only=false)
{
    // Row/column count, which is based on the wider size of the desired grid.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);

	// As has been the case with most ventilation grids, we create an intersection of a cuboid the size
	// of the space to ventilate, and punch it full of holes.
    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

		difference()
		{
            // Create a base cuboid to hole-punch.
            cube([larger_size, larger_size, plate_thickness], center=true);

			// And then cut slots into the base cuboid. We start with a single slot centered
			// at zero-zero and then expand in all directions. Ikea's Skadis™ pattern is a 
			// 5x15mm slot on a staggered 20mm grid to create a diamond pattern.
			translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
				rotate([0, 0, 0 + vent_grid_angle])
					union()            
					{
						skadis_slot();
						
						// First, we place the major slots on 40mm centers...
						for (x = [0:40:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 5 : 0)])
							for (y = [0:40:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 15 : 0)])
							{
								translate([x, y, 0])
									skadis_slot();
								translate([-x, y, 0])
									skadis_slot();
								translate([x, -y, 0])
									skadis_slot();
								translate([-x, -y, 0])
									skadis_slot();
							}

						// Then, we place the minor slots on the same 40mm centers but offset 20mm.
						for (x = [0:40:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 5 : 0)])
							for (y = [0:40:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 15 : 0)])
							{
								translate([x + 20, y + 20, 0])
									skadis_slot();
								translate([-x - 20, y + 20, 0])
									skadis_slot();
								translate([x + 20, -y - 20, 0])
									skadis_slot();
								translate([-x - 20, -y - 20, 0])
									skadis_slot();
							}
					}
		}
    }
}

// Create a pegboard grid.
module pegboard_grid(grid_width, grid_height, plate_thickness, vent_grid_angle=0, vent_grid_horizontal_offset=0,vent_grid_vertical_offset=0, vent_hole_based_grid_generate_full_holes_only=false)
{
    // Determine which dimension of the grid is larger.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);

	// As has been the case with most ventilation grids, we create an intersection of a cuboid the size
	// of the space to ventilate, and punch it full of holes.
    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

		difference()
		{
            // Create a cuboid to hole-punch.
            cube([larger_size, larger_size, plate_thickness], center=true);

			translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
				rotate([0, 0, 0 + vent_grid_angle])
					union()            
					{
						cylinder(d=6.35, h=plate_thickness + 2, center=true, $fn=this_fn);
						
						for (x = [0:25.4:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 6.35 : 0)])
							for (y = [0:25.4:larger_size / 2 - (vent_hole_based_grid_generate_full_holes_only ? 6.35 : 0)])
							{
								translate([x, y, 0])
									rotate([0, 0, 90])
										cylinder(d=6.35, h=plate_thickness + 2, center=true, $fn=this_fn);
										
								translate([-x, y, 0])
									rotate([0, 0, 90])
										cylinder(d=6.35, h=plate_thickness + 2, center=true, $fn=this_fn);

								translate([x, -y, 0])
									rotate([0, 0, 90])
										cylinder(d=6.35, h=plate_thickness + 2, center=true, $fn=this_fn);

								translate([-x, -y, 0])
									rotate([0, 0, 90])
										cylinder(d=6.35, h=plate_thickness + 2, center=true, $fn=this_fn);
										
							}
					}
		}
    }
}

// Create Worley noise, based on a Voronoi diagram of pseudorandom points within the target
// area. This requires a handful of helper functions since it's pretty math-intensive.

// Strip the mantiss off a decimal number.
function mantissa(x) = x - floor(x);

// "Hash" three values and return only their mantissa.
function hash(a, b, s) = mantissa(sin(a * 21.71431 + b * 29.03468 + s * 41.62510) * 29329.03673);

// Scatter the focal point of a grid cell inside that cell 
function site(x, y, jitter_amplitude, pitch, seed) = [
    x * pitch + pitch / 2 + (hash(x, y, seed + 0.13) - 0.5) * 2 * jitter_amplitude,
    y * pitch + pitch / 2 + (hash(x, y, seed + 7.71) - 0.5) * 2 * jitter_amplitude
];

// Calculate the half-plane polygon
module half_plane(a, b, halfplane_size)
{
    d = b - a;
    l = sqrt(d[0] * d[0] + d[1] * d[1]); 
    n = [d[0] / l,  d[1] / l]; // direction a -> b
    u = [-n[1], n[0]];
    m = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
	
    polygon([
        m + u * halfplane_size,
        m + u * halfplane_size - n * 2 * halfplane_size,
        m - u * halfplane_size - n * 2 * halfplane_size,
        m - u * halfplane_size
    ]);
}

// Create one Worley/Voronoi cell. Note that the eight children MUST be written out: a for
// loop inside intersection() would be a single (unioned) child, which is not what
// we want.
module voronoi_cell(x, y, halfplane_size, jitter_amplitude, pitch, seed)
{
    a = site(x, y, jitter_amplitude, pitch, seed);
	
    intersection() {
        half_plane(a, site(x-1, y-1, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x  , y-1, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x+1, y-1, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x-1, y, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x+1, y, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x-1, y+1, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x  , y+1, jitter_amplitude, pitch, seed), halfplane_size);
        half_plane(a, site(x+1, y+1, jitter_amplitude, pitch, seed), halfplane_size);
    }
}

// Create a Voronoi cell to use as an opening to hole-punch into the panel.
module opening(x, y, grid_width, grid_height, inside_corner_radius, halfplane_size, jitter_amplitude, pitch, seed, vent_wall_thickness)
{
	// Run a scatter operation on the given coordinates.
    c = site(x, y, jitter_amplitude, pitch, seed);

	// Range-check the resulting scatter coordinates and if they check out, create a voronoi cell
	// around that location.
    if (abs(c[0]) <= grid_width / 2 + 1.4 * pitch && abs(c[1]) <= grid_height / 2 + 1.4 * pitch)
	{
        if (inside_corner_radius > 0.001)
            offset(r = inside_corner_radius, $fn=this_fn)
                offset(delta = -inside_corner_radius, $fn=this_fn)
                    offset(delta = -vent_wall_thickness / 2)
                        voronoi_cell(x, y, halfplane_size, jitter_amplitude, pitch, seed);
        else
            offset(delta = -vent_wall_thickness / 2)
                voronoi_cell(x, y, halfplane_size, jitter_amplitude, pitch, seed);
    }
}

// Perform the actual grid generation.
module worley_grid_of_holes(grid_width, grid_height, plate_thickness, vent_hole_size, vent_wall_thickness, vent_grid_angle, vent_grid_horizontal_offset, vent_grid_vertical_offset, vent_hole_based_grid_generate_full_holes_only)
{
    // Determine which dimension of the grid is larger.
    larger_size = (grid_width >= grid_height ? grid_width : grid_height);

	// Calculate some things based on the ventilation grid settings, and preconfigure
	// some values we'll need later.
	
	// Set the inside corner radius of each hole as a fraction of the hole size.
	// This rounds out the hole a bit. For sharp corners, set this variable to
	// zero, but bear in mind the 3D print of this grid will have slight rounding.
	//inside_corner_radius = 0;
	inside_corner_radius = vent_hole_size * 0.25;
	
	// Jitter multiplier for feature points - this should be kept below 0.33 or things
	// might break - at higher settings holes can merge and overwrite walls.
    jitter = 0.3;

	// Calculate the random seed if it's not already set. Since random seeds can
	// be locked, we'll also display it in case we want to reuse it.
	seed = random_seed >= 0 ? random_seed : floor(rands(0, 999999, 1)[0]);
	echo(str("Worley seed is ", seed, " - Save this for reuse if needed.")); // Display it for later reuse?
	echo();
	
	// Mean pitch between feature points is hole size plus wall thickness.
	pitch = vent_hole_size + vent_wall_thickness;
	
	// Jitter aplitude is mean pitch times the jitter rate.
	jitter_amplitude = jitter * pitch;
	
	// Half-plane quad size, usually triple-pitch
	halfplane_size = pitch * 3;


	// As has been the case with most ventilation grids, we create an intersection of a cuboid the size
	// of the space to ventilate, and punch it full of holes.
    intersection()
    {
        cube([grid_width - 2, grid_height - 2, plate_thickness], center=true);

		difference()
		{
            // Create a cuboid to hole-punch.
            cube([larger_size, larger_size, plate_thickness], center=true);

			translate([vent_grid_horizontal_offset,vent_grid_vertical_offset,0])
				union()            
				{
					// We'll create a working range based on the height/width divided by mean pitch,
					// and create cells to cut out within that range.
					x0 = floor(((-grid_width) / 2) / pitch) - (vent_hole_based_grid_generate_full_holes_only ? -1 : 2);
					x1 = ceil(( grid_width / 2) / pitch) + (vent_hole_based_grid_generate_full_holes_only ? -2 : 2);
					y0 = floor((-grid_height / 2) / pitch) - (vent_hole_based_grid_generate_full_holes_only ? -1 : 2);
					y1 = ceil(( grid_height / 2) / pitch) + (vent_hole_based_grid_generate_full_holes_only ? -2 : 2);

					for (x = [x0 : x1], y = [y0 : y1])
						linear_extrude(plate_thickness + 1, center=true)
							opening(x, y, grid_width, grid_height, inside_corner_radius, halfplane_size, jitter_amplitude, pitch, seed, vent_wall_thickness);
							// Note that we're passing varaibles through to submodules so they can do math and
							// hand them off to other submodules without having to make the variables global.
				}
		}
	}
}



// END!