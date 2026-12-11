/* This module tests the obstacle module. We tested for the obstacle's initial position,
 * and that movement followed expected signals. We also tested resetting.
 */
module obstacle_tb();
	parameter CLOCK_PERIOD = 10;
	logic clk, reset, game_reset, enable, game_tick;
	logic [3:0] speed;
	logic [9:0] x;
	logic [8:0] y;
	logic [2:0] random_seed;
	logic signed [10:0] first_offset;
	logic obstacle_pixel_on, moved;

	// Device under test
	obstacle dut (.*);

	//Clock logic
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end

	initial begin
		// Testing initial position using a known pixel and set offset
		$display("Initial position and cactus pixels");
		random_seed = 3'd3; first_offset = -11'sd680; speed = 4'd4;
		x = 26; y = 283; enable = 0; game_tick = 0;
		reset = 1; game_reset = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 20 && dut.obs_y == 299 && moved == 0)
		else $fatal(1, "Expected initial anchor (20,299) and moved low");

		reset = 0; game_reset = 0; enable = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (obstacle_pixel_on == 1) else $fatal(1, "Expected lit cactus pixel at (26,283)");

		x = 25; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (obstacle_pixel_on == 0) else $fatal(1, "Expected transparent pixel at (25,283)");

		//Checking if the obstacle moves while disabled, between ticks, or does not move
		enable = 0; game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 20) else $fatal(1, "Obstacle moved while disabled");

		enable = 1; game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 20) else $fatal(1, "Obstacle moved without a tick");

		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 16 && moved == 0) else $fatal(1, "Expected one four-pixel step");

		game_tick = 0; x = 22; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (obstacle_pixel_on == 1) else $fatal(1, "Expected shifted pixel at (22,283)");

		x = 26; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (obstacle_pixel_on == 0) else $fatal(1, "Old cactus pixel is still lit");

		$display("Left boundary and moved pulse");
		repeat (11) begin
		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (moved == 0) else $fatal(1, "Early moved pulse at x=%d", dut.obs_x);
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (moved == 0) else $fatal(1, "Unexpected moved pulse between ticks");
		end
		assert (dut.obs_x == -11'sd28) else $fatal(1, "Expected x=-28 before exit");

		game_tick = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == -11'sd32 && moved == 1) else $fatal(1, "Expected moved at x=-32");

		$display("Sprite selection and respawn");
		// Checking whether sprite selection changes the obstacle sprite
		game_tick = 0; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (moved == 0 && dut.obs_x == -11'sd32) else $fatal(1, "Expected one-cycle moved pulse");
		assert (dut.gen_obs.random == 6 && dut.obs_y == 260) else $fatal(1, "Expected flying sprite");

		@(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 736 && moved == 0) else $fatal(1, "Expected respawn at x=736");

		// Resetting during play
		game_reset = 1; @(posedge clk);
		#(CLOCK_PERIOD/2);
		assert (dut.obs_x == 20 && moved == 0) else $fatal(1, "Restart did not restore initial x");
		assert (dut.gen_obs.random == 6 && dut.obs_y == 260) else $fatal(1, "Restart changed sprite");

		$display("Obstacle tests passed");
		$stop;
	end
endmodule //obstacle_tb