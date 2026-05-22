`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:14:00
// Design Name: 
// Module Name: WAVEFRONT_SKEW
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

module WAVEFRONT_SKEW #(
    parameter N  = 4,
    parameter BW = 8
)(
    input clk,
    input reset,

    input valid_in,

    input [N*BW-1:0] data_in,

    output reg valid_out,
    output reg [N*BW-1:0] data_out
);

integer i,j;

reg [BW-1:0] delay [0:N-1][0:N-1];
reg [N-1:0] valid_pipe;

always @(posedge clk) begin

    if(reset) begin

        valid_out <= 0;
        data_out  <= 0;

        for(i=0;i<N;i=i+1)
            for(j=0;j<N;j=j+1)
                delay[i][j] <= 0;

    end
    else begin

        valid_pipe[0] <= valid_in;

        for(i=1;i<N;i=i+1)
            valid_pipe[i] <= valid_pipe[i-1];

        valid_out <= valid_pipe[N-1];

        for(i=0;i<N;i=i+1) begin

            delay[i][0] <= data_in[(i*BW)+:BW];

            for(j=1;j<N;j=j+1)
                delay[i][j] <= delay[i][j-1];

            data_out[(i*BW)+:BW] <= delay[i][i];

        end
    end
end

endmodule
