`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/22/2026 08:48:05 PM
// Design Name: 
// Module Name: window_controller_tb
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


module window_controller_tb(

    );
    
    reg clk = 0;
    reg reset = 1;
    reg sample_valid;
    reg [7:0] channel_id;
    
    wire first_sample;
    wire second_sample;
    wire window_done;
    
    window_controller dut(
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .channel_id(channel_id),
        .first_sample(first_sample),
        .second_sample(second_sample),
        .window_done(window_done)
        );
    
    always #5 clk = ~clk;
    
    integer i;
    integer round_num;
    
    initial begin
        reset = 0;
        sample_valid = 0;
        channel_id = 0;
        #12;
    
        reset = 1;
    
        // Test 3 complete rounds (768 samples)
        for (round_num = 0; round_num < 3; round_num = round_num + 1) begin
            for (i = 0; i < 256; i = i + 1) begin
                @(negedge clk);
                sample_valid = 1;
                channel_id = i;
            end
        end
    
        // Pause to verify the counter holds
        @(negedge clk);
        sample_valid = 0;
        repeat (3) @(negedge clk);
    
        // Jump to the final round of the window
        dut.count = 11'd1535;
    
        // Test the final 256 samples
        for (i = 0; i < 256; i = i + 1) begin
            @(negedge clk);
            sample_valid = 1;
            channel_id = i;
        end
    
        // Stop after the final sample is captured
        @(negedge clk);
        sample_valid = 0;
    
        repeat (3) @(negedge clk);
        $finish;
    end
        
endmodule
