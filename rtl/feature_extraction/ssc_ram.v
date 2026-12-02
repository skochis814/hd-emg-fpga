`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 06:13:14 PM
// Design Name: 
// Module Name: ssc_ram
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


module ssc_ram(
    input clk,
    input read_en,
    input [7:0] read_address,
    output reg [10:0] ssc_out,
    
    input write_en,
    input [7:0] write_address,
    input [10:0] new_ssc_in
    );
    
    reg [10:0] ssc_ram [255:0];
    
    // Read operation
    always@(posedge clk) begin
        if (read_en) begin
            ssc_out <= ssc_ram[read_address];
        end
   end
   
   // Write operation
    always@(posedge clk) begin
        if (write_en) begin
            ssc_ram[write_address] <= new_ssc_in;
        end
    end
endmodule
