`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 12:43:31 PM
// Design Name: 
// Module Name: argmax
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


module argmax(
    input clk,
    input reset,
    input argmax_start,
    input signed [47:0] score [0:33],
    output reg [5:0] gesture_id,
    output reg argmax_done
    );
    
    // Stage 1 Comparators
    reg signed [47:0] score_stage1 [0:16];
    reg [5:0] id_stage1 [0:16];
    genvar i;
    
    generate
        for (i = 0; i < 17; i = i + 1) begin : stage1
        
            always@(posedge clk) begin
                if (argmax_start) begin
                    if (score[2*i] >= score[2*i+1]) begin
                        score_stage1[i] <= score[2*i];
                        id_stage1[i] <= 2*i;
                    end
                    else begin
                        score_stage1[i] <= score[2*i+1];
                        id_stage1[i] <= 2*i+1;
                    end
                end
            end
        end
    endgenerate
    
    reg valid_stage1;
    always @(posedge clk or negedge reset) begin
        if (~reset)
            valid_stage1 <= 0;
        else
            valid_stage1 <= argmax_start;
    end
    
    // Stage 2 Comparators
    reg signed [47:0] score_stage2 [0:8];
    reg [5:0] id_stage2 [0:8];
    genvar ii;
    
    generate
        for (ii = 0; ii < 8; ii = ii + 1) begin : stage2
        
            always@(posedge clk) begin
                if (valid_stage1) begin
                    if (score_stage1[2*ii] >= score_stage1[2*ii+1]) begin
                        score_stage2[ii] <= score_stage1[2*ii];
                        id_stage2[ii] <= id_stage1[2*ii];
                    end
                    else begin
                        score_stage2[ii] <= score_stage1[2*ii+1];
                        id_stage2[ii] <= id_stage1[2*ii+1];
                    end
               end
           end
        end
    endgenerate
    
    always @(posedge clk) begin
        if (valid_stage1) begin
            score_stage2[8] <= score_stage1[16];
            id_stage2[8] <= id_stage1[16];
        end
    end
    
    reg valid_stage2;
    always @(posedge clk or negedge reset) begin
        if (~reset)
            valid_stage2 <= 0;
        else
            valid_stage2 <= valid_stage1;
    end
    
    // Stage 3 comparators
    reg signed [47:0] score_stage3 [0:4];
    reg [5:0] id_stage3 [0:4];
    genvar j;
    
    generate
        for (j = 0; j < 4; j = j + 1) begin : stage3
        
            always@(posedge clk) begin
                if (valid_stage2) begin
                    if (score_stage2[2*j] >= score_stage2[2*j+1]) begin
                        score_stage3[j] <= score_stage2[2*j];
                        id_stage3[j] <= id_stage2[2*j];
                    end
                    else begin
                        score_stage3[j] <= score_stage2[2*j+1];
                        id_stage3[j] <= id_stage2[2*j+1];
                    end
               end
           end
        end
    endgenerate
    
    always @(posedge clk) begin
        if (valid_stage2) begin
            score_stage3[4] <= score_stage2[8];
            id_stage3[4] <= id_stage2[8];
        end
    end
    
    reg valid_stage3;
    always @(posedge clk or negedge reset) begin
        if (~reset)
            valid_stage3 <= 0;
        else
            valid_stage3 <= valid_stage2;
    end
    
    
    // Stage 4 comparators
    reg signed [47:0] score_stage4 [0:2];
    reg [5:0] id_stage4 [0:2];
    genvar jj;
    
    generate
        for (jj = 0; jj < 2; jj = jj + 1) begin : stage4
        
            always@(posedge clk) begin
                if (valid_stage3) begin
                    if (score_stage3[2*jj] >= score_stage3[2*jj+1]) begin
                        score_stage4[jj] <= score_stage3[2*jj];
                        id_stage4[jj] <= id_stage3[2*jj];
                    end
                    else begin
                        score_stage4[jj] <= score_stage3[2*jj+1];
                        id_stage4[jj] <= id_stage3[2*jj+1];
                    end
               end
           end
        end
    endgenerate
    
    always @(posedge clk) begin
        if (valid_stage3) begin
            score_stage4[2] <= score_stage3[4];
            id_stage4[2] <= id_stage3[4];
        end
    end
    
    reg valid_stage4;
    always @(posedge clk or negedge reset) begin
        if (~reset)
            valid_stage4 <= 0;
        else
            valid_stage4 <= valid_stage3;
    end
    
    
    // Stage 5 Comparator
    reg signed [47:0] score_stage5 [0:1];
    reg [5:0] id_stage5 [0:1];    
    always@(posedge clk) begin
        if (valid_stage4) begin
            score_stage5[1] <= score_stage4[2];
            id_stage5[1] <= id_stage4[2];
            
            if (score_stage4[0] >= score_stage4[1]) begin
                score_stage5[0] <= score_stage4[0];
                id_stage5[0] <= id_stage4[0];
            end
            else begin
                score_stage5[0] <= score_stage4[1];
                id_stage5[0] <= id_stage4[1];
            end
        end
    end

    reg valid_stage5;
    always @(posedge clk or negedge reset) begin
        if (~reset)
            valid_stage5 <= 0;
        else
            valid_stage5 <= valid_stage4;
    end
    
    
    // Final Stage Comparator
    always@(posedge clk) begin
        if (valid_stage5) begin
            if (score_stage5[0] >= score_stage5[1])
                gesture_id <= id_stage5[0];
            else
                gesture_id <= id_stage5[1];
        end
    end
    
    always@(posedge clk or negedge reset) begin
        if (~reset)
            argmax_done <= 0;
        else
            argmax_done <= valid_stage5;
    end
         
endmodule
