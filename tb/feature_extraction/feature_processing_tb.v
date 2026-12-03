`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 04:49:25 PM
// Design Name: 
// Module Name: feature_processing_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module feature_processing_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg feature_valid_in = 0;

    reg [40:0] rms_in = 0;
    reg [38:0] wl_in = 0;
    reg [10:0] zc_in = 0;
    reg [10:0] ssc_in = 0;

    wire [20:0] rms_out;
    wire [38:0] wl_out;
    wire [10:0] zc_out;
    wire [10:0] ssc_out;
    wire feature_valid_out;

    feature_processing dut (
        .clk(clk),
        .reset(reset),
        .feature_valid_in(feature_valid_in),
        .rms_in(rms_in),
        .wl_in(wl_in),
        .zc_in(zc_in),
        .ssc_in(ssc_in),
        .rms_out(rms_out),
        .wl_out(wl_out),
        .zc_out(zc_out),
        .ssc_out(ssc_out),
        .feature_valid_out(feature_valid_out)
    );

    always #5 clk = ~clk;

    initial begin
        repeat (3) @(negedge clk);
        reset = 1;

        @(negedge clk);
        feature_valid_in = 1;
        rms_in = 100;
        wl_in = 10;
        zc_in = 1;
        ssc_in = 5;

        @(negedge clk);
        rms_in = 400;
        wl_in = 20;
        zc_in = 2;
        ssc_in = 6;

        @(negedge clk);
        rms_in = 900;
        wl_in = 30;
        zc_in = 3;
        ssc_in = 7;

        @(negedge clk);
        rms_in = 1600;
        wl_in = 40;
        zc_in = 4;
        ssc_in = 8;

        @(negedge clk);
        feature_valid_in = 0;
        rms_in = 0;
        wl_in = 0;
        zc_in = 0;
        ssc_in = 0;

        repeat (30) @(negedge clk);

        $finish;
    end

endmodule
