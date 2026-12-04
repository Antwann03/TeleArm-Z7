# TeleArm-Z7: FPGA Based Teleporated Robotic Arm Control System
---
This repository will contain project files for TeleArm-Z7, a teleoperated robotic arm developed for the Fall 2026 ECE 520: System on Chip Design course. The goal of the project is to design, build, and program a functional teleoperated robotic arm system. Where it consists of a hand operated master arm and a servo-driven slave arm that's capable of remotely grasping and manipualting objectss

**Performed By:**
- Antonio Anzora Jr

**Professor:**
- Aaron Nanas

# Description 
---
TeleArm-Z7 is a teleoperated robotic arm capable of picking up objects from a distance, with the master and slave arms connected via a 3+ foot UART cable.
# Results and Video Demonstration Links
---

# Background and Methodology
---
TeleArm-Z7 is a teleoperated robotic arm built around a master-slave architecture. A hand-operated master arm senses joint positions via the Zynq's XADC, while a trigger controls the gripper. This data is sent over UART to a servo-driven slave arm, which mirrors the master's movements to grasp objects from a distance.

The design splits tasks across the Zynq-7000's PS-PL architecture: the PL handles PWM generation and XADC feedback in parallel hardware, while the PS manages control logic and UART communication in software. This lets the system generate servo signals and read sensors simultaneously in real time something a sequential microcontroller like an Arduino or ESP32 can't do without time-slicing.


# Block Diagram
---
![Block Diagram](Drawings/TeleArm-Z7%20(1).png)
# Components Used
---
| Description | Quantity | Manufacturer | Price ($) | Link |
|-------------|----------|--------------|-----------|------|
|Zybo Z7-10 (Zynq-7000 SoC)|1|Digilent|$314.00|[Product Link](https://digilent.com/shop/zybo-z7-zynq-7000-arm-fpga-soc-development-board/)|
|25KG Digital Servo Motor|4|LewanSoul|$13.99|[Product Link](https://www.amazon.com/dp/B0DDKN9RS6?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1)|
|MG995 Server Motor 6 Pack|1|Deego-FPV|$26.99|[Product Link](https://www.amazon.com/dp/B0D7M4LHBP?ref=ppx_yo2ov_dt_b_fed_asin_title&th=1)|
| Rotary Potentiometer, 10kΩ Linear (COM-09939) | 4 (plus spares) | SparkFun | $1.25 | [Product Link](https://www.sparkfun.com/rotary-potentiometer-10k-ohm-linear.html) |
| Metal Pushbutton with Wires, Momentary, 16mm Blue (COM-11967) | 1 | SparkFun | ~$8 | [Product Link](https://www.sparkfun.com/metal-pushbutton-momentary-16mm-blue.html) |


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
| pot_base | Input (analog) | JA1 (JA7 to GND) | N15 | Lead arm base pot wiper (XADC VAUX14) |
| pot_shoulder | Input (analog) | JA2 (JA8 to GND) | L14 | Lead arm shoulder pot wiper (XADC VAUX7) |
| pot_elbow | Input (analog) | JA3 (JA9 to GND) | K16 | Lead arm elbow pot wiper (XADC VAUX15) |
| pot_wrist | Input (analog) | JA4 (JA10 to GND) | K14 | Lead arm wrist pot wiper (XADC VAUX6) |
| grip_btn | Input | JC1 | V15 | Lead arm gripper pushbutton (other side to GND, pull-up enabled) |
| pwm_base | Output | JE7 | V13 | Follower base servo (25KG) signal |
| pwm_shoulder | Output | JE8 | U17 | Follower shoulder servo (25KG) signal |
| pwm_elbow | Output | JE9 | T17 | Follower elbow servo (25KG) signal |
| pwm_wrist | Output | JE10 | Y17 | Follower wrist servo (25KG) signal |
| pwm_gripper | Output | JE1 | V12 | Follower gripper servo (MG995) signal |
| GND | Power | JA5, JE5, JE11 | n/a | Common ground shared with the servo supply |

# CAD & 3D Models
---