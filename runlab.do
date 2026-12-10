# Create work library
vlib work

# Compile Verilog
#     All Verilog files that are part of this design should have
#     their own "vlog" line below."
vlog "./DE1_SoC_RGB.sv"
vlog "./synchronizer.sv"
vlog "./userInput.sv"
vlog "./LSFR.sv"
vlog "./LEDDriver.sv"
vlog "./gameTick.sv"
vlog "./clock_divider_RGB.sv"
vlog "./direction.sv"
vlog "./snake.sv"
vlog "./apple.sv"
vlog "./lightCell.sv"
vlog "./score.sv"
vlog "./seg7.sv"
vlog "./highScore.sv"
vlog "./gameplay.sv"
#     Or to avoid listing every Verilog file here, grab all of them
#     at once with a wildcard, like this.
# vlog "./*.sv"

# Call vsim to invoke simulator
#     Make sure the last item on the line is the name of the
#     testbench module you want to execute.
vsim -voptargs="+acc" -t 1ps -lib work DE1_SoC_RGB_testbench

# Source the wave do file
#     This should be the file that sets up the signal window for
#     the module you are testing.
do DE1_SoC_RGB_wave.do

# Set the window types
view wave
view structure
view signals

# Run the simulation
run -all

# End
