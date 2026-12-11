/* This module is a testbench for the user_input module. We test whether a button press actually produces one
 * pulse output. We also test reset mid-run.
 */
module user_input_tb();
	logic CLOCK_50;
   logic reset;
   logic B;
	logic result;
	
	user_input dut (.clk(CLOCK_50), .reset(reset), .B(B), .P(result));

	parameter CLOCK_PERIOD=100;
	initial begin
		CLOCK_50 <= 0;
		forever #(CLOCK_PERIOD/2) CLOCK_50 <= ~CLOCK_50;
	end
	
	initial begin
		// start in reset to init state
		reset = 1;
		B     = 0;                   // not pressed (remember: DUT expects active-HIGH)
		repeat (2) @(posedge CLOCK_50);

		reset = 0;
		repeat (2) @(posedge CLOCK_50);

		// Press & hold (should produce EXACTLY one pulse on result)
		B = 1;  repeat (4) @(posedge CLOCK_50);  // press (active-high)
		B = 0;  repeat (3) @(posedge CLOCK_50);  // release

		// Another press
		B = 1;  repeat (3) @(posedge CLOCK_50);
		B = 0;  repeat (3) @(posedge CLOCK_50);

		// Reset mid-run
		reset = 1; @(posedge CLOCK_50);
		reset = 0; @(posedge CLOCK_50);

		// One more press
		B = 1;  repeat (2) @(posedge CLOCK_50);
		B = 0;  repeat (2) @(posedge CLOCK_50);

		$stop;
	end
endmodule // user_input_tb