`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 04:48:45 PM
// Design Name: 
// Module Name: zc_datapath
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


module zc_datapath(
    input clk,
    input initialize_accumulator,
    input signed [15:0] current_sample,
    input signed [15:0] previous_sample,
    input [10:0] zc_in,
    output reg [10:0] zc_out
    );
    
    localparam signed [16:0] THRESHOLD = 17'sd2;
    
    wire sign_compare;
    assign sign_compare = (current_sample[15] != previous_sample[15])
                      && (current_sample != 0)
                      && (previous_sample != 0);
    
    wire signed [16:0] sub_result;
    assign sub_result = current_sample - previous_sample;
    
    wire signed [16:0] abs_sub_result;
    assign abs_sub_result = (sub_result[16]) ? -sub_result : sub_result;
    
    wire thresh_check;
    assign thresh_check = (abs_sub_result >= THRESHOLD) ? 1'b1 : 0;
    
    wire zc_valid;
    assign zc_valid = sign_compare && thresh_check;
    
    always@(posedge clk) begin
        if (initialize_accumulator) begin
            zc_out <= 0;
        end
        else begin
            zc_out <= zc_valid + zc_in;
        end
    end
endmodule
