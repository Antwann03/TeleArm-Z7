`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: POT_Scaler_Z7_TB

Summary of Design:
This module will be a testbench for the POT_Scaer_Z7 where it drives raw=0,2048, and 4095. It will also
chceck that pulse_us is 1300,1550, and 1799.

Note: Since the POT_Scaler_Z7 is combinational we WONT need a clk.
*/

module POT_Scaler_Z7_TB(); 

    reg [11:0] raw;
    wire [14:0] pulse_us;
    integer i =0;
    integer expected=0;
    integer error =0;   
    POT_Scaler_Z7 UUT
        (
            .raw(raw), .pulse_us(pulse_us)
        );
    
    initial begin
        for (i =0; i<3; i=i+1) begin
            if(i==0) begin
                raw=0;
                expected =1300;
            end
            else if(i==1) begin
                raw =2048;
                expected = 1550;
            end
            else if(i==2) begin
                raw=4095;
                expected = 1799;      
            end
            #1;
            
            if (pulse_us !== expected) begin
                $display("FAILED: raw=%0d pulse_us=%0d expected=%0d", raw,pulse_us,expected);
            error=error+1;
            end 
            else
                $display("PASSED: raw=%0d pulse_us=%0d", raw,pulse_us);
            end    
        if (error==0)
            $display("TEST PASSED");
        else
            $display("%0d TEST(S) FAILED",error);
        $finish;
    end    
endmodule
