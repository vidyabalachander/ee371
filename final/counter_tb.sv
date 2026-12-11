/* This module tests the counter module. We check whether the tens digit, hundreds, digit, and thousands digit
 * increment when the incr variable is asserted the appropriate nnumber of times.
 */
module counter_tb();
	parameter CLOCK_PERIOD = 10;
	logic clk, reset, incr;
	logic [15:0] score;

	counter dut (.ones(score[3:0]), .tens(score[7:4]), .hundreds(score[11:8]), .thousands(score[15:12]), .*);

	//Clock logic
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end

	initial begin
		// Resetting at start
		reset = 1; incr = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0000) else $fatal(1, "Reset failed");

		reset = 0; repeat (2) @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0000) else $fatal(1, "Idle score changed");

		//Incrementing into the tens
		incr = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0010) else $fatal(1, "Expected 0010");

		incr = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0010) else $fatal(1, "Score changed without incr");

		incr = 1; repeat (2) @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0030) else $fatal(1, "Expected 0030");

		//Incrementing into the hundreds
		repeat (6) @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0090) else $fatal(1, "Expected 0090");
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0100) else $fatal(1, "Hundreds carry failed");

		//Incrementing into the thousands
		repeat (89) @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0990) else $fatal(1, "Expected 0990");
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h1000) else $fatal(1, "Thousands carry failed");

		//Incrementing to max score (9990) and testing wrap-around to 0000
		repeat (899) @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h9990) else $fatal(1, "Expected 9990 before wrap");
		
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0000) else $fatal(1, "Wrap from 9990 to 0000 failed");

		//Verify it keeps counting normally after wrapping
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (score == 16'h0010) else $fatal(1, "Failed to increment after wrap");

		$display("PASS: counter wrapped cleanly to 0000 and resumed counting (%h)", score);
		$finish;
	end
endmodule //counter_tb
