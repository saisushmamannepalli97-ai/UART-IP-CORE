`timescale 1ns / 1ps

module uart_tx (
    input clk,
    input rst,
    input tx_start,
    input [7:0] tx_data,
    input baud_tick,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

    // FSM state definitions
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // 8-bit data shift register
    reg [7:0] shift_reg;

    // Counts transmitted data bits
    reg [2:0] bit_count;

    always @(posedge clk) begin

        if (rst) begin

            state     <= IDLE;
            shift_reg <= 8'b0;
            bit_count <= 0;

            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;

        end

        else begin

            // Default: completion pulse is LOW
            tx_done <= 1'b0;
            case (state)
                // IDLE STATE
                IDLE: begin
                    tx      <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start) begin

                        shift_reg <= tx_data;
                        bit_count <= 0;

                        tx_busy <= 1'b1;
                        state <= START;

                    end
                end

                // START BIT
                START: begin

                    if (baud_tick) begin

                        tx <= 1'b0;
                        state <= DATA;

                    end
                end

                // DATA BITS
                DATA: begin

                    if (baud_tick) begin

                        tx <= shift_reg[0];

                        shift_reg <= {1'b0, shift_reg[7:1]};

                        if (bit_count == 7) begin

                            bit_count <= 0;
                            state <= STOP;

                        end
                        else begin

                            bit_count <= bit_count + 1;

                        end
                    end
                end

                // STOP BIT
                STOP: begin

                    if (baud_tick) begin

                        tx <= 1'b1;
                        tx_busy <= 1'b0;
                        tx_done <= 1'b1;

                        state <= IDLE;

                    end
                end

                default: begin

                    state <= IDLE;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;

                end
            endcase
        end
    end
endmodule