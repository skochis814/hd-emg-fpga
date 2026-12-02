`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 04:29:30 PM
// Design Name: 
// Module Name: rms_integration_tb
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


module rms_integration_tb(

    );
    
    reg clk = 0;
    reg reset = 0;
    reg sample_valid;
    reg [7:0] channel_id;
    reg first_sample;
    reg signed [15:0] sample_in;
    
    wire [40:0] rms_out;
    wire [7:0] write_address;
    wire write_en;
    
    rms_integration dut(
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .sample_in(sample_in),
        .rms_out(rms_out),
        .write_address(write_address),
        .write_en(write_en)
        );
        
    always #5 clk = ~clk;
    
    initial begin
        // TEST 1: Reset
        // Active-low reset
        reset = 0;
        sample_valid = 0;

        repeat(3) @(negedge clk);
        reset = 1;

        // TEST 2: First sample, channel 0
        // Expected: 3^2 = 9
        @(negedge clk);
        sample_valid = 1;
        channel_id = 0;
        sample_in = 16'sd3;
        first_sample = 1;

        @(negedge clk);
        sample_valid = 0;
        first_sample = 0;

        // Allow pipeline to finish
        repeat(4) @(negedge clk);

        // TEST 3: Normal accumulation, channel 0
        // Expected: 9 + 4^2 = 25
        sample_valid = 1;
        channel_id = 0;
        sample_in = 16'sd4;
        first_sample = 0;

        @(negedge clk);
        sample_valid = 0;

        repeat(4) @(negedge clk);

        // TEST 4: Multiple channels
        // Channel 1: 5^2 = 25
        // Channel 2: (-3)^2 = 9

        sample_valid = 1;
        channel_id = 1;
        sample_in = 16'sd5;
        first_sample = 1;

        @(negedge clk);
        channel_id = 2;
        sample_in = -16'sd3;
        first_sample = 1;

        @(negedge clk);
        sample_valid = 0;
        first_sample = 0;

        repeat(4) @(negedge clk);

        // TEST 5: Consecutive valid samples
        // Channel 3: 2^2 = 4
        // Channel 4: 6^2 = 36
        // Channel 5: 7^2 = 49

        sample_valid = 1;
        first_sample = 1;

        channel_id = 3;
        sample_in = 16'sd2;

        @(negedge clk);
        channel_id = 4;
        sample_in = 16'sd6;

        @(negedge clk);
        channel_id = 5;
        sample_in = 16'sd7;

        @(negedge clk);
        sample_valid = 0;
        first_sample = 0;

        repeat(4) @(negedge clk);

        // TEST 6: Invalid sample between valid samples
        // Channel 6: 4^2 = 16
        // Invalid sample should NOT be written
        // Channel 7: 8^2 = 64

        sample_valid = 1;
        first_sample = 1;
        channel_id = 6;
        sample_in = 16'sd4;

        @(negedge clk);
        sample_valid = 0;
        channel_id = 100;
        sample_in = 16'sd99;

        @(negedge clk);
        sample_valid = 1;
        channel_id = 7;
        sample_in = 16'sd8;

        @(negedge clk);
        sample_valid = 0;
        first_sample = 0;

        repeat(5) @(negedge clk);

        $finish;
    end
endmodule
