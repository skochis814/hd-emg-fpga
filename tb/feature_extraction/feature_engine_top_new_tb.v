`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/23/2026 05:27:17 PM
// Design Name: 
// Module Name: feature_engine_top_new_tb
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


module feature_engine_top_new_tb(

    );

    reg clk = 0;
    reg reset = 0;
    reg sample_valid = 0;
    reg [7:0] channel_id = 0;
    reg signed [15:0] sample_in = 0;

    reg classifier_read_en = 0;
    reg [7:0] classifier_read_address = 0;

    wire [40:0] rms_out;
    wire [38:0] wl_out;
    wire [10:0] zc_out;
    wire [10:0] ssc_out;

    wire [40:0] classifier_rms_out;
    wire [38:0] classifier_wl_out;
    wire [10:0] classifier_zc_out;
    wire [10:0] classifier_ssc_out;

    wire window_done;
    wire features_ready;

    integer window_done_count = 0;
    integer features_ready_count = 0;
    integer ch, round_num;

    always #5 clk = ~clk;

    feature_engine_top dut (
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .sample_in(sample_in),

        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),

        .rms_out(rms_out),
        .wl_out(wl_out),
        .zc_out(zc_out),
        .ssc_out(ssc_out),

        .classifier_rms_out(classifier_rms_out),
        .classifier_wl_out(classifier_wl_out),
        .classifier_zc_out(classifier_zc_out),
        .classifier_ssc_out(classifier_ssc_out),

        .window_done(window_done),
        .features_ready(features_ready)
    );

    // Count completed-window notifications.
    always @(posedge clk) begin
        if (!reset) begin
            window_done_count <= 0;
            features_ready_count <= 0;
        end
        else begin
            if (window_done)
                window_done_count <= window_done_count + 1;

            if (features_ready)
                features_ready_count <= features_ready_count + 1;
        end
    end

    // Send one sample per clock cycle.
    // Channel IDs are interleaved from 0 to 255.
    task send_sample;
        input [7:0] channel;
        input signed [15:0] value;
        begin
            @(negedge clk);
            sample_valid = 1;
            channel_id = channel;
            sample_in = value;
        end
    endtask

    initial begin
        // Reset
        repeat (4) @(negedge clk);
        reset = 1;

        // ----------------------------------------
        // WINDOW A: 1536 samples per channel
        // Channel 0 = 10; all others = 0
        // ----------------------------------------
        for (round_num = 0; round_num < 1536;
             round_num = round_num + 1) begin

            for (ch = 0; ch < 256; ch = ch + 1) begin
                if (ch == 0)
                    send_sample(ch, 16'sd10);
                else
                    send_sample(ch, 16'sd0);
            end
        end

        // ----------------------------------------
        // WINDOW B: immediately continue streaming
        // Send 4 rounds, channel 0 = 10
        // ----------------------------------------
        for (round_num = 0; round_num < 4;
             round_num = round_num + 1) begin

            for (ch = 0; ch < 256; ch = ch + 1) begin
                if (ch == 0)
                    send_sample(ch, 16'sd10);
                else
                    send_sample(ch, 16'sd0);
            end
        end

        // Stop sending samples
        @(negedge clk);
        sample_valid = 0;

        repeat (5) @(negedge clk);

        // ----------------------------------------
        // Read completed Bank A through classifier
        // ----------------------------------------
        classifier_read_address = 0;
        classifier_read_en = 1;

        repeat (3) @(negedge clk);
        
    $display("Bank A RAM[0] = %0d",
        dut.rms_inst.rms_ram_inst1.rms_ram[0]);
    
    $display("Bank B RAM[0] = %0d",
        dut.rms_inst.rms_ram_inst2.rms_ram[0]);
    
    $display("buff_select = %b", dut.buff_select);
    $display("buff_d1 = %b", dut.rms_inst.buff_d1);
    $display("buff_d2 = %b", dut.rms_inst.buff_d2);

        $display("Bank A RMS channel 0 = %0d",
                 classifier_rms_out);

        if (classifier_rms_out !== 41'd153600)
            $error("FAIL: Bank A RMS incorrect");
        else
            $display("PASS: Bank A RMS correct");

        // ----------------------------------------
        // Check Bank B accumulator directly
        // ----------------------------------------
        // Bank B has received four channel-0 samples.
        // Its stored sum should be 400.
        if (dut.rms_inst.rms_ram_inst2.rms_ram[0] !== 41'd400)
            $error("FAIL: Bank B RMS incorrect");
        else
            $display("PASS: Bank B RMS correct");

        // ----------------------------------------
        // Check window notification counts
        // ----------------------------------------
        if (window_done_count !== 1)
            $error("FAIL: window_done count = %0d",
                   window_done_count);
        else
            $display("PASS: window_done count");

        if (features_ready_count !== 1)
            $error("FAIL: features_ready count = %0d",
                   features_ready_count);
        else
            $display("PASS: features_ready count");

        $finish;
    end

endmodule
