# Nexys Video Rev A, Artix-7 xc7a200tsbg484-1.
# Scalar top-level ports: clk, rst, led.
# Official master: https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc

set_property -dict {PACKAGE_PIN R4 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -name sys_clk -period 10.000 [get_ports clk]

set_property -dict {PACKAGE_PIN E22 IOSTANDARD LVCMOS12} [get_ports rst]
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS25} [get_ports led]
