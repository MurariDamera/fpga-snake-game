module highScore (clk,clear,ones, tens, hundreds, hiOnes, hiTens, hiHundreds);
	input logic clk, clear;
	input logic [3:0] ones, tens, hundreds;
	output logic [3:0] hiOnes = 4'b0000, hiTens = 4'b0000, hiHundreds = 4'b0000;
	

	

always_ff @(posedge clk) begin
	if (clear) begin
			hiHundreds <= 4'b0000;
			hiTens     <= 4'b0000;
			hiOnes     <= 4'b0000;
		end
	if ({hundreds, tens, ones} > {hiHundreds, hiTens, hiOnes}) begin
		hiHundreds <= hundreds;
		hiTens     <= tens;
		hiOnes     <= ones;
	end
end

endmodule

module highScore_testbench();
	logic clk, clear;
	logic [3:0] ones, tens, hundreds;
	logic [3:0] hiOnes, hiTens, hiHundreds;
	
	highScore dut (clk, clear, ones, tens, hundreds, hiOnes, hiTens, hiHundreds);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		clear <=1; hundreds <= 4'b0000; tens <= 4'b0000; ones <= 4'b0000;	repeat(2) @(posedge clk);	// Start: score 000, high 000
		clear <= 0;                                                        @(posedge clk);
		hundreds <= 4'b0000; tens <= 4'b0000; ones <= 4'b0110;	repeat(2) @(posedge clk);	// Ones high: score 006 > 000, high becomes 006
		hundreds <= 4'b0000; tens <= 4'b0000; ones <= 4'b0100;	repeat(2) @(posedge clk);	// Ones not high: score 004 < 006, high stays 006
		hundreds <= 4'b0000; tens <= 4'b0010; ones <= 4'b0111;	repeat(2) @(posedge clk);	// Tens high: score 027 > 006, high becomes 027
		hundreds <= 4'b0000; tens <= 4'b0001; ones <= 4'b1001;	repeat(2) @(posedge clk);	// Tens not high: score 019 < 027, high stays 027
		hundreds <= 4'b0010; tens <= 4'b0111; ones <= 4'b0001;	repeat(2) @(posedge clk);	// Hundreds high: score 271 > 027, high becomes 271
		hundreds <= 4'b0001; tens <= 4'b1001; ones <= 4'b1001;	repeat(2) @(posedge clk);	// Hundreds not high: score 199 < 271, high stays 271
		hundreds <= 4'b0000; tens <= 4'b0000; ones <= 4'b0000;	repeat(2) @(posedge clk);	// New game (score 000): high stays 271
		$stop;
	end
endmodule