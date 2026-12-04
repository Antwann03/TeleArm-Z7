# TeleArm-Z7: FPGA Based Teleoperated Robotic Arm Control System
---
This repository will contain project files for TeleArm-Z7, a teleoperated robotic arm developed for the Fall 2026 ECE 520: System on Chip Design course. The goal of the project is to design, build, and program a functional teleoperated robotic arm system. Where it consists of a hand operated master arm and a servo-driven slave arm that's capable of remotely grasping and manipualting objectss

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
- **PS (software):** bare-metal C on the ARM core reads the pot values and button state from the PL over AXI GPIO and prints them over UART for debugging. (Status: in progress.)
 
**Signal path for one joint:** pot angle → voltage (0 to about 0.9 V) → XADC (12-bit) → averaging filter → pulse width (`MIN_US + reading × RANGE / 4096`) → PWM generator → servo angle.


# Block Diagram
---
![Block Diagram](Drawings/TeleArm-Z7%20(1).png)

# Schematic 
---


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
| `counter` | Parameterized counter with enable and max value |
| `pwm_comparator` | Compares the period count to the pulse width to make the PWM output |
| `servo_pwm` | Two cascaded counters (1 µs tick, 20 ms period) plus a comparator |
| `POT_cont` | Scales the 12-bit pot reading to a pulse width (`MIN_US`, `RANGE` per joint) |
| `top` | XADC read logic, per-channel filters, button debounce, five PWM generators |
 
**Xilinx/AMD IP used:** XADC Wizard (four-channel sequencer, DRP interface). *(Add ZYNQ7 Processing System and AXI GPIO if the block design is built.)*
 
**Clock:** 125 MHz system clock (pin K17), also used as the XADC DCLK.
 
**Resource utilization (from Vivado, after implementation):**
 
| LUTs | FFs | BRAMs | DSPs |
|------|-----|-------|------|
| (fill in) | (fill in) | (fill in) | (fill in) | 
-  FIL IN LATER
 
**Timing:** (fill in WNS, TNS and WHS from the timing summary, and state whether the 125 MHz constraint is met.)
 
# Software Design (PS)
---
*(Fill in once the PS works. If it does not, replace this section with a short "planned design" description and label it future work.)*
 
- Bare-metal C application on the Cortex-A9 (standalone OS, no Linux).
- Reads four 12-bit pot values and the button state from the PL through AXI GPIO (`xgpio` driver).
- Prints them over the PS UART at 115200 baud.
- No custom AXI IP or driver: standard AXI GPIO was enough for four values and a button bit.
 
# Verification and Testing
---
Each block was tested alone before the next was added.
 
| Step | What was tested | Result |
|------|-----------------|--------|
| 1 | PWM generator in simulation (testbench) | 20 ms period, correct pulse width |
| 2 | One servo on hardware with fixed pulse widths | Moves to set positions |
| 3 | XADC reading of one pot | LEDs sweep as the pot turns |
| 4 | One pot controlling one servo | Servo follows the pot |
| 5 | Debounced button driving the gripper | Opens and closes |
| 6 | Multiple joints together | (fill in which joints work) |
 
**Problems found and fixed**
- No common ground: servos did not move until the supply, servos and Zybo grounds were tied together.
- Floating XADC inputs: unwired channels made servos twitch; wiring them (or tying them to GND) stopped it.
- Servo power and range: an overheated servo was replaced, and the gripper range was narrowed.