`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:23:30
// Design Name: 
// Module Name: DOUBLE_BUFFER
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

module DOUBLE_BUFFER #(
    parameter BW = 8,
    parameter DEPTH = 16
)(
    input clk,
    input we_a,
    input we_b,

    input [3:0] addr,

    input [BW-1:0] din,

    output [BW-1:0] dout_a,
    output [BW-1:0] dout_b
);

reg [BW-1:0] bram_a [0:DEPTH-1];
reg [BW-1:0] bram_b [0:DEPTH-1];

always @(posedge clk) begin

    if(we_a)
        bram_a[addr] <= din;

    if(we_b)
        bram_b[addr] <= din;

end

assign dout_a = bram_a[addr];
assign dout_b = bram_b[addr];

endmodule
