module game_fsm_tb();
	logic clk, reset, user, game_over;
	logic [1:0] state;
	
	game_fsm dut (
		.clk(clk),
		.reset(reset),
		.game_over(game_over),
		.state(state),
		.user(user)
	);
	
	parameter CLOCK_PERIOD = 10;
	initial begin
		clk = 0;
		forever #(CLOCK_PERIOD/2) clk = ~clk;
	end
	
	initial begin
		reset = 1;
		user = 0;
		game_over = 0;
		repeat(2) @(posedge clk);
		
		reset = 0;
		repeat(2) @(posedge clk);
		
		// home to play
		user = 1;
		@(posedge clk);
		user = 0;
		@(posedge clk);
		repeat(3) @(posedge clk);
		
		// play to done
		game_over = 1;
		@(posedge clk);
		@(posedge clk);
		repeat(3) @(posedge clk);
		
		// done to play
		user = 1;
		@(posedge clk);
		user = 0;
		@(posedge clk);
		repeat(3) @(posedge clk);
		
		// should go to home
		repeat(2) @(posedge clk);
		reset = 1;
		@(posedge clk);
		reset = 0;
		@(posedge clk);
		
		repeat(2) @(posedge clk);
		
		$stop;
	end
	
endmodule