`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: POT_Scaler_Z7

Summary of Design:
This module scales one 12-bit potentiometer reading (raw, 0 to 4095) into a servo pulse width in 
microseconds. The output from MIN_Us up to the just beloew MIN_US + RANGE (1300 to 1799)
pulse = MIN_US + (raw+RANGE) / 4096, where the divide is a shift right by 12.
2^12 = 4096 

*/
module POT_Scaler_Z7 #(parameter [14:0] MIN_US =15'd1300, parameter [14:0] RANGE =15'd500)
    (
        input wire [11:0] raw,
        output wire [14:0] pulse_us
    );
    
    wire [26:0] product  = (raw*RANGE);
    //Shifitng by 12 is the same as dividing by 12
    assign pulse_us = MIN_US+(product >>12);
    
endmodule
