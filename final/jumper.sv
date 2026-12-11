/* This module tracks the bottom of the player character and determines through state logic whether
 * the character should be moving up or down at the current moment. At every tick, the character
 * moves up or down a number of pixels correlated to the game speed, capped at the max height and the 
 * ground height
 */
module jumper #(parameter logic [8:0] GROUND_Y = 9'd299, 
					parameter logic [8:0] MIN_Y = 9'd236)
					(clk, reset, enable, game_tick, speed, jump, dino_y);

	input logic clk, reset, enable, game_tick, jump;
	input logic [3:0] speed;
	output logic [8:0] dino_y;

	logic at_max_height, at_ground;
	logic [8:0] y_step;

	assign y_step = {5'd0, speed};

	enum logic [1:0] {ground = 2'b00, rise = 2'b01, fall = 2'b10} ps, ns;

	// Next state logic to determine whether we should go up down, or stay at ground
	always_comb begin
		ns = ps;

		case (ps)
			ground: begin
				if (jump && enable)	ns = rise;
			end
			rise: begin
				if (at_max_height) ns = fall;
			end
			fall: begin
				if (at_ground)	ns = ground;
			end

			default: ns = ground;
		endcase
	end //always_comb

	always_ff @(posedge clk) begin
		if (reset) begin // right now enable means it's in the play mode
			ps <= ground;  
			dino_y <= GROUND_Y;
		end else begin
			ps <= ns;

			if (ps == ground) begin
				dino_y <= GROUND_Y;
			end else if (game_tick) begin
				if (ps == rise) begin
					if (dino_y - y_step >= MIN_Y)
						dino_y <= dino_y - y_step;
					else
						dino_y <= MIN_Y;
				end else if (ps == fall) begin
					if (dino_y + y_step <= GROUND_Y)
						dino_y <= dino_y + y_step;
					else
						dino_y <= GROUND_Y;
				end
			end
		end
	end //always_ff

	assign at_max_height = (dino_y <= MIN_Y);
	assign at_ground = (dino_y >= GROUND_Y);

endmodule // jumper
