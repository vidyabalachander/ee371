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
	 
	localparam logic [8:0] GROUND_Y = 9'd300;
	localparam logic [9:0] DINO_X = 10'd80;
	 
	assign reset = SW[9];
	logic key3_sync, jump;
	logic [1:0] state;
	logic game_over;
	
	logic [4:0] dino_addr;
	logic [31:0] dino_data;
	logic [8:0] dino_y; // this changes based on the jump
	logic dino_pixel_on;
	
	series_ff sync_key (.clk(CLOCK_50), .d(~KEY[3]), .q(key3_sync));
	
	user_input debounce (.clk(CLOCK_50), .reset, .B(key3_sync), .P(jump));
	
	game_fsm controller (.clk(CLOCK_50), .reset, .user(jump), .game_over, .state);
	
	video_driver #(.WIDTH(640), .HEIGHT(480)) v1 (.CLOCK_50, .reset, .x, .y, .r, .g, .b, .VGA_R, 
					.VGA_G, .VGA_B, .VGA_BLANK_N, .VGA_CLK, .VGA_HS, .VGA_SYNC_N, .VGA_VS);
	
	// dinosaur ROM and rendering
	dinosaur_rom sprite_dino (.address(dino_addr), .clock(CLOCK_50), .q(dino_data));
	
	renderer #(.SPRITE_W(32), .SPRITE_H(32)) 
		render_dino (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(DINO_X), 
			.anchor_y(dino_y), .rom_addr(dino_addr), .rom_data(dino_data),
			.pixel_on(dino_pixel_on));

	
			
	logic [3:0] cactus1_addr;
	logic [15:0] cactus1_data;
	logic signed [10:0] cactus1_x;
	logic cactus1_pixel_on;
		
	cactus1_rom sprite_cactus1 (.address(cactus1_addr), .clock(CLOCK_50), .q(cactus1_data));
	
	/*renderer #(.SPRITE_W(32), .SPRITE_H(32)) 
		render_obstacle (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(cactus1_x),
			.anchor_y(GROUND_Y - 1), .rom_addr(cactus1_addr), .rom_data(cactus1_data), 
			.pixel_on(cactus1_pixel_on)); */
			
	logic [4:0] cactus2_addr;
	logic [31:0] cactus2_data;
	logic signed [10:0] cactus2_x;
	logic cactus2_pixel_on;
		
	cactus2_rom sprite_cactus2 (.address(cactus2_addr), .clock(CLOCK_50), .q(cactus2_data));
	
	renderer #(.SPRITE_W(32), .SPRITE_H(32)) 
		render_obstacle (.clk(CLOCK_50), .vga_x(x), .vga_y(y), .anchor_x(cactus2_x),
			.anchor_y(GROUND_Y - 1), .rom_addr(cactus2_addr), .rom_data(cactus2_data), 
			.pixel_on(cactus2_pixel_on));
				
				
	// random obstacle generator module (returns bit data about the shape of the obstacle
		// 
		// returns SPRITE_W, SPRITE_H
			
	logic obstacle_pixel_on;
	assign obstacle_pixel_on = cactus1_pixel_on || cactus2_pixel_on;
		
	logic game_tick;
	logic [3:0] speed;
	logic enable;
	assign enable = state == 2'b01;
	
	logic moved;
		
	game_speed speed_controller (.clk(CLOCK_50), .reset, .enable, .game_tick, .speed);
								
	jumper #(.GROUND_Y(GROUND_Y))
		dino_jump (.clk(CLOCK_50), .reset, .enable, .game_tick, .speed, .jump, .dino_y);
	
	mover move_obstacle (.clk(CLOCK_50), .reset, .enable, .game_tick, .speed, 
		.obstacle_x(cactus2_x), .moved);
	
	collision_detector detect_collision (.dino_pixel_on, .obstacle_pixel_on, .game_over);
	
	
	logic score_pixel_on;
	score_display scorer (.clk(CLOCK_50), .reset, .incr_score(moved), .vga_x(x), .vga_y(y), .score_pixel_on);
	
	
	
	always_ff @(posedge CLOCK_50) begin
		if (y == GROUND_Y || dino_pixel_on || obstacle_pixel_on || score_pixel_on) begin
			r <= 8'hFF;
			g <= 8'hFF;
			b <= 8'hFF;
		end else begin
			r <= 8'h00;
			g <= 8'h00;
			b <= 8'h00;		
		end	
	end
	
	assign HEX0 = '1;
	assign HEX1 = '1;
	assign HEX2 = '1;
	assign HEX3 = '1;
	assign HEX4 = '1;
	assign HEX5 = '1;
	
endmodule
