`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 04:33:54 PM
// Design Name: 
// Module Name: wl_datapath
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


module wl_datapath(
    input clk,
    input initialize_accumulator,
    input signed [15:0] current_sample,
    input signed [15:0] previous_sample,
    input [26:0] wl_in,
    output reg [26:0] wl_out
    );
    
    // wire is for executing combinational logic
    wire [16:0] abs_sub_result;
    wire signed [16:0] sub_result;
    
    assign sub_result = current_sample - previous_sample;
    assign abs_sub_result = (sub_result[16]) ? -sub_result : sub_result;
                                      
    always@(posedge clk) begin
        if (initialize_accumulator) begin
            wl_out <= 0;
        end
        else begin
            wl_out <= abs_sub_result + wl_in;
        end
    end
    
endmodule
