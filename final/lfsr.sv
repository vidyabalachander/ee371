// This module is an lfsr, or linear feedback shift register. It uses the XOR
// operation to continually generate a random number from 1 to 7 from a seed.
module lfsr(clk, reset, seed, lfsr_o);
	input logic clk, reset;
	input logic [2:0] seed;
	output logic [2:0] lfsr_o;
	
	always_ff @(posedge clk or posedge reset) begin
		if (reset) 
			lfsr_o <= seed;
		else
			lfsr_o <= {lfsr_o[1:0], lfsr_o[2] ^ lfsr_o[1]};
	end //always_ff
	
endmodule // lfsr