`timescale 1ns/1ps
module lfsr (
    input  logic clk, rst,
    output logic [15:0] random_num
);
    wire feedback = random_num[15] ^ random_num[13] ^ random_num[12] ^ random_num[10];

    always_ff @(posedge clk) begin
        if (rst) begin
            random_num <= 16'hACE1;
        end else begin
            random_num <= {random_num[14:0], feedback};
        end
    end
endmodule
