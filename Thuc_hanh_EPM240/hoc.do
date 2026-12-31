# Run from Thuc_hanh_EPM240 in ModelSim. No Quartus programming.
if {![file exists source/timebase.vhd]} {error "Change directory to Thuc_hanh_EPM240 first"}
if {![file exists work]} {vlib work}
vmap work [file normalize work]
foreach unit {timebase buttons stopwatch_core sevenseg_driver stopwatch_top stopwatch_hw button_debounce} {
    vcom -93 -work work source/$unit.vhd
}
foreach unit {tb_compare tb_timebase tb_buttons tb_stopwatch tb_sevenseg_driver tb_system_sevenseg} {
    vcom -93 -work work simulation/$unit.vhd
}
proc bai {unit duration scale} {
    catch {quit -sim}
    vsim -t 1ps work.$unit
    add wave -radix binary sim:/$unit/*
    run $duration $scale
    wave zoom full
}
bai tb_compare 850 ns
