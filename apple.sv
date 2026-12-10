module apple (clk, reset, row, col, randRow, randCol, cellFree, appleRow, appleCol, ate);
	input logic clk, reset, cellFree;
	input  logic [3:0] row, col;     
	input  logic [3:0] randRow, randCol;     
	output logic [3:0] appleRow, appleCol;   
	output logic       ate;                  

	
	enum logic {DEPLOYED, SEARCH} ps,ns;
	
	always_comb begin	
		case(ps)
			DEPLOYED: begin
				if ((row)==(appleRow) && (col)==(appleCol)) begin
					ns = SEARCH;
					ate = 1'b1;
				end
				else begin
					ns = DEPLOYED;
					ate = 1'b0;
				end
			end
			SEARCH: begin
				if (cellFree) ns = DEPLOYED;
				else 			  ns = SEARCH;	
				
				ate = 1'b0;
			end
			
			endcase
			
			end
			
always_ff @(posedge clk) begin
		if (reset)
			ps <= SEARCH;                    
		else begin
			ps <= ns;
			if ((ps == SEARCH) & cellFree) begin
				appleRow <= randRow;         
				appleCol <= randCol;
			end
		end
	end
endmodule

module apple_testbench();
	logic clk, reset, cellFree, ate;
	logic [3:0] row, col, randRow, randCol, appleRow, appleCol;
	
	apple dut (clk, reset, row, col, randRow, randCol, cellFree, appleRow, appleCol, ate);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		reset <= 1; cellFree <= 0; row <= 4'b0111; col <= 4'b0000; randRow <= 4'b0101; randCol <= 4'b1001;	repeat(2) @(posedge clk);	// Reset: SEARCH
		reset <= 0;																														repeat(3) @(posedge clk);	// Candidate occupied: stays SEARCH
		cellFree <= 1;																													repeat(1) @(posedge clk);	// Free square: apple placed at (5,9), DEPLOYED
		cellFree <= 0; randRow <= 4'b0010; randCol <= 4'b0011;															repeat(2) @(posedge clk);	// New random value: apple stays at (5,9)
		cellFree <= 1;																													repeat(2) @(posedge clk);	// Free while DEPLOYED: apple still stays
		cellFree <= 0; col <= 4'b0001;																							repeat(2) @(posedge clk);	// Head not on apple: ate stays 0
		row <= 4'b0101; col <= 4'b1001;																							repeat(4) @(posedge clk);	// Head on apple: ate pulses once, SEARCH
		cellFree <= 0;																													repeat(2) @(posedge clk);	// Candidate occupied: stays SEARCH
		cellFree <= 1;																													repeat(1) @(posedge clk);	// Free square: apple moves to (2,3)
		cellFree <= 0;																													repeat(2) @(posedge clk);	// Apple stays at (2,3)
		row <= 4'b0010; col <= 4'b0011;																							repeat(3) @(posedge clk);	// Head on new apple: ate pulses once, SEARCH
		randRow <= 4'b1100; randCol <= 4'b1110; cellFree <= 1;															repeat(1) @(posedge clk);	// Free square: apple moves to (12,14)
		cellFree <= 0;																													repeat(2) @(posedge clk);	// Apple stays at (12,14)
		reset <= 1;																														repeat(1) @(posedge clk);	// Reset mid-game: SEARCH
		reset <= 0;																														repeat(3) @(posedge clk);	// Searching again after reset
		$stop;
	end
endmodule
