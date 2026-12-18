`timescale 1ns/1ps
module tick #(
    parameter int clk_freq = 100_000_000
)(
    input  logic clk, rst,
    output logic tick_ms
);
    localparam int CYCLES_PER_MS = clk_freq / 1000;
    localparam int WIDTH = $clog2(CYCLES_PER_MS);
    logic [WIDTH-1:0] counter;

    always_ff @(posedge clk) begin
        if (rst) begin
            counter <= 0;
            tick_ms <= 0;
        end else if (counter == WIDTH'(CYCLES_PER_MS - 1)) begin
            counter <= 0;
            tick_ms <= 1;
        end else begin
            counter <= counter + 1'b1;
            tick_ms <= 0;
        end
    end
endmodule
