`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 05:52:35 PM
// Design Name: 
// Module Name: rms_ram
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


module rms_ram(
    input clk,
    input [40:0] new_rms_in,
    input [7:0] write_address,
    input write_en,
    
    input [7:0] read_address,
    input read_en,
    output reg [40:0] rms_out
    );
    
    reg [40:0] rms_ram [255:0];
    
    // Read operation
    always@(posedge clk) begin
        if (read_en) begin
            rms_out <= rms_ram[read_address];
        end
    end
    
    // Write operation
    always@(posedge clk) begin
        if (write_en) begin
            rms_ram[write_address] <= new_rms_in;
        end
    end
endmodule
