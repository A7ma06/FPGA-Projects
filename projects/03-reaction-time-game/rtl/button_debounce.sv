`timescale 1ns/1ps
module button_debounce #(
    parameter int DEBOUNCE_MS = 5
)(
    input  logic clk, rst, tick_ms, btn_in,
    output logic btn_out, btn_pressed
);
    logic btn_meta, btn_sync;
    logic [2:0] counter;

    always_ff @(posedge clk) begin
        btn_meta <= btn_in;
        btn_sync <= btn_meta;
        btn_pressed <= 1'b0;

        if (rst) begin
            btn_meta <= 0;
            btn_sync <= 0;
            btn_pressed <= 0;
            btn_out <= 0;
            counter <= 0;
        end else if (btn_sync == btn_out) begin
            counter <= 0;
        end else if (tick_ms) begin
            if (int'(counter) == DEBOUNCE_MS - 1) begin
                // Update the level on both edges, pulse only on a press.
                btn_out <= btn_sync;
                btn_pressed <= btn_sync;
                counter <= 0;
            end else begin
                counter <= counter + 1'b1;
            end
        end
    end
endmodule
