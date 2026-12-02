`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 01:58:52 PM
// Design Name: 
// Module Name: hd_emg_top_tb3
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


module hd_emg_top_tb3(

    );


    parameter NUM_RECORDINGS = 34;
    localparam SAMPLES_PER_RECORDING = 393216;

    reg clk = 0;
    reg reset = 0;
    reg signed [15:0] data_in = 0;
    reg write_en = 0;

    wire full;
    wire [5:0] gesture_id;
    wire classification_done;

    always #5 clk = ~clk;

    hd_emg_top dut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .write_en(write_en),
        .full(full),
        .gesture_id(gesture_id),
        .classification_done(classification_done)
    );

    // Raw input memory: one recording at a time
    reg [15:0] emg_samples [0:SAMPLES_PER_RECORDING-1];

    // Reference gesture IDs
    reg [5:0] actual_ids [0:NUM_RECORDINGS-1];
    reg [5:0] predicted_ids [0:NUM_RECORDINGS-1];

    // Reference feature memories
    reg [40:0] expected_rms [0:NUM_RECORDINGS*256-1];
    reg [26:0] expected_wl  [0:NUM_RECORDINGS*256-1];
    reg [10:0] expected_zc  [0:NUM_RECORDINGS*256-1];
    reg [10:0] expected_ssc [0:NUM_RECORDINGS*256-1];

    // Reference classification scores
    reg signed [47:0] expected_scores [0:NUM_RECORDINGS*34-1];

    // Verification counters
    integer rms_matches = 0;
    integer wl_matches = 0;
    integer zc_matches = 0;
    integer ssc_matches = 0;

    integer channels_checked = 0;
    integer score_matches = 0;
    integer prediction_matches = 0;
    integer correct_classifications = 0;
    integer recordings_completed = 0;

    // Latency measurements
    time features_ready_time;
    time latency;
    time total_latency = 0;
    time min_latency = 64'hFFFFFFFFFFFFFFFF;
    time max_latency = 0;

    // Confusion matrix
    integer confusion_matrix [0:33][0:33];

    integer recording;
    integer sample;
    integer row, col;
    integer csv_file;

    string filename;

    // Input stimulus
    initial begin

        $readmemh("actual_ids.mem", actual_ids);
        $readmemh("predicted_ids.mem", predicted_ids);

        $readmemh("expected_rms_tb3.mem", expected_rms);
        $readmemh("expected_wl_tb3.mem", expected_wl);
        $readmemh("expected_zc_tb3.mem", expected_zc);
        $readmemh("expected_ssc_tb3.mem", expected_ssc);

        $readmemh("expected_scores_tb3.mem", expected_scores);

        // Initialize confusion matrix
        for (row = 0; row < 34; row = row + 1)
            for (col = 0; col < 34; col = col + 1)
                confusion_matrix[row][col] = 0;

        #100;
        reset = 1;

        repeat (10) @(negedge clk);

        // Stream all recordings
        for (recording = 0;
             recording < NUM_RECORDINGS;
             recording = recording + 1) begin

            filename = $sformatf(
                "recording_%04d.mem", recording
            );

            $readmemh(filename, emg_samples);

            for (sample = 0;
                 sample < SAMPLES_PER_RECORDING;
                 sample = sample + 1) begin

                @(negedge clk);

                while (full !== 1'b0) begin
                    write_en = 0;
                    @(negedge clk);
                end

                data_in = emg_samples[sample];
                write_en = 1;

            end

        end

        @(negedge clk);
        write_en = 0;

        // Allow final classification to complete
        repeat (1000) @(negedge clk);

        // Final verification summary
        $display("\n--- BATCH VERIFICATION SUMMARY ---");

        $display("Recordings completed: %0d/%0d",
                 recordings_completed, NUM_RECORDINGS);

        $display("Channels checked: %0d/%0d",
                 channels_checked, NUM_RECORDINGS*256);

        $display("RMS matches: %0d/%0d",
                 rms_matches, NUM_RECORDINGS*256);

        $display("WL matches:  %0d/%0d",
                 wl_matches, NUM_RECORDINGS*256);

        $display("ZC matches:  %0d/%0d",
                 zc_matches, NUM_RECORDINGS*256);

        $display("SSC matches: %0d/%0d",
                 ssc_matches, NUM_RECORDINGS*256);

        $display("Total feature matches: %0d/%0d",
                 rms_matches + wl_matches +
                 zc_matches + ssc_matches,
                 NUM_RECORDINGS*1024);

        $display("Score matches: %0d/%0d",
                 score_matches, NUM_RECORDINGS*34);

        $display("Prediction agreement: %0d/%0d",
                 prediction_matches, NUM_RECORDINGS);

        $display("Correct classifications: %0d/%0d",
                 correct_classifications, NUM_RECORDINGS);

        $display("Classification accuracy: %0.2f%%",
                 100.0*correct_classifications/NUM_RECORDINGS);

        if (recordings_completed > 0) begin

            $display("Minimum classifier latency: %0d ns",
                     min_latency);

            $display("Maximum classifier latency: %0d ns",
                     max_latency);

            $display("Average classifier latency: %0.2f ns",
                     real'(total_latency)/recordings_completed);

        end

        // Export confusion matrix
        csv_file = $fopen("confusion_matrix.csv", "w");

        if (csv_file != 0) begin

            for (row = 0; row < 34; row = row + 1) begin

                for (col = 0; col < 34; col = col + 1) begin

                    if (col == 33)
                        $fwrite(csv_file, "%0d\n",
                                confusion_matrix[row][col]);
                    else
                        $fwrite(csv_file, "%0d,",
                                confusion_matrix[row][col]);

                end

            end

            $fclose(csv_file);

        end
        else
            $display("ERROR: Could not open confusion matrix file");

        $finish;

    end

    // Align read address with synchronous RAM output
    reg read_valid = 0;
    reg [7:0] read_address_d;

    always @(posedge clk) begin

        read_valid <= dut.classifier_read_en;

        if (dut.classifier_read_en)
            read_address_d <= dut.classifier_read_address;

    end

    // Feature verification
    integer feature_index;

    always @(negedge clk) begin

        if (reset && read_valid) begin

            feature_index =
                recordings_completed*256 + read_address_d;

            if (dut.classifier_rms === expected_rms[feature_index])
                rms_matches = rms_matches + 1;

            if (dut.classifier_wl === expected_wl[feature_index])
                wl_matches = wl_matches + 1;

            if (dut.classifier_zc === expected_zc[feature_index])
                zc_matches = zc_matches + 1;

            if (dut.classifier_ssc === expected_ssc[feature_index])
                ssc_matches = ssc_matches + 1;

            channels_checked = channels_checked + 1;

        end

    end

    // Record classifier start time
    always @(posedge dut.features_ready)
        features_ready_time = $time;

    // Classification verification
    integer g;
    integer score_index;
    integer recording_score_matches;

    always @(posedge classification_done) begin

        latency = $time - features_ready_time;

        // Allow registered outputs to settle
        #1;

        if (recordings_completed >= NUM_RECORDINGS)
            $fatal(1, "Unexpected extra classification");

        recording_score_matches = 0;

        // Compare all 34 classification scores
        for (g = 0; g < 34; g = g + 1) begin

            score_index = recordings_completed*34 + g;

            if (dut.classifier_inst.score[g] ===
                expected_scores[score_index]) begin

                score_matches = score_matches + 1;

                recording_score_matches =
                    recording_score_matches + 1;

            end

        end

        // Hardware-software prediction agreement
        if (gesture_id === predicted_ids[recordings_completed])
            prediction_matches = prediction_matches + 1;

        // Classification accuracy
        if (gesture_id === actual_ids[recordings_completed])
            correct_classifications =
                correct_classifications + 1;

        // Update confusion matrix
        if (!$isunknown(gesture_id) && gesture_id < 34)
            confusion_matrix[
                actual_ids[recordings_completed]
            ][gesture_id] = confusion_matrix[
                actual_ids[recordings_completed]
            ][gesture_id] + 1;

        // Update latency statistics
        total_latency = total_latency + latency;

        if (latency < min_latency)
            min_latency = latency;

        if (latency > max_latency)
            max_latency = latency;

        // Report individual recording results
        $display(
            "Recording %04d: Actual=%0d Python=%0d FPGA=%0d Scores=%0d/34 Latency=%0d ns",
            recordings_completed,
            actual_ids[recordings_completed],
            predicted_ids[recordings_completed],
            gesture_id,
            recording_score_matches,
            latency
        );

        recordings_completed = recordings_completed + 1;

    end

endmodule
