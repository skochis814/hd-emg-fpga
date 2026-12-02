`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 01:11:14 PM
// Design Name: 
// Module Name: hd_emg_top_tb2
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


module hd_emg_top_tb2(

    );


    reg clk = 0;
    reg reset = 0;
    reg signed [15:0] data_in = 0;
    reg write_en = 0;

    wire full;
    wire [5:0] gesture_id;
    wire classification_done;

    // Input sample memory
    reg [15:0] emg_samples [0:393215];

    // Expected feature memories
    reg [40:0] expected_rms [0:255];
    reg [26:0] expected_wl [0:255];
    reg [10:0] expected_zc [0:255];
    reg [10:0] expected_ssc [0:255];

    // Expected classification scores
    reg signed [47:0] expected_scores [0:33];

    initial begin
        $readmemh("emg_samples.mem", emg_samples);
        $readmemh("expected_rms.mem", expected_rms);
        $readmemh("expected_wl.mem", expected_wl);
        $readmemh("expected_zc.mem", expected_zc);
        $readmemh("expected_ssc.mem", expected_ssc);
        $readmemh("expected_scores_tb2.mem", expected_scores);
    end

    hd_emg_top dut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_en(write_en),
        .full(full),
        .gesture_id(gesture_id),
        .classification_done(classification_done)
    );

    always #5 clk = ~clk;

    integer i;

    // Send raw EMG samples
    initial begin

        #100;
        reset = 1;

        repeat (10) @(negedge clk);

        for (i = 0; i < 393216; i = i + 1) begin

            @(negedge clk);

            while (full !== 1'b0) begin
                write_en = 0;
                @(negedge clk);
            end

            data_in = emg_samples[i];
            write_en = 1;

        end

        @(negedge clk);
        write_en = 0;

        repeat (1000) @(negedge clk);

        $finish;

    end

    // Feature verification
    integer rms_matches = 0;
    integer wl_matches = 0;
    integer zc_matches = 0;
    integer ssc_matches = 0;
    integer channels_checked = 0;

    reg read_valid = 0;
    reg [7:0] read_address_d;

    always @(posedge clk) begin
        read_valid <= dut.classifier_read_en;

        if (dut.classifier_read_en)
            read_address_d <= dut.classifier_read_address;
    end

    always @(negedge clk) begin
        if (reset && read_valid) begin

            if (dut.classifier_rms === expected_rms[read_address_d])
                rms_matches = rms_matches + 1;

            if (dut.classifier_wl === expected_wl[read_address_d])
                wl_matches = wl_matches + 1;

            if (dut.classifier_zc === expected_zc[read_address_d])
                zc_matches = zc_matches + 1;

            if (dut.classifier_ssc === expected_ssc[read_address_d])
                ssc_matches = ssc_matches + 1;

            channels_checked = channels_checked + 1;

        end
    end

    // Classification score verification
    integer score_matches = 0;
    integer g;

    // Latency measurement
    time features_ready_time;
    time classification_time;

    always @(posedge dut.features_ready)
        features_ready_time = $time;

    always @(posedge classification_done) begin

        classification_time = $time;

        // Allow registered outputs to settle
        #1;

        for (g = 0; g < 34; g = g + 1) begin
            if (dut.classifier_inst.score[g] === expected_scores[g])
                score_matches = score_matches + 1;
        end

        $display("\n--- SYSTEM VERIFICATION RESULTS ---");

        $display("Channels checked: %0d/256", channels_checked);

        $display("RMS matches: %0d/256", rms_matches);
        $display("WL matches:  %0d/256", wl_matches);
        $display("ZC matches:  %0d/256", zc_matches);
        $display("SSC matches: %0d/256", ssc_matches);

        $display("Total feature matches: %0d/1024",
                 rms_matches + wl_matches +
                 zc_matches + ssc_matches);

        $display("Score matches: %0d/34", score_matches);

        $display("Expected gesture ID: 9");
        $display("Actual gesture ID: %0d", gesture_id);

        $display("Classifier latency: %0d ns",
                 classification_time - features_ready_time);

    end

endmodule
