`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2026 09:48:37 AM
// Design Name: 
// Module Name: coefficient_rom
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


module coefficient_rom (
    input clk,
    input read_en,
    input [7:0] channel_address,

    output reg signed [13:0] rms_weight [0:33],
    output reg signed [10:0] wl_weight  [0:33],
    output reg signed [8:0] zc_weight   [0:33],
    output reg signed [8:0] ssc_weight  [0:33],
    output wire signed [19:0] bias     [0:33]
);

    reg [13:0] rms_mem [0:8703];
    reg [10:0] wl_mem  [0:8703];
    reg [8:0] zc_mem   [0:8703];
    reg [8:0] ssc_mem  [0:8703];
    reg [19:0] bias_mem [0:33];

    initial begin
        $readmemh("rms_weights.mem", rms_mem);
        $readmemh("wl_weights.mem", wl_mem);
        $readmemh("zc_weights.mem", zc_mem);
        $readmemh("ssc_weights.mem", ssc_mem);
        $readmemh("biases.mem", bias_mem);
    end

    genvar g;

    generate
        for (g = 0; g < 34; g = g + 1) begin : gesture_rom

            wire [13:0] address;
            assign address = g * 256 + channel_address;

            always @(posedge clk) begin
                if (read_en) begin
                    rms_weight[g] <= rms_mem[address];
                    wl_weight[g]  <= wl_mem[address];
                    zc_weight[g]  <= zc_mem[address];
                    ssc_weight[g] <= ssc_mem[address];
                end
            end

            assign bias[g] = bias_mem[g];

        end
    endgenerate

endmodule
