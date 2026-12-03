`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 01:25:10 PM
// Design Name: 
// Module Name: rms_datapath_tb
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


module rms_datapath_tb(

    );
    
    reg clk = 0;
    reg initialize_accumulator = 0;
    reg signed [15:0] sample_in;
    reg [40:0] rms_in;
    
    wire [40:0] rms_out;
    
    rms_datapath dut(
        .clk(clk),
        .sample_in(sample_in),
        .initialize_accumulator(initialize_accumulator),
        .rms_in(rms_in),
        .rms_out(rms_out)
        );
        
    always #5 clk = ~clk;
    
    initial begin
        // rms_out should be 4 - first sample in window is just result of multiplication
        sample_in = 2;
        initialize_accumulator = 1;
        rms_in = 1;
        #20;
        
        sample_in = 10;
        initialize_accumulator = 0;
        rms_in = 1;
        #20;
        
        $finish;
    end
endmodule
