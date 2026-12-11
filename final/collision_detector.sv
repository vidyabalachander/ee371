/* This module is used to detect whether the player's character touches the obstacle. 
 * If it does, we send a game over assertion. The check clears when the pixel signal goes low
 */
module collision_detector (dino_pixel_on, obstacle_pixel_on, game_over);
	input logic dino_pixel_on;
	input logic obstacle_pixel_on;
	output logic game_over;
	
	always_comb begin
		if (dino_pixel_on && obstacle_pixel_on)
			game_over = 1'b1;
		else
			game_over = 1'b0;
	end
endmodule // collision_detector