module gameTick( clk,reset, speed, tick);
input logic clk,reset;
input logic [1:0] speed;
output logic tick;


logic [15:0] clkCount;

always_ff @(posedge clk)	begin
	if(reset)
		clkCount <= 15'b000000000000000;
	else
		clkCount <= clkCount + 15'b000000000000001;
	end
	
always_comb begin
	case (speed)
		2'b00:   tick = (clkCount[15:0] == 16'b1111111111111111);   // easy   snake moves 1 block every 2^16 clock cycles
		2'b01:   tick = (clkCount[14:0] == 15'b111111111111111);    // normal snake moves 1 block every 2^15 clock cycles
		2'b10:   tick = (clkCount[13:0] == 14'b11111111111111);     // hard   snake moves 1 block every 2^14 clock cycles
		2'b11:   tick = (clkCount[12:0] == 13'b1111111111111);      // insane snake moves 1 block every 2^13 clock cycles
	endcase
end
endmodule

module gameTick_testbench();
	logic clk, reset, tick;
	logic [1:0] speed;
	
	gameTick dut (.clk(clk), .reset(reset), .speed(speed), .tick(tick));
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		reset <= 1; speed <= 2'b11;  repeat(4)      @(posedge clk);  // Reset, insane speed
		reset <= 0;                  repeat(17000)  @(posedge clk);  // Insane: tick every 8192 cycles
		reset <= 1; speed <= 2'b10;  repeat(1)      @(posedge clk);  // Hard speed
		reset <= 0;                  repeat(33000)  @(posedge clk);  // Hard: tick every 16384 cycles
		reset <= 1; speed <= 2'b01;  repeat(1)      @(posedge clk);  // Normal speed
		reset <= 0;                  repeat(66000)  @(posedge clk);  // Normal: tick every 32768 cycles
		reset <= 1; speed <= 2'b00;  repeat(1)      @(posedge clk);  // Easy speed
		reset <= 0;                  repeat(132000) @(posedge clk);  // Easy: tick every 65536 cycles
		speed <= 2'b11;              repeat(17000)  @(posedge clk);  // Switch speed mid-game: ticks faster right away
		$stop;
	end
endmodule
