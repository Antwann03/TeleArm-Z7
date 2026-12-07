`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: Counter_Z7_TB

Summary of Design: 
This module is a testbench that uses a small max_count of 4 so the output is easy to read. It checks that
count is 0 after reset, that count goes 0 to 4 and wraps with at_max high onoy at 4, and the count holds
its value while enable is low.
*/

module Counter_Z7_TB();
    reg clk =0;
    reg rst_n =0;
    reg enable =0;
    wire [3:0] count;
    wire at_max;
    
    integer error=0;
    integer i;
    
    reg[3:0] expected;
    reg[3:0] held;
    
    Counter_Z7 #(.WIDTH(4)) UUT
    (.clk(clk), .rst_n(rst_n), .enable(enable),
     .count(count), .at_max(at_max),
     .max_count(4'd4));
     
     always #4 clk = ~clk;
     
     initial begin
     // Test 1: THis is where the reset is, but it must be 0
     for (i = 0; i<2; i=i+1)
        @(posedge clk);
        #5;
     if (count !== 0) begin
        $display("FAILED: count=%0d after reset", count);
        error = error +1;
        end
     else $display("PASSED: count =0 after rest");
     //Test 2: Thhis should enable the count from 0 to 4 and at_max high only at 4
     rst_n = 1;
     enable=1;
     for(i=0;i<12;i=i+1) begin
        expected =i%5;
        if (count !== expected || at_max !== (expected ==4)) begin
            $display("FAILED: step%0d: at_max%b (expected count=%0d)",i,count,at_max,expected);
            error = error+1;
        end else
            $display("PASSED: step%0d: count=at_max%b",i,count,at_max);
        @(posedge clk);
        #5;
     end 
     //Test 3: This is where we check that the enable is off, so the count moust hold its value
     enable =0;
     held=count;
     for (i=0; i <4; i=i+1)
        @(posedge clk);
        #5;
     if (count !== held) begin
        $display("FAIL count changed while enable =0");
        error = error +1;
        end
     else $display("PASS count holds at %0d while enable =0", count);
     if (error ==0) 
        $display("ALL Test Passed");
     else
        $display("%0d TEST(S) Failed", error);
        $finish;
     end
endmodule
