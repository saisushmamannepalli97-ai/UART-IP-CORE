`timescale 1ns / 1ps

module tb_uart_top;

// Testbench signals
reg clk;
reg rst;
reg tx_start;
reg [7:0] tx_data;

wire tx;
wire tx_busy;
wire tx_done;

wire [7:0] rx_data;
wire rx_done;
wire rx_busy;

// Loopback connection
wire rx_line;
assign rx_line = tx;

// Instantiate UART Top Module
uart_top uut (
    .clk(clk),
    .rst(rst),
    .tx_start(tx_start),
    .tx_data(tx_data),
    .rx(rx_line),
    .tx(tx),
    .tx_busy(tx_busy),
    .tx_done(tx_done),
    .rx_data(rx_data),
    .rx_done(rx_done),
    .rx_busy(rx_busy)
);

// 100 MHz clock
always #5 clk = ~clk;

// Test sequence
initial begin

    clk = 0;
    rst = 1;
    tx_start = 0;
    tx_data = 8'h00;

    // Apply reset
    #100;
    rst = 0;

    // Send data A5
    #100;
    tx_data = 8'hA5;
    tx_start = 1;

    #10;
    tx_start = 0;

    // Wait for receiver completion
    wait(rx_done == 1'b1);

    #10;

    // Check received data
    if (rx_data == 8'hA5) begin
        $display("UART LOOPBACK TEST PASSED");
        $display("TX DATA = %h", tx_data);
        $display("RX DATA = %h", rx_data);
    end
    else begin
        $display("UART LOOPBACK TEST FAILED");
        $display("RX DATA = %h", rx_data);
    end

    #100;
    $finish;

end

// Timeout protection
initial begin
    #20000000;
    $display("ERROR: Simulation Timeout");
    $finish;
end

endmodule
