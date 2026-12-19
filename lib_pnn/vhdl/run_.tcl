.main clear

# 1. Delete work and create again
if {[file exists "work"]} {
    vdel -all -lib work
}
vlib work
vlog -work work ../../sv_tools/sv_tools.sv

# 2. VHDL compilation in .src
set vhdl_files [glob -nocomplain src/*.vhd]
if {[llength $vhdl_files] > 0} { eval vcom $vhdl_files }

# 3. Verilog compilation in .src
set v_files [glob -nocomplain src/*.v]
if {[llength $v_files] > 0} { eval vlog $v_files }

# 3. Compilation of the TB
set sv_files [glob -nocomplain tb/*.sv]
if {[llength $sv_files] > 0} {
    eval vlog -sv $sv_files
    
    # 4. Launch sim only if it is a tb_top file
    if {[file exists "tb/tb_top.sv"]} {
        # vsim -c work.tb_top -do "run 100ns"
        vsim -c work.tb_top
        do CfgWave.do
        run 1 us
    } else {
        echo "Simulation aborted. No tb_top.sv file found."
    }
}
