`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 09:17:43 PM
// Design Name: 
// Module Name: wl_integration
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


module wl_integration(
    input clk,
    input reset,
    input signed [15:0] current_sample,
    input signed [15:0] previous_sample,
    input buff_select,
    
    input read_en,
    input [7:0] read_address,
    input write_en,
    input [7:0] write_address,
    input initialize_accumulator,
    
    input classifier_read_en,
    input [7:0] classifier_read_address,
    output [26:0] classifier_wl_out,
    
    output [26:0] wl_out
    );

    reg buff_d1, buff_d2;
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            buff_d1 <= 0;
            buff_d2 <= 0;
        end
        else begin
            buff_d1 <= buff_select;
            buff_d2 <= buff_d1;
        end
    end

    wire write_en1 = !buff_d2 && write_en;
    wire write_en2 =  buff_d2 && write_en;
    
    wire read_en1 = buff_select
                  ? classifier_read_en : read_en;

    wire read_en2 = buff_select
                  ? read_en : classifier_read_en;

    wire [7:0] read_address1 = buff_select
                            ? classifier_read_address : read_address;

    wire [7:0] read_address2 = buff_select
                            ? read_address : classifier_read_address;

    wire [38:0] wl_ram_out1, wl_ram_out2;
    
    wire [38:0] wl_ram_out =
        buff_d1 ? wl_ram_out2 : wl_ram_out1;
        
    assign classifier_wl_out =
        buff_d1 ? wl_ram_out1 : wl_ram_out2;    
        
    wl_ram wl_ram_inst1(
        .clk(clk),
        .read_en(read_en1),
        .read_address(read_address1),
        .write_en(write_en1),
        .write_address(write_address),
        .new_wl_in(wl_out),
        .wl_out(wl_ram_out1)
        );
        
    wl_ram wl_ram_inst2(
        .clk(clk),
        .read_en(read_en2),
        .read_address(read_address2),
        .write_en(write_en2),
        .write_address(write_address),
        .new_wl_in(wl_out),
        .wl_out(wl_ram_out2)
        );
        
        
    wl_datapath wl_data_inst(
        .clk(clk),
        .initialize_accumulator(initialize_accumulator),
        .current_sample(current_sample),
        .previous_sample(previous_sample),
        .wl_in(wl_ram_out),
        .wl_out(wl_out)
        );
        
endmodule
