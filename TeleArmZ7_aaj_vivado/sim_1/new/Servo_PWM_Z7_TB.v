`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: Servo_PWM_Z7_TB

Summary of Design:
This module is a testbench for Servo_PWM_Z7 at the real timing. It will try three pulses widths 
1000,1500,2000 us). 
For each one it measures how long pwm_out stays high and how long one full period lasts, and checks 
that they equal pulse_us and 20000 us (50Hz).
*/

module Servo_PWM_Z7_TB();
    reg clk =0;
    reg rst_n = 0;
    reg [14:0] pulse_us = 15'd1000;
    wire pwm_out;
    
    integer error=0;
    integer j;
    time timeRising1, timeRising2, timeFalling;
    integer high_us, period_us;
    
    Servo_PWM_Z7 UUT (
    .clk(clk), .rst_n(rst_n), .pulse_us(pulse_us), .pwm_out(pwm_out)
    );
    
    always #4 clk = ~clk;
    initial begin
        #100
        rst_n =1;
        
        for (j = 0; j<3;j=j+1) begin
            //1000,1500,2000
            pulse_us = 1000+500*j;
            //Wait for one rising of pwm_out and ignore it. Clean Period
            @(posedge pwm_out);
            //2nd rising edge, start of a clean period
            @(posedge pwm_out);
            timeRising1 = $time;
            //falling edge the end of the pulse
            @(negedge pwm_out);
            timeFalling = $time;
            //The next rising edge, the end of the period
            @(posedge pwm_out);
            timeRising2 = $time;
            // Converting ns into us
            high_us = (timeFalling-timeRising1)/1000; 
            period_us = (timeRising2-timeRising1)/1000;
            // if the high time equals pulse_us and the period is 20000 us, print PASS
            // if not print Failed and add 1 to error
            if (high_us == pulse_us&&period_us ==20000)
                $display("PASSED: pulse=%0d us, high=%0d us, period=%0d us", pulse_us,high_us,period_us);
            else begin
                $display("FAILED: pulse=%0d us, high=%0d us, period=%0d us", pulse_us,high_us,period_us);
                error=error+1;
            end            
        end
        if(error==0)
            $display("All the tests have PASSED");
        else    
            $display("%0d TEST(s) FAILED", error);
        $finish;
   end 
endmodule
