# Nexys Video Rev A pin assignments for scalar clk, rst and led.
# Official source: https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc
# Verify project PART is xc7a200tsbg484-1 before implementation.

# 100 MHz oscillator
set_property -dict {PACKAGE_PIN R4 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name sys_clk -period 10.000 [get_ports clk]

# Slide switch SW0: active-high synchronous reset
set_property -dict {PACKAGE_PIN E22 IOSTANDARD LVCMOS12} [get_ports rst]

# LED0
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS25} [get_ports led]
