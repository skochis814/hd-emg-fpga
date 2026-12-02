`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/23/2026 02:20:31 PM
// Design Name: 
// Module Name: feature_engine_top_full_window_tb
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


module feature_engine_top_full_window_tb(

    );
    reg clk = 0;
    reg reset = 0;
    reg sample_valid = 0;
    reg [7:0] channel_id = 0;
    reg signed [15:0] sample_in = 0;

    wire [40:0] rms_out;
    wire [38:0] wl_out;
    wire [10:0] zc_out, ssc_out;
    wire window_done;

    always #5 clk = ~clk;

    feature_engine_top dut (
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .sample_in(sample_in),
        .rms_out(rms_out),
        .wl_out(wl_out),
        .zc_out(zc_out),
        .ssc_out(ssc_out),
        .window_done(window_done)
    );

    integer round_num;
    integer ch;

    initial begin
        repeat (3) @(negedge clk);
        reset = 1;

        // First complete window: 1536 rounds
        for (round_num = 0; round_num < 1536; round_num = round_num + 1) begin
            for (ch = 0; ch < 256; ch = ch + 1) begin
                @(negedge clk);
                sample_valid = 1;
                channel_id = ch;
                sample_in = (ch == 0) ? 16'sd10 : 16'sd0;
            end
        end

        // Second window: first four rounds
        // No reset or pause between windows
        for (round_num = 0; round_num < 4; round_num = round_num + 1) begin
            for (ch = 0; ch < 256; ch = ch + 1) begin
                @(negedge clk);
                sample_valid = 1;
                channel_id = ch;
                sample_in = (ch == 0) ? 16'sd10 : 16'sd0;
            end
        end

        @(negedge clk);
        sample_valid = 0;

        repeat (6) @(negedge clk);


        $finish;
    end

endmodule
