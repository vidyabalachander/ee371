module mover #(parameter logic signed [10:0] X_RIGHT = 11'd700, 
								parameter logic signed [10:0] X_LEFT = -11'd32)
								(clk, reset, enable, game_tick, speed, obstacle_x, moved);
	input logic clk, reset, enable, game_tick;
	input logic [3:0] speed;
	output logic signed [10:0] obstacle_x;
	output logic moved;
			
	logic signed [10:0] x_step;
	assign x_step = {7'd0, speed};
	
	enum logic {ready = 1'b0, moving = 1'b1} ps, ns;
	
	always_comb begin
		ns = ps;
		
		case(ps) 
			ready: if (enable) ns = moving;
			moving: if (moved) ns = ready;
			
			default: ns = ready;
		endcase
	end
	
	always_ff @(posedge clk) begin
		if (reset) begin
			ps <= ready;
			obstacle_x <= X_RIGHT;
		end else begin
			ps <= ns;
			
			if (ps == ready)
				obstacle_x <= X_RIGHT; // + some amount of random offset //
			else if (game_tick) begin
				if (obstacle_x > X_LEFT) 
					obstacle_x <= obstacle_x - x_step;
			end else
				obstacle_x <= obstacle_x;
		end
	end
	
	assign moved = (ps == moving) && (obstacle_x <= X_LEFT);
	
endmodule // obstacle_mover