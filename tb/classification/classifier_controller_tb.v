`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 12:30:17 PM
// Design Name: 
// Module Name: classifier_controller_tb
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


module classifier_controller_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg features_ready = 0;
    reg feature_valid = 0;
    reg score_valid = 0;
    reg argmax_done = 0;

    wire read_start;
    wire [7:0] weight_address;
    wire weight_read_en;
    wire gesture_valid;
    wire argmax_start;

    classifier_controller dut (
        .clk(clk),
        .reset(reset),
        .features_ready(features_ready),
        .feature_valid(feature_valid),
        .score_valid(score_valid),
        .argmax_done(argmax_done),
        .read_start(read_start),
        .weight_address(weight_address),
        .weight_read_en(weight_read_en),
        .gesture_valid(gesture_valid),
        .argmax_start(argmax_start)
    );

    always #5 clk = ~clk;

    initial begin
        #20;
        reset = 1;

        // Feature engine completes window
        @(negedge clk);
        features_ready = 1;

        @(negedge clk);
        features_ready = 0;

        // Simulate feature read and processing latency
        repeat (23) @(negedge clk);

        // Stream 256 processed channels
        feature_valid = 1;

        repeat (256) @(negedge clk);

        feature_valid = 0;

        // Allow gesture processing pipeline to finish
        repeat (5) @(negedge clk);

        score_valid = 1;

        @(negedge clk);
        score_valid = 0;

        // Simulate argmax processing
        repeat (10) @(negedge clk);

        argmax_done = 1;

        @(negedge clk);
        argmax_done = 0;

        repeat (5) @(negedge clk);

        $finish;
    end

endmodule
