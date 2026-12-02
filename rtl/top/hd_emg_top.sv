`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 05:14:35 PM
// Design Name: 
// Module Name: hd_emg_top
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


module hd_emg_top(
    input clk,
    input reset,
    input write_en,
    input signed [15:0] data_in,
    
    output full,        // will eventually signal FIFO is full to ethernet interface
    
    output [5:0] gesture_id,
    output classification_done
    );
    
    wire valid_input;
    wire [7:0] channel_id;
    wire signed [15:0] data_out;
    input_top input_top_inst(
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .data_in(data_in),
        .full(full),
        .sample_valid(valid_input),
        .channel_id(channel_id),
        .data_out(data_out)
        );
    
    wire classifier_read_en;
    wire [7:0] classifier_read_address;
    wire [40:0] classifier_rms;
    wire [26:0] classifier_wl;
    wire [10:0] classifier_zc;
    wire [10:0] classifier_ssc;
    wire features_ready;
    feature_engine_top feat_eng_inst(
        .clk(clk),
        .reset(reset),
        .sample_valid(valid_input),
        .channel_id(channel_id),
        .sample_in(data_out),
        
        .rms_out(),
        .wl_out(),
        .zc_out(),
        .ssc_out(),
        .window_done(),
        
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_rms_out(classifier_rms),
        .classifier_wl_out(classifier_wl),
        .classifier_zc_out(classifier_zc),
        .classifier_ssc_out(classifier_ssc),
        .features_ready(features_ready)
        );
        
    classifier_top classifier_inst(
        .clk(clk),
        .reset(reset),
        .features_ready(features_ready),
        .rms_in(classifier_rms),
        .wl_in(classifier_wl),
        .zc_in(classifier_zc),
        .ssc_in(classifier_ssc),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .gesture_id(gesture_id),
        .classification_done(classification_done)
        );
        
endmodule        
