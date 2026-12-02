`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 02:05:25 PM
// Design Name: 
// Module Name: sample_controller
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


module sample_controller(
    input clk,
    input reset,
    input signed [15:0] data_in,
    input empty,
    input valid,
    output read_en,
    output reg sample_valid,
    output reg [7:0] channel_id = 0,
    output reg signed [15:0] data_out
    );
    
    assign read_en = ~empty;
    
    reg [7:0] channel_count = 0;
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            channel_count <= 0;
            channel_id <= 0;
            data_out <= 0;
            sample_valid <= 0;
        end
        else begin
            sample_valid <= valid;
    
            if (valid) begin
                data_out <= data_in;
                channel_id <= channel_count;
                channel_count <= channel_count + 1'b1;
            end
        end
    end
    
    
    
endmodule
