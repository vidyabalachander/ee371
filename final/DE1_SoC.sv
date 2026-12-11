/* Top level module for this project. SW[9] resets the game and KEY[3] is the start/jump button that 
 * the user interacts with. This module connects player, obstacles, collision logic, and score display, and
 * combines their pixels with the ground for VGA output
 */
module DE1_SoC (HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, LEDR, SW,
					 CLOCK_50, VGA_R, VGA_G, VGA_B, VGA_BLANK_N, VGA_CLK, VGA_HS, VGA_SYNC_N, VGA_VS);
	output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output logic [9:0] LEDR;
	input logic [3:0] KEY;
	input logic [9:0] SW;

	input CLOCK_50;
	output [7:0] VGA_R;
	output [7:0] VGA_G;
	output [7:0] VGA_B;
	output VGA_BLANK_N;
	output VGA_CLK;
	output VGA_HS;
	output VGA_SYNC_N;
	output VGA_VS;

	logic reset;
	logic [9:0] x;
	logic [8:0] y;
	logic [7:0] r, g, b;
	
	/* Don't touch above line!!
	 --------------------------------------------------------------------------------------------- */
	
	// local variables
	localparam logic [8:0] GROUND_Y = 9'd300;
	localparam logic [9:0] DINO_X = 10'd80;
	
	// reset
	assign reset = SW[9];
	
	// video driver
	video_driver #(.WIDTH(640), .HEIGHT(480)) v1 (.CLOCK_50, .reset, .x, .y, .r, .g, .b, .VGA_R, 
		.VGA_G, .VGA_B, .VGA_BLANK_N, .VGA_CLK, .VGA_HS, .VGA_SYNC_N, .VGA_VS);
	
	// user input
	logic key3_sync, jump;
	series_ff sync_key (.clk(CLOCK_50), .d(~KEY[3]), .q(key3_sync));
	user_input debounce (.clk(CLOCK_50), .reset, .B(key3_sync), .P(jump));
	
	// game fsm
	logic [1:0] state;
	logic enable, game_over, game_reset;
	game_fsm controller (.clk(CLOCK_50), .reset, .user(jump), .game_over, .state);
	assign enable = (state == 2'b01);
	assign game_reset = reset || (state == 2'b00);
	
	// game speed
	logic game_tick;
	logic [3:0] speed;
	game_speed speed_controller (.clk(CLOCK_50), .reset(game_reset), .enable, .game_tick, .speed);	
	
	// dinosaur
	logic [4:0] dino_addr;
	logic [31:0] dino_data;
	logic [8:0] dino_y;
	logic dino_pixel_on;
	
	dinosaur_rom sprite_dino (.address(dino_addr), .clock(CLOCK_50), .q(dino_data));
	
	jumper #(.GROUND_Y(GROUND_Y))
		dino_jump (.clk(CLOCK_50), .reset(game_reset), .enable, .game_tick, .speed, .jump, .dino_y);
		
	renderer #(.SPRITE_W(32), .SPRITE_H(32)) 
		render_dino (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(DINO_X), 
			.anchor_y(dino_y), .rom_addr(dino_addr), .rom_data(dino_data),
			.pixel_on(dino_pixel_on));

	// obstacles
	logic obstacle_pixel_on, moved;
	logic obstacle1_pixel_on, obstacle2_pixel_on, obstacle3_pixel_on;
	logic moved_obs_1, moved_obs_2, moved_obs_3;
	
	obstacle #(.GROUND_Y(GROUND_Y))
		obstacle1 (.clk(CLOCK_50), .reset, .game_reset, .enable, .game_tick, .speed, .x, .y, 
		.random_seed(3'b001), .first_offset(11'sd350 * -1), .obstacle_pixel_on(obstacle1_pixel_on), 
		.moved(moved_obs_1));
		
	obstacle #(.GROUND_Y(GROUND_Y))
		obstacle2 (.clk(CLOCK_50), .reset, .game_reset, .enable, .game_tick, .speed, .x, .y, 
		.random_seed(3'b010), .first_offset(11'sd100 * -1), .obstacle_pixel_on(obstacle2_pixel_on), 
		.moved(moved_obs_2));
		
	obstacle #(.GROUND_Y(GROUND_Y))
		obstacle3 (.clk(CLOCK_50), .reset, .game_reset, .enable, .game_tick, .speed, .x, .y, 
		.random_seed(3'b011), .first_offset(11'sd150), .obstacle_pixel_on(obstacle3_pixel_on), 
		.moved(moved_obs_3));
		
	assign obstacle_pixel_on = obstacle1_pixel_on || obstacle2_pixel_on || obstacle3_pixel_on;
	assign moved = moved_obs_1 || moved_obs_2 || moved_obs_3;
		
	// collision detection
	collision_detector detect_collision (.dino_pixel_on, .obstacle_pixel_on, .game_over);
	
	// score display
	logic score_pixel_on;
	score_display scorer (.clk(CLOCK_50), .reset(game_reset), .incr_score(moved), .vga_x(x), 
		.vga_y(y), .score_pixel_on);
	
	// home graphic
	logic [4:0] home_addr;
	logic [191:0] home_data;
	logic home_pixel_on;
	
	home_graphic_rom home_graphic (.address(home_addr), .clock(CLOCK_50), .q(home_data));
	
	renderer #(.SPRITE_W(192), .SPRITE_H(32)) 
		render_home (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(10'd224), 
			.anchor_y(10'd244), .rom_addr(home_addr), .rom_data(home_data),
			.pixel_on(home_pixel_on));
	
	// game over graphic
	logic [4:0] game_over_addr;
	logic [191:0] game_over_data;
	logic game_over_pixel_on;
	
	game_over_graphic_rom game_over_graphic (.address(game_over_addr), .clock(CLOCK_50), 
		.q(game_over_data));
	
	renderer #(.SPRITE_W(192), .SPRITE_H(32)) 
		render_game_over (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(10'd224), 
			.anchor_y(10'd244), .rom_addr(game_over_addr), .rom_data(game_over_data),
			.pixel_on(game_over_pixel_on));
	
	// outputting color values to vga
	always_ff @(posedge CLOCK_50) begin
		if (y == GROUND_Y || dino_pixel_on || obstacle_pixel_on || score_pixel_on ||
			((state==2'b10) && game_over_pixel_on) || ((state == 2'b00) && home_pixel_on)) begin
			r <= 8'hFF;
			g <= 8'hFF;
			b <= 8'hFF;
		end else begin
			r <= 8'h00;
			g <= 8'h00;
			b <= 8'h00;		
		end	
	end // always_ff
	
	//Assigning hexes to keep them blank
	assign HEX0 = '1;
	assign HEX1 = '1;
	assign HEX2 = '1;
	assign HEX3 = '1;
	assign HEX4 = '1;
	assign HEX5 = '1;
	
endmodule
