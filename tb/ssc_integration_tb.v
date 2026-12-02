`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 05:45:39 PM
// Design Name: 
// Module Name: ssc_integration_tb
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


module ssc_integration_tb(

    );
    reg clk = 0;
    reg reset = 0;
    reg sample_valid = 0;
    reg [7:0] channel_id = 0;
    reg first_sample = 0;
    reg second_sample = 0;
    reg signed [15:0] sample_in = 0;

    wire [10:0] ssc_out;
    wire [7:0] write_address;
    wire write_en;

    // 10 ns clock period
    always #5 clk = ~clk;

    ssc_integration dut (
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .second_sample(second_sample),
        .sample_in(sample_in),
        .ssc_out(ssc_out),
        .write_address(write_address),
        .write_en(write_en)
    );


    integer round_num;
    integer ch;
    
    initial begin
        // Initial conditions
        reset = 0;
        sample_valid = 0;
        channel_id = 0;
        sample_in = 0;
        first_sample = 0;
        second_sample = 0;
    
        repeat (3) @(negedge clk);
        reset = 1;
    
        // Four rounds of 256 channels
        for (round_num = 0; round_num < 4; round_num = round_num + 1) begin
            for (ch = 0; ch < 256; ch = ch + 1) begin
    
                @(negedge clk);
    
                sample_valid = 1;
                channel_id = ch;
                first_sample = (round_num == 0);
                second_sample = (round_num == 1);
    
                // Channel 0: 0 -> 10 -> 0 -> 10
                if (ch == 0) begin
                    case (round_num)
                        0: sample_in = 16'sd0;
                        1: sample_in = 16'sd10;
                        2: sample_in = 16'sd0;
                        3: sample_in = 16'sd10;
                    endcase
                end
    
                // Channel 1: 5 -> 15 -> 25 -> 15
                else if (ch == 1) begin
                    case (round_num)
                        0: sample_in = 16'sd5;
                        1: sample_in = 16'sd15;
                        2: sample_in = 16'sd25;
                        3: sample_in = 16'sd15;
                    endcase
                end
    
                // Remaining channels: constant input
                else begin
                    sample_in = 16'sd10;
                end
    
            end
        end
    
        // Stop streaming after final sample is captured
        @(negedge clk);
        sample_valid = 0;
        first_sample = 0;
        second_sample = 0;
    
        // Allow pipeline to finish
        repeat (6) @(negedge clk);
    
        $finish;
    end



endmodule

