`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 11:08:44 AM
// Design Name: 
// Module Name: coefficient_rom_tb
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


module coefficient_rom_tb(

    );
    
    reg clk = 0;
    reg read_en = 0;
    reg [7:0] channel_address = 0;

    wire signed [13:0] rms_weight [0:33];
    wire signed [10:0] wl_weight  [0:33];
    wire signed [8:0] zc_weight   [0:33];
    wire signed [8:0] ssc_weight  [0:33];
    wire signed [19:0] bias       [0:33];

    coefficient_rom dut (
        .clk(clk),
        .read_en(read_en),
        .channel_address(channel_address),
        .rms_weight(rms_weight),
        .wl_weight(wl_weight),
        .zc_weight(zc_weight),
        .ssc_weight(ssc_weight),
        .bias(bias)
    );

    always #5 clk = ~clk;

    integer i;

    initial begin
        #20;

        @(negedge clk);
        read_en = 1;

        for (i = 0; i < 256; i = i + 1) begin
            channel_address = i;
            @(negedge clk);
        end

        read_en = 0;

        repeat (5) @(negedge clk);

        $finish;
    end
endmodule
