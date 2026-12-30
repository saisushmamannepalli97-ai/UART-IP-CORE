
`timescale 1ns/1ps

module tb_baud_generator;

    reg clk;
    reg rst;

    wire baud_tick;

    integer tick_count;
    integer cycle_count;
    integer last_tick_cycle;

    // Instantiate the baud generator
    baud_generator uut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;

    // Monitor output
    always @(posedge clk) begin

        if (rst) begin
            cycle_count = 0;
        end

        else begin
            cycle_count = cycle_count + 1;

            if (baud_tick) begin

                tick_count = tick_count + 1;

                if (tick_count > 1) begin
                    $display("Tick interval = %0d cycles",
                        cycle_count - last_tick_cycle);
                end

                last_tick_cycle = cycle_count;

                $display("Baud tick detected at time %0t", $time);
            end
        end
    end

    initial begin

        clk = 0;
        rst = 1;

        tick_count = 0;
        cycle_count = 0;
        last_tick_cycle = 0;

        // Apply reset
        repeat(5) @(posedge clk);

        @(negedge clk);
        rst = 0;

        $display("UART Baud Generator Test Started");

        // Wait for approximately 3 baud ticks
        repeat(31270) @(posedge clk);

        #1;

        $display("--------------------------------");
        $display("Total baud ticks = %0d", tick_count);
        $display("Expected ticks   = 3");
        $display("--------------------------------");

        if (tick_count == 3)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;

    end

endmodule
