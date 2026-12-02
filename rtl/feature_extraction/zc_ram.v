`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 06:14:56 PM
// Design Name: 
// Module Name: zc_ram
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


module zc_ram(
    input clk,
    input read_en,
    input [7:0] read_address,
    output reg [10:0] zc_out,
    
    input write_en,
    input [7:0] write_address,
    input [10:0] new_zc_in
    );
    
    reg [10:0] zc_ram [255:0];
    
    // Read operation
    always@(posedge clk) begin
        if (read_en) begin
            zc_out <= zc_ram[read_address];
        end
   end
   
   // Write operation
    always@(posedge clk) begin
        if (write_en) begin
            zc_ram[write_address] <= new_zc_in;
        end
    end
endmodule
