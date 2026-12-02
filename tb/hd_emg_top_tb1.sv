`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2026 12:45:22 PM
// Design Name: 
// Module Name: hd_emg_top_tb1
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


module hd_emg_top_tb1(

    );


    reg clk = 0;
    reg reset = 0;
    reg signed [15:0] data_in = 0;
    reg write_en = 0;

    wire full;
    wire [5:0] gesture_id;
    wire classification_done;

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

    integer sample;
    integer channel;

    initial begin

        #100;
        reset = 1;

        repeat (10) @(negedge clk);

        // Send one complete window
        for (sample = 0; sample < 1536; sample = sample + 1) begin
            for (channel = 0; channel < 256; channel = channel + 1) begin

                @(negedge clk);

                while (full !== 1'b0) begin
                    write_en = 0;
                    @(negedge clk);
                end

                case (channel)

                    0: data_in = 16'sd10;

                    1: data_in = (sample % 2 == 0)
                                 ? 16'sd0 : 16'sd10;

                    2: data_in = (sample % 2 == 0)
                                 ? -16'sd10 : 16'sd10;

                    default: data_in = 16'sd0;

                endcase

                write_en = 1;

            end
        end

        @(negedge clk);
        write_en = 0;

        // Allow feature finalization and classification
        repeat (400) @(negedge clk);

        $finish;

    end

endmodule
