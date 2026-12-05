/* This module is a finite state machine for the game state. It takes clk, reset, a user
	input signal, and a game_over signal as inputs to help determine next states. It outputs
	the current state, state. If the reset key is pressed, the module handles it by turning
	the state to the home state. */
	
module game_fsm(clk, reset, user, game_over, state);
	input logic clk, reset, user, game_over;
	output logic [1:0] state;
	
	enum logic [1:0] {home = 2'b00, play = 2'b01, done = 2'b10} ps, ns;
	
	always_comb begin
		ns = ps;
		
		case (ps)
			home: begin
				if (user)	ns = play;
			end
			play: begin
				if (game_over)		ns = done;
			end
			done: begin
				if (user)	ns = play;
			end
			
			default: ns = ps;
		endcase
	end
	
	always_ff @(posedge clk) begin
		if (reset)
			ps <= home;  
		else
			ps <= ns;
	end
	
	assign state = ps;
	 
endmodule // game_fsm