/* This module tests the game_speed module, which controls the game tick and spacing between concurrent ticks
 * We test resetting, enabling and disabling speed increase during the play state, and going up to max speed
 */
module game_speed_tb();
    logic clk, reset, enable, game_tick;
    logic [3:0] speed;
    parameter CLOCK_PERIOD = 10;

    game_speed #(.CLOCK_HZ(8), .FPS(2), .SPEED_INCREMENT_SEC(1),.MIN_SPEED(4'd1), .MAX_SPEED(4'd3)) dut (.*);

    initial begin
        clk = 0;
        forever #(CLOCK_PERIOD/2) clk = ~clk;
    end

    initial begin
		// Resetting at the start
		reset = 1; enable = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 0 && speed == 1)
			else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);

		// Checking initial tick spacing
		reset = 0; enable = 1;
		repeat (2) begin
			repeat (3) begin
				@(posedge clk);
				#(CLOCK_PERIOD/2);
				assert (game_tick == 0 && speed == 1)
				 else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);
			end
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 1 && speed == 1)
				else $fatal(1, "Expected tick=1 speed=1, got tick=%b speed=%d", game_tick, speed);
		end

		// Speed increase, tick spacing should decrease
		reset = 0; enable = 1;
		repeat (3) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 1)
				 else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);
		end
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 1 && speed == 1)
			else $fatal(1, "Expected tick=1 speed=1, got tick=%b speed=%d", game_tick, speed);
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 0 && speed == 2)
			else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);

		reset = 0; enable = 1;
		repeat (2) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 2)
				 else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);
		end
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 1 && speed == 2)
			else $fatal(1, "Expected tick=1 speed=2, got tick=%b speed=%d", game_tick, speed);
		repeat (2) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 2)
				 else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);
		end

		// De-asserting enable during elevated speed
		reset = 0; enable = 0;
		repeat (5) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 1)
				 else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);
		end

		reset = 0; enable = 1;
		repeat (3) begin
			repeat (3) begin
				 @(posedge clk);
				 #(CLOCK_PERIOD/2);
				 assert (game_tick == 0 && speed == 1)
					  else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);
			end
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 1 && speed == 1)
				 else $fatal(1, "Expected tick=1 speed=1, got tick=%b speed=%d", game_tick, speed);
		end
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 0 && speed == 2)
			else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);

		// Reaching max speed
		reset = 0; enable = 1;
		repeat (2) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 2)
				 else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);
		end
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 1 && speed == 2)
			else $fatal(1, "Expected tick=1 speed=2, got tick=%b speed=%d", game_tick, speed);
		repeat (2) begin
			repeat (3) begin
				 @(posedge clk);
				 #(CLOCK_PERIOD/2);
				 assert (game_tick == 0 && speed == 2)
					  else $fatal(1, "Expected tick=0 speed=2, got tick=%b speed=%d", game_tick, speed);
			end
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 1 && speed == 2)
				 else $fatal(1, "Expected tick=1 speed=2, got tick=%b speed=%d", game_tick, speed);
		end
		repeat (4) begin
			repeat (3) begin
				 @(posedge clk);
				 #(CLOCK_PERIOD/2);
				 assert (game_tick == 0 && speed == 3)
					  else $fatal(1, "Expected tick=0 speed=3, got tick=%b speed=%d", game_tick, speed);
			end
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 1 && speed == 3)
				 else $fatal(1, "Expected tick=1 speed=3, got tick=%b speed=%d", game_tick, speed);
		end
		repeat (3) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 3)
				 else $fatal(1, "Expected tick=0 speed=3, got tick=%b speed=%d", game_tick, speed);
		end

		// Resetting during play
		reset = 1; enable = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 0 && speed == 1)
			else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);

		reset = 0; enable = 1;
		repeat (3) begin
			@(posedge clk);
			#(CLOCK_PERIOD/2);
			assert (game_tick == 0 && speed == 1)
				 else $fatal(1, "Expected tick=0 speed=1, got tick=%b speed=%d", game_tick, speed);
		end
		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (game_tick == 1 && speed == 1)
			else $fatal(1, "Expected tick=1 speed=1, got tick=%b speed=%d", game_tick, speed);

		$display("PASS: all six game_speed tests completed.");
		$stop;
	end
endmodule //game_speed_tb