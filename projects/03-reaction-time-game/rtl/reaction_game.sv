`timescale 1ns/1ps
// Nexys Video. Accelerate simulation by reducing the clocks per game ms.
module reaction_game #(
    parameter integer CLKS_PER_MS = 100000
) (
    input  logic clk, btnl, btnc, btnu, sw0,
    output logic [7:0] led
);
    // Start in reset after FPGA configuration. BTNU is synchronous after two flops.
    (* ASYNC_REG = "TRUE" *) logic [1:0] reset_pipe = 2'b11;
    (* ASYNC_REG = "TRUE" *) logic [1:0] switch_pipe;
    always_ff @(posedge clk) begin
        reset_pipe  <= {reset_pipe[0], btnu};
        switch_pipe <= {switch_pipe[0], sw0};
    end
    wire rst = reset_pipe[1];
    logic start_press, hit_held;
    clean_button #(.STABLE_CYCLES(5 * CLKS_PER_MS)) start_button (
        .clk(clk), .rst(rst), .pin(btnl), .held(), .pressed(start_press)
    );
    clean_button #(.STABLE_CYCLES(5 * CLKS_PER_MS)) hit_button (
        .clk(clk), .rst(rst), .pin(btnc), .held(hit_held), .pressed()
    );

    typedef enum logic [2:0] {IDLE, WAITING, CUE, RESULT, EARLY, TIMEOUT} state_t;
    state_t state;
    localparam integer W = (CLKS_PER_MS > 1) ? $clog2(CLKS_PER_MS) : 1;
    logic [W-1:0] phase;
    logic [11:0] wait_ms;
    // Keep the two display fields directly, avoiding division in hardware.
    logic [7:0] tens;
    logic [3:0] units;
    logic [15:0] lfsr;
    wire tick = (phase == W'(CLKS_PER_MS - 1));

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            lfsr <= 16'hACE1;
            phase <= '0;
            wait_ms <= '0;
            tens <= '0;
            units <= '0;
        end else begin
            // Free-running Fibonacci LFSR, sample once when a round starts.
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            phase <= tick ? '0 : phase + 1'b1;
            case (state)
                IDLE, RESULT, EARLY, TIMEOUT: begin
                    if (start_press) begin
                        phase <= '0;
                        wait_ms <= 12'd1000 + {1'b0, lfsr[10:0]};
                        tens <= '0;
                        units <= '0;
                        state <= hit_held ? EARLY : WAITING;
                    end
                end
                WAITING: begin
                    // A confirmed press on the cue boundary is still early.
                    if (hit_held) state <= EARLY;
                    else if (tick) begin
                        if (wait_ms == 1) state <= CUE;
                        else wait_ms <= wait_ms - 1'b1;
                    end
                end
                CUE: begin
                    if (tick && tens == 249 && units == 9) state <= TIMEOUT;
                    else begin
                        if (tick) begin
                            if (units == 9) begin
                                units <= '0;
                                tens <= tens + 1'b1;
                            end else units <= units + 1'b1;
                        end
                        if (hit_held) state <= RESULT;
                    end
                end
                default: state <= IDLE;
            endcase
        end
    end

    // 0..249 ten-ms units fit in eight LEDs. SW0 reveals the final digit.
    always_comb begin
        case (state)
            IDLE:    led = 8'h80;
            WAITING: led = 8'h00;
            CUE:     led = 8'hff;
            EARLY:   led = 8'hfe;
            TIMEOUT: led = 8'hfd;
            RESULT:  led = switch_pipe[1] ? {4'b0, units} : tens;
            default: led = 8'h00;
        endcase
    end
endmodule
