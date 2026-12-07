`timescale 1ns / 1ps
/*
Name: Antonio Anzora Jr

Project Name: TeleArm_Z7

Design Name: TOP_Z7

Summary of Design:
This module is to be able to read the XADC inputs where we will be carrying the 5 PWM outputs.

*/

module TOP_Z7(
    //125 MHz
    input wire clk,
    // PMOD Pins JA1 and JA7  - Base Potentiometer
    input wire vauxp14, vauxn14,
    // PMOD Pins JA2 and JA8 - Shoulder Potentiometer
    input wire vauxp7, vauxn7,
    // PMOD Pins JA3 and JA9 - Elbow Potentiometer
    input wire vauxp15, vauxn15,
    // PMOD Pins JA4 and JA10 - Wrist Potentiometer
    input wire vauxp6, vauxn6,
    // JC1 Gripper Button - Low when pressed
    input wire btn,
    // LD0 represents button is pressed
    // LD3 - LD1 represents the Base Potentiometer
    output wire [3:0] led,
    /*  [4]: Gripper = JE1
        [3]: Wrist = JE10
        [2]: Elbow = JE9
        [1]: Shoulder = JE8
        [0]: Base = JE7
    */
        output wire [4:0] servo_pin,
    // PS DDR and fixed I/O (fixed pins, no XDC needed)
    inout [14:0] DDR_addr,
    inout [2:0]  DDR_ba,
    inout        DDR_cas_n,
    inout        DDR_ck_n,
    inout        DDR_ck_p,
    inout        DDR_cke,
    inout        DDR_cs_n,
    inout [3:0]  DDR_dm,
    inout [31:0] DDR_dq,
    inout [3:0]  DDR_dqs_n,
    inout [3:0]  DDR_dqs_p,
    inout        DDR_odt,
    inout        DDR_ras_n,
    inout        DDR_reset_n,
    inout        DDR_we_n,
    inout        FIXED_IO_ddr_vrn,
    inout        FIXED_IO_ddr_vrp,
    inout [53:0] FIXED_IO_mio,
    inout        FIXED_IO_ps_clk,
    inout        FIXED_IO_ps_porb,
    inout        FIXED_IO_ps_srstb
    );

    
    //Power - On Reset
    reg [3:0] power_on = 4'd0;
    always @(posedge clk)
    if (power_on != 4'hF)
        power_on <=power_on+1;
    wire rst_n = (power_on==4'hF);
        
   // XADC in channel-sequencer mode, read over Dynamic Reconfiguration Port (DRP).
   // It's the XADC built-in read/write interface so that we can read its registers
    wire [15:0] do_out;
    wire drdy, eoc;
    wire [4:0] chan;
    
    XADC_WIZ u_xadc
    (
    .dclk_in(clk), .reset_in(~rst_n), .den_in(eoc), .dwe_in(1'b0), 
    .daddr_in({2'b00,chan}), .di_in(16'h0000), .do_out(do_out),
    .drdy_out(drdy), .vp_in(1'b0), .vn_in(1'b0),
    .vauxp14(vauxp14), .vauxn14(vauxn14), .vauxp7(vauxp7), .vauxn7(vauxn7),
    .vauxp15(vauxp15), .vauxn15(vauxn15), .vauxp6(vauxp6), .vauxn6(vauxn6),
    .channel_out(chan), .eoc_out(eoc), .alarm_out(), .eos_out(), .busy_out()
    );
    
    reg [4:0] ch_q = 5'd0;
    always @(posedge clk) 
        if (eoc) 
            ch_q <= chan;
           
    reg [14:0] acc0 =15'd0, acc1 =15'd0, acc2 =15'd0, acc3=15'd0;
    always @(posedge clk)
        if(drdy)
            case(ch_q)
                //VAUX14 Base
                5'h1E: acc0 <=acc0-(acc0 >>3)+do_out[15:4];
                //VAUX7 Shoulder
                5'h17: acc1 <=acc1-(acc1 >>3)+do_out[15:4];
                //VAUX15 Elbow
                5'h1F: acc2 <=acc2-(acc2 >>3)+do_out[15:4];
                //VAUX6 Wrist
                5'h16: acc3 <=acc3-(acc3 >>3)+do_out[15:4];
                default: ;
            endcase
    wire [11:0] f0 = acc0[14:3];
    wire [11:0] f1 = acc1[14:3];
    wire [11:0] f2 = acc2[14:3];
    wire [11:0] f3 = acc3[14:3];
           
    // Gripper Button Section:
    reg [1:0] sync =2'b11;
    always @(posedge clk) sync <= {sync[0], btn};
    reg [20:0] cnt = 21'd0;  
    reg stable =1'b1;
    always @(posedge clk) begin
        if (sync[1] ==stable)
            cnt<= 21'd0;
        else begin
            cnt<=cnt+1;
            if (cnt==21'd1_250_000) begin
                stable<= sync[1];
                cnt<=21'd0;
            end
        end
    end
    wire pressed =~stable;
    
    // pulse widths in microseconds
    /*
    us0 = base, comes from s0 and goes to p0
    us1 = shoulder, come from s1 and goes to p1
    us2 = elbow, comes from s2 and goes to p2
    us3 = wrist, comes from s3 and goes to p3
    us4 = gripper, comes from s4 and goes to p4
    */
    wire[14:0] us0, us1,us2,us3;
    //Base
    POT_Scaler_Z7 #(.MIN_US(15'd1300), .RANGE(15'd500)) s0 (.raw(f0), .pulse_us(us0));
    // Shoulder
    POT_Scaler_Z7 #(.MIN_US(15'd1300), .RANGE(15'd500)) s1 (.raw(f1), .pulse_us(us1));
    // Elbow
    POT_Scaler_Z7 #(.MIN_US(15'd1300), .RANGE(15'd500)) s2 (.raw(f2), .pulse_us(us2));
    // Wrist
    POT_Scaler_Z7 #(.MIN_US(15'd1300), .RANGE(15'd500)) s3 (.raw(f3), .pulse_us(us3));
    
    //Gripper BUtton: it will pick eiher of the two fixed pulse widths
    localparam [14:0] OPEN_US =15'd1400;
    localparam [14:0] CLOSE_US=15'd1600;
    wire [14:0] us4 = pressed ? CLOSE_US:OPEN_US;
    
    // FIVE 5 PWM running in PARALLEL
    // Base
    Servo_PWM_Z7 p0 (.clk(clk), .rst_n(rst_n), .pulse_us(us0), .pwm_out(servo_pin[0])); 
    // Shoulder
    Servo_PWM_Z7 p1 (.clk(clk), .rst_n(rst_n), .pulse_us(us1), .pwm_out(servo_pin[1])); 
    // Elbow
    Servo_PWM_Z7 p2 (.clk(clk), .rst_n(rst_n), .pulse_us(us2), .pwm_out(servo_pin[2]));
    // Wrist
    Servo_PWM_Z7 p3 (.clk(clk), .rst_n(rst_n), .pulse_us(us3), .pwm_out(servo_pin[3]));
    // Gripper
    Servo_PWM_Z7 p4 (.clk(clk), .rst_n(rst_n), .pulse_us(us4), .pwm_out(servo_pin[4]));
    // LD3 to LD1 = top 3 bits of the base pot, LD0 = button pressed
    assign led = {f0[11:9], pressed};
    
        // PS side: pot values and button state sent to the ARM over AXI GPIO
    wire [31:0] pots_a = {4'd0, f1, 4'd0, f0};
    wire [31:0] pots_b = {3'd0, pressed, f3, 4'd0, f2};

    TeleArmZ7_bd_wrapper u_ps (
        .DDR_addr(DDR_addr), .DDR_ba(DDR_ba), .DDR_cas_n(DDR_cas_n),
        .DDR_ck_n(DDR_ck_n), .DDR_ck_p(DDR_ck_p), .DDR_cke(DDR_cke),
        .DDR_cs_n(DDR_cs_n), .DDR_dm(DDR_dm), .DDR_dq(DDR_dq),
        .DDR_dqs_n(DDR_dqs_n), .DDR_dqs_p(DDR_dqs_p), .DDR_odt(DDR_odt),
        .DDR_ras_n(DDR_ras_n), .DDR_reset_n(DDR_reset_n), .DDR_we_n(DDR_we_n),
        .FIXED_IO_ddr_vrn(FIXED_IO_ddr_vrn), .FIXED_IO_ddr_vrp(FIXED_IO_ddr_vrp),
        .FIXED_IO_mio(FIXED_IO_mio), .FIXED_IO_ps_clk(FIXED_IO_ps_clk),
        .FIXED_IO_ps_porb(FIXED_IO_ps_porb), .FIXED_IO_ps_srstb(FIXED_IO_ps_srstb),
        .pots_a_tri_i(pots_a),
        .pots_b_tri_i(pots_b)
    );
    
endmodule
