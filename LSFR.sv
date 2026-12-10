module LSFR (clk, reset, out);
	input  logic clk, reset;
	output logic [9:0] out;

	logic x, XNOR;

	xor g1 (x, out[9], out[6]);      // x = XOR of bits 9 and 6
	not g2 (XNOR, x);                // XNOR = NOT x

	always_ff @(posedge clk) begin
		if (reset)
			out <= 10'b0;
		else
			out <= {out[8:0], XNOR};   // shift left, XNOR into bit 0
	end
endmodule

module LSFR_testbench();
	logic clk, reset;
	logic [9:0] out;
	
	LSFR dut (clk, reset, out);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end	
		
	// Set up the inputs to the design.  Each line is a clock cycle.	
	initial begin
		reset <= 1;								 @(posedge clk);	
													 @(posedge clk);
		reset <= 0;								 @(posedge clk);	
								repeat(40)		 @(posedge clk);	
		reset <= 1;								 @(posedge clk);	
		reset <= 0;								 @(posedge clk);
								repeat(10)  	 @(posedge clk);	
		$stop; // End the simulation.	
	end	
endmodule