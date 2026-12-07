`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: PWM_Comparator_Z7

Summary of Design:
This module covers the PWM output. 
Where A is the runnning period count where it counts microseconds form 0 to 19999
B is the pulse width in microseconds. PWM is high while A is below B, so the pulse
is high for B microseconds at the start of the every 20 ms, then it'll become low 
for the rest of the period.

*/

module PWM_Comparator_Z7 #(parameter WIDTH = 15)
    (
    // A: Running Count in microseconds, example is 0 up to 19999
    input wire [WIDTH-1:0] A, 
    //B: Pulse Width in micrseconds, example could be 1500
    input wire [WIDTH-1:0] B,
    output wire PWM
    );
    // A < B: We have not reached the pulse width so we consider the output high.
    // A >= B: Means pulse width is used up, so output is low for the rest of the period.
    assign PWM = (A<B);
endmodule
