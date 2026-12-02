`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 01:19:54 PM
// Design Name: 
// Module Name: input_fifo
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


module input_fifo(
    input clk,
    input reset,
    input signed [15:0] data_in,
    input write_en,
    input read_en,
    output signed [15:0] data_out,
    output empty,
    output full,
    output valid
    );
    
    fifo_generator_0 input_buff(
      .clk(clk),      // input wire clk
      .srst(~reset),      // input wire rst
      .din(data_in),      // input wire [15 : 0] din
      .wr_en(write_en),  // input wire wr_en
      .rd_en(read_en),  // input wire rd_en
      .dout(data_out),    // output wire [15 : 0] dout
      .full(full),    // output wire full
      .empty(empty),
      .valid(valid)  // output wire empty
      );           
    
endmodule
