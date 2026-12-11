/* This module tests the jumper module that controls the player's character jumping. 
 * Tests reset, jump while disabled or character is midair, and jumping successfully, landing, then jumping again
 */
module jumper_tb();

	parameter CLOCK_PERIOD = 10;
	logic clk, reset, enable, game_tick, jump;
	logic [3:0] speed;
	logic [8:0] dino_y;

	//Initializing dut
	jumper #(.GROUND_Y(9'd300), .MIN_Y(9'd294)) dut (.*);

	//Clock
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end

	initial begin
		//Reset at start
		$display("Reset");
		reset = 1; enable = 0; jump = 0; game_tick = 0; speed = 4'd4; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd300) else $fatal(1, "Reset: expected 300, got %d", dino_y);

		//Testing a jump while enable is not asserted
		$display("Jump while disabled");
		reset = 0; jump = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 0; enable = 1; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd300) else $fatal(1, "Jump while disabled: expected 300, got %d", dino_y);

		// Testing a jump pulse while character is midair
		$display("Ignore a midair jump");
		game_tick = 0; jump = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 0; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 0; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd298) else $fatal(1, "Ignore a midair jump: expected 298, got %d", dino_y);

		//Testing jump after landing
		$display("Land and jump again");
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd300) else $fatal(1, "Land and jump again: expected 300, got %d", dino_y);
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		jump = 0; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd296) else $fatal(1, "Land and jump again: expected 296, got %d", dino_y);

		//Asserting reset while the dino is jumping
		$display("Reset mid-jump");
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		reset = 1; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd300) else $fatal(1, "Reset mid-jump: expected 300, got %d", dino_y);
		reset = 0; game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dino_y == 9'd300) else $fatal(1, "Reset mid-jump: expected 300, got %d", dino_y);

		$display("PASS: jumper tests completed.");
		$stop;
	end
endmodule //jumper_tb