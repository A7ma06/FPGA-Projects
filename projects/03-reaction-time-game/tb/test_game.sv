`timescale 1ns/1ps
module test_game;
    bit clk, rst, tick_ms, start_pressed, reaction_pressed;
    logic [15:0] random_num;
    logic [7:0] led;
    logic [11:0] reaction_time;
    logic [2:0] state_code;

    game_fsm dut (.*);

    task automatic step(input bit tick, start, react);
        tick_ms = tick;
        start_pressed = start;
        reaction_pressed = react;
        #5 clk = 1;
        #5 clk = 0;
    endtask

    task automatic check_state(input int code, lamps, score);
        if (int'(state_code) != code || int'(led) != lamps || int'(reaction_time) != score)
            $fatal(1, "Expected state %0d LEDs %h score %0d, got %0d %h %0d",
                   code, lamps, score, state_code, led, reaction_time);
    endtask

    task automatic round_start(input logic [15:0] sample, input int delay_ms);
        random_num = sample;
        step(0, 1, 0);
        random_num = ~sample;
        repeat (delay_ms - 1) begin
            step(0, 0, 0);
            step(1, 0, 0);
            check_state(1, 0, 0);
        end
    endtask

    initial begin
        rst = 1;
        step(1, 1, 1);
        rst = 0;
        check_state(0, 1, 0);

        // Pressing on the final waiting tick still counts as early.
        round_start(2001, 1000);
        step(1, 0, 1);
        check_state(3, 170, 0);
        step(0, 1, 0);
        check_state(0, 1, 0);

        round_start(2000, 3000);
        step(1, 0, 0);
        check_state(2, 255, 0);
        repeat (4100) step(1, 0, 0);
        check_state(2, 255, 4095);
        step(0, 0, 1);
        check_state(4, 15, 4095);
        step(0, 1, 0);
        round_start(2001, 1000);
        step(1, 0, 0);
        repeat (6) step(1, 0, 0);
        step(0, 0, 1);
        repeat (10) step(1, 0, 0);
        check_state(4, 15, 6);
        $display("PASS delay limits, early priority, saturation, replay and 6 ms hold");
        $finish;
    end
endmodule
