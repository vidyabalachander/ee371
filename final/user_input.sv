/*	This module handles the logic behind the user input to ensure that one button press
	corresponds exactly to one signal to perform an action. Simply, if the user holds down
	a button for multiple clock cycles, this module ensures that the press is only registered
	on the first clock cycle the button is pressed. It takes in a signal B (signifying a
	button press by the user), clk, and reset. It ouputs the pulsed output, P.
	*/
module user_input (clk, reset, B, P);
	input logic clk, reset;
	input logic B; // button, B=1 if user presses/holds
	output logic P;
	
	enum {none, pressed, held} ps, ns;
	
	always_comb begin
		ns = ps;
		
			case (ps)
				none: begin
					if (B)	ns = pressed;
					else		ns = ps;
				end
            pressed: begin
					if (B)	ns = held;
					else		ns = none;
            end
            held: begin
					if (B)	ns = ps;
					else 		ns = none;
            end
				
				default: ns = ps;
         endcase
	end // always_comb
	
	always_ff @(posedge clk) begin
		if (reset)
			ps <= none;
		else
			ps <= ns;
	end // always_ff
	
	assign P = (ps == pressed);
	 
endmodule // user_input
