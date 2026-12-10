module snake(clk, reset, tick, dir, row, col);
	input  logic       clk, reset, tick;
	input  logic [1:0] dir;     // 00 = UP, 01 = DOWN, 10 = LEFT, 11 = RIGHT
	output logic [3:0] row;     // 0 = top,  15 = bottom
	output logic [3:0] col;     // 0 = left, 15 = right

	always_ff @(posedge clk) begin
		if (reset) begin
			row <= 4'b0111;               // start at row 7
			col <= 4'b0000;               // start at col 0
		end
		else if (tick) begin              // move only on a game tick
			case (dir)
				2'b00: row <= row - 4'b0001;   // UP
				2'b01: row <= row + 4'b0001;   // DOWN
				2'b10: col <= col - 4'b0001;   // LEFT
				2'b11: col <= col + 4'b0001;   // RIGHT
			endcase
		end
	end
endmodule

module snake_testbench();
 logic clk, reset, tick;
 logic [1:0] dir;
 logic [3:0] row;    
 logic [3:0] col; 
  snake dut (clk, reset, tick, dir, row, col);
  
  
  parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end	
		
	// Set up the inputs to the design.  Each line is a clock cycle.	
	initial begin
		reset <= 1; tick <= 0; dir <= 2'b11;	repeat(2) @(posedge clk);	// Reset: (row 7, col 0)
		reset <= 0;										repeat(2) @(posedge clk);	// No tick: stays (7,0)
		tick <= 1;										repeat(1) @(posedge clk);	// RIGHT 1: (7,1)
		tick <= 0;										repeat(2) @(posedge clk);	// No tick: holds (7,1)
		tick <= 1;										repeat(3) @(posedge clk);	// RIGHT 3: (7,4)
		tick <= 0; dir <= 2'b10;					repeat(2) @(posedge clk);	// Change dir, no tick: holds (7,4)
		tick <= 1;										repeat(5) @(posedge clk);	// LEFT 5: col 3,2,1,0, wraps to 15: (7,15)
		tick <= 0; dir <= 2'b11;					repeat(1) @(posedge clk);
		tick <= 1;										repeat(1) @(posedge clk);	// RIGHT 1: col 15 wraps to 0: (7,0)
		tick <= 0; dir <= 2'b00;					repeat(1) @(posedge clk);
		tick <= 1;										repeat(8) @(posedge clk);	// UP 8: row 6..0, wraps to 15: (15,0)
		tick <= 0; dir <= 2'b01;					repeat(1) @(posedge clk);
		tick <= 1;										repeat(1) @(posedge clk);	// DOWN 1: row 15 wraps to 0: (0,0)
		tick <= 1;										repeat(3) @(posedge clk);	// DOWN 3: (3,0)
		tick <= 0; reset <= 1;						repeat(1) @(posedge clk);	// Reset mid-game: back to (7,0)
		reset <= 0;										repeat(2) @(posedge clk);
		$stop; // End the simulation.	
	end	
endmodule