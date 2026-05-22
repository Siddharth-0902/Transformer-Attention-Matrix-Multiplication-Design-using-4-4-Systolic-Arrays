`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:19:01
// Design Name: 
// Module Name: ONLINE_SOFTMAX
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

module ONLINE_SOFTMAX #(
    parameter N  = 4,
    parameter AW = 32
)(
    input clk,
    input reset,

    input valid_in,

    input signed [N*N*AW-1:0] matrix_in,

    output reg valid_out,

    output reg signed [N*8-1:0] softmax_out
);

integer i;

reg signed [AW-1:0] max_val;
reg signed [AW-1:0] temp;

reg [31:0] sum_exp;
reg [31:0] exp_val [0:N-1];

always @(posedge clk) begin

    if(reset) begin

        valid_out  <= 0;
        softmax_out <= 0;

    end
    else begin

        if(valid_in) begin

            max_val = matrix_in[0+:AW];

            for(i=0;i<N;i=i+1) begin

                temp = matrix_in[(i*AW)+:AW];

                if(temp > max_val)
                    max_val = temp;

            end

            sum_exp = 0;

            for(i=0;i<N;i=i+1) begin

                temp = matrix_in[(i*AW)+:AW];

                if(temp >= max_val)
                    exp_val[i] = 256;

                else if(temp >= max_val-2)
                    exp_val[i] = 128;

                else if(temp >= max_val-4)
                    exp_val[i] = 64;

                else
                    exp_val[i] = 8;

                sum_exp = sum_exp + exp_val[i];

            end

            for(i=0;i<N;i=i+1) begin

                softmax_out[(i*8)+:8]
                    <= (exp_val[i] << 8) / sum_exp;

            end

            valid_out <= 1;

        end
        else begin

            valid_out <= 0;

        end
    end
end

endmodule