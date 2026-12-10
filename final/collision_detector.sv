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