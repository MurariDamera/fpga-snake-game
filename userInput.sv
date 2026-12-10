module userInput(clk, reset, in, out);
	input logic clk,reset,in;
	output logic out;

	enum logic {A,B} ps,ns;
		always_comb begin
		case (ps)
			A: if (~in)	ns = A;
				else		ns = B;
			B: if (~in) ns = A; 
				else 		ns = B;
		endcase
		end

	assign out = (ps == A) && in; 
	
	always_ff @(posedge clk) begin
		if(reset)
			ps <= A;
		else
			ps <= ns;
	end
endmodule

module userInput_Testbench();
	logic clk,reset,in,out;
	
	userInput dut (clk,reset,in,out);
	
		parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end	
		
	// Set up the inputs to the design.  Each line is a clock cycle.	
	initial begin
													 @(posedge clk);
		reset <= 1;								 @(posedge clk); 	
		reset <= 0;	 in <= 0;				 @(posedge clk);	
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
						in <= 1;				    @(posedge clk);	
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
						in <= 0;					 @(posedge clk);	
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
		$stop; // End the simulation.	
	end	
endmodule	
