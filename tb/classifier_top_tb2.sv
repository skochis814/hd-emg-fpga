`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 03:56:14 PM
// Design Name: 
// Module Name: classifier_top_tb2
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

// tests back to back classifications
// first gesture classification should be 7

module classifier_top_tb2(

    );
    
    reg clk = 0;
    reg reset = 0;
    reg features_ready = 0;
    reg test_select = 0;

    reg [40:0] rms_in;
    reg [26:0] wl_in;
    reg [10:0] zc_in;
    reg [10:0] ssc_in;

    wire classifier_read_en;
    wire [7:0] classifier_read_address;
    wire [5:0] gesture_id;
    wire classification_done;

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
            if (!test_select) begin
                rms_in <= (classifier_read_address + 41'd1)
                        * (classifier_read_address + 41'd1);
                wl_in  <= classifier_read_address + 100;
                zc_in  <= classifier_read_address + 10;
                ssc_in <= classifier_read_address + 20;
            end
            else begin
                rms_in <= (classifier_read_address + 41'd2)
                        * (classifier_read_address + 41'd2);
                wl_in  <= classifier_read_address + 200;
                zc_in  <= classifier_read_address + 30;
                ssc_in <= classifier_read_address + 40;
            end
        end
    end

    initial begin

        #20;
        reset = 1;

        // First classification
        @(negedge clk);
        features_ready = 1;

        @(negedge clk);
        features_ready = 0;

        wait (classification_done == 1);

        repeat (10) @(negedge clk);

        // Second classification without resetting
        test_select = 1;
        features_ready = 1;

        @(negedge clk);
        features_ready = 0;

        repeat (350) @(negedge clk);

        $finish;
    end

endmodule
