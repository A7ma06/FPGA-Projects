`timescale 1ns/1ps
// At 100 MHz, toggle SCLK every five clocks for a 10 MHz serial clock.
module spi_master (
    input  logic clk, rst, start,
    input  logic [7:0] data_in,
    output logic sclk, mosi, busy, done
);
    logic [2:0] clk_counter, bit_counter;
    logic [7:0] shift_reg;
    assign mosi = shift_reg[7];

    always_ff @(posedge clk) begin
        if (rst) begin
            clk_counter <= 0;
            bit_counter <= 0;
            shift_reg <= 0;
            sclk <= 0;
            busy <= 0;
            done <= 0;
        end else begin
            done <= 1'b0;
            if (start && !busy) begin
                shift_reg <= data_in;
                busy <= 1;
                clk_counter <= 0;
                bit_counter <= 0;
                sclk <= 0;
            end else if (busy) begin
                if (clk_counter == 4) begin
                    clk_counter <= 0;
                    sclk <= ~sclk;
                    if (sclk) begin
                        if (bit_counter == 7) begin
                            busy <= 0;
                            done <= 1;
                            bit_counter <= 0;
                        end else begin
                            shift_reg <= {shift_reg[6:0], 1'b0};
                            bit_counter <= bit_counter + 1'b1;
                        end
                    end
                end else clk_counter <= clk_counter + 1'b1;
            end
        end
    end
endmodule
