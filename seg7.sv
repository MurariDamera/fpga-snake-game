module seg7 (bcd, leds);
	input logic [3:0] bcd;
	output logic [6:0] leds;
always_comb begin
	case (bcd)
	// Light: 6543210
	4'b0000: leds = 7'b0111111; // 0
	4'b0001: leds = 7'b0000110; // 1
	4'b0010: leds = 7'b1011011; // 2
	4'b0011: leds = 7'b1001111; // 3
	4'b0100: leds = 7'b1100110; // 4
	4'b0101: leds = 7'b1101101; // 5
	4'b0110: leds = 7'b1111101; // 6
	4'b0111: leds = 7'b0000111; // 7
	4'b1000: leds = 7'b1111111; // 8
	4'b1001: leds = 7'b1101111; // 9
	default: leds = 7'b0000000;
	endcase
end
endmodule

module seg7_testbench();
	logic clk;
	logic [3:0] bcd;
	logic [6:0] leds;
	
	seg7 dut (bcd, leds);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		bcd <= 4'b0000;	repeat(1) @(posedge clk);	// 0: 0111111
		bcd <= 4'b0001;	repeat(1) @(posedge clk);	// 1: 0000110
		bcd <= 4'b0010;	repeat(1) @(posedge clk);	// 2: 1011011
		bcd <= 4'b0011;	repeat(1) @(posedge clk);	// 3: 1001111
		bcd <= 4'b0100;	repeat(1) @(posedge clk);	// 4: 1100110
		bcd <= 4'b0101;	repeat(1) @(posedge clk);	// 5: 1101101
		bcd <= 4'b0110;	repeat(1) @(posedge clk);	// 6: 1111101
		bcd <= 4'b0111;	repeat(1) @(posedge clk);	// 7: 0000111
		bcd <= 4'b1000;	repeat(1) @(posedge clk);	// 8: 1111111
		bcd <= 4'b1001;	repeat(1) @(posedge clk);	// 9: 1101111
		bcd <= 4'b1010;	repeat(1) @(posedge clk);	// 10: don't care (X)
		bcd <= 4'b1111;	repeat(1) @(posedge clk);	// 15: don't care (X)
		$stop;
	end
endmodule