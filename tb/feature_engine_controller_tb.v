`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2026 09:55:55 PM
// Design Name: 
// Module Name: feature_engine_controller_tb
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

// Testbench verifies that the controller delays the channel id/write enable,
// asserts read enable when a sample is valid, and
// first sample flag behaves correctly

module feature_engine_controller_tb(

    );
    
    reg clk = 0;
    reg reset = 0;
    reg sample_valid = 0;
    reg [7:0] channel_id = 0;
    reg first_sample = 0;
    
    wire read_en;
    wire [7:0] read_address;
    wire write_en;
    wire [7:0] write_address;
    wire initialize_accumulator;
    
    feature_engine_controller dut(
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_accumulator(initialize_accumulator)
        );
        
    always #5 clk = ~clk;
    
    initial begin
        #12;
        reset = 1;
        
        @(negedge clk);
        sample_valid = 1;
        channel_id = 0;
        first_sample = 1;
        
        @(negedge clk);
        channel_id = 1;
        first_sample = 0;
        @(negedge clk);
        channel_id = 2;
        @(negedge clk);
        channel_id = 3;
        @(negedge clk);
        sample_valid = 0;
        
        repeat (5) @(negedge clk);
        $finish;
     end  
    
endmodule
