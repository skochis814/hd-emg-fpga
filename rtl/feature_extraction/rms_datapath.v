`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 06:18:00 PM
// Design Name: 
// Module Name: rms_datapath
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


module rms_datapath(
    input clk,
    input initialize_accumulator,
    input signed [15:0] sample_in,
    input [40:0] rms_in,
    output reg [40:0] rms_out
    );
   
    reg [31:0] mult_result;
    always@(posedge clk) begin
        mult_result <= (sample_in * sample_in);
        if (initialize_accumulator) begin
            rms_out <= mult_result;
        end
        else begin
            rms_out <= rms_in + mult_result;
        end
    end
endmodule
