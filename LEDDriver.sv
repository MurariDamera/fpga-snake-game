// A unified driver for the 16x16 LED display expansion boards.
// Supports both the 2-Color (Red/Green) and Expansion RGB boards.
// Read below for an overview of the parameters and ports.
//
// IMPORTANT ABSTRACTION NOTE: You should write your logic arrays using standard 
// Active-High logic (1 = ON, 0 = OFF). This driver automatically handles the 
// required Active-Low inversion (~) right before sending signals to the physical GPIO pins.
//
// PARAMETERS:
// ==============================================================================
// FREQDIV:   Sets the scanning speed (how often the display cycles through rows).
//            The CLK input divided by 2^(FREQDIV) is the interval at which the 
//            driver switches rows. 
// ColorMode: Sets the hardware target. 
//            0 = Red/Green board logic.
//            1 = Expansion RGB board logic.
//
// PORTS:
// ==============================================================================
// GPIO_1:      (Output) The 36-pin GPIO1 header, as on the DE1-SoC board.
// RedPixels:   (Input)  A 16x16 array of logic items corresponding to the red pixels.
// GrnPixels:   (Input)  A 16x16 array of logic items corresponding to the green pixels.
// BluPixels:   (Input)  A 16x16 array of logic items corresponding to the blue pixels. 
//              (Note: This port is safely ignored by the hardware if ColorMode is 0.)
// EnableCount: (Input)  Whether to continue moving through the rows.
// CLK:         (Input)  The system clock.
// RST:         (Input)  Resets the display driver. Required during startup before use.
// ==============================================================================
// Dev Note:  This device works optimally with a system clock speed 97.7 kHz. For EE 271 
//            assignments, in the DE1_SoC.sv file, assign "SYSTEM_CLOCK" to clk[8]
//            if using the provided clock_divider module.

module LEDDriver #(
    parameter FREQDIV = 0, 
    parameter ColorMode = 0 // 0 = Red/Green, 1 = RGB
) (
    output logic [35:0] GPIO_1,
    input  logic [15:0][15:0] RedPixels,
    input  logic [15:0][15:0] GrnPixels,
    input  logic [15:0][15:0] BluPixels,
    input  logic EnableCount, 
    input  logic CLK, 
    input  logic RST
);
  
    logic [(FREQDIV + 7):0] Counter;
    logic [3:0] RowSelect;
    logic [3:0] ColSelect;
    assign RowSelect = Counter[(FREQDIV + 7):(FREQDIV + 4)];
    assign ColSelect = Counter[(FREQDIV + 3):FREQDIV];
    assign GPIO_1[35:32] = RowSelect;
    assign GPIO_1[31:28] = ColSelect;

    always_ff @(posedge CLK) begin
        if (RST) Counter <= 'b0;
        else if (EnableCount) Counter <= Counter + 1'b1;
    end
 
    generate
        if (ColorMode == 1) begin : gen_rgb_mode
        // RGB LOGIC     
        assign GPIO_1[27:25] = ~{ RedPixels[RowSelect][ColSelect],     
                                  GrnPixels[RowSelect][ColSelect], 
                                  BluPixels[RowSelect][ColSelect] }; 
        assign GPIO_1[24:0]  = '0;              
        end 

        else begin : gen_rg_mode
        // Red/Green LOGIC
        assign GPIO_1[27:26] = ~{ RedPixels[RowSelect][ColSelect], 
                                  GrnPixels[RowSelect][ColSelect] };
        assign GPIO_1[25]    = '1;
        assign GPIO_1[24:0]  = '0; 
        end
    endgenerate
 
endmodule