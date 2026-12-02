`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 01:41:45 PM
// Design Name: 
// Module Name: feature_read_interface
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


module feature_read_interface(
    input clk,
    input reset,
    input start,
    input [40:0] rms_in,
    input [26:0] wl_in,
    input [10:0] zc_in,
    input [10:0] ssc_in,
    
    output reg read_done,
    output reg feature_valid,
    output reg read_en,
    output [7:0] read_address,
    output [40:0] rms_out,
    output [26:0] wl_out,
    output [10:0] zc_out,
    output [10:0] ssc_out
    );
    
    reg [7:0] count;
    assign read_address = count;
    always@(posedge clk or negedge reset) begin
        if (~reset) begin
            count <= 0;
        end
        else if (read_en) begin
            count <= count + 1'b1;
        end
    end
    
    always@(posedge clk or negedge reset) begin
        if (~reset) begin
            read_en <= 0;
        end
        else if (start) begin
            read_en <= 1;
        end
        else if (count == 255) begin
            read_en <= 0;
        end
    end
    
    always @(posedge clk or negedge reset) begin
        if (~reset) begin
            feature_valid <= 0;
            read_done <= 0;
        end
        else begin
            feature_valid <= read_en;
            read_done <= read_en && (count == 8'd255);
        end
    end
    
    assign rms_out = rms_in;
    assign wl_out = wl_in;
    assign zc_out = zc_in;
    assign ssc_out = ssc_in;

endmodule
