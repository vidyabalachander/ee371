/* This module, series_ff is used to synchorinze the input d using two flip flops (clocked by clk)
	in series and output it in variable q. */
module series_ff (clk, d, q);
	input logic clk, d;
	output logic q;
	
	logic q1;
	
	always_ff @(posedge clk) begin
		q1 <= d;
		q <= q1;
	end
endmodule // series_ff