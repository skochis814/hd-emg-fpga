`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 04:42:13 PM
// Design Name: 
// Module Name: input_top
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


module input_top(
    input clk,
    input reset,
    input write_en,
    input signed [15:0] data_in,
    output full,
    output sample_valid,
    output [7:0] channel_id,
    output signed [15:0] data_out
    );
    
    wire empty, fifo_valid;
    wire signed [15:0] fifo_data_out;
    input_fifo input_fifo_inst(
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_en(write_en),
        .read_en(read_en),
        .data_out(fifo_data_out),
        .empty(empty),
        .full(full),
        .valid(fifo_valid)
        );
    
    wire read_en;
    sample_controller sample_control_inst(
        .clk(clk),
        .reset(reset),
        .data_in(fifo_data_out),
        .empty(empty),
        .valid(fifo_valid),
        .read_en(read_en),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .data_out(data_out)
        );
    
endmodule
