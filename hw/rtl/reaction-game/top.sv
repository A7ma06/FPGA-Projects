`timescale 1ns/1ps
module top (
    input  logic       clk,           // 100 MHz
    input  logic       rst,           // active-high game reset button
    input  logic       btn_start,
    input  logic       btn_reaction,
    output logic [7:0] led,
    output logic       oled_sclk, oled_sdin, oled_dc,
    output logic       oled_res, oled_vdd, oled_vbat
);

    logic        tick_ms, start_pressed, reaction_pressed;
    logic [15:0] random_num;
    logic [2:0]  game_state;
    logic [11:0] reaction_time;
    logic        oled_rst, oled_ready, game_rst;

    // Hold the OLED in reset for four clocks at startup. BTNU resets only the game.
    logic [3:0] startup_pipe = 4'b1111;
    (* ASYNC_REG = "TRUE" *) logic [1:0] reset_pipe = 2'b11;

    always_ff @(posedge clk) begin
        startup_pipe <= {startup_pipe[2:0], 1'b0};
        reset_pipe   <= {reset_pipe[0], rst};
    end

    assign oled_rst = startup_pipe[3];
    // Wait for the first frame. A game reset leaves the display powered.
    assign game_rst = oled_rst || reset_pipe[1] || !oled_ready;

    tick #(.clk_freq(100_000_000)) u_tick (
        .clk     (clk),
        .rst     (game_rst),
        .tick_ms (tick_ms)
    );

    button_debounce #(.DEBOUNCE_MS(5)) u_start (
        .clk         (clk),
        .rst         (game_rst),
        .tick_ms     (tick_ms),
        .btn_in      (btn_start),
        .btn_out     (),              // unused held level
        .btn_pressed (start_pressed)  // one-clock pulse to u_game
    );

    button_debounce #(.DEBOUNCE_MS(5)) u_reaction (
        .clk         (clk),
        .rst         (game_rst),
        .tick_ms     (tick_ms),
        .btn_in      (btn_reaction),
        .btn_out     (),
        .btn_pressed (reaction_pressed)
    );

    lfsr u_random (
        .clk        (clk),
        .rst        (game_rst),
        .random_num (random_num)
    );

    // The game owns the LEDs, the current state and the score.
    game_fsm u_game (
        .clk              (clk),
        .rst              (game_rst),
        .tick_ms          (tick_ms),
        .start_pressed    (start_pressed),
        .reaction_pressed (reaction_pressed),
        .random_num       (random_num),
        .led              (led),
        .reaction_time    (reaction_time),
        .state_code       (game_state)
    );

    oled_controller u_display (
        .clk           (clk),
        .rst           (oled_rst),
        .game_state    (game_state),
        .reaction_time (reaction_time),
        .oled_sclk     (oled_sclk),
        .oled_sdin     (oled_sdin),
        .oled_dc       (oled_dc),
        .oled_res      (oled_res),
        .oled_vdd      (oled_vdd),
        .oled_vbat     (oled_vbat),
        .ready         (oled_ready)
    );
endmodule
