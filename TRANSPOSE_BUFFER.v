`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:15:54
// Design Name: 
// Module Name: TRANSPOSE_BUFFER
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


module TRANSPOSE_BUFFER #(
    parameter N  = 4,
    parameter BW = 8
)(
    input [N*N*BW-1:0] matrix_in,
    output [N*N*BW-1:0] matrix_out
);

genvar i,j;

generate

for(i=0;i<N;i=i+1) begin : ROWS

    for(j=0;j<N;j=j+1) begin : COLS

        assign matrix_out[((i*N+j)*BW)+:BW] =
               matrix_in[((j*N+i)*BW)+:BW];

    end

end

endgenerate

endmodule
