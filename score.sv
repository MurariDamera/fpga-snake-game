module score (clk, reset, ate, ones, tens, hundreds, length);
	input  logic       clk, reset, ate;
	output logic [3:0] ones, tens, hundreds;
	output logic [8:0] length;

	always_ff @(posedge clk) begin
		if (reset) begin
			ones     <= 4'b0000;
			tens     <= 4'b0000;
			hundreds <= 4'b0000;
			length   <= 9'b000000011;
		end
		else if (ate) begin
			length <= length + 9'b000000001;

			if (ones != 4'b1001) begin
				ones <= ones + 4'b0001;
			end
			else if (tens != 4'b1001) begin
				ones <= 4'b0000;
				tens <= tens + 4'b0001;
			end
			else begin
				ones     <= 4'b0000;
				tens     <= 4'b0000;
				hundreds <= hundreds + 4'b0001;
			end
		end
	end
endmodule

module score_testbench();
	logic clk, reset, ate;
	logic [3:0] ones, tens, hundreds;
	logic [8:0] length;
	
	score dut (clk, reset, ate, ones, tens, hundreds, length);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		reset <= 1; ate <= 0;	repeat(2)  @(posedge clk);	// Reset: 000, length 3
		reset <= 0;				repeat(2)  @(posedge clk);	// No ate: holds 000
		ate <= 1;				repeat(8)  @(posedge clk);	// Count up to 008
		ate <= 0;				repeat(2)  @(posedge clk);	// No ate: holds 008
		ate <= 1;				repeat(1)  @(posedge clk);	// 8 -> 9
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 9 -> 10 (carry into tens)
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 10 -> 11
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 11 -> 12
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(7)  @(posedge clk);	// Count up to 019
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 19 -> 20 (carry into tens)
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(79) @(posedge clk);	// Count up to 099
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 99 -> 100 (carry into hundreds)
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 100 -> 101
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(8)  @(posedge clk);	// Count up to 109
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 109 -> 110 (carry into tens)
		ate <= 0;				repeat(1)  @(posedge clk);
		ate <= 1;				repeat(1)  @(posedge clk);	// 110 -> 111
		ate <= 0;				repeat(2)  @(posedge clk);	// No ate: holds 111
		reset <= 1;				repeat(1)  @(posedge clk);	// Reset mid-game: 000, length 3
		reset <= 0;				repeat(2)  @(posedge clk);
		$stop;
	end
endmodule
