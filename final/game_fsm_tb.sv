/* This module tests the game_fsm module. We test resetting, and next state logic from each of our states
 * Finally, we also test resetting while playing/while both inputs are HIGH
 */
module game_fsm_tb();
	logic clk, reset, user, game_over;
	logic [1:0] state;
	
	//Initializing device under test
	game_fsm dut (
		.clk(clk),
		.reset(reset),
		.game_over(game_over),
		.state(state),
		.user(user)
	);
	
	//clock
	parameter CLOCK_PERIOD = 10;
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end
	
	initial begin
		// Resetting at the start
		reset = 1; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		
		// At HOME, checking all combinations of user and game_over
		reset = 0; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 1; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);

		// Entering DONE when game_over is asserted, despite user input
		reset = 0; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);

		//Checking holding state at DONE and returning HOME from DONE
		reset = 0; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 0; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 0; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);

		reset = 1; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 1; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 1; user = 1; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);


		// Resetting with both inputs high
		reset = 0; user = 1; game_over = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b01) else $fatal(1, "Expected PLAY, got %b", state);
		reset = 0; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b10) else $fatal(1, "Expected DONE, got %b", state);
		reset = 1; user = 0; game_over = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (state == 2'b00) else $fatal(1, "Expected HOME, got %b", state);

		$display("PASS: all five game_fsm tests completed.");
		$stop;
	end
endmodule //game_fsm_tb