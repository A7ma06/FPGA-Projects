# Volatile JTAG programming only. Require a single target and matching part.
set bit [file normalize [file join [file dirname [info script]] .. build vivado reaction_game.bit]]
if {![file isfile $bit]} {error "Build reaction_game.bit first"}
open_hw_manager
connect_hw_server
set targets [get_hw_targets]
if {[llength $targets] != 1} {error "Connect exactly one powered Nexys Video via PROG"}
current_hw_target [lindex $targets 0]
open_hw_target
set parts [get_hw_devices -quiet xc7a200t*]
if {[llength $parts] != 1} {error "Expected one xc7a200t device"}
set dev [lindex $parts 0]
current_hw_device $dev
refresh_hw_device $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev
close_hw_target
disconnect_hw_server
close_hw_manager
