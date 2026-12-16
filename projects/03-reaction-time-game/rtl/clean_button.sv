`timescale 1ns/1ps
// Require STABLE_CYCLES samples in a row for either change of level.
module clean_button #(
    parameter integer STABLE_CYCLES = 500000
) (
    input  logic clk, rst, pin,
    output logic held, pressed
);
    localparam integer W = (STABLE_CYCLES > 1) ? $clog2(STABLE_CYCLES) : 1;
    (* ASYNC_REG = "TRUE" *) logic meta, sync_pin;
    logic [W-1:0] count;

    always_ff @(posedge clk) begin
        meta <= pin;
        sync_pin <= meta;
        pressed <= 1'b0;
        if (rst) begin
            held <= 1'b0;
            count <= '0;
        end else if (sync_pin == held) begin
            count <= '0;
        end else if (count == W'(STABLE_CYCLES - 1)) begin
            held <= sync_pin;
            pressed <= sync_pin;
            count <= '0;
        end else begin
            count <= count + 1'b1;
        end
    end
endmodule
