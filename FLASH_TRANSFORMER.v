`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:25:20
// Design Name: 
// Module Name: FLASH_TRANSFORMER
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

module FLASH_TRANSFORMER #(
    parameter N      = 4,
    parameter BW     = 8,
    parameter AW     = 32,
    parameter HEADS  = 2
)(
    input clk,
    input reset,

    input start,
    input valid_in,

    input [N*BW-1:0] q_data,

    input [N*N*BW-1:0] k_matrix,

    input [N*BW-1:0] v_data,

    output valid_out,

    output [HEADS*N*N*AW-1:0] attention_out
);

wire [N*N*BW-1:0] k_transpose;

TRANSPOSE_BUFFER #(
    .N(N),
    .BW(BW)
)
KT
(
    .matrix_in(k_matrix),
    .matrix_out(k_transpose)
);

wire [N*BW-1:0] skew_q;
wire skew_valid;

WAVEFRONT_SKEW #(
    .N(N),
    .BW(BW)
)
SKEW
(
    .clk(clk),
    .reset(reset),

    .valid_in(valid_in),

    .data_in(q_data),

    .valid_out(skew_valid),

    .data_out(skew_q)
);

//////////////////////////////////////////////////////////////////////////////
// TEMPORAL K STREAMING
//////////////////////////////////////////////////////////////////////////////

reg [N*BW-1:0] k_stream;
reg [2:0] k_cycle;

always @(posedge clk) begin

    if(reset) begin

        k_cycle <= 0;
        k_stream <= 0;

    end
    else if(skew_valid) begin

        k_stream <=
            k_transpose[(k_cycle*N*BW)+:(N*BW)];

        if(k_cycle == N-1)
            k_cycle <= 0;
        else
            k_cycle <= k_cycle + 1;

    end
end

//////////////////////////////////////////////////////////////////////////////
// QK MMU
//////////////////////////////////////////////////////////////////////////////

wire [N*N*AW-1:0] qk_out;
wire qk_valid;

MMU #(
    .N(N),
    .BW(BW),
    .AW(AW)
)
QK_MMU
(
    .clk(clk),
    .reset(reset),

    .enable(start),
    .clear(reset),

    .valid_in(skew_valid),

    .act_in(skew_q),

    .wt_in(k_stream),

    .valid_out(qk_valid),

    .acc_out(qk_out)
);

//////////////////////////////////////////////////////////////////////////////
// CAUSAL MASK
//////////////////////////////////////////////////////////////////////////////

wire [N*N*AW-1:0] masked_qk;

CAUSAL_MASK #(
    .N(N),
    .AW(AW)
)
MASK
(
    .matrix_in(qk_out),
    .matrix_out(masked_qk)
);

//////////////////////////////////////////////////////////////////////////////
// ONLINE SOFTMAX
//////////////////////////////////////////////////////////////////////////////

wire [N*8-1:0] softmax_out;
wire softmax_valid;

ONLINE_SOFTMAX #(
    .N(N),
    .AW(AW)
)
SOFTMAX
(
    .clk(clk),
    .reset(reset),

    .valid_in(qk_valid),

    .matrix_in(masked_qk),

    .valid_out(softmax_valid),

    .softmax_out(softmax_out)
);

//////////////////////////////////////////////////////////////////////////////
// ATTENTION × V
//////////////////////////////////////////////////////////////////////////////

wire [N*N*AW-1:0] av_out;
wire av_valid;

MMU #(
    .N(N),
    .BW(8),
    .AW(AW)
)
AV_MMU
(
    .clk(clk),
    .reset(reset),

    .enable(start),
    .clear(reset),

    .valid_in(softmax_valid),

    .act_in(softmax_out),

    .wt_in(v_data),

    .valid_out(av_valid),

    .acc_out(av_out)
);

//////////////////////////////////////////////////////////////////////////////
// MULTIHEAD OUTPUT
//////////////////////////////////////////////////////////////////////////////

genvar h;

generate

for(h=0;h<HEADS;h=h+1) begin : HEAD_GEN

    assign attention_out[(h*N*N*AW)+:(N*N*AW)] = av_out;

end

endgenerate

assign valid_out = av_valid;

endmodule
