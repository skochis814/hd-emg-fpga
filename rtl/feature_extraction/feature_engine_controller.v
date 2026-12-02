`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 09:27:29 PM
// Design Name: 
// Module Name: feature_engine_controller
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


module feature_engine_controller(
    input clk,
    input reset,
    input sample_valid,
    input [7:0] channel_id,
    input first_sample,
    input second_sample,
    output read_en,
    output [7:0] read_address,
    output initialize_accumulator,
    output initialize_ssc,
    output write_en,
    output [7:0] write_address
    );
    
    assign read_en = sample_valid;
    assign read_address = channel_id;
    
    // Create internal registers to delay sample_valid and channel by 2 clk cycles
    reg valid1, valid2;
    reg [7:0] channel1, channel2;
    
    assign write_en = valid2;
    assign write_address = channel2;
    
    always@(posedge clk or negedge reset) begin
        if (~reset) begin
            valid1 <= 0;
            valid2 <= 0;
            channel1 <= 0;
            channel2 <= 0;
        end
        else begin
            valid1 <= sample_valid;
            valid2 <= valid1;
            channel1 <= channel_id;
            channel2 <= channel1;
        end
    end
    
    reg first1;
    always @(posedge clk or negedge reset) begin
        if (~reset) begin
            first1 <= 0;
        end
        else begin
            first1 <= first_sample;
        end
    end
    
    assign initialize_accumulator = valid1 && first1;
    
    reg second1;
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            second1 <= 0;
        end
        else begin
            second1 <= second_sample;
        end
    end
    
    assign initialize_ssc = valid1 && (first1 || second1);
           
endmodule
