module lightCell (clk, reset, tick, headHere, length, lit);
	input  logic       clk, reset, tick, headHere;
	input  logic [8:0] length;
	output logic       lit;

	logic [8:0] timer;

	always_ff @(posedge clk) begin
		if (reset)
			timer <= 9'b000000000;
		else if (tick) begin
			if (headHere)
				timer <= length[8:0] - 9'b000000001; 
			else if (timer >= length)
				timer <= 9'b000000000;
			else if (timer != 9'b000000000)
				timer <= timer - 9'b000000001;
				
		end
	end

	assign lit = (timer != 9'b00000000) & (timer < length);
endmodule

module lightCell_testbench();
	logic clk, reset, tick, headHere;
	logic [8:0] length;
	logic lit;
	
	lightCell dut (clk, reset, tick, headHere, length, lit);
	 
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		reset <= 1; tick <= 0; headHere <= 0; length <= 9'b000000011;	repeat(2) @(posedge clk);
		reset <= 0;																			repeat(2) @(posedge clk);
		headHere <= 1;																		repeat(2) @(posedge clk);
		tick <= 1;																			repeat(1) @(posedge clk);
		tick <= 0; headHere <= 0;														repeat(3) @(posedge clk);
		tick <= 1;																			repeat(1) @(posedge clk);
		tick <= 0;																			repeat(1) @(posedge clk);
		tick <= 1;																			repeat(1) @(posedge clk);
		tick <= 0;																			repeat(1) @(posedge clk);
		tick <= 1;																			repeat(3) @(posedge clk);
		tick <= 0; length <= 9'b000000110;											repeat(1) @(posedge clk);
		tick <= 1; headHere <= 1;														repeat(1) @(posedge clk);
		headHere <= 0;																		repeat(2) @(posedge clk);
		headHere <= 1;																		repeat(1) @(posedge clk);
		headHere <= 0;																		repeat(5) @(posedge clk);
		tick <= 0; length <= 9'b100000000;											repeat(1) @(posedge clk);
		tick <= 1; headHere <= 1;														repeat(1) @(posedge clk);
		headHere <= 0;																		repeat(1) @(posedge clk);
		tick <= 0; reset <= 1;															repeat(1) @(posedge clk);
		reset <= 0;																			repeat(2) @(posedge clk);
		$stop;
	
	end
endmodule