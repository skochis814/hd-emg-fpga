`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 05:18:30 PM
// Design Name: 
// Module Name: gesture_processing_v1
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


module gesture_processing(
    input clk,
    input reset,
    input feature_valid,
    
    input [20:0] rms_in,
    input [26:0] wl_in,
    input [10:0] zc_in,
    input [10:0] ssc_in,
    
    input signed [13:0] rms_weight,
    input signed [10:0] wl_weight,
    input signed [8:0] zc_weight,
    input signed [8:0] ssc_weight,
    input signed [19:0] bias,
    
    output reg signed [47:0] score,
    output reg score_valid
    );
    
    reg [7:0] count;
    reg valid_d1;   // mults are valid
    reg valid_d2;   // 256 products accumulated
    reg valid_d3;   // partial sums are valid
    reg valid_d4;   // final sum is valid
    
    reg signed [34:0] rms_mult;
    reg signed [37:0] wl_mult;
    reg signed [19:0] zc_mult;
    reg signed [19:0] ssc_mult;
    
    
    always@(posedge clk) begin
        if (feature_valid) begin
            rms_mult <= $signed({1'b0, rms_in}) * rms_weight;
            wl_mult <= $signed({1'b0, wl_in}) * wl_weight;
            zc_mult <= $signed({1'b0, zc_in}) * zc_weight;
            ssc_mult <= $signed({1'b0, ssc_in}) * ssc_weight;
        end
    end
    
    reg signed [42:0] rms_acc;
    reg signed [45:0] wl_acc;
    reg signed [27:0] zc_acc;
    reg signed [27:0] ssc_acc;
    
    always@(posedge clk or negedge reset) begin
        if (~reset) begin
            count <= 0;
            rms_acc <= 0;
            wl_acc <= 0;
            zc_acc <= 0;
            ssc_acc <= 0;
        end
        else if (valid_d1) begin
            count <= count + 1'b1;
            
            if (count == 0) begin
                rms_acc <= rms_mult;
                wl_acc <= wl_mult;
                zc_acc <= zc_mult;
                ssc_acc <= ssc_mult;
            end
            else begin
                rms_acc <= rms_acc + rms_mult;
                wl_acc <= wl_acc + wl_mult;
                zc_acc <= zc_acc + zc_mult;
                ssc_acc <= ssc_acc + ssc_mult;
            end
        end
    end
    
    wire signed [47:0] zc_extended = zc_acc;
    wire signed [47:0] ssc_extended = ssc_acc;
    wire signed [47:0] bias_extended = bias;

    reg signed [47:0] sum1;
    reg signed [47:0] sum2;
    reg signed [47:0] bias_d3;
    reg signed [47:0] bias_d4;

    always @(posedge clk) begin
        if (valid_d2) begin
            sum1 <= rms_acc + wl_acc;
            sum2 <= (zc_extended <<< 12)
                  + (ssc_extended <<< 12);

            bias_d3 <= bias_extended <<< 12;
        end
    end

    reg signed [47:0] total_sum;
    always @(posedge clk) begin
        if (valid_d3) begin
            total_sum <= sum1 + sum2;
            bias_d4 <= bias_d3;
        end
    end


    always @(posedge clk) begin
        if (valid_d4)
            score <= total_sum + bias_d4;
    end

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            valid_d1    <= 0;
            valid_d2    <= 0;
            valid_d3    <= 0;
            valid_d4    <= 0;
            score_valid <= 0;
        end
        else begin
            valid_d1    <= feature_valid;
            valid_d2    <= valid_d1 && (count == 8'd255);
            valid_d3    <= valid_d2;
            valid_d4    <= valid_d3;
            score_valid <= valid_d4;
        end
    end

            
endmodule
