`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 04:53:21 PM
// Design Name: 
// Module Name: wl_datapath_tb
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


module wl_datapath_tb(
    );
    reg clk = 0;
    reg initialize_accumulator = 0;
    reg signed [15:0] current_sample = 0;
    reg signed [15:0] previous_sample = 0;
    reg [38:0] wl_in = 0;

    wire [38:0] wl_out;

    wl_datapath dut (
        .clk(clk),
        .initialize_accumulator(initialize_accumulator),
        .current_sample(current_sample),
        .previous_sample(previous_sample),
        .wl_in(wl_in),
        .wl_out(wl_out)
    );

    always #5 clk = ~clk;

    initial begin

        // TEST 1: First sample initialization
        @(negedge clk);
        current_sample = 16'sd10;
        previous_sample = 16'sd0;
        wl_in = 39'd100;  // Old accumulator value

        @(negedge clk);
        initialize_accumulator = 1;

        @(negedge clk);
        #1;
        if (wl_out !== 39'd0)
            $display("FAIL: Initialization");
        else
            $display("PASS: Initialization");

        // TEST 2: Normal accumulation
        initialize_accumulator = 0;
        current_sample = 16'sd15;
        previous_sample = 16'sd10;
        wl_in = 39'd20;

        // First edge: register |15 - 10| = 5
        @(posedge clk);

        // Second edge: accumulate 20 + 5 = 25
        @(posedge clk);
        #1;

        if (wl_out !== 39'd25)
            $display("FAIL: Expected 25, got %d", wl_out);
        else
            $display("PASS: Normal accumulation");

        $finish;
    end
endmodule
