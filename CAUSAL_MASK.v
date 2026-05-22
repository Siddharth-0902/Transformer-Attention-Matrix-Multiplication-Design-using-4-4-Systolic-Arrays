`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:20:54
// Design Name: 
// Module Name: CAUSAL_MASK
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

module CAUSAL_MASK #(
    parameter N  = 4,
    parameter AW = 32
)(
    input [N*N*AW-1:0] matrix_in,
    output [N*N*AW-1:0] matrix_out
);

genvar i,j;

generate

for(i=0;i<N;i=i+1) begin : ROWS

    for(j=0;j<N;j=j+1) begin : COLS

        if(j > i) begin

            assign matrix_out[((i*N+j)*AW)+:AW] =
                   -32'sd999999;

        end
        else begin

            assign matrix_out[((i*N+j)*AW)+:AW] =
                   matrix_in[((i*N+j)*AW)+:AW];

        end

    end

end

endgenerate

endmodule
