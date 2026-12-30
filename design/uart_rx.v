`timescale 1ns / 1ps

module uart_rx #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600
)
(
    input clk,
    input rst,
    input rx,

    output reg [7:0] rx_data,
    output reg rx_done,
    output reg rx_busy
);

    // Calculate clock cycles per bit
    localparam CLKS_PER_BIT =
        (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // Timing counter
    reg [31:0] clk_count;

    // Data bit counter
    reg [2:0] bit_count;

    // Temporary data register
    reg [7:0] rx_shift_reg;

    // Synchronize asynchronous RX input
    reg rx_sync1;
    reg rx_sync2;

    always @(posedge clk) begin

        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end

        else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end

    end

    // UART receiver FSM
    always @(posedge clk) begin

        if (rst) begin

            state        <= IDLE;
            clk_count    <= 0;
            bit_count    <= 0;
            rx_shift_reg <= 0;
            rx_data      <= 0;
            rx_done      <= 0;
            rx_busy      <= 0;

        end

        else begin

            // Default completion pulse
            rx_done <= 0;

            case (state)

                // IDLE STATE
                IDLE: begin

                    clk_count <= 0;
                    bit_count <= 0;
                    rx_busy <= 0;

                    if (rx_sync2 == 1'b0) begin

                        state <= START;
                        rx_busy <= 1'b1;

                    end

                end

                // START BIT VALIDATION
                START: begin

                    if (clk_count == (CLKS_PER_BIT/2)-1) begin

                        if (rx_sync2 == 1'b0) begin

                            clk_count <= 0;
                            state <= DATA;

                        end

                        else begin

                            state <= IDLE;
                            clk_count <= 0;
                            rx_busy <= 0;

                        end

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end

                // DATA RECEPTION
                DATA: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;

                        rx_shift_reg[bit_count] <= rx_sync2;

                        if (bit_count == 7) begin

                            bit_count <= 0;
                            state <= STOP;

                        end

                        else begin

                            bit_count <= bit_count + 1;

                        end

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end

                // STOP BIT VALIDATION
                STOP: begin

                    if (clk_count == CLKS_PER_BIT-1) begin

                        clk_count <= 0;
                        state <= IDLE;
                        rx_busy <= 0;

                        if (rx_sync2 == 1'b1) begin

                            rx_data <= rx_shift_reg;
                            rx_done <= 1'b1;

                        end

                    end

                    else begin

                        clk_count <= clk_count + 1;

                    end

                end

                default: begin

                    state <= IDLE;
                    clk_count <= 0;
                    rx_busy <= 0;

                end

            endcase

        end

    end

endmodule
