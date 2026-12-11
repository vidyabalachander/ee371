/* This module's function is to move a particular obstacle from it's position on the right end of the screen
 * towards the left end at a certain speed every game tick. When the obstacle reaches the left end,
 * 'moved' is asserted, and reloads the position on the right using an LFSR to randomize offset.
 */
module obstacle_mover #(parameter logic signed [10:0] X_RIGHT = 11'd700, 
								parameter logic signed [10:0] X_LEFT = -11'd32)
								(clk, reset, game_reset, enable, game_tick, speed, first_offset, 
								random_seed, obstacle_x, moved);
								
	input logic clk, reset, game_reset, enable, game_tick;
	input logic [3:0] speed;
	input logic signed [10:0] first_offset;
	input logic [2:0] random_seed;
	output logic signed [10:0] obstacle_x;
	output logic moved;
	
	// Randomizing offset for gameplay
	logic [2:0] lfsr_o;
	logic signed [10:0] random_offset;
	lfsr random_num_0_to_7(.clk, .reset, .seed(random_seed), .lfsr_o);
	assign random_offset = signed'({8'b0, lfsr_o}) * 11'sd9;
			
	logic signed [10:0] x_step;
	assign x_step = {7'd0, speed};
	
	enum logic [1:0] {first = 2'b00, ready = 2'b01, moving = 2'b10} ps, ns;
	
	// Next state logic to determine whether an obstacle should be moving or reset to the right
	always_comb begin
		ns = ps;
		
		case(ps) 
			first: if(enable) ns = moving;
			ready: ns = moving;
			moving: if (moved) ns = ready;
			
			default: ns = ready;
		endcase
	end //always_comb
	
	always_ff @(posedge clk) begin
		// reset logic
		if (game_reset) begin
			ps <= first;
			obstacle_x <= X_RIGHT + first_offset;
		end else begin
			ps <= ns;
			
			if (ps == ready)
				obstacle_x <= X_RIGHT + random_offset;
			else if (game_tick && enable) begin
				if (obstacle_x > X_LEFT) 
					obstacle_x <= obstacle_x - x_step;
			end else
				obstacle_x <= obstacle_x;
		end
	end //always_ff
	
	assign moved = (ps == moving) && (obstacle_x <= X_LEFT);
	
endmodule // obstacle_mover