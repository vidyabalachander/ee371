module counter (clk, reset, incr, ones, tens, hundreds, thousands);
	input logic clk, reset, incr;
	output logic [3:0] ones, tens, hundreds, thousands;
	
	
	always_ff @(posedge clk) begin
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
					thousands <= thousands + 4'd1;
				end else 
					hundreds <= hundreds + 4'd1;
			end else
				tens <= tens + 4'd1;
		end
	end
	
endmodule // counter