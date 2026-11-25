`timescale 1ns / 1ps

// Reconstructed and slightly cleaned-up testbench from the working
// 10-cycle XSim waveform shared during Project 01 development.
module tb_led_blink;
    logic clk = 1'b0;
    logic rst;
    logic led;

    LedSequentialBlinker #(
        .TOGGLE_CYCLES(10)
    ) led_blink_inst (
        .clk(clk),
        .rst(rst),
        .led(led)
    );

    always #5 clk = ~clk;

    initial begin
        rst = 1'b1;
        #10 rst = 1'b0;

        repeat (10) @(posedge clk);
        @(negedge clk);
        if (led !== 1'b1)
            $error("FAIL: LED must be ON after 10 counted rising edges");

        repeat (10) @(posedge clk);
        @(negedge clk);
        if (led !== 1'b0)
            $error("FAIL: LED must be OFF after 20 counted rising edges");

        $display("Test completed");
        $finish;
    end
endmodule
