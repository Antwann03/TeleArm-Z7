`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: Servo_PWM_Z7

Summary of Design:
This module makes the 50 Hz servo signal. It wires together THREE pieces

1: Counter1Loop: counts 0 to 124 on the 125 MHz clock (125 clocks = 1us), so its
at_max output is a 1us tick

2: Counter2Loop: ONLY counts when tick is high, so it counts microseconds from 0 to 19999 (20ms, 1 PWM period)

3:Comparator: The comparator sets pwm_out high while the perido count is below pulse_us.
The pulse width pulse_us (around 1000 to 2000) decides the servos angle.

*/

module Servo_PWM_Z7 #(parameter [6:0] tick_max=7'd124, parameter [14:0] period_max=15'd19999)
    (
    input wire clk,
    input wire rst_n,
    input wire [14:0] pulse_us,
    output wire pwm_out
    ); 
    
    wire tick;
    wire [14:0] period_count;
    
    //Counter 1: 1us tick
    Counter_Z7 #(.WIDTH(7)) Counter1Loop
    (
    .clk(clk), .rst_n(rst_n), .enable(1'b1), .max_count(tick_max), .count(), .at_max(tick)
    );
    //Counter 2: counts microseconds, 0 to 19999
    Counter_Z7 #(.WIDTH(15)) Counter2Loop
    (
    .clk(clk), .rst_n(rst_n), .enable(tick), .max_count(period_max), .count(period_count), .at_max()
    );
    //ComparatorL high while period_count is less than (<) pulse_us
    PWM_Comparator_Z7 #(.WIDTH(15)) Comparator
    (
    .A(period_count), .B(pulse_us), .PWM(pwm_out)
    );

endmodule
