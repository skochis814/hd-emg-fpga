`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 06:05:52 PM
// Design Name: 
// Module Name: wl_ram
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


module wl_ram(
    input clk,
    input read_en,
    input [7:0] read_address,
    output reg [39:0] wl_out,
    
    input write_en,
    input [7:0] write_address,
    input [26:0] new_wl_in
    );
    
    reg [26:0] wl_ram [255:0];
    
    // Read operation
    always@(posedge clk) begin
        if (read_en) begin
            wl_out <= wl_ram[read_address];
        end
   end
   
   // Write operation
    always@(posedge clk) begin
        if (write_en) begin
            wl_ram[write_address] <= new_wl_in;
        end
    end
endmodule
