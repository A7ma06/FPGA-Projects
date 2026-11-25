// Project 02 — PWM LED Dimmer (fixed-duty demonstration)
// Reconstructed from the RTL shared in development.
// Default 1024 / 65536 = 1.5625% duty cycle at approximately 1.526 kHz.
module pwm_led #(
    parameter integer DUTY_COUNTS = 1024
) (
    input  logic clk,
    input  logic rst,
    output logic led
);

    logic [15:0] counter;

    always_ff @(posedge clk) begin
        if (rst) begin
            counter <= '0;
            led     <= 1'b0;
        end else begin
            counter <= counter + 1'b1; // 16-bit wraparound is intentional
            if (counter < DUTY_COUNTS)
                led <= 1'b1;
            else
                led <= 1'b0;
        end
    end

endmodule
