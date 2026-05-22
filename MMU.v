`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:16:54
// Design Name: 
// Module Name: MMU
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

module MMU #(
    parameter N  = 4,
    parameter BW = 8,
    parameter AW = 32
)(
    input clk,
    input reset,

    input enable,
    input clear,

    input valid_in,

    input [N*BW-1:0] act_in,
    input [N*BW-1:0] wt_in,

    output valid_out,

    output [N*N*AW-1:0] acc_out
);

wire signed [BW-1:0] act_bus [0:N-1][0:N];
wire signed [BW-1:0] wt_bus  [0:N][0:N-1];

wire signed [AW-1:0] psum_bus [0:N-1][0:N-1];

wire valid_bus [0:N][0:N];

assign valid_bus[0][0] = valid_in;

genvar i,j;

generate

for(i=0;i<N;i=i+1) begin

    assign act_bus[i][0] = act_in[(i*BW)+:BW];

end

endgenerate

generate

for(j=0;j<N;j=j+1) begin

    assign wt_bus[0][j] = wt_in[(j*BW)+:BW];

end

endgenerate

generate

for(i=0;i<N;i=i+1) begin : ROWS

    for(j=0;j<N;j=j+1) begin : COLS

        PE #(
            .BW(BW),
            .AW(AW)
        )
        PE_INST
        (
            .clk(clk),
            .reset(reset),

            .enable(enable),
            .clear(clear),

            .act_in(act_bus[i][j]),
            .wt_in(wt_bus[i][j]),

            .valid_in(valid_bus[i][j]),

            .act_out(act_bus[i][j+1]),
            .wt_out(wt_bus[i+1][j]),

            .valid_out(valid_bus[i+1][j+1]),

            .psum_out(psum_bus[i][j])
        );

    end

end

endgenerate

assign valid_out = valid_bus[N][N];

generate

for(i=0;i<N;i=i+1) begin

    for(j=0;j<N;j=j+1) begin

        assign acc_out[((i*N+j)*AW)+:AW] =
               psum_bus[i][j];

    end

end

endgenerate

endmodule
