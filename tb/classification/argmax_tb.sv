`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 01:44:15 PM
// Design Name: 
// Module Name: argmax_tb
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


module argmax_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg argmax_start = 0;
    reg signed [47:0] score [0:33];

    wire [5:0] gesture_id;
    wire argmax_done;

    argmax dut (
        .clk(clk),
        .reset(reset),
        .argmax_start(argmax_start),
        .score(score),
        .gesture_id(gesture_id),
        .argmax_done(argmax_done)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin

        // Initialize each score to its gesture ID
        for (i = 0; i < 34; i = i + 1)
            score[i] = i;

        #20;
        reset = 1;

        @(negedge clk);
        argmax_start = 1;

        @(negedge clk);
        argmax_start = 0;

        // Allow pipeline to finish
        repeat (10) @(negedge clk);

        $finish;
    end

endmodule
