`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 04:57:15 PM
// Design Name: 
// Module Name: input_top_tb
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


module input_top_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg signed [15:0] data_in = 0;
    reg write_en = 0;

    wire full;
    wire sample_valid;
    wire [7:0] channel_id;
    wire signed [15:0] data_out;

    input_top dut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_en(write_en),
        .full(full),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .data_out(data_out)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin

        #100;
        reset = 1;

        repeat (10) @(negedge clk);

        // Send two complete rounds of samples
        for (i = 0; i < 512; i = i + 1) begin
            @(negedge clk);

            while (full)
                @(negedge clk);

            data_in = i;
            write_en = 1;
        end

        @(negedge clk);
        write_en = 0;

        repeat (50) @(negedge clk);

        $finish;
    end

endmodule
