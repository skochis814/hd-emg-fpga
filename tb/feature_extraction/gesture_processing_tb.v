`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 08:48:02 PM
// Design Name: 
// Module Name: gesture_processing_tb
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


module gesture_processing_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg feature_valid = 0;

    reg [20:0] rms_in = 0;
    reg [26:0] wl_in = 0;
    reg [10:0] zc_in = 0;
    reg [10:0] ssc_in = 0;

    reg signed [13:0] rms_weight = 0;
    reg signed [10:0] wl_weight = 0;
    reg signed [8:0] zc_weight = 0;
    reg signed [8:0] ssc_weight = 0;
    reg signed [19:0] bias = 0;

    wire signed [47:0] score;
    wire score_valid;

    gesture_processing dut (
        .clk(clk),
        .reset(reset),
        .feature_valid(feature_valid),
        .rms_in(rms_in),
        .wl_in(wl_in),
        .zc_in(zc_in),
        .ssc_in(ssc_in),
        .rms_weight(rms_weight),
        .wl_weight(wl_weight),
        .zc_weight(zc_weight),
        .ssc_weight(ssc_weight),
        .bias(bias),
        .score(score),
        .score_valid(score_valid)
    );

    always #5 clk = ~clk;

    initial begin
        #20;
        reset = 1;

        @(negedge clk);

        rms_in = 10;
        wl_in  = 20;
        zc_in  = 3;
        ssc_in = 4;

        rms_weight = 2;
        wl_weight  = -3;
        zc_weight  = 4;
        ssc_weight = -2;
        bias = 5;

        feature_valid = 1;

        // Process all 256 channels
        repeat (256) @(negedge clk);

        feature_valid = 0;

        // Allow pipeline to finish
        repeat (10) @(negedge clk);

        $finish;
    end

endmodule
