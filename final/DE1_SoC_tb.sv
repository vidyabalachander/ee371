/* This module tests the top-level module for this project. We test board inputs, resetting, jumping, score increment,
 * collision, and return to the home screen using KEY[3].
 */
module DE1_SoC_tb();
	parameter CLOCK_PERIOD = 20;
	logic CLOCK_50;
	logic [3:0] KEY;
	logic [9:0] SW;
	wire [15:0] score;

	DE1_SoC dut (.*);
	assign score = {dut.scorer.thousands, dut.scorer.hundreds,
						dut.scorer.tens, dut.scorer.ones};

	initial begin
		CLOCK_50 = 0;
		forever #(CLOCK_PERIOD/2) CLOCK_50 = ~CLOCK_50;
	end

	initial begin
		repeat (600) #(CLOCK_PERIOD * 1000000);
		$fatal(1, "Timed out: state=%b, dino_y=%d, score=%h", dut.state, dut.dino_y, score);
	end

	initial begin
		// KEY[3] is active low. Release it between the start, jump, and restart presses.
		$display("Reset to home");
		KEY = 4'b1111; SW = 0; SW[9] = 1; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		SW[9] = 0; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (dut.state == 2'b00 && !dut.enable && dut.game_reset)
		else $fatal(1, "Expected home with movement disabled");
		assert (score == 16'h0000 && dut.dino_y == 300)
		else $fatal(1, "Expected zero score and grounded dinosaur");

		// Let the first cactus approach and test jumping
		KEY[3] = 0; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		KEY[3] = 1; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (dut.state == 2'b01 && dut.enable && !dut.game_reset)
		else $fatal(1, "Start press did not enable play");

		repeat (220) @(posedge dut.game_tick);
		@(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		KEY[3] = 0; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		KEY[3] = 1; @(posedge dut.game_tick);
		@(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (dut.state == 2'b01 && dut.dino_y < 300)
		else $fatal(1, "Jump press did not lift the dinosaur during play");

		// The obstacle exit asserts moved. The score increments on the next board clock.
		@(posedge dut.moved_obs_1);
		#(CLOCK_PERIOD/2);
		assert (dut.moved && score == 16'h0000)
		else $fatal(1, "Expected first obstacle exit with score still zero");
		@(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0010) else $fatal(1, "Expected ten points after exit");

		// Leaving the player grounded for the next cactus and check the state after the collision is sampled.
		@(posedge dut.game_over);
		@(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (dut.state == 2'b10 && !dut.enable && score == 16'h0010)
		else $fatal(1, "Expected done with movement disabled and score held");

		KEY[3] = 0; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		KEY[3] = 1; repeat (8) @(posedge CLOCK_50);
		#(CLOCK_PERIOD/2);
		assert (dut.state == 2'b00 && dut.game_reset && !dut.enable)
		else $fatal(1, "Restart press did not return to home");
		assert (score == 16'h0000 && dut.dino_y == 300)
		else $fatal(1, "Restart did not clear the score and ground the dinosaur");

		$display("DE1_SoC integration tests passed");
		$finish;
	end
endmodule