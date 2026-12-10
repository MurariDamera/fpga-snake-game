module direction (clk, reset, tick, up, down, left, right, dir);
	input  logic clk, reset, tick, up, down, left, right;
	output logic [1:0] dir;
	
	logic [1:0] curDir, next1, next2;   
	logic v1, v2;                       
	logic press, ok1, ok2;
	logic [1:0] p;                      
	
	
enum logic [1:0] {UP, DOWN, LEFT, RIGHT} ps, ns;
 
	always_comb begin
		press = up | down | left | right;
		if      (up)   p = 2'b00;
		else if (down) p = 2'b01;
		else if (left) p = 2'b10;
		else           p = 2'b11;
	end
	
	assign ok1 = (p[1] != curDir[1]); //ok1 and ok2 are assigned only its not in the opposite direction
	assign ok2 = (p[1] != next1[1]);  // ex, snake going right cannot be told to go left
	
always_ff @(posedge clk) begin
	if (reset) begin 
		curDir = 2'b11; next1 = 2'b11; next2 = 2'b11; // at reset everything is to right
		v1 = 1'b0; v2 = 1'b0; 								//validity of slot 1 and 2 is 0 since nothing has been press yet 
end
	else if (tick) begin 
	if (v1) begin
		curDir <= next1; 
		next1 <= next2;
		v1 <= v2; 
		v2 <= 1'b0;
		end
	end
	else if (press)
		if(~v1) begin		// slot 1 is empty
			if (ok1) begin 
			next1 <= p; v1 <= 1'b1; // if its valid, then slot 1 becomes what is pressed, and v1 is occupied
				end  
			end
			else if (~v2) begin        // slot 2 empty	// its v1 is occupied then v2 also executes the same, valid means it takes the slot ok ok2 and v2 is occupied.
				if (ok2) begin 
				next2 <= p; v2 <= 1'b1; 
				end
			end
			end
			
	
	always_comb begin
		if (v1) dir = next1;    // checks if thre is a turn waiting with validity, and sends it
		else    dir = curDir;	// if not current press is sent
	end
endmodule
	


module direction_testbench();
 logic clk, reset,tick, up, down, left, right;
 logic [1:0] dir;
  direction dut (clk, tick, reset, up, down, left, right, dir);
  
  
  parameter CLOCK_PERIOD=100;	
	initial begin	
		clk <= 0;	
		forever #(CLOCK_PERIOD/2) clk <= ~clk;	// Forever toggle the clock
	end	
		
	// Set up the inputs to the design.  Each line is a clock cycle.	
	initial begin
		reset <= 1; tick <= 0; up <= 0; down <= 0; left <= 0; right <= 0;		repeat(2) @(posedge clk);	// Reset: RIGHT, queue empty
		reset <= 0;															repeat(2) @(posedge clk);	// Nothing pressed: stays RIGHT
		left <= 1;															repeat(1) @(posedge clk);	// RIGHT + left: ignored
		left <= 0;															repeat(2) @(posedge clk);
		up <= 1;																repeat(1) @(posedge clk);	// RIGHT + up: UP queued, dir = UP
		up <= 0;																repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves UP
		tick <= 0;															repeat(2) @(posedge clk);
		down <= 1;															repeat(1) @(posedge clk);	// UP + down: ignored
		down <= 0;															repeat(2) @(posedge clk);
		left <= 1;															repeat(1) @(posedge clk);	// UP + left: LEFT queued
		left <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves LEFT
		tick <= 0;															repeat(2) @(posedge clk);
		right <= 1;															repeat(1) @(posedge clk);	// LEFT + right: ignored
		right <= 0;															repeat(2) @(posedge clk);
		down <= 1;															repeat(1) @(posedge clk);	// LEFT + down: DOWN queued
		down <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves DOWN
		tick <= 0;															repeat(2) @(posedge clk);
		up <= 1;																repeat(1) @(posedge clk);	// DOWN + up: ignored
		up <= 0;																repeat(2) @(posedge clk);
		right <= 1;															repeat(1) @(posedge clk);	// DOWN + right: RIGHT queued
		right <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves RIGHT
		tick <= 0;															repeat(2) @(posedge clk);
		up <= 1;																repeat(1) @(posedge clk);	// RIGHT + up: UP into slot 1
		up <= 0;																repeat(2) @(posedge clk);
		left <= 1;															repeat(1) @(posedge clk);	// Quick left: LEFT into slot 2 (old death case)
		left <= 0;															repeat(2) @(posedge clk);
		down <= 1;															repeat(1) @(posedge clk);	// Queue full: ignored
		down <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves UP, not LEFT
		tick <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: moves LEFT, clean U-turn
		tick <= 0;															repeat(2) @(posedge clk);
		tick <= 1;															repeat(1) @(posedge clk);	// Tick: queue empty, stays LEFT
		tick <= 0;															repeat(2) @(posedge clk);
		down <= 1;															repeat(1) @(posedge clk);	// LEFT + down: DOWN into slot 1
		down <= 0;															repeat(2) @(posedge clk);
		right <= 1;															repeat(1) @(posedge clk);	// Quick right: RIGHT into slot 2
		right <= 0;															repeat(2) @(posedge clk);
		reset <= 1;															repeat(1) @(posedge clk);	// Reset with full queue: RIGHT, queue cleared
		reset <= 0;															repeat(2) @(posedge clk);
		$stop; // End the simulation

end
endmodule		

	