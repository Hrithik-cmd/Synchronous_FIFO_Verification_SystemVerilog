transcript file ./outputs/simulation.log
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work
vlog -sv ./rtl/sync_fifo.sv
vlog -sv ./testbench/fifo_interface.sv
vlog -sv ./testbench/fifo_pkg.sv
vlog -sv ./testbench/testbench.sv
vsim work.testbench
add wave -r sim:/testbench/*
run -all
transcript off