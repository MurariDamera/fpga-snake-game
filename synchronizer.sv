module synchronizer(clk,in,out);
	input logic clk,in;
	output logic out;
	
	logic middle;  // middle wire between the two d flip flopa

always_ff @(posedge clk) begin
 middle <= in;
 out <= middle;
end
endmodule

module synchronizer_testbench();
logic  clk,in,out;
	
	synchronizer dut (clk,in,out);	
		
	// Set up a simulated clock.	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end	
		
	// Set up the inputs to the design.  Each line is a clock cycle.	
	initial begin
													 @(posedge clk); // Always reset FSMs at start	
		in <= 0;									 @(posedge clk);	
													 @(posedge clk);	
													 @(posedge clk);	
												    @(posedge clk);	
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
		in <= 1;	 							    @(posedge clk);	
													 @(posedge clk);	
													 @(posedge clk);	
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);
													 @(posedge clk);

end	
endmodule		
