/* This module counts the score increments, draw the Score label, and then the four score digits 
 * Each digit and its current sprite row form a digit ROM address. 
 */

module score_display #(parameter logic [8:0] SCORE_Y_ANCHOR = 9'd30, 
							parameter signed [10:0] SCORE_X_ANCHOR = 11'd550) 
	(clk, reset, incr_score, vga_x, vga_y, score_pixel_on);
	
	input logic clk, reset, incr_score;
	input logic [9:0] vga_x;
	input logic [8:0] vga_y;
	output logic score_pixel_on;
	
	logic [3:0] ones, tens, hundreds, thousands;
	logic [3:0] ones_addr, tens_addr, hundreds_addr, thousands_addr, word_addr;
	logic [15:0] ones_data, tens_data, hundreds_data, thousands_data;
	logic ones_pixel_on, tens_pixel_on, hundreds_pixel_on, thousands_pixel_on, word_pixel_on;
	
	logic [63:0] word_data;
	
	// draws the SCORE label to the left of the thousands digit
	score_rom word_sprite (.address(word_addr), .clock(clk), .q(word_data));
	
	renderer #(.SPRITE_W(64), .SPRITE_H(16)) 
		render_word (.clk, .vga_x, .vga_y, .anchor_x(SCORE_X_ANCHOR - 11'd64),
			.anchor_y(SCORE_Y_ANCHOR), .rom_addr(word_addr), .rom_data(word_data), 
			.pixel_on(word_pixel_on));
	
	// each incr_score pulse adds 10 points, to the tens digit
	counter score_counter (.clk, .reset, .incr(incr_score), .ones, .tens, .hundreds, 
		.thousands);
	
	// Each ROM address combines a digit value with a row number. Each instance returns a 16-pixel row of its selected digit
	digits_rom ones_sprite (.address({ones, ones_addr}), .clock(clk), .q(ones_data));
	digits_rom tens_sprite (.address({tens, tens_addr}), .clock(clk), .q(tens_data));
	digits_rom hundreds_sprite (.address({hundreds, hundreds_addr}), .clock(clk), .q(hundreds_data));
	digits_rom thousands_sprite (.address({thousands, thousands_addr}), .clock(clk), .q(thousands_data));
	
	renderer #(.SPRITE_W(16), .SPRITE_H(16)) 
		render_ones (.clk, .vga_x, .vga_y, .anchor_x(SCORE_X_ANCHOR + 11'd30),
			.anchor_y(SCORE_Y_ANCHOR), .rom_addr(ones_addr), .rom_data(ones_data), 
			.pixel_on(ones_pixel_on));
	
	renderer #(.SPRITE_W(16), .SPRITE_H(16)) 
		render_tens (.clk, .vga_x, .vga_y, .anchor_x(SCORE_X_ANCHOR + 11'd20),
			.anchor_y(SCORE_Y_ANCHOR), .rom_addr(tens_addr), .rom_data(tens_data), 
			.pixel_on(tens_pixel_on));
	
	renderer #(.SPRITE_W(16), .SPRITE_H(16)) 
		render_hundreds (.clk, .vga_x, .vga_y, .anchor_x(SCORE_X_ANCHOR + 11'd10),
			.anchor_y(SCORE_Y_ANCHOR), .rom_addr(hundreds_addr), .rom_data(hundreds_data), 
			.pixel_on(hundreds_pixel_on));
	
	renderer #(.SPRITE_W(16), .SPRITE_H(16)) 
		render_thousands (.clk, .vga_x, .vga_y, .anchor_x(SCORE_X_ANCHOR),
			.anchor_y(SCORE_Y_ANCHOR), .rom_addr(thousands_addr), .rom_data(thousands_data), 
			.pixel_on(thousands_pixel_on));

	// Light the current pixel if it belongs to the label or digits
	assign score_pixel_on = word_pixel_on || ones_pixel_on || tens_pixel_on || hundreds_pixel_on
									|| thousands_pixel_on;
	
	
endmodule // score_display