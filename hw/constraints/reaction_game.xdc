# Nexys Video reaction game
# Pin source https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc

# 100 MHz system clock
set_property -dict { PACKAGE_PIN R4  IOSTANDARD LVCMOS33 } [get_ports {clk}]
create_clock -name sys_clk -period 10.000 [get_ports {clk}]

# Up resets the game, Left starts a round and Centre records the press.
set_property -dict { PACKAGE_PIN F15 IOSTANDARD LVCMOS12 } [get_ports {rst}]
set_property -dict { PACKAGE_PIN C22 IOSTANDARD LVCMOS12 } [get_ports {btn_start}]
set_property -dict { PACKAGE_PIN B22 IOSTANDARD LVCMOS12 } [get_ports {btn_reaction}]

# Game LEDs
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS25 } [get_ports {led[0]}]
set_property -dict { PACKAGE_PIN T15 IOSTANDARD LVCMOS25 } [get_ports {led[1]}]
set_property -dict { PACKAGE_PIN T16 IOSTANDARD LVCMOS25 } [get_ports {led[2]}]
set_property -dict { PACKAGE_PIN U16 IOSTANDARD LVCMOS25 } [get_ports {led[3]}]
set_property -dict { PACKAGE_PIN V15 IOSTANDARD LVCMOS25 } [get_ports {led[4]}]
set_property -dict { PACKAGE_PIN W16 IOSTANDARD LVCMOS25 } [get_ports {led[5]}]
set_property -dict { PACKAGE_PIN W15 IOSTANDARD LVCMOS25 } [get_ports {led[6]}]
set_property -dict { PACKAGE_PIN Y13 IOSTANDARD LVCMOS25 } [get_ports {led[7]}]

# OLED serial bus, control and power enables
set_property -dict { PACKAGE_PIN W22 IOSTANDARD LVCMOS33 } [get_ports {oled_dc}]
set_property -dict { PACKAGE_PIN U21 IOSTANDARD LVCMOS33 } [get_ports {oled_res}]
set_property -dict { PACKAGE_PIN W21 IOSTANDARD LVCMOS33 } [get_ports {oled_sclk}]
set_property -dict { PACKAGE_PIN Y22 IOSTANDARD LVCMOS33 } [get_ports {oled_sdin}]
set_property -dict { PACKAGE_PIN P20 IOSTANDARD LVCMOS33 } [get_ports {oled_vbat}]
set_property -dict { PACKAGE_PIN V22 IOSTANDARD LVCMOS33 } [get_ports {oled_vdd}]
