// Board test: KEY1 = red, KEY2 = green, KEY3 = blue, KEY0 = reset
module DE1_SoC_RGB (HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, SW, LEDR, GPIO_1, CLOCK_50);
	output logic [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
	output logic [9:0]  LEDR;
	input  logic [3:0]  KEY;
	input  logic [9:0]  SW;
	output logic [35:0] GPIO_1;
	input  logic        CLOCK_50;


	assign LEDR = '0;

	// System clock: ~97.7 kHz
	logic [31:0] clk;
	logic SYSTEM_CLOCK;
	clock_divider_RGB divider (.clock(CLOCK_50), .divided_clocks(clk));
	
	logic blink;
	assign blink = clk[23];      //game over flash every 8 million cycles for flashing at 3mHz

	`ifdef ALTERA_RESERVED_QIS
	assign SYSTEM_CLOCK = clk[8];      // board: ~97.7 kHz
`else
	assign SYSTEM_CLOCK = CLOCK_50;    // simulation: fast clock
`endif


	// Reset: sw9
	logic reset;
	synchronizer syncReset (.clk(SYSTEM_CLOCK), .in(SW[9]), .out(reset));


	// KEY1 = red, KEY2 = green, KEY3 = blue (KEYs are active-low)
	logic [15:0][15:0] RedPixels, GrnPixels, BluPixels;

	// LED board driver (RGB mode)
	LEDDriver #(.FREQDIV(0), .ColorMode(1)) Driver (
		.CLK(SYSTEM_CLOCK),
		.RST(1'b0),
		.EnableCount(1'b1),
		.RedPixels(RedPixels),
		.GrnPixels(GrnPixels),
		.BluPixels(BluPixels),
		.GPIO_1(GPIO_1)
	);

	
logic syncLeft, syncUp, syncDown, syncRight;
logic leftPress, upPress, downPress, rightPress;
logic [1:0] dir;
logic tick, playTick, hit, gameOver, wallHit, crash;
logic [3:0] row, col;
	
synchronizer syncL (.clk(SYSTEM_CLOCK), .in(~KEY[3]), .out(syncLeft));
synchronizer syncU (.clk(SYSTEM_CLOCK), .in(~KEY[2]), .out(syncUp));
synchronizer syncD (.clk(SYSTEM_CLOCK), .in(~KEY[1]), .out(syncDown));
synchronizer syncR (.clk(SYSTEM_CLOCK), .in(~KEY[0]), .out(syncRight));

userInput inL (.clk(SYSTEM_CLOCK), .reset(reset), .in(syncLeft),  .out(leftPress));
userInput inU (.clk(SYSTEM_CLOCK), .reset(reset), .in(syncUp),    .out(upPress));
userInput inD (.clk(SYSTEM_CLOCK), .reset(reset), .in(syncDown),  .out(downPress));
userInput inR (.clk(SYSTEM_CLOCK), .reset(reset), .in(syncRight), .out(rightPress));

direction path (.clk(SYSTEM_CLOCK), .reset(reset), .tick(playTick), .up(upPress), .down(downPress), .left(leftPress), .right(rightPress), .dir(dir));

gameplay state (.clk(SYSTEM_CLOCK), .reset(reset), .hit(crash), .gameOver(gameOver));
gameTick timer (.clk(SYSTEM_CLOCK), .reset(reset), .speed(SW[1:0]), .tick(tick));

snake head (.clk(SYSTEM_CLOCK), .reset(reset), .tick(playTick), .dir(dir), .row(row), .col(col));


assign wallHit = ((dir == 2'b00) & (row == 4'b0000)) |
                 ((dir == 2'b01) & (row == 4'b1111)) |
                 ((dir == 2'b10) & (col == 4'b0000)) |
                 ((dir == 2'b11) & (col == 4'b1111));

assign crash = hit | (SW[3] & wallHit & tick & ~SW[2]);

assign playTick = tick & ~gameOver & ~SW[2] & ~(SW[3] & wallHit);


// ALL 256 lightcells are declared with row and column address through using the generate statements. 
//two nested loops are used to traverse, and each cell is hooked with clk reset playtick head length and
// lit so that the the snake can move per ticks and head length and lit help identify if the snake is hit


logic [8:0] length;              // snake length (driven by score in Section 7)
logic [15:0][15:0] litGrid;      // litGrid[r][c] = 1 if square (r,c) is body

genvar r, c;
generate
	for (r = 0; r < 16; r++) begin : rows
		for (c = 0; c < 16; c++) begin : cols
			lightCell square (
				.clk(SYSTEM_CLOCK),
				.reset(reset),
				.tick(playTick),
				.headHere((row == r) & (col == c)),
				.length(length),
				.lit(litGrid[r][c])
			);
		end
	end
endgenerate

assign hit = litGrid[row][col];  // head landed on a body square


logic [9:0] lfsrOut;
logic [3:0] randRow, randCol, appleRow, appleCol;
logic cellFree, ate;

LSFR random (.clk(SYSTEM_CLOCK), .reset(reset), .out(lfsrOut));

assign randRow = lfsrOut[3:0];
assign randCol = lfsrOut[7:4];

assign cellFree = ~litGrid[randRow][randCol] & ~((randRow == row) & (randCol == col));

apple food (.clk(SYSTEM_CLOCK), .reset(reset), .row(row), .col(col),
            .randRow(randRow), .randCol(randCol), .cellFree(cellFree),
            .appleRow(appleRow), .appleCol(appleCol), .ate(ate));

logic [3:0] ones, tens, hundreds;
logic [3:0] hiOnes, hiTens, hiHundreds;
logic [6:0] onesLeds, tensLeds, hundredsLeds;
logic [6:0] hiOnesLeds, hiTensLeds, hiHundredsLeds;

score points (.clk(SYSTEM_CLOCK), .reset(reset), .ate(ate), .ones(ones), .tens(tens), .hundreds(hundreds), .length(length));

logic clearHigh;
synchronizer syncClear (.clk(SYSTEM_CLOCK), .in(SW[8]), .out(clearHigh));
highScore best (.clk(SYSTEM_CLOCK), .clear(clearHigh), .ones(ones), .tens(tens), .hundreds(hundreds), .hiOnes(hiOnes), .hiTens(hiTens), .hiHundreds(hiHundreds));

seg7 d0 (.bcd(ones),       .leds(onesLeds));
seg7 d1 (.bcd(tens),       .leds(tensLeds));
seg7 d2 (.bcd(hundreds),   .leds(hundredsLeds));
seg7 d3 (.bcd(hiOnes),     .leds(hiOnesLeds));
seg7 d4 (.bcd(hiTens),     .leds(hiTensLeds));
seg7 d5 (.bcd(hiHundreds), .leds(hiHundredsLeds));

assign HEX0 = ~onesLeds;
assign HEX1 = ~tensLeds;
assign HEX2 = ~hundredsLeds;
assign HEX3 = ~hiOnesLeds;
assign HEX4 = ~hiTensLeds;
assign HEX5 = ~hiHundredsLeds;

always_comb begin
	RedPixels = '0;
	GrnPixels = '0;
	BluPixels = '0;

	if (~gameOver) begin
		GrnPixels = litGrid;                    // body: green
		RedPixels[appleRow][appleCol] = 1'b1;   // apple: red
		RedPixels[row][col] = 1'b1;             // head: red + green = yellow
		GrnPixels[row][col] = 1'b1;
	end
	else if(blink) begin
		RedPixels = litGrid;                    // game over: body turns red
		RedPixels[row][col] = 1'b1;             // head red too
	end
end

				
				
endmodule



module DE1_SoC_RGB_testbench();	
	 logic  [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5; 		
	 logic  [9:0]  LEDR; 		
	 logic  [3:0]  KEY;
	 logic  [9:0]  SW; 
	 logic  [35:0] GPIO_1;
	 logic         CLOCK_50; 	
	
	DE1_SoC_RGB dut (HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, KEY, SW, LEDR, GPIO_1, CLOCK_50);	
		
	// Set up a simulated clock.	
	parameter CLOCK_PERIOD=100;	
	initial begin	
		CLOCK_50 <= 0;	
		forever #(CLOCK_PERIOD/2) CLOCK_50 <= ~CLOCK_50;	// Forever toggle the clock
	end	
		
	// Test the design.
	initial begin	
		KEY <= 4'b1111; SW <= 10'b0000000001;  repeat(2)      @(posedge CLOCK_50);  // Nothing pressed
		SW[9] <= 1;                            repeat(4)      @(posedge CLOCK_50);  // Reset the game
		SW[9] <= 0;                            repeat(10)     @(posedge CLOCK_50);  // Snake at (7,0), apple at (0,0)
		                                       repeat(65536)  @(posedge CLOCK_50);  // Snake moves right twice
		KEY[3] <= 0;                           repeat(4)      @(posedge CLOCK_50);  // Press LEFT
		KEY[3] <= 1;                           repeat(4)      @(posedge CLOCK_50);  // Ignored: can't reverse
		                                       repeat(32768)  @(posedge CLOCK_50);  // Snake keeps going right
		KEY[2] <= 0;                           repeat(4)      @(posedge CLOCK_50);  // Press UP
		KEY[2] <= 1;                           repeat(4)      @(posedge CLOCK_50);
		                                       repeat(229376) @(posedge CLOCK_50);  // Snake moves up to the top row
		KEY[3] <= 0;                           repeat(4)      @(posedge CLOCK_50);  // Press LEFT
		KEY[3] <= 1;                           repeat(4)      @(posedge CLOCK_50);
		                                       repeat(98304)  @(posedge CLOCK_50);  // Snake eats the apple: score 1, grows
		                                       repeat(32768)  @(posedge CLOCK_50);  // Snake wraps to the right edge
		KEY[1] <= 0;                           repeat(4)      @(posedge CLOCK_50);  // Press DOWN
		KEY[1] <= 1;                           repeat(4)      @(posedge CLOCK_50);
		                                       repeat(98304)  @(posedge CLOCK_50);  // Snake moves down
		SW[9] <= 1;                            repeat(4)      @(posedge CLOCK_50);  // Reset: score 0, high score stays 1
		SW[9] <= 0;                            repeat(65536)  @(posedge CLOCK_50);  // New game: snake moves right again
		$stop; // End the simulation.	
	end	
endmodule