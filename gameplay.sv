module gameplay (clk, reset, hit, gameOver);
	input logic clk, reset, hit;
	output logic gameOver;

enum logic {PLAY, OVER} ps, ns;
always_comb begin
	case (ps)
	PLAY: begin
	if (hit) ns = OVER;
	else ns = PLAY;
	end
	OVER:begin
	ns = OVER;
	end
	endcase
end

always_ff @(posedge clk) begin
	if (reset)
		ps <= PLAY;
	else
		ps <= ns;
	end
	
 assign gameOver = (ps == OVER);

 endmodule
 
 module gameplay_testbench();
	logic clk, reset, hit, gameOver;
	
	gameplay dut (clk, reset, hit, gameOver);
	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;
	end	
		
	initial begin
		reset <= 1; hit <= 0;	repeat(2) @(posedge clk);	// Reset: PLAY, gameOver 0
		reset <= 0;				repeat(4) @(posedge clk);	// Normal play, no hit: stays PLAY
		hit <= 1;				repeat(1) @(posedge clk);	// Snake hits itself: OVER, gameOver 1
		hit <= 0;				repeat(4) @(posedge clk);	// Hit goes away: stays OVER
		hit <= 1;				repeat(2) @(posedge clk);	// Hit again while OVER: stays OVER
		hit <= 0;				repeat(1) @(posedge clk);
		reset <= 1;				repeat(1) @(posedge clk);	// Reset (SW9): back to PLAY, gameOver 0
		reset <= 0;				repeat(4) @(posedge clk);	// Normal play again: stays PLAY
		$stop;
	end
endmodule