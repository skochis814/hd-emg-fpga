`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 02:09:07 PM
// Design Name: 
// Module Name: feature_read_interface_tb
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


module feature_read_interface_tb(

    );
    
    reg clk = 0;
    reg reset = 0;
    reg start = 0;

    reg [40:0] rms_in;
    reg [38:0] wl_in;
    reg [10:0] zc_in;
    reg [10:0] ssc_in;

    wire read_done;
    wire feature_valid;
    wire read_en;
    wire [7:0] read_address;

    wire [40:0] rms_out;
    wire [38:0] wl_out;
    wire [10:0] zc_out;
    wire [10:0] ssc_out;

    feature_read_interface dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .rms_in(rms_in),
        .wl_in(wl_in),
        .zc_in(zc_in),
        .ssc_in(ssc_in),
        .read_done(read_done),
        .feature_valid(feature_valid),
        .read_en(read_en),
        .read_address(read_address),
        .rms_out(rms_out),
        .wl_out(wl_out),
        .zc_out(zc_out),
        .ssc_out(ssc_out)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Model synchronous feature RAMs
    always @(posedge clk) begin
        if (read_en) begin
            rms_in <= read_address + 1000;
            wl_in  <= read_address + 2000;
            zc_in  <= read_address + 100;
            ssc_in <= read_address + 200;
        end
    end

    initial begin
        repeat (3) @(negedge clk);
        reset = 1;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        repeat (260) @(negedge clk);

        $finish;
    end

endmodule
