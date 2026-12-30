
`timescale 1ns / 1ps

module uart_top #(
    parameter CLK_FREQ = 100000000,
    parameter BAUD_RATE = 9600
)(
    input clk,
    input rst,

    input tx_start,
    input [7:0] tx_data,
    input rx,

    output tx,
    output tx_busy,
    output tx_done,

    output [7:0] rx_data,
    output rx_done,
    output rx_busy
);

wire baud_tick;

// Baud Generator
baud_generator #(
    .CLK_FREQ(CLK_FREQ),
    .BAUD_RATE(BAUD_RATE)
) baud_inst (
    .clk(clk),
    .rst(rst),
    .baud_tick(baud_tick)
);

// UART Transmitter
uart_tx tx_inst (
    .clk(clk),
    .rst(rst),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .baud_tick(baud_tick),
    .tx(tx),
    .tx_busy(tx_busy),
    .tx_done(tx_done)
);

// UART Receiver
uart_rx #(
    .CLK_FREQ(CLK_FREQ),
    .BAUD_RATE(BAUD_RATE)
) rx_inst (
    .clk(clk),
    .rst(rst),
    .rx(rx),
    .rx_data(rx_data),
    .rx_done(rx_done),
    .rx_busy(rx_busy)
);

endmodule
