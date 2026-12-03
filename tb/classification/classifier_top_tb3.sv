`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 04:31:25 PM
// Design Name: 
// Module Name: classifier_top_tb3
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


module classifier_top_tb3(

    );
    
    reg clk = 0;
    reg reset = 0;
    reg features_ready = 0;

    reg [40:0] rms_in;
    reg [26:0] wl_in;
    reg [10:0] zc_in;
    reg [10:0] ssc_in;

    wire classifier_read_en;
    wire [7:0] classifier_read_address;
    wire [5:0] gesture_id;
    wire classification_done;

    // Test feature memories
    reg [40:0] rms_mem [0:255];
    reg [26:0] wl_mem [0:255];
    reg [10:0] zc_mem [0:255];
    reg [10:0] ssc_mem [0:255];

    reg signed [47:0] expected_scores [0:33];

    initial begin
        $readmemh("test_rms.mem", rms_mem);
        $readmemh("test_wl.mem", wl_mem);
        $readmemh("test_zc.mem", zc_mem);
        $readmemh("test_ssc.mem", ssc_mem);
        $readmemh("expected_scores.mem", expected_scores);
    end

    classifier_top dut (
        .clk(clk),
        .reset(reset),
        .features_ready(features_ready),

        .rms_in(rms_in),
        .wl_in(wl_in),
        .zc_in(zc_in),
        .ssc_in(ssc_in),

        .classifier_read_en(classifier_read_en),
        .classifier_read_address(classifier_read_address),

        .gesture_id(gesture_id),
        .classification_done(classification_done)
    );

    always #5 clk = ~clk;

    // Model synchronous feature RAM reads
    always @(posedge clk) begin
        if (classifier_read_en) begin
            rms_in <= rms_mem[classifier_read_address];
            wl_in  <= wl_mem[classifier_read_address];
            zc_in  <= zc_mem[classifier_read_address];
            ssc_in <= ssc_mem[classifier_read_address];
        end
    end

    initial begin

        #20;
        reset = 1;

        @(negedge clk);
        features_ready = 1;

        @(negedge clk);
        features_ready = 0;

        repeat (350) @(negedge clk);

        $finish;
    end

endmodule
