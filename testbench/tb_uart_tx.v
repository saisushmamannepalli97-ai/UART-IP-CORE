
`timescale 1ns/1ps

module tb_uart_tx;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;
    reg baud_tick;

    wire tx;
    wire tx_busy;
    wire tx_done;

    integer i;
    integer errors;

    reg [9:0] expected_frame;

    // Instantiate UART transmitter
    uart_tx uut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .baud_tick(baud_tick),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    // Generate one baud tick and allow DUT to process it
    task generate_tick;
        begin
            repeat(10) @(negedge clk);

            baud_tick = 1'b1;

            @(posedge clk);
            #1;

            @(negedge clk);
            baud_tick = 1'b0;
        end
    endtask

    initial begin

        clk = 0;
        rst = 1;
        tx_start = 0;
        tx_data = 8'hA5;
        baud_tick = 0;
        errors = 0;

        expected_frame = {1'b1, 8'hA5, 1'b0};

        // Apply reset
        repeat(5) @(posedge clk);
        @(negedge clk);
        rst = 0;

        $display("--------------------------------");
        $display("UART TX TEST STARTED");
        $display("Input Data = %h", tx_data);
        $display("--------------------------------");

        // Start transmission
        tx_start = 1;

        @(posedge clk);
        #1;

        @(negedge clk);
        tx_start = 0;

        // Check transmitter busy
        if (tx_busy !== 1'b1) begin
            $display("ERROR: TX busy not asserted");
            errors = errors + 1;
        end

        // Check all 10 UART frame bits
        for (i = 0; i < 10; i = i + 1) begin

            generate_tick();

            if (tx !== expected_frame[i]) begin

                $display("ERROR: Bit %0d Expected=%b Actual=%b",
                         i, expected_frame[i], tx);

                errors = errors + 1;

            end

            else begin

                $display("Bit %0d = %b PASS",
                         i, tx);

            end

        end

        // Check completion
        if (tx_done !== 1'b1) begin
            $display("ERROR: TX done not asserted");
            errors = errors + 1;
        end

        if (tx_busy !== 1'b0) begin
            $display("ERROR: TX busy not cleared");
            errors = errors + 1;
        end

        $display("--------------------------------");

        if (errors == 0)
            $display("UART TX TEST PASSED");
        else
            $display("UART TX TEST FAILED: %0d errors", errors);

        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule