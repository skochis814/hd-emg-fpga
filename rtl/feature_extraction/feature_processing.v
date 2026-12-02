`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 04:07:46 PM
// Design Name: 
// Module Name: feature_processing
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


module feature_processing(
    input clk,
    input reset,
    input feature_valid_in,
    input [40:0] rms_in,
    input [26:0] wl_in,
    input [10:0] zc_in,
    input [10:0] ssc_in,
    
    output feature_valid_out,
    output [20:0] rms_out,
    output [26:0] wl_out,
    output [10:0] zc_out,
    output [10:0] ssc_out    
    );
    
    parameter LATENCY = 21;
    
    wire [47:0] cordic_in;
    wire [23:0] cordic_out;
    assign cordic_in = {7'b0, rms_in};
    assign rms_out = cordic_out[20:0];
     
    sqrt_rms sqrt_inst(
      .aclk(clk),    // input wire aclk 
      .aresetn(reset),               
      .s_axis_cartesian_tvalid(feature_valid_in),  // input wire s_axis_cartesian_tvalid
      .s_axis_cartesian_tdata(cordic_in),    // input wire [47 : 0] s_axis_cartesian_tdata
      .m_axis_dout_tvalid(feature_valid_out),            // output wire m_axis_dout_tvalid
      .m_axis_dout_tdata(cordic_out)              // output wire [23 : 0] m_axis_dout_tdata
    );
        
    reg [(27*LATENCY)-1:0] wl_pipe;
    reg [(11*LATENCY)-1:0] zc_pipe;
    reg [(11*LATENCY)-1:0] ssc_pipe;
    
    always @(posedge clk) begin
        wl_pipe <= {wl_pipe[(27*(LATENCY-1))-1:0], wl_in};
        zc_pipe <= {zc_pipe[(11*(LATENCY-1))-1:0], zc_in};
        ssc_pipe <= {ssc_pipe[(11*(LATENCY-1))-1:0], ssc_in};
    end
    
    assign wl_out = wl_pipe[(27*LATENCY)-1:27*(LATENCY-1)];
    assign zc_out = zc_pipe[(11*LATENCY)-1:11*(LATENCY-1)];
    assign ssc_out = ssc_pipe[(11*LATENCY)-1:11*(LATENCY-1)];
endmodule
