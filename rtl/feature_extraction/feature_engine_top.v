`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 09:28:27 PM
// Design Name: 
// Module Name: feature_engine_top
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


module feature_engine_top(
    input clk,
    input reset,
    input sample_valid,
    input [7:0] channel_id,
    input signed [15:0] sample_in,
    
    output [40:0] rms_out,
    output [26:0] wl_out,
    output [10:0] zc_out,
    output [10:0] ssc_out,
    output window_done,
    
    // Classifier read interface
    input classifier_read_en,
    input [7:0] classifier_read_address,
    
    output [40:0] classifier_rms_out,
    output [26:0] classifier_wl_out,
    output [10:0] classifier_zc_out,
    output [10:0] classifier_ssc_out,
    output features_ready
    );
    
    wire read_en, write_en;
    wire initialize_accumulator, initialize_ssc;
    wire [7:0] read_address, write_address;
    feature_engine_controller feat_eng_inst(
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .second_sample(second_sample),
        .read_en(read_en),
        .read_address(read_address),
        .initialize_accumulator(initialize_accumulator),
        .initialize_ssc(initialize_ssc),
        .write_en(write_en),
        .write_address(write_address)
        );
    
    wire buff_select;
    wire first_sample, second_sample;
    window_controller window_control_inst(
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .second_sample(second_sample),
        .window_done(window_done),
        .buff_select(buff_select)
        );
        
        
    wire signed [15:0] previous_sample, older_sample;
    reg signed [15:0] sample_d1, sample_d2;
    always @(posedge clk) begin
        sample_d1 <= sample_in;
        sample_d2 <= sample_d1;
    end
        
    reg signed [15:0] prev_sample_d1;
    always @(posedge clk) begin
        prev_sample_d1 <= previous_sample;
    end

    history_ram ssc_history_inst(
        .clk(clk),
        .read_address(read_address),
        .read_en(read_en),
        .write_address(write_address),
        .write_en(write_en),
        .new_sample(sample_d2),
        .prev_sample_in(prev_sample_d1),
        .prev_sample(previous_sample),
        .older_sample(older_sample)
        );
        


    // Delay window_done until the final accumulator RAM write
    // has completed before notifying the classifier
    reg window_done_d1;
    reg features_ready_reg;
    
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            window_done_d1 <= 0;
            features_ready_reg <= 0;
        end
        else begin
            window_done_d1 <= window_done;
            features_ready_reg <= window_done_d1;
        end
    end
    
    assign features_ready = features_ready_reg;
        
    rms_integration rms_inst(
        .clk(clk),
        .sample_in(sample_in),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_accumulator(initialize_accumulator),
        .rms_out(rms_out),
        // update to include classifier interface
        .buff_select(buff_select),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_rms_out(classifier_rms_out)
        );
        
    wl_integration wl_inst(
        .clk(clk),
        .current_sample(sample_d1),
        .previous_sample(previous_sample),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_accumulator(initialize_accumulator),
        .wl_out(wl_out),
        // update to include classifier interface
        .buff_select(buff_select),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_wl_out(classifier_wl_out)
        );
        
    zc_integration zc_inst(
        .clk(clk),
        .current_sample(sample_d1),
        .previous_sample(previous_sample),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_accumulator(initialize_accumulator),
        .zc_out(zc_out),
        // update to include classifier interface
        .buff_select(buff_select),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_zc_out(classifier_zc_out)
        );
        
    ssc_integration ssc_inst(
        .clk(clk),
        .current_sample(sample_d1),
        .previous_sample(previous_sample),
        .older_sample(older_sample),
        .read_en(read_en),
        .read_address(read_address),
        .write_en(write_en),
        .write_address(write_address),
        .initialize_ssc(initialize_ssc),
        .ssc_out(ssc_out),
        // update to include classifier interface
        .buff_select(buff_select),
        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),
        .classifier_ssc_out(classifier_ssc_out)
        );
        
endmodule
