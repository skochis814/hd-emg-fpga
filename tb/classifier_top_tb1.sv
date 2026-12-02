`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2026 03:41:16 PM
// Design Name: 
// Module Name: classifier_top_tb1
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

// onlys tests 1 classification cycle with simple features

module classifier_top_tb1(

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
            rms_in <= (classifier_read_address + 41'd1)
                    * (classifier_read_address + 41'd1);
            wl_in  <= classifier_read_address + 100;
            zc_in  <= classifier_read_address + 10;
            ssc_in <= classifier_read_address + 20;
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
