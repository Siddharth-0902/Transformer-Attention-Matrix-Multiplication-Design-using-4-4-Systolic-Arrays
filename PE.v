`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:12:40
// Design Name: 
// Module Name: PE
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
module PE #(
    parameter BW = 8,
    parameter AW = 32
)(
    input clk,
    input reset,

    input enable,
    input clear,

    input signed [BW-1:0] act_in,
    input signed [BW-1:0] wt_in,

    input valid_in,

    output reg signed [BW-1:0] act_out,
    output reg signed [BW-1:0] wt_out,

    output reg valid_out,

    output reg signed [AW-1:0] psum_out
);

wire signed [2*BW-1:0] mult;

assign mult = act_in * wt_in;

always @(posedge clk) begin

    if(reset) begin

        act_out   <= 0;
        wt_out    <= 0;
        valid_out <= 0;
        psum_out  <= 0;

    end
    else begin

        act_out   <= act_in;
        wt_out    <= wt_in;

        valid_out <= valid_in;

        if(clear)
            psum_out <= 0;

        else if(enable && valid_in)
            psum_out <= psum_out + mult;

    end
end

endmodule
