/* This module tests the renderer module, checking for sprite row addressing, pixel selection, all four boundaries
 * and what happens when the sprite moves off the left side of the screen
 */
module renderer_tb();
	//Creating the wires
	parameter CLOCK_PERIOD = 10;
	logic clk, solid, pixel_on;
	logic [9:0] vga_x;
	logic [8:0] vga_y, anchor_y;
	logic signed [10:0] anchor_x;
	logic [1:0] rom_addr;
	logic [3:0] rom_data;

	//Initializing dut
	renderer #(.SPRITE_W(4), .SPRITE_H(4)) dut (.*);

	//Clock logic
	initial begin
	 clk = 0;
	 forever #(CLOCK_PERIOD/2) clk = ~clk;
	end

	// Shift the lit bit one column right per row to form a diagonal
	always @(posedge clk) begin
		if (solid)
			rom_data <= 4'b1111;
		else
			rom_data <= 4'b1000 >> rom_addr;
	end

	initial begin
		anchor_x = 10; anchor_y = 20; solid = 0;

		// Bottom row is at y = 20, top row is at y = 15
		$display("ROM row address");
		vga_x = 10; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (rom_addr == 0) else $fatal(1, "ROM row address at (10,17): expected 0, got %d", rom_addr);
		vga_x = 10; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (rom_addr == 1) else $fatal(1, "ROM row address at (10,18): expected 1, got %d", rom_addr);
		vga_x = 10; vga_y = 19; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (rom_addr == 2) else $fatal(1, "ROM row address at (10,19): expected 2, got %d", rom_addr);
		vga_x = 10; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (rom_addr == 3) else $fatal(1, "ROM row address at (10,20): expected 3, got %d", rom_addr);

		$display("Pixel selection within a row");
		vga_x = 10; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Pixel selection within a row at (10,17): expected 1, got %d", pixel_on);
		vga_x = 13; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Pixel selection within a row at (13,17): expected 0, got %d", pixel_on);
		vga_x = 10; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Pixel selection within a row at (10,20): expected 0, got %d", pixel_on);
		vga_x = 13; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Pixel selection within a row at (13,20): expected 1, got %d", pixel_on);

		// Use solid rows so only the bounds check can turn an outside pixel off.
		$display("Sprite boundaries");
		solid = 1;
		vga_x = 10; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Sprite boundaries at (10,18): expected 1, got %d", pixel_on);
		vga_x = 9; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Sprite boundaries at (9,18): expected 0, got %d", pixel_on);
		vga_x = 13; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Sprite boundaries at (13,18): expected 1, got %d", pixel_on);
		vga_x = 14; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Sprite boundaries at (14,18): expected 0, got %d", pixel_on);
		vga_x = 11; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Sprite boundaries at (11,17): expected 1, got %d", pixel_on);
		vga_x = 11; vga_y = 16; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Sprite boundaries at (11,16): expected 0, got %d", pixel_on);
		vga_x = 11; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Sprite boundaries at (11,20): expected 1, got %d", pixel_on);
		vga_x = 11; vga_y = 21; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Sprite boundaries at (11,21): expected 0, got %d", pixel_on);

		// Change coordinates every cycle to check that the row and column stay aligned.
		solid = 0;
		vga_x = 10; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "One-clock alignment at (10,17): expected 1, got %d", pixel_on);
		vga_x = 11; vga_y = 17; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "One-clock alignment at (11,17): expected 0, got %d", pixel_on);
		vga_x = 11; vga_y = 18; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "One-clock alignment at (11,18): expected 1, got %d", pixel_on);
		vga_x = 11; vga_y = 19; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "One-clock alignment at (11,19): expected 0, got %d", pixel_on);

		//Testing whether obstacle clips when partly off-screeen to the left
		$display("Obstacle partly off-screen");
		anchor_x = -11'sd2;
		vga_x = 0; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Obstacle partly off-screen at (0,20): expected 0, got %d", pixel_on);
		vga_x = 1; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 1) else $fatal(1, "Obstacle partly off-screen at (1,20): expected 1, got %d", pixel_on);
		vga_x = 2; vga_y = 20; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (pixel_on == 0) else $fatal(1, "Obstacle partly off-screen at (2,20): expected 0, got %d", pixel_on);

		$display("Renderer tests passed");
		$stop;
	end
endmodule //renderer_tb