`timescale 1ns/1ps
module game_fsm (
    input  logic clk, rst, tick_ms, start_pressed, reaction_pressed,
    input  logic [15:0] random_num,
    output logic [7:0] led,
    output logic [11:0] reaction_time,
    output logic [2:0] state_code
);
    typedef enum logic [2:0] {
        IDLE,
        WAITING,
        GO,
        EARLY,
        RESULT
    } state_t;

    state_t state, next;
    logic [11:0] delay_target, wait_counter;

    assign state_code = state;

    always_comb begin
        next = state;
        case (state)
            IDLE: if (start_pressed) next = WAITING;
            WAITING: begin
                if (reaction_pressed) next = EARLY;
                else if (tick_ms && wait_counter == delay_target - 1) next = GO;
            end
            GO:     if (reaction_pressed) next = RESULT;
            EARLY:  if (start_pressed) next = IDLE;
            RESULT: if (start_pressed) next = IDLE;
            default: next = IDLE;
        endcase
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            wait_counter <= 0;
            delay_target <= 0;
            reaction_time <= 0;
        end else begin
            state <= next;
            if (state == IDLE && start_pressed) begin
                // Sample the LFSR once so the target stays fixed for this round.
                delay_target <= 12'(1000 + (int'(random_num) % 2001));
                wait_counter <= 0;
                reaction_time <= 0;
            end else if (state == WAITING && tick_ms) begin
                wait_counter <= wait_counter + 1'b1;
            end else if (state == GO && tick_ms && reaction_time != 12'hFFF) begin
                reaction_time <= reaction_time + 1'b1;
            end
        end
    end

    always_comb begin
        case (state)
            IDLE:    led = 8'b00000001;
            WAITING: led = '0;
            GO:      led = '1;
            EARLY:   led = 8'b10101010;
            RESULT:  led = 8'b00001111;
            default: led = '0;
        endcase
    end
endmodule
