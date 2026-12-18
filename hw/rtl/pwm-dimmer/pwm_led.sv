// LED0 stays high for DUTY_COUNTS clocks out of every 65,536.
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
            counter <= counter + 1'b1; // Wrap after 65,535.
            if (counter < DUTY_COUNTS)
                led <= 1'b1;
            else
                led <= 1'b0;
        end
    end

endmodule
