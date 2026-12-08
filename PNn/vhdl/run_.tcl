.main clear

# 1. Borrar y recrear librería
if {[file exists "work"]} {
    vdel -all -lib work
}
vlib work
vlog -work work ../../sv_tools/sv_tools.sv

# 2. Compilar VHDL (.vhd) y Verilog (.v) en 'src'
set vhdl_files [glob -nocomplain src/*.vhd]
if {[llength $vhdl_files] > 0} { eval vcom $vhdl_files }

set v_files [glob -nocomplain src/*.v]
if {[llength $v_files] > 0} { eval vlog $v_files }

# 3. Compilar todos los ficheros .sv en 'tb'
set sv_files [glob -nocomplain tb/*.sv]
if {[llength $sv_files] > 0} {
    eval vlog -sv $sv_files
    
    # 4. Lanzar simulación SOLO si existe específicamente tb_top.sv
    if {[file exists "tb/tb_top.sv"]} {
        # vsim -c work.tb_top -do "run 100ns"
        vsim -c work.tb_top
        do CfgWave.do
        run 1 us
    } else {
        echo "Compilados otros ficheros en tb/, pero no se ha encontrado tb_top.sv. Simulación omitida."
    }
}
