## TeleArm-Z7 constraints for TOP_Z7 (Zybo Z7-10)
## Pins taken from the Digilent Zybo Z7 master XDC; ports renamed to match TOP_Z7.

## Clock (125 MHz)
set_property -dict { PACKAGE_PIN K17   IOSTANDARD LVCMOS33 } [get_ports { clk }]
create_clock -add -name sys_clk_pin -period 8.00 -waveform {0 4} [get_ports { clk }]

## LEDs: LD0 = button pressed, LD3 to LD1 = base pot (top 3 bits)
set_property -dict { PACKAGE_PIN M14   IOSTANDARD LVCMOS33 } [get_ports { led[0] }]
set_property -dict { PACKAGE_PIN M15   IOSTANDARD LVCMOS33 } [get_ports { led[1] }]
set_property -dict { PACKAGE_PIN G14   IOSTANDARD LVCMOS33 } [get_ports { led[2] }]
set_property -dict { PACKAGE_PIN D18   IOSTANDARD LVCMOS33 } [get_ports { led[3] }]

## Pmod JA (XADC): pot wipers on the positive pins, negative pins tied to GND
set_property -dict { PACKAGE_PIN N15   IOSTANDARD LVCMOS33 } [get_ports { vauxp14 }]   ;# JA1  base
set_property -dict { PACKAGE_PIN N16   IOSTANDARD LVCMOS33 } [get_ports { vauxn14 }]   ;# JA7
set_property -dict { PACKAGE_PIN L14   IOSTANDARD LVCMOS33 } [get_ports { vauxp7 }]    ;# JA2  shoulder
set_property -dict { PACKAGE_PIN L15   IOSTANDARD LVCMOS33 } [get_ports { vauxn7 }]    ;# JA8
set_property -dict { PACKAGE_PIN K16   IOSTANDARD LVCMOS33 } [get_ports { vauxp15 }]   ;# JA3  elbow
set_property -dict { PACKAGE_PIN J16   IOSTANDARD LVCMOS33 } [get_ports { vauxn15 }]   ;# JA9
set_property -dict { PACKAGE_PIN K14   IOSTANDARD LVCMOS33 } [get_ports { vauxp6 }]    ;# JA4  wrist
set_property -dict { PACKAGE_PIN J14   IOSTANDARD LVCMOS33 } [get_ports { vauxn6 }]    ;# JA10

## Gripper button on JC1 (other side to GND, internal pull-up)
set_property -dict { PACKAGE_PIN V15   IOSTANDARD LVCMOS33  PULLUP true } [get_ports { btn }]

## Servo signals on Pmod JE
set_property -dict { PACKAGE_PIN V13   IOSTANDARD LVCMOS33 } [get_ports { servo_pin[0] }]   ;# JE7  base
set_property -dict { PACKAGE_PIN U17   IOSTANDARD LVCMOS33 } [get_ports { servo_pin[1] }]   ;# JE8  shoulder
set_property -dict { PACKAGE_PIN T17   IOSTANDARD LVCMOS33 } [get_ports { servo_pin[2] }]   ;# JE9  elbow
set_property -dict { PACKAGE_PIN Y17   IOSTANDARD LVCMOS33 } [get_ports { servo_pin[3] }]   ;# JE10 wrist
set_property -dict { PACKAGE_PIN V12   IOSTANDARD LVCMOS33 } [get_ports { servo_pin[4] }]   ;# JE1  gripper