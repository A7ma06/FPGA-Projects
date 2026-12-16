# Run with Vivado in batch mode. Do not require an existing .xpr.
set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root build vivado]
file mkdir $out
read_verilog -sv [file join $root rtl clean_button.sv]
read_verilog -sv [file join $root rtl reaction_game.sv]
read_xdc [file join $root constraints nexys_video.xdc]
synth_design -top reaction_game -part xc7a200tsbg484-1
opt_design
place_design
route_design
report_timing_summary -report_unconstrained -file [file join $out timing.rpt]
report_utilization -file [file join $out utilization.rpt]
report_drc -file [file join $out drc.rpt]
report_route_status -file [file join $out route.rpt]
write_checkpoint -force [file join $out routed.dcp]
foreach delay {max min} {
    set path [get_timing_paths -delay_type $delay -max_paths 1]
    if {[llength $path] == 0} {error "No $delay timing paths"}
    if {[get_property SLACK $path] < 0} {error "Negative $delay slack. See timing.rpt"}
}
write_bitstream -force [file join $out reaction_game.bit]
puts "Built [file join $out reaction_game.bit]"
