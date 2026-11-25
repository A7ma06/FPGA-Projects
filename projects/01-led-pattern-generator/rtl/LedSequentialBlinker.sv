// Project 01 — single-LED blinker milestone for the LED Pattern Generator.
// Reconstructed from the working design shared during development.
// Hardware target: Nexys Video 100 MHz clock; active-high reset via SW0.
module LedSequentialBlinker #(
    parameter integer TOGGLE_CYCLES = 50_000_000
) (
    input  logic clk,
    input  logic rst,
    output logic led
);

    logic [25:0] counter;

    always_ff @(posedge clk) begin
        if (rst) begin
            counter <= '0;
            led     <= 1'b0;
        end else begin
            if (counter == TOGGLE_CYCLES - 1) begin
                counter <= '0;
                led     <= ~led;
            end else begin
                counter <= counter + 1'b1;
            end
        end
    end

endmodule
