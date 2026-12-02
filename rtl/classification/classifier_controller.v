`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 10:37:41 PM
// Design Name: 
// Module Name: classifier_controller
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


module classifier_controller(
    input clk,
    input reset,
    input features_ready,   // from feature_engine
    input feature_valid,    // from feature_processing
    input score_valid,      // from gesture_processing
    input argmax_done,      // from argmax
    
    output reg read_start,      // to feature_read_interface
    output [7:0] weight_address,  // to coefficient ROM
    output weight_read_en,  // to coefficient ROM
    output reg gesture_valid,   // to all 34 gesture processing units
    output reg argmax_start     // to argmax
    );
    
    
    reg [7:0] count;
    reg [1:0] state;
    reg [1:0] next_state;
    
    localparam IDLE = 2'b00;
    localparam PROCESS = 2'b01;
    localparam WAIT_SCORE = 2'b10;
    localparam ARGMAX = 2'b11;
    
    always @(posedge clk or negedge reset) begin
        if (~reset)
            state <= IDLE;
        else
            state <= next_state;
    end
    
    always@(*) begin
        next_state = state;
        read_start = 0;
        argmax_start = 0;
        
        case (state)
            IDLE: begin
                if (features_ready) begin
                    next_state = PROCESS;
                    read_start = 1'b1;
                end                  
            end
            
            PROCESS: begin
                if (weight_address == 255 && feature_valid)
                    next_state = WAIT_SCORE;
            end
            
            WAIT_SCORE: begin
                if (score_valid) begin
                    argmax_start = 1'b1;
                    next_state = ARGMAX;
                end
            end
            
            ARGMAX: begin
                if (argmax_done)
                    next_state = IDLE;
            end
            
            default: next_state = IDLE;
        endcase
    end
                
    assign weight_address = count;              
    always@(posedge clk or negedge reset) begin
        if (~reset)
            count <= 0;
        else if (weight_read_en)
            count <= count + 1'b1;
    end
    
    assign weight_read_en = (state == PROCESS) && feature_valid;
    always@(posedge clk or negedge reset) begin
        if (~reset)
            gesture_valid <= 0;
        else
            gesture_valid <= weight_read_en;
    end
    
endmodule
