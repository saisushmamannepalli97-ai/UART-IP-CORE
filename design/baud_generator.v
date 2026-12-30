`timescale 1ns / 1ps


module baud_generator #(
    parameter CLK_FREQ  = 100000000,
    parameter BAUD_RATE = 9600
)
(
    input clk,
    input rst,
    output reg baud_tick
);

    // Calculate clock cycles per bit
    localparam CLKS_PER_BIT =
        (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    // Counter
    reg [31:0] count;

    always @(posedge clk) begin

        if (rst) begin
            count <= 0;
            baud_tick <= 0;
        end

        else begin

            if (count == CLKS_PER_BIT - 1) begin
                count <= 0;
                baud_tick <= 1;
            end

            else begin
                count <= count + 1;
                baud_tick <= 0;
            end

        end
    end

endmodule
