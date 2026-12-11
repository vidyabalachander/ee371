/* This module determines whether the current pixel being displayed on the screen is part of a sprite
 * We use a bottom-left anchor to select the sprite ROM row and treat the MSB as the leftmost pixel
 */
module renderer #(parameter int SPRITE_W = 16, parameter int SPRITE_H = 16,
						parameter int ADDRESS_BIT_WIDTH = $clog2(SPRITE_H)) 
						(clk, vga_x, vga_y, anchor_x, anchor_y, rom_addr, rom_data, pixel_on);
	
	// anchor pixel is the bottom-left pixel of a sprite
	input logic clk;
	input logic [9:0] vga_x;
	input logic signed [10:0] anchor_x;
	input logic [8:0] vga_y, anchor_y;
	input logic [SPRITE_W - 1:0] rom_data;
	output logic [ADDRESS_BIT_WIDTH-1:0] rom_addr;
	output logic pixel_on;

	localparam int DATA_BIT_W = $clog2(SPRITE_W);
	
	//giving vga_x a zero sign bit so it stays positive when anchor leaves the screen
	logic signed [10:0] extended_vga_x, right_edge;
	assign extended_vga_x = {1'b0, vga_x};
	assign right_edge = anchor_x + 11'(SPRITE_W); 
	logic [8:0] top_edge;
	assign top_edge = anchor_y - 9'(SPRITE_H) + 1'b1;

	logic is_sprite;
	
	// if the current vga_x and vga_y coords are pointing at a pixel that is part of the sprite
	assign is_sprite = (extended_vga_x >= anchor_x) && (extended_vga_x < right_edge) &&
								(vga_y <= anchor_y) && (vga_y >= top_edge);

	logic [DATA_BIT_W-1:0] x_offset;
	assign x_offset = DATA_BIT_W'(extended_vga_x - anchor_x);
	logic [ADDRESS_BIT_WIDTH-1:0] y_offset;
	assign y_offset = ADDRESS_BIT_WIDTH'(vga_y - top_edge);
	assign rom_addr = y_offset;

	logic assign_pixel;
	logic [DATA_BIT_W-1:0] index_in_rom_data;

	always_ff @(posedge clk) begin
		assign_pixel <= is_sprite;
		index_in_rom_data <= DATA_BIT_W'((SPRITE_W - 1) - x_offset);
	end //always_ff

	assign pixel_on = assign_pixel && rom_data[index_in_rom_data];
endmodule // renderer