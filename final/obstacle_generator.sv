/* This module generates a random obstacle from 8 options using an LFSR. There are different 62
	types of cacti which spawn on the ground and pterodactyls are flying in the sky. Using a linear
	right shift register, or LFSR, a random number is sampled on every reset or moved signal. When 
	the random number changes, new obstacle data and a new obstacle_y coordinate is outputted. 
	Inputs are clk, reset, the moved signal, and the 5 bit rom address. */
module obstacle_generator #(parameter GROUND_Y = 9'd300) (clk, reset, moved, random_seed, rom_addr,
	rom_data, obs_y);

	input logic clk, reset, moved;
	input logic [2:0] random_seed;
	input logic [4:0] rom_addr;
	output logic [31:0] rom_data;
	output logic [8:0] obs_y;
	
	logic [31:0] cactus1_data, cactus2_data, cactus3_data, cactus4_data, cactus5_data, cactus6_data,
		ptero_data;
	
	// ROMs for every obstacle
	cactus1_rom sprite_cactus1 (.address(rom_addr), .clock(clk), .q(cactus1_data));
	cactus2_rom sprite_cactus2 (.address(rom_addr), .clock(clk), .q(cactus2_data));
	cactus3_rom sprite_cactus3 (.address(rom_addr), .clock(clk), .q(cactus3_data));
	cactus4_rom sprite_cactus4 (.address(rom_addr), .clock(clk), .q(cactus4_data));
	cactus5_rom sprite_cactus5 (.address(rom_addr), .clock(clk), .q(cactus5_data));
	cactus6_rom sprite_cactus6 (.address(rom_addr), .clock(clk), .q(cactus6_data));
	ptero_rom 	sprite_ptero 	(.address(rom_addr), .clock(clk), .q(ptero_data));
	
	// generate random number from 0 to 7
	logic [2:0] lfsr_o, random;
	lfsr random_num_0_to_7 (.clk, .reset, .seed(random_seed), .lfsr_o);
	
	always_ff @(posedge clk) begin
		if (reset)
			random <= 3'd0;
		else if (moved)
			random <= lfsr_o;
		else
			random <= random;
	end // always_ff
	
	always_comb begin
		case (random)
			3'd0: begin // small cactus
				rom_data = cactus1_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd1: begin
				rom_data = cactus2_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd2: begin
				rom_data = cactus3_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd3: begin
				rom_data = cactus4_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd4: begin
				rom_data = cactus5_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd5: begin
				rom_data = cactus6_data;
				obs_y = 9'(GROUND_Y - 1);
			end
			3'd6: begin // high ptero
				rom_data = ptero_data;
				obs_y = 9'(GROUND_Y - 40);
			end
			3'd7: begin // high ptero  2x probability
				rom_data = ptero_data;
				obs_y = 9'(GROUND_Y - 40);
			end
			
		endcase //case
		
	end // always_comb
	
endmodule // obstacle_generator
