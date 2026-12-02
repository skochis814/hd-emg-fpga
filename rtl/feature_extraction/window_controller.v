`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 08:33:56 PM
// Design Name: 
// Module Name: window_controller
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


module window_controller(
    input clk,
    input reset,
    input sample_valid,
    input [7:0] channel_id,
    output first_sample,
    output second_sample,
    output reg window_done,
    output reg buff_select    
    );
    
    reg [10:0] count;
    always@(posedge clk or negedge reset) begin
        if (~reset) begin
            count <= 0;
            window_done <= 0;
            buff_select <= 0;
        end
        else begin
            window_done <= sample_valid && (channel_id == 8'd255) && (count == 11'd1535);
        
            if (sample_valid && channel_id == 8'd255) begin
                if (count == 11'd1535) begin
                    count <= 0;
                    buff_select <= ~buff_select;
                end
                else begin
                    count <= count + 1'b1;
                end
            end
        end
    end
    
    assign first_sample = sample_valid && (count == 0);
    assign second_sample = sample_valid && (count == 1);
    
    // window_done asserts when the last sample in the window arrives, 
    // still need to account for final RAM write to finish
    
endmodule
