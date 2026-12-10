onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /DE1_SoC_RGB_testbench/dut/KEY
add wave -noupdate /DE1_SoC_RGB_testbench/dut/SW
add wave -noupdate /DE1_SoC_RGB_testbench/dut/reset
add wave -noupdate /DE1_SoC_RGB_testbench/dut/tick
add wave -noupdate /DE1_SoC_RGB_testbench/dut/playTick
add wave -noupdate /DE1_SoC_RGB_testbench/dut/appleRow
add wave -noupdate /DE1_SoC_RGB_testbench/dut/appleCol
add wave -noupdate /DE1_SoC_RGB_testbench/dut/ate
add wave -noupdate /DE1_SoC_RGB_testbench/dut/length
add wave -noupdate /DE1_SoC_RGB_testbench/dut/ones
add wave -noupdate /DE1_SoC_RGB_testbench/dut/hiOnes
add wave -noupdate /DE1_SoC_RGB_testbench/dut/hit
add wave -noupdate /DE1_SoC_RGB_testbench/dut/gameOver
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {49867 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {0 ps} {19148857 ps}
