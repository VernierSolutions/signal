add wave    -expand    -group {Config Signals}    -label DATA_WIDTH     -radix unsigned       /tb_top/DATA_WIDTH
add wave    -expand    -group {Config Signals}    -label CLK_FREQ       -radix unsigned       /tb_top/CLK_FREQ
add wave    -expand    -group {Config Signals}    -label TARGET_FREQ    -radix unsigned       /tb_top/TARGET_FREQ
add wave    -expand    -group {TB Top}            -label CLK                                  /tb_top/CLK
add wave    -expand    -group {TB Top}            -label RESET                                /tb_top/RESET
add wave    -expand    -group {TB Top}            -label LOAD                                 /tb_top/LOAD
add wave    -expand    -group {TB Top}            -label ND_IN                                /tb_top/ND_IN
add wave    -expand    -group {TB Top}            -label S_CONFIG       -radix Binary         /tb_top/S_CONFIG
add wave    -expand    -group {TB Top}            -label SEED           -radix hexadecimal    /tb_top/SEED
add wave    -expand    -group {TB Top}            -label DATA_OUT       -radix hexadecimal    /tb_top/DATA_OUT
add wave    -expand    -group {TB Top}            -label ND_OUT                               /tb_top/ND_OUT
add wave    -expand    -group {TB Top}            -label FINISH                               /tb_top/FINISH
add wave    -expand    -group {TB Top}            -label RESET_CNT             				  /tb_top/RESET_CNT
add wave    -expand    -group {TB Top}            -label ND_Cnt         -radix unsigned       /tb_top/cnt