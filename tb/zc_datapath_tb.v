`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2026 05:44:36 PM
// Design Name: 
// Module Name: zc_datapath_tb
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


module zc_datapath_tb(

    );
    reg clk = 0;
    reg initialize_accumulator = 0;
    reg signed [15:0] current_sample;
    reg signed [15:0] previous_sample;
    reg [10:0] zc_in;
    
    wire [10:0] zc_out;
    
    zc_datapath dut1(
        .clk(clk),
        .initialize_accumulator(initialize_accumulator),
        .current_sample(current_sample),
        .previous_sample(previous_sample),
        .zc_in(zc_in),
        .zc_out(zc_out)
        );
        
    always #5 clk = ~clk;
    
    initial begin
        current_sample = 0;
        previous_sample = 0;
        zc_in = 0;
        #12;
        current_sample = 2;
        previous_sample = -1;
        zc_in = 2;
        initialize_accumulator = 1;
        #15;
        initialize_accumulator = 0;
        #15;
        previous_sample = 15;
        #20;
        current_sample = 2;
        previous_sample = 1;
        #20;
        current_sample = -2;
        previous_sample = 0;
        #20;
        
        $finish;
    end
       
endmodule
