`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 05:33:13 PM
// Design Name: 
// Module Name: history_RAM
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


module history_ram(
    input clk,
    input [7:0] read_address,
    input read_en,
    output reg signed [15:0] prev_sample,
    output reg signed [15:0] older_sample,
    
    input [7:0] write_address,
    input write_en,
    input signed [15:0] new_sample,
    input signed [15:0] prev_sample_in
    );
    
    
    reg [31:0] history_ram [255:0]; // prev sample = least sig 16 bits, older sample = most sig 16 bits
    
    // Read opertation
    always@(posedge clk) begin
        if (read_en) begin
            older_sample <= history_ram[read_address][31:16];
            prev_sample <= history_ram[read_address][15:0];
        end
    end
    
    
    // Write operation
    always@(posedge clk) begin
        if (write_en) begin
            history_ram[write_address][31:16] <= prev_sample_in;
            history_ram[write_address][15:0] <= new_sample;
        end
    end
    
endmodule
