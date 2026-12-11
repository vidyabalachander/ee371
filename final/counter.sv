/* This module stores the four score digits. Each clock edge adds ten points to the score.
 * We carry over into hundreds and thousands. When the score is 999, and incr is asserted,
 * the score resets back to 0.
 */
module counter (clk, reset, incr, ones, tens, hundreds, thousands);
	input logic clk, reset, incr;
	output logic [3:0] ones, tens, hundreds, thousands;
	
	
	always_ff @(posedge clk) begin
		//reset logic synchornously sets all digits to 0
		if (reset) begin
			ones <= 4'd0;
			tens <= 4'd0;
			hundreds <= 4'd0;
			thousands <= 4'b0;
		end else if (incr) begin
			if (tens == 4'd9) begin
				tens <= 4'd0;
				if (hundreds == 4'd9) begin
					hundreds <= 4'd0;
					if (thousands == 4'd9)
						thousands <= 4'd0;
					else
						thousands <= thousands + 4'd1;
				end else 
					hundreds <= hundreds + 4'd1;
			end else
				tens <= tens + 4'd1;
		end
	end //always_ff
	
endmodule // counter
