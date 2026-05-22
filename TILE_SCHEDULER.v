`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.05.2026 14:22:00
// Design Name: 
// Module Name: TILE_SCHEDULER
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

module TILE_SCHEDULER #(
    parameter SEQ_LEN = 16,
    parameter TILE    = 4
)(
    input clk,
    input reset,

    input start,

    output reg valid_tile,
    output reg done,

    output reg [15:0] q_tile,
    output reg [15:0] k_tile,
    output reg [15:0] v_tile
);

localparam IDLE    = 0;
localparam LOAD    = 1;
localparam COMPUTE = 2;
localparam NEXT    = 3;
localparam FINISH  = 4;

reg [2:0] state;

always @(posedge clk) begin

    if(reset) begin

        state <= IDLE;

        valid_tile <= 0;
        done <= 0;

        q_tile <= 0;
        k_tile <= 0;
        v_tile <= 0;

    end
    else begin

        case(state)

        IDLE: begin

            done <= 0;

            if(start)
                state <= LOAD;

        end

        LOAD: begin

            valid_tile <= 1;

            state <= COMPUTE;

        end

        COMPUTE: begin

            valid_tile <= 0;

            state <= NEXT;

        end

        NEXT: begin

            q_tile <= q_tile + TILE;
            k_tile <= k_tile + TILE;
            v_tile <= v_tile + TILE;

            if(q_tile >= SEQ_LEN-TILE)
                state <= FINISH;
            else
                state <= LOAD;

        end

        FINISH: begin

            done <= 1;
            state <= IDLE;

        end

        endcase

    end
end

endmodule
