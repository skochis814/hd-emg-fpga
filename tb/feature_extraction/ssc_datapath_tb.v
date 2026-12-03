`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 01:06:28 PM
// Design Name: 
// Module Name: ssc_datapath_tb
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


module ssc_datapath_tb(

    );
    
    reg clk = 0;
    reg initialize_accumulator = 0;
    reg signed [15:0] current_sample;
    reg signed [15:0] previous_sample;
    reg signed [15:0] older_sample;
    reg [10:0] ssc_in;
    
    wire [10:0] ssc_out;
    
    ssc_datapath dut(
        .clk(clk),
        .initialize_accumulator(initialize_accumulator),
        .current_sample(current_sample),
        .previous_sample(previous_sample),
        .older_sample(older_sample),
        .ssc_in(ssc_in),
        .ssc_out(ssc_out)
        );
        
    always #5 clk = ~clk;
    
    initial begin
    
        // ssc_out should be 0 - first sample in window
        current_sample = 1;
        previous_sample = 2;
        older_sample = 1;
        initialize_accumulator = 1;
        #20;
        
        // ssc_out should be 0 - fails threshold check
        initialize_accumulator = 0;
        ssc_in = 0;
        #20;
        
        // ssc_out should be 1
        current_sample = 1;
        previous_sample = 4;
        older_sample = 1;
        #20;
        
        $finish;
    end
endmodule
