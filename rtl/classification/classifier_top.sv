`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 01:49:20 PM
// Design Name: 
// Module Name: classifier_top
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


module classifier_top(
    input clk,
    input reset,
    input features_ready,
    
    // features from feature engine
    input [40:0] rms_in,
    input [26:0] wl_in,
    input [10:0] zc_in,
    input [10:0] ssc_in,
    
    // feature RAM read control
    output classifier_read_en,
    output [7:0] classifier_read_address,
    
    // results
    output [5:0] gesture_id,
    output classification_done
    );
    
    wire read_start, weight_read_en, gesture_valid, argmax_start;
    wire [7:0] weight_address;
    classifier_controller class_cntrl_inst(
        .clk(clk),
        .reset(reset),
        .features_ready(features_ready),    // input to top module
        .feature_valid(feature_valid),      // need wire from feature_processing
        .score_valid(all_scores_valid),          // need wire from gesture_processing
        .argmax_done(argmax_done),          // need wire from argmax
        .read_start(read_start),
        .weight_address(weight_address),
        .weight_read_en(weight_read_en),
        .gesture_valid(gesture_valid),
        .argmax_start(argmax_start)
        );
        
    wire feature_valid_interface;   // will go to feature_processing
    wire [40:0] interface_rms_out;
    wire [26:0] interface_wl_out;
    wire [10:0] interface_zc_out, interface_ssc_out;
    feature_read_interface read_interface_inst(
        .clk(clk),
        .reset(reset),
        .start(read_start),
        .rms_in(rms_in),
        .wl_in(wl_in),
        .zc_in(zc_in),
        .ssc_in(ssc_in),
        .read_done(),
        .feature_valid(feature_valid_interface),
        .read_en(classifier_read_en),
        .read_address(classifier_read_address),
        .rms_out(interface_rms_out),
        .wl_out(interface_wl_out),
        .zc_out(interface_zc_out),
        .ssc_out(interface_ssc_out)
        );
        
    wire feature_valid; // goes to controller
    wire [20:0] rms_processed;
    wire [26:0] wl_processed;
    wire [10:0] zc_processed, ssc_processed;
    feature_processing feat_process_inst(
        .clk(clk),
        .reset(reset),
        .feature_valid_in(feature_valid_interface),
        .rms_in(interface_rms_out),
        .wl_in(interface_wl_out),
        .zc_in(interface_zc_out),
        .ssc_in(interface_ssc_out),
        .feature_valid_out(feature_valid),
        .rms_out(rms_processed),
        .wl_out(wl_processed),
        .zc_out(zc_processed),
        .ssc_out(ssc_processed)
        );
        
    reg [20:0] rms_d;
    reg [26:0] wl_d;
    reg [10:0] zc_d;
    reg [10:0] ssc_d;
    always @(posedge clk) begin
        if (weight_read_en) begin
            rms_d <= rms_processed;
            wl_d  <= wl_processed;
            zc_d  <= zc_processed;
            ssc_d <= ssc_processed;
        end
    end
    
    wire signed [13:0] rms_weight [0:33];
    wire signed [10:0] wl_weight [0:33];
    wire signed [8:0] zc_weight [0:33];
    wire signed [8:0] ssc_weight [0:33];
    wire signed [19:0] bias [0:33];
    wire signed [47:0] score [0:33];
    wire [33:0] score_valid;
    
    genvar g;
    generate
        for (g = 0; g < 34; g = g + 1) begin : gesture_units
    
            gesture_processing gp_inst(
                .clk(clk),
                .reset(reset),
                .feature_valid(gesture_valid),
                .rms_in(rms_d),
                .wl_in(wl_d),
                .zc_in(zc_d),
                .ssc_in(ssc_d),
                .rms_weight(rms_weight[g]),
                .wl_weight(wl_weight[g]),
                .zc_weight(zc_weight[g]),
                .ssc_weight(ssc_weight[g]),
                .bias(bias[g]),
                .score(score[g]),
                .score_valid(score_valid[g])
                );
        end
    endgenerate

    wire all_scores_valid;
    assign all_scores_valid = &score_valid;  
    
    coefficient_rom rom_inst(
        .clk(clk),
        .read_en(weight_read_en),
        .channel_address(weight_address),
        .rms_weight(rms_weight),
        .wl_weight(wl_weight),
        .zc_weight(zc_weight),
        .ssc_weight(ssc_weight),
        .bias(bias)
    );
    
    wire argmax_done;
    argmax argmax_inst(
        .clk(clk),
        .reset(reset),
        .argmax_start(argmax_start),
        .score(score),
        .gesture_id(gesture_id),
        .argmax_done(argmax_done)
        );
        
    assign classification_done = argmax_done;
   
endmodule
