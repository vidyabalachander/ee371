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
	localparam logic [9:0] DINO_x = 10'd80;
	 
	assign reset = SW[9];
	logic key3_sync, jump;
	logic [1:0] state;
	logic game_over;
	
	logic [3:0] dino_addr;
	logic [15:0] dino_data;
	
	series_ff sync_key (.clk(CLOCK_50), .d(~KEY[3]), .q(key3_sync));
	
	user_input debounce (.clk(CLOCK_50), .reset, .B(key3_sync), .P(jump));
	
	game_fsm controller (.clk(CLOCK_50), .reset, .user(jump), .game_over, .state);
	
	video_driver #(.WIDTH(640), .HEIGHT(480))
		v1 (.CLOCK_50, .reset, .x, .y, .r, .g, .b,
			 .VGA_R, .VGA_G, .VGA_B, .VGA_BLANK_N,
			 .VGA_CLK, .VGA_HS, .VGA_SYNC_N, .VGA_VS);
			 
	dinosaur_rom sprite_dino (.address, .clk, .q);
			 
	always_ff @(posedge CLOCK_50) begin
		if (y == GROUND_Y) begin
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
