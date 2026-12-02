`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 06:22:32 PM
// Design Name: 
// Module Name: ssc_datapath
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


module ssc_datapath(
    input clk,
    input initialize_ssc,
    input signed [15:0] current_sample,
    input signed [15:0] previous_sample,
    input signed [15:0] older_sample,
    input [10:0] ssc_in,
    output reg [10:0] ssc_out
    );
    
    localparam signed [16:0] THRESHOLD = 17'sd2;
    
    wire signed [16:0] diff1, diff2;
    wire sign_compare;
    assign diff1 = previous_sample - older_sample;
    assign diff2 = previous_sample - current_sample;
    assign sign_compare = (diff1[16] == diff2[16])
                      && (diff1 != 0)
                      && (diff2 != 0);
    
    wire signed [16:0] abs_diff1, abs_diff2;
    wire thresh_check;
    assign abs_diff1 = (diff1[16]) ? -diff1 : diff1;
    assign abs_diff2 = (diff2[16]) ? -diff2 : diff2;
    assign thresh_check = ((abs_diff1 >= THRESHOLD) | (abs_diff2 >= THRESHOLD)) ? 1'b1 : 0;
    

    always@(posedge clk) begin
        if (initialize_ssc) begin
            ssc_out <= 0;
        end
        else begin
            ssc_out <= (sign_compare && thresh_check) + ssc_in;
        end
    end
    
endmodule
