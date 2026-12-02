`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 04:56:52 PM
// Design Name: 
// Module Name: ssc_integration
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


module ssc_integration(
    input clk,
    input reset,
    input signed [15:0] current_sample,
    input signed [15:0] previous_sample,
    input signed [15:0] older_sample,
    input buff_select,
    
    input read_en,
    input [7:0] read_address,
    input write_en,
    input [7:0] write_address,
    input initialize_ssc,
    
    input classifier_read_en,
    input [7:0] classifier_read_address,
    output [10:0] classifier_ssc_out,
    
    output [10:0] ssc_out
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

    wire [10:0] ssc_ram_out1, ssc_ram_out2;
    
    wire [10:0] ssc_ram_out =
        buff_d1 ? ssc_ram_out2 : ssc_ram_out1;

    assign classifier_ssc_out =
        buff_d1 ? ssc_ram_out1 : ssc_ram_out2;

    ssc_ram ssc_ram_inst1(
        .clk(clk),
        .read_en(read_en1),
        .read_address(read_address1),
        .write_en(write_en1),
        .write_address(write_address),
        .new_ssc_in(ssc_out),
        .ssc_out(ssc_ram_out1)
        );
        
    ssc_ram ssc_ram_inst2(
        .clk(clk),
        .read_en(read_en2),
        .read_address(read_address2),
        .write_en(write_en2),
        .write_address(write_address),
        .new_ssc_in(ssc_out),
        .ssc_out(ssc_ram_out2)
        );         

    ssc_datapath ssc_data_inst(
        .clk(clk),
        .initialize_ssc(initialize_ssc),
        .current_sample(current_sample),
        .previous_sample(previous_sample),
        .older_sample(older_sample),
        .ssc_in(ssc_ram_out),
        .ssc_out(ssc_out)
        );
        
endmodule
