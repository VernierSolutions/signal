onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -expand -group {Config Signals} -label DATA_WIDTH -radix unsigned /tb_top/DATA_WIDTH
add wave -noupdate -expand -group {Config Signals} -label CLK_FREQ -radix unsigned /tb_top/CLK_FREQ
add wave -noupdate -expand -group {Config Signals} -label TARGET_FREQ -radix unsigned /tb_top/TARGET_FREQ
add wave -noupdate -expand -group {TB Top} -label CLK /tb_top/CLK
add wave -noupdate -expand -group {TB Top} -label RESET /tb_top/RESET
add wave -noupdate -expand -group {TB Top} -label LOAD /tb_top/LOAD
add wave -noupdate -expand -group {TB Top} -label ND /tb_top/ND
add wave -noupdate -expand -group {TB Top} -label S_CONFIG -radix binary /tb_top/S_CONFIG
add wave -noupdate -expand -group {TB Top} -label SEED -radix hexadecimal /tb_top/SEED
add wave -noupdate -expand -group {TB Top} -label DATA_OUT -radix hexadecimal /tb_top/DATA_OUT
add wave -noupdate -expand -group {TB Top} -label FINISH /tb_top/FINISH
add wave -noupdate -expand -group {TB Top} -label RESET_CNT /tb_top/RESET_CNT
add wave -noupdate -expand -group {TB Top} -label ND_Cnt -radix unsigned /tb_top/cnt
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {475000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {536910995 ps}
