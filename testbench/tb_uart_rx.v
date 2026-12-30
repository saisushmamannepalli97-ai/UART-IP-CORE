
`timescale 1ns/1ps

module tb_uart_rx;

    reg clk;
    reg rst;
    reg rx;

    wire [7:0] rx_data;
    wire rx_done;
    wire rx_busy;

    reg [7:0] tx_test_data;
    reg rx_done_seen;

    integer i;
    integer errors;
    integer timeout_count;

    // UART Receiver instantiation
    // 16 clock cycles per bit
    uart_rx #(
        .CLK_FREQ(1600),
        .BAUD_RATE(100)
    ) uut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_busy(rx_busy)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Monitor RX completion pulse
    always @(posedge clk) begin

        if (rst)
            rx_done_seen <= 1'b0;

        else if (rx_done)
            rx_done_seen <= 1'b1;

    end

    // Task to send one serial bit
    task send_bit;
        input bit_value;
        begin

            @(negedge clk);
            rx = bit_value;

            repeat(16)
                @(negedge clk);

        end
    endtask

    initial begin

        clk = 0;
        rst = 1;
        rx = 1;

        tx_test_data = 8'hA5;
        rx_done_seen = 0;
        errors = 0;
        timeout_count = 0;

        // Apply reset
        repeat(5)
            @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("--------------------------------");
        $display("UART RX TEST STARTED");
        $display("Expected Data = %h", tx_test_data);
        $display("--------------------------------");

        // Send START bit
        send_bit(1'b0);

        // Send 8 DATA bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin

            send_bit(tx_test_data[i]);

        end

        // Send STOP bit
        send_bit(1'b1);

        // Wait for RX completion with timeout
        while ((rx_done_seen == 1'b0) &&
               (timeout_count < 200)) begin

            @(posedge clk);
            timeout_count = timeout_count + 1;

        end

        // Check timeout
        if (rx_done_seen == 1'b0) begin

            $display("ERROR: RX TIMEOUT");
            errors = errors + 1;

        end

        else begin

            // Check received data
            #1;

            if (rx_data === tx_test_data) begin

                $display("Received Data = %h", rx_data);
                $display("UART RX DATA PASS");

            end

            else begin

                $display("Received Data = %h", rx_data);
                $display("Expected Data = %h", tx_test_data);
                $display("UART RX DATA FAIL");

                errors = errors + 1;

            end

            $display("RX DONE PASS");

            // Check busy signal
            if (rx_busy == 1'b0) begin

                $display("RX BUSY CLEAR PASS");

            end

            else begin

                $display("RX BUSY CLEAR FAIL");
                errors = errors + 1;

            end

        end

        $display("--------------------------------");

        if (errors == 0)
            $display("UART RX TEST PASSED");

        else
            $display("UART RX TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
