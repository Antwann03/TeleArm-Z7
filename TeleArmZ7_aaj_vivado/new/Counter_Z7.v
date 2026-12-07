`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: Counter_Z7

Summary of Design:
This module is a timer. It counts clock cycles, and the servo_pwm module uses two copies of it two
make two time references:

Counter1Loop: counts from 0 to 124 on the 125 MHz clock (125 clocks =  1us), producing a 1 us tick.
- Using 7 bits wide for the counter 1 is because 7 bits holds 0 to 127, which fits 124. 

Counter2Loop: counts those ticks from 0 to 19999 (20,000 us = 20 ms), which is one 50 MHz PWM period.
- Using 15 bits is becasue 15 bits holds 0 to 32767, which fits 19999. 
The counters only provide timing. The potentiometer reading sets the pulse width, and a comparator drives 
the PWM output high while counter 2 is below that pulse width.

*/

// WIDTH: To see how many bits the counter has, I can reuse it 
module Counter_Z7 #( parameter WIDTH = 15)
    (   //Inputs
        input wire clk,
        input wire rst_n,
        input wire enable,
        input wire [WIDTH-1:0] max_count,
        //Outputs
        output reg [WIDTH-1:0] count,
        output wire at_max
    );
    //a continuous wire.
    assign at_max =(count ==max_count);
    
    //Reset is only checked on the clock edge. 
    always @(posedge clk) begin
        if(!rst_n)
            count <=0;
        else if (enable) begin
            if(at_max) count <=0;
            else count <=count+1;
      end  
   end 
endmodule
