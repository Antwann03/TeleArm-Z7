# TeleArm-Z7: FPGA Based Teleoperated Robotic Arm Control System
---
This repository contains the project files for TeleArm-Z7, a teleoperated robotic arm developed for Fall 2026 ECE 520: System on Chip Design. The project uses a Zybo Z7-10 (Zynq-7000) to read a hand-moved leader arm and drive a servo-powered follower arm that copies its motion.

**Performed By:**
- Antonio Anzora Jr

**Professor:**
- Aaron Nanas

# Description
TeleArm-Z7 is a leader/follower robotic arm controlled by a Zybo Z7-10 (Zynq-7000). A hand-moved leader arm with a potentiometer at each joint is read by the Zynq's XADC, and the follower arm's servos copy its motion in real time. A button on the leader opens and closes the follower's gripper.

# Background and Methodology
TeleArm-Z7 is a teleoperated robotic arm built around a leader/follower architecture. A hand-moved leader arm has a potentiometer at each joint. The Zynq's XADC reads the four joint voltages (through a 30 kΩ resistor chain per pot that keeps each wiper under the XADC's 1 V limit), and a button on the leader controls the follower's gripper. The follower arm's servos copy the leader's motion in real time.
 
The design uses the Zynq-7000 PS-PL architecture:
 
- **PL (hardware):** the XADC sequencer reads four channels, a fixed-point averaging filter smooths each reading, a scaler turns it into a servo pulse width, and five parallel PWM generators (50 Hz, 1 µs resolution) drive the servos. A debounce circuit handles the gripper button. This work is timing-critical, so it runs in hardware, where every servo signal is generated in parallel and independent of software timing.
- **PS (software):** bare-metal C on the ARM core reads the pot values and button state from the PL over AXI GPIO and prints them over UART for debugging.
**Signal path for one joint:** pot angle → voltage (0 to about 0.9 V) → XADC (12-bit) → averaging filter → pulse width (`MIN_US + reading × RANGE / 4096`) → PWM generator → servo angle.


# Block Diagram
---
![Block Diagram](Drawings/TeleArm-Z7%20(1).png)

**Vivado block design (PS side):**
![Block Design](screenshots/TB_Simu_Photos/BlockDesign_PS.png)

The ARM reads the PL pot values and the button state through a dual-channel AXI GPIO. Servo PWM stays in the PL.
# Virtuoso Schematic Design 
---
![Schematic](Linux_Virtuoso_Files/SchematicLinuxDesign.png)

The schematic shows one pot input channel (repeated four times), the gripper button, and the servo power with the common ground. Servos are powered from a bench supply, never from the Pmod pins, and the supply, servo and Zybo grounds are tied together.

 
# Components Used
---
| Description | Quantity | Manufacturer | Price ($) | Link |
|-------------|----------|--------------|-----------|------|
|Zybo Z7-10 (Zynq-7000 SoC)|1|Digilent|$314.00|[Product Link](https://digilent.com/shop/zybo-z7-zynq-7000-arm-fpga-soc-development-board/)|
|MG90S Micro Servo Motor|3|Miuzei Store|13.88|[Product Link](https://www.amazon.com/dp/B0CP98TZJ2?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1)|
|MG995 Servo Motor (from a 6 pack)|2|Deego-FPV|$26.99 (pack)|[Product Link](https://www.amazon.com/dp/B0D7M4LHBP?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1)|
| Rotary Potentiometer, 10kΩ Linear (COM-09939) | 4 (plus spares) | SparkFun | $1.25 | [Product Link](https://www.sparkfun.com/rotary-potentiometer-10k-ohm-linear.html) |
| Metal Pushbutton with Wires, Momentary, 16mm Blue (COM-11967) | 1 | SparkFun | ~$8 | [Product Link](https://www.sparkfun.com/metal-pushbutton-momentary-16mm-blue.html) |
| 10/2 kΩ resistor | 12 (3/5 in series per pot, 30 kΩ chain) | N/A | N/A | N/A |
| DC bench power supply (0 to 30 V) | 1 | Jesverty Store | 47.99 |[Product Link]( https://www.amazon.com/dp/B09YSJQWRG?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1) |


## Software Used
- Vivado 2023.1 (Verilog RTL, XADC Wizard, bitstream)
- Vitis 2023.1 (C code for the ARM)
- Fusion 360 (CAD)
- Bambu Studio (3D printing)

# Pinout Table
---
| Signal | Direction | Pmod Pin | FPGA Pin | Connects To |
|--------|-----------|----------|----------|-------------|
| clk | Input | Onboard | K17 | 125 MHz system clock |
| pot_base | Input (analog) | JA1 (JA7 to GND) | N15 | Leader arm base pot wiper (XADC VAUX14) |
| pot_shoulder | Input (analog) | JA2 (JA8 to GND) | L14 | Leader arm shoulder pot wiper (XADC VAUX7) |
| pot_elbow | Input (analog) | JA3 (JA9 to GND) | K16 | Leader arm elbow pot wiper (XADC VAUX15) |
| pot_wrist | Input (analog) | JA4 (JA10 to GND) | K14 | Leader arm wrist pot wiper (XADC VAUX6) |
| grip_btn | Input | JC1 | V15 | Leader arm gripper pushbutton (other side to GND, pull-up enabled) |
| pwm_base | Output | JE7 | V13 | Follower base servo (MG90S) signal |
| pwm_shoulder | Output | JE8 | U17 | Follower shoulder servo (MG995) signal |
| pwm_elbow | Output | JE9 | T17 | Follower elbow servo (MG995) signal |
| pwm_wrist | Output | JE10 | Y17 | Follower wrist servo (MG90S) signal |
| pwm_gripper | Output | JE1 | V12 | Follower gripper servo (MG90S) signal |
| 3.3 V | Power | JA6 | n/a | Feeds the 30 kΩ chain on each pot |
| GND | Power | JA5, JE5, JE11 | n/a | Common ground shared with the servo supply |
 
# Hardware Design (PL)
---
**Custom RTL modules:**

| Module | Purpose |
|--------|---------|
| `Counter_Z7` | Parameterized counter with enable and max value |
| `PWM_Comparator_Z7` | PWM output is high while the period count is below the pulse width |
| `Servo_PWM_Z7` | Two cascaded counters (1 µs tick, 20 ms period) plus a comparator |
| `POT_Scaler_Z7` (file `POT_Z7.v`) | Scales the 12-bit pot reading to a pulse width (`MIN_US`, `RANGE`) |
| `TOP_Z7` | Power-on reset, XADC read logic, per-channel filters, button debounce, five PWM generators, PS interface |

**Xilinx/AMD IP used:** XADC Wizard (four-channel sequencer, DRP interface), ZYNQ7 Processing System, AXI GPIO (dual channel, 32-bit inputs), AXI Interconnect, Processor System Reset.

**Clock:** 125 MHz system clock (pin K17), also used as the XADC DCLK.

**Resource utilization (Vivado, after implementation):**

| LUTs | FFs | BRAMs | DSPs |
|------|-----|-------|------|
| 191 (1.09%) | 203 (0.58%) | 0 | 4 (5%) |

![Utilization and timing](screenshots/TB_Simu_Photos/ResourceReport.png)

**Timing:** the 125 MHz constraint is met. WNS +2.011 ns, TNS 0.000, WHS +0.179 ns, THS 0.000, 0 failed routes. Total on-chip power 0.121 W.
# Software Design (PS)
---
Bare-metal C on the ARM Cortex-A9, built in Vitis 2023.1 (standalone BSP). The PL packs the four 12-bit pot readings and the button state into two 32-bit words, and the ARM reads them over a dual-channel AXI GPIO using the stock Xilinx `XGpio` driver (no custom AXI IP, so no custom driver). It prints the decoded values over UART at 115200 baud. The PS only monitors; servo control stays in the PL.

Source: `TeleArmZ7_aaj_Vitis/src/helloworld.c`. To rebuild, create a platform from `hw/TeleArmZ7.xsa` (standalone, `ps7_cortexa9_0`), create a Hello World application, and replace its source with that file.

![Vitis code](screenshots/TB_Simu_Photos/VitisCodeExampleUse.png)
![Vitis code, decode and print](screenshots/TB_Simu_Photos/VitisCodeExampleUse2.png)

**UART output:**
![UART output](screenshots/TB_Simu_Photos/VitisTerminal_PS_other.png)

# Verification and Testing
--- 

**Simulation results (Vivado XSim)**
 
Every module has a self-checking testbench that prints PASSED or FAILED and counts errors.
 
| Testbench | What the waveform and console show |
|-----------|------------------------------------|
| `Counter_Z7_TB` | `count` goes 0, 1, 2, 3, 4 and wraps to 0 when `at_max` is high (`max_count = 4`). `count` holds when `enable = 0`. |
| `PWM_Comparator_Z7_TB` | `PWM` is 1 while `A < B` and 0 when `A >= B`, for `B` = 5, 0 and 9. |
| `Servo_PWM_Z7_TB` | `pwm_out` is high for 1000, 1500 and 2000 µs, repeating every 20000 µs (50 Hz). Run for 200 ms. |
| `POT_Scaler_Z7_TB` or `POT Z7_TB`| `raw` = 0, 2048, 4095 gives `pulse_us` = 1300, 1550, 1799. |


**Counter Z7 Simulation**
![Counter_Z7 simulation](screenshots/TB_Simu_Photos/Counter_Z7_TB_Simu.png)

**PWM Comparator Z7 Simulation**
![PWM_Comparator_Z7 simulation](screenshots/TB_Simu_Photos/PWM_Comparator_Z7_TB_Simu.png)

**Servo PWM Z7 Simulation**
![Servo_PWM_Z7 simulation, 20 ms period with three pulse widths](screenshots/TB_Simu_Photos/Servo_PWM_Z7_TB_Simu.png)

 **POT Scaler Z7 Simulation**
![POT_Scaler_Z7 simulation](screenshots/TB_Simu_Photos/POT_Scaler_Z7_TB_Simu.png)


**Strategy:** bottom-up. Each module has a self-checking testbench, then the full design was checked for timing in Vivado, then tested on the Zybo (button first using LD0, then the pots and servos, then the PS over UART).

**Hardware tests:** the button closes the gripper and lights LD0, each pot moves its servo, and the ARM prints the live pot and button values over UART (see Software Design).

**Bugs found and fixed:**
- A 14-bit period counter gave a 3.6 ms period instead of 20 ms, so it was widened to 15 bits.
- A 1-bit product wire in the pot scaler was widened to 27 bits.
- The button wasn't closing the gripper. LD0 showed the logic worked, which isolated the fault to the wiring (the common pin wasn't connected to GND).

# Repository Structure
---
- `TeleArmZ7_aaj_vivado/new/`: Verilog sources (`POT_Z7.v` contains `POT_Scaler_Z7`)
- `TeleArmZ7_aaj_vivado/sim_1/`: testbenches
- `TeleArmZ7_aaj_vivado/constrs_1/`: XDC constraints
- `TeleArmZ7_aaj_Vitis/src/`: ARM application (`helloworld.c`)
- `screenshots/`: simulation, block design, report and UART images
- `TeleArm_Z7_Copy.xsa`: exported hardware platform (includes the bitstream); used to build the Vitis platform

# Demo
---
[YouTube Link Demo Video](https://youtu.be/Q2A0eT7UGUg)

**Leader arm (potentiometers):**
![Leader arm](Demos/LeaderArmZ7.jpeg)

**Follower arm (servos):**
![Follower arm](Demos/FollowerArmZ7.jpeg)

**Follower arm, extended:**
![Follower arm extended](Demos/FollowerArmZ7_Extended.jpeg)

**Follower arm, posed:**
![Follower arm posed](Demos/FollowerArmZ7_Posed.jpeg)