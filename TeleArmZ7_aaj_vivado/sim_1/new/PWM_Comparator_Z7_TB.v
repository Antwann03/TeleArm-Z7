`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: PWM_Comparator_Z7_TB

Summary of Design:
This module is a testbench that uses a small width of 4 bits so the output is easy to read.
We will set B to 5, sweeps A from 0 to 9, and checks that PWM is high only while A is below B
(A=0 to 4) and low for A =5 and above.
It will then repeat with B=0(PWM will never be high) and B=9 (will be high until the last A)

*/

module PWM_Comparator_Z7_TB();
    reg [3:0] A= 0;
    reg[3:0] B=0;
    wire PWM;
    
    integer error= 0;
    integer i;
    integer j;
    reg expected;
    
    PWM_Comparator_Z7 #(.WIDTH(4)) UUT
    (
    .A(A), .B(B), .PWM(PWM)
    );
    
    initial begin
        for (j=0;j<3;j=j+1) begin
            // Test 1: Choosing three pulse width such as 5,0,9
            if(j==0) B=4'd5;
            if(j==1) B=4'd0;
            if(j==2) B=4'd9;
            
            for (i=0; i<10;i=i+1) begin
                A=i;
                #1;
                expected =(i<B);
                if (PWM !== expected) begin
                    $display("FAILED: B =%0d A=%0d PWM=%b (expected %b)",B,A,PWM,expected);
                    error=error+1;
                end else
                    $display("PASSED: B =%0d A=%0d PWM=%b", B,A,PWM);
            end                  
        end
        
        if (error==0)
            $display("TEST PASSED");
        else
            $display("%0d TEST(S) FAILED",error);
        $finish;    
    end       
endmodule
