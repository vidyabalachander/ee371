/* This module controls the 'game speed' by changing the update rate of a one-clock game tick. At the frequency
 * of this tick, obstacles move and the player character jumps at a certain speed. During play, this speed increases
 * at a specified rate upto a certain maximum. Reset clears the timing counter and restores the minimum speed.
*/
module game_speed #(parameter int CLOCK_HZ = 50_000_000, parameter int FPS = 60, 
                    parameter logic[3:0] MIN_SPEED = 4'd1, parameter logic [3:0] MAX_SPEED = 4'd8,
                    parameter int SPEED_INCREMENT_SEC = 15)
                    (clk, reset, enable, game_tick, speed);
	
   input logic clk, reset, enable;
   output logic game_tick;
   output logic [3:0] speed;
	
   localparam int SMALL_TICK_MAX = (CLOCK_HZ / FPS) - 1;
   logic [19:0] small_tick;

	// Setting tick logic
   always_ff @(posedge clk) begin
      if (reset || !enable) begin
         small_tick <= 20'b0;
         game_tick <= 1'b0;
      end else if (small_tick == SMALL_TICK_MAX) begin
         small_tick <= 20'b0;
         game_tick <= 1'b1;
      end else begin
         small_tick <= small_tick + 20'b1;
         game_tick <= 1'b0;
      end
   end // always_ff

	//measuring time in between speed increases in game ticks
   localparam int ticks_to_incr_speed = FPS * SPEED_INCREMENT_SEC;
   logic [9:0] ticks_in_this_speed;

	
   always_ff @(posedge clk) begin
      if (reset || !enable) begin
         speed <= MIN_SPEED;
         ticks_in_this_speed <= 0;
      end else if (game_tick) begin
         if (speed < MAX_SPEED) begin
				//After tick 900, the count goes to 901 and the speed increases, resetting count
            if (ticks_in_this_speed == ticks_to_incr_speed) begin
               speed <= speed + 4'b1;
               ticks_in_this_speed <= 1'b0;
            end else begin
               ticks_in_this_speed <= ticks_in_this_speed + 10'b1;
            end
         end
      end
   end // always_ff

endmodule //game_speed
