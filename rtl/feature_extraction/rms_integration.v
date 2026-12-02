`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 04:10:08 PM
// Design Name: 
// Module Name: rms_integration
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



module rms_integration(
    input clk,
    input reset,
    input signed [15:0] sample_in,
    input buff_select,

    input read_en,
    input [7:0] read_address,
    input write_en,
    input [7:0] write_address,
    input initialize_accumulator,

    // ADDED: Classifier reads the inactive bank
    input classifier_read_en,
    input [7:0] classifier_read_address,
    output [40:0] classifier_rms_out,

    output [40:0] rms_out
    );

    // ADDED: Delay bank selection to match the write pipeline.
    // buff_select identifies the bank at the input/read stage.
    reg buff_d1, buff_d2;

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            buff_d1 <= 0;
            buff_d2 <= 0;
        end
        else begin
            buff_d1 <= buff_select;
            buff_d2 <= buff_d1;
        end
    end

    // FIXED: Writes use the delayed bank selection.
    // This prevents the final samples of one window
    // from being written into the next window's bank.
    wire write_en1 = !buff_d2 && write_en;
    wire write_en2 =  buff_d2 && write_en;

    // ADDED: Each bank has its own read enable and address.
    // The active bank is read by the feature engine.
    // The inactive bank is read by the classifier.
    wire read_en1 = buff_select
                  ? classifier_read_en : read_en;

    wire read_en2 = buff_select
                  ? read_en : classifier_read_en;

    wire [7:0] read_address1 = buff_select
                            ? classifier_read_address : read_address;

    wire [7:0] read_address2 = buff_select
                            ? read_address : classifier_read_address;

    wire [40:0] rms_ram_out1, rms_ram_out2;

    // FIXED: Your original declaration was only 1 bit wide.
    // Select the bank corresponding to the registered RAM read.
    wire [40:0] rms_ram_out =
        buff_d1 ? rms_ram_out2 : rms_ram_out1;

    // ADDED: Classifier receives data from the opposite bank.
    // buff_d1 aligns selection with the synchronous RAM output.
    assign classifier_rms_out =
        buff_d1 ? rms_ram_out1 : rms_ram_out2;

    rms_ram rms_ram_inst1(
        .clk(clk),
        .new_rms_in(rms_out),
        .write_address(write_address),
        .write_en(write_en1),
        .read_address(read_address1),
        .read_en(read_en1),
        .rms_out(rms_ram_out1)
    );

    rms_ram rms_ram_inst2(
        .clk(clk),
        .new_rms_in(rms_out),
        .write_address(write_address),
        .write_en(write_en2),
        .read_address(read_address2),
        .read_en(read_en2),
        .rms_out(rms_ram_out2)
    );

    // UNCHANGED: Both banks share the same RMS datapath.
    rms_datapath rms_data_inst(
        .clk(clk),
        .initialize_accumulator(initialize_accumulator),
        .sample_in(sample_in),
        .rms_in(rms_ram_out),
        .rms_out(rms_out)
    );

endmodule
