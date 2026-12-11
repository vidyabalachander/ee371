/* This is the top-level module for the obstacles. We instantiate modules to generate, move, and render obstacles
 * Outputs a visible pixel and a 'moved' signal when the obstacle touches the left wall
 */
module obstacle #(parameter GROUND_Y = 9'd300) (clk, reset, game_reset, enable, game_tick, 
	speed, x, y, random_seed, first_offset, obstacle_pixel_on, moved);

	input logic clk, reset, game_reset, enable, game_tick;
	input logic [3:0] speed;
	input logic [9:0] x;
	input logic [8:0] y;
	input logic [2:0] random_seed;
	input logic signed [10:0] first_offset;
	output logic obstacle_pixel_on;
	output logic moved;
	
	logic [4:0] rom_addr;
	logic [31:0] rom_data;
	logic [8:0] obs_y;
	logic signed [10:0] obs_x;
		
	//Instantiating the helper modules
	obstacle_generator #(.GROUND_Y(GROUND_Y)) gen_obs (.clk, .reset, .moved,
		.random_seed, .rom_addr, .rom_data, .obs_y);
	
	obstacle_mover move_obstacle (.clk, .reset, .game_reset, .enable, .game_tick, .speed, .first_offset,
		.random_seed, .obstacle_x(obs_x), .moved);

	renderer #(.SPRITE_W(32), .SPRITE_H(32)) 
		render_obstacle (.clk, .vga_x(x), .vga_y(y), .anchor_x(obs_x), .anchor_y(obs_y),
			.rom_addr, .rom_data, .pixel_on(obstacle_pixel_on));
			
			
endmodule // obstacle