`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/23/2026 04:03:09 PM
// Design Name: 
// Module Name: rms_pingpong_tb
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


module rms_pingpong_tb(

    );


    reg clk = 0;
    reg reset = 0;
    reg signed [15:0] sample_in = 0;
    reg buff_select = 0;

    reg read_en = 0;
    reg [7:0] read_address = 0;
    reg write_en = 0;
    reg [7:0] write_address = 0;
    reg initialize_accumulator = 0;

    reg classifier_read_en = 0;
    reg [7:0] classifier_read_address = 0;

    wire [40:0] classifier_rms_out;
    wire [40:0] rms_out;

    always #5 clk = ~clk;

    rms_integration dut (
        .clk(clk),
        .reset(reset),
        .sample_in(sample_in),
        .buff_select(buff_select),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_accumulator(initialize_accumulator),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_rms_out(classifier_rms_out),
        .rms_out(rms_out)
    );

    // Send one sample through the existing RMS pipeline
    task send_sample;
        input signed [15:0] value;
        input initialize;
        begin
            @(negedge clk);
            sample_in = value;
            read_en = 1;

            @(negedge clk);
            read_en = 0;
            initialize_accumulator = initialize;

            @(negedge clk);
            initialize_accumulator = 0;
            write_en = 1;

            @(negedge clk);
            write_en = 0;

            repeat (2) @(negedge clk);
        end
    endtask

    initial begin
        repeat (3) @(negedge clk);
        reset = 1;

        // Window A
        buff_select = 0;
        send_sample(16'sd1, 1);
        send_sample(16'sd2, 0);
        send_sample(16'sd3, 0);
        send_sample(16'sd4, 0);

        // Window B
        buff_select = 1;
        send_sample(16'sd5, 1);
        send_sample(16'sd6, 0);
        send_sample(16'sd7, 0);
        send_sample(16'sd8, 0);

        repeat (5) @(negedge clk);
        $finish;
    end

endmodule

