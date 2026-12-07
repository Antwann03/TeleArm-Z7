# Usage with Vitis IDE:
# In Vitis IDE create a Single Application Debug launch configuration,
# change the debug type to 'Attach to running target' and provide this 
# tcl script in 'Execute Script' option.
# Path of this script: C:\Xilinx\ECE520\TeleArmZ7_aaj\TeleArmZ7_vitis\TeleArmZ7_Copy_application_system\_ide\scripts\debugger_telearmz7_copy_application-default.tcl
# 
# 
# Usage with xsct:
# To debug using xsct, launch xsct and run below command
# source C:\Xilinx\ECE520\TeleArmZ7_aaj\TeleArmZ7_vitis\TeleArmZ7_Copy_application_system\_ide\scripts\debugger_telearmz7_copy_application-default.tcl
# 
connect -url tcp:127.0.0.1:3121
targets -set -nocase -filter {name =~"APU*"}
rst -system
after 3000
targets -set -filter {jtag_cable_name =~ "Digilent Zybo Z7 210351C0B74EA" && level==0 && jtag_device_ctx=="jsn-Zybo Z7-210351C0B74EA-13722093-0"}
fpga -file C:/Xilinx/ECE520/TeleArmZ7_aaj/TeleArmZ7_vitis/TeleArmZ7_Copy_application/_ide/bitstream/TOP_Z7_Copy.bit
targets -set -nocase -filter {name =~"APU*"}
loadhw -hw C:/Xilinx/ECE520/TeleArmZ7_aaj/TeleArmZ7_vitis/TeleArmZ7_platform/export/TeleArmZ7_platform/hw/TOP_Z7_Copy.xsa -mem-ranges [list {0x40000000 0xbfffffff}] -regs
configparams force-mem-access 1
targets -set -nocase -filter {name =~"APU*"}
source C:/Xilinx/ECE520/TeleArmZ7_aaj/TeleArmZ7_vitis/TeleArmZ7_Copy_application/_ide/psinit/ps7_init.tcl
ps7_init
ps7_post_config
targets -set -nocase -filter {name =~ "*A9*#0"}
dow C:/Xilinx/ECE520/TeleArmZ7_aaj/TeleArmZ7_vitis/TeleArmZ7_Copy_application/Debug/TeleArmZ7_Copy_application.elf
configparams force-mem-access 0
targets -set -nocase -filter {name =~ "*A9*#0"}
con
