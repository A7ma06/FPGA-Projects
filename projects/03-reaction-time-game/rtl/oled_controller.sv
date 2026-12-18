`timescale 1ns/1ps
// rst is synchronous, active high, for cold startup. Reset the game separately.
// Board outputs oled_vdd, oled_vbat and oled_res are all ACTIVE LOW.
module oled_controller (
    input  logic        clk, rst,
    input  logic [2:0]  game_state,
    input  logic [11:0] reaction_time,   // unsigned milliseconds
    output logic        oled_sclk, oled_sdin, oled_dc,
    output logic        oled_res, oled_vdd, oled_vbat,
    output logic        ready            // first full message has been sent
);
    // Match the order of the enum in game_fsm.sv.
    localparam logic [2:0] IDLE=0, WAITING=1, GO=2, EARLY=3, RESULT=4;

    typedef enum logic [3:0] {
        POWER_UP, WAIT_VDD, RESET_LOW, RESET_RELEASE, CONFIGURE,
        WAIT_VBAT, CLEAR_RAM, DISPLAY_ON, CHECK, CONVERT, DRAW
    } phase_t;
    phase_t phase;

    logic [23:0] timer;                   // up to 10,000,000 clocks
    logic [4:0]  cmd_index;
    logic [8:0]  addr;                    // one 128 x 32 frame = 512 bytes
    logic [2:0]  saved_state;
    logic [11:0] saved_time, remainder_ms;
    logic [3:0]  thousands, hundreds, tens;
    logic        spi_start, spi_busy, spi_done, sending;
    logic [7:0]  tx_byte, pixel_byte;

    // Commands follow Digilent Nexys Video reference manual section 15.
    // Horizontal addressing walks columns 0..127, then pages 0..3 and wraps.
    localparam logic [4:0] LAST_CMD = 5'd25;
    function automatic logic [7:0] command(input logic [4:0] n);
        case (n)
             0: command=8'hAE;                         // display off
             1: command=8'hD5;  2: command=8'h80;     // oscillator
             3: command=8'hA8;  4: command=8'h1F;     // 32 rows
             5: command=8'hD3;  6: command=8'h00;     // offset
             7: command=8'h40;                         // start row 0
             8: command=8'h8D;  9: command=8'h14;     // charge pump
            10: command=8'hD9; 11: command=8'hF1;     // pre-charge
            12: command=8'h81; 13: command=8'h0F;     // contrast
            14: command=8'hA0; 15: command=8'hC0;     // panel orientation
            16: command=8'hDA; 17: command=8'h00;     // COM wiring
            18: command=8'h20; 19: command=8'h00;     // horizontal mode
            20: command=8'h21; 21: command=8'h00; 22: command=8'h7F;
            23: command=8'h22; 24: command=8'h00; 25: command=8'h03;
            default: command=8'h00;
        endcase
    endfunction

    // One transfer at a time. done lasts one clock, so mask start on
    // that clock while the sequencer advances the byte address.
    spi_master tx (
        .clk(clk), .rst(rst), .start(spi_start), .data_in(tx_byte),
        .sclk(oled_sclk), .mosi(oled_sdin), .busy(spi_busy), .done(spi_done)
    );
    assign spi_start = sending && !spi_busy && !spi_done;
    always_comb begin
        sending = 1'b1;
        oled_dc = 1'b0;                                // command
        tx_byte = 8'h00;
        case (phase)
            CONFIGURE:  tx_byte = command(cmd_index);
            CLEAR_RAM:  oled_dc = 1'b1;                // write zeros
            DISPLAY_ON: tx_byte = 8'hAF;
            DRAW: begin
                oled_dc = 1'b1;                        // pixel data
                tx_byte = pixel_byte;
            end
            default: sending = 1'b0;
        endcase
    end

    // The controller owns the power sequence. The game can keep running
    // while we send an entire frame from one saved copy of the inputs.
    always_ff @(posedge clk) begin
        if (rst) begin
            phase <= POWER_UP;
            oled_vdd <= 1'b1;
            oled_vbat <= 1'b1;
            oled_res <= 1'b1;
            ready <= 1'b0;
            timer <= 0;
            cmd_index <= 0;
            addr <= 0;
            saved_state <= IDLE;
            saved_time <= 0;
            remainder_ms <= 0;
            thousands <= 0;
            hundreds <= 0;
            tens <= 0;
        end else begin
            case (phase)
                POWER_UP: begin
                    oled_vdd <= 1'b0;
                    timer <= 24'd99_999;               // 1 ms
                    phase <= WAIT_VDD;
                end
                WAIT_VDD: begin
                    if (timer != 0) timer <= timer - 1'b1;
                    else begin
                        oled_res <= 1'b0;
                        timer <= 24'd999;              // 10 us
                        phase <= RESET_LOW;
                    end
                end
                RESET_LOW: begin
                    if (timer != 0) timer <= timer - 1'b1;
                    else begin
                        oled_res <= 1'b1;
                        timer <= 24'd999;
                        phase <= RESET_RELEASE;
                    end
                end
                RESET_RELEASE: begin
                    if (timer != 0) timer <= timer - 1'b1;
                    else phase <= CONFIGURE;
                end
                CONFIGURE: if (spi_done) begin
                    if (cmd_index == LAST_CMD) begin
                        oled_vbat <= 1'b0;
                        timer <= 24'd9_999_999;        // 100 ms
                        phase <= WAIT_VBAT;
                    end else cmd_index <= cmd_index + 1'b1;
                end
                WAIT_VBAT: begin
                    if (timer != 0) timer <= timer - 1'b1;
                    else phase <= CLEAR_RAM;
                end
                CLEAR_RAM: if (spi_done) begin
                    addr <= addr + 1'b1;               // 511 wraps to 0
                    if (addr == 511) phase <= DISPLAY_ON;
                end
                DISPLAY_ON: if (spi_done) phase <= CHECK;
                CHECK: begin
                    // Ignore changes to the running timer until RESULT.
                    if (!ready || game_state != saved_state ||
                        (game_state == RESULT && reaction_time != saved_time)) begin
                        saved_state <= game_state;
                        saved_time <= reaction_time;
                        remainder_ms <= reaction_time;
                        thousands <= 0;
                        hundreds <= 0;
                        tens <= 0;
                        if (game_state == RESULT) phase <= CONVERT;
                        else phase <= DRAW;
                    end
                end
                CONVERT: begin
                    // Subtract one decimal place value per clock. The final
                    // remainder is the units digit. No divider is needed.
                    if (remainder_ms >= 1000) begin
                        remainder_ms <= remainder_ms - 12'd1000;
                        thousands <= thousands + 1'b1;
                    end else if (remainder_ms >= 100) begin
                        remainder_ms <= remainder_ms - 12'd100;
                        hundreds <= hundreds + 1'b1;
                    end else if (remainder_ms >= 10) begin
                        remainder_ms <= remainder_ms - 12'd10;
                        tens <= tens + 1'b1;
                    end else phase <= DRAW;
                end
                DRAW: if (spi_done) begin
                    addr <= addr + 1'b1;
                    if (addr == 511) begin
                        ready <= 1'b1;
                        phase <= CHECK;
                    end
                end
                default: phase <= CHECK;
            endcase
        end
    end

    // Ten ASCII characters, each a 5 x 7 glyph scaled up by two.
    // Each hex byte is one vertical column, bit zero at the top.
    function automatic logic [39:0] glyph(input logic [7:0] ch);
        case (ch)
            "0": glyph=40'h3E_51_49_45_3E;
            "1": glyph=40'h00_42_7F_40_00;
            "2": glyph=40'h42_61_51_49_46;
            "3": glyph=40'h21_41_45_4B_31;
            "4": glyph=40'h18_14_12_7F_10;
            "5": glyph=40'h27_45_45_45_39;
            "6": glyph=40'h3C_4A_49_49_30;
            "7": glyph=40'h01_71_09_05_03;
            "8": glyph=40'h36_49_49_49_36;
            "9": glyph=40'h06_49_49_29_1E;
            "A": glyph=40'h7E_09_09_09_7E;
            "D": glyph=40'h7F_41_41_22_1C;
            "E": glyph=40'h7F_49_49_49_41;
            "G": glyph=40'h3E_41_49_49_7A;
            "I": glyph=40'h00_41_7F_41_00;
            "L": glyph=40'h7F_40_40_40_40;
            "M": glyph=40'h7F_02_0C_02_7F;
            "O": glyph=40'h3E_41_41_41_3E;
            "R": glyph=40'h7F_09_19_29_46;
            "S": glyph=40'h46_49_49_49_31;
            "T": glyph=40'h01_01_7F_01_01;
            "W": glyph=40'h3F_40_38_40_3F;
            "Y": glyph=40'h03_04_78_04_03;
            "!": glyph=40'h00_00_5F_00_00;
            default: glyph=40'd0;
        endcase
    endfunction

    function automatic logic [7:0] digit(input logic [3:0] n);
        digit = 8'h30 + {4'b0, n};
    endfunction

    logic [79:0] message;
    always_comb begin
        case (saved_state)
            WAITING: message = "   WAIT   ";
            GO:      message = "    GO    ";
            EARLY:   message = "TOO EARLY!";
            RESULT:  message = {" ", (saved_time >= 1000 ? digit(thousands) : 8'h20),
                                (saved_time >= 100 ? digit(hundreds) : 8'h20),
                                (saved_time >= 10 ? digit(tens) : 8'h20),
                                digit(remainder_ms[3:0]), " MS  "};
            default: message = "  READY   ";
        endcase
    end

    // Ten 12-pixel cells, starting at column 5. Blank the top/bottom pages.
    // Count explicitly so no divide-by-12 is required.
    logic [3:0] slot, offset;
    always_ff @(posedge clk) begin
        if (rst || phase != DRAW) begin
            slot <= 0;
            offset <= 0;
        end else if (spi_done) begin
            if (addr[6:0] == 127) begin
                slot <= 0;
                offset <= 0;
            end else if (addr[6:0] >= 5 && addr[6:0] < 124) begin
                if (offset == 11) begin
                    slot <= slot + 1'b1;
                    offset <= 0;
                end else offset <= offset + 1'b1;
            end
        end
    end

    logic [39:0] shape;
    logic [7:0] column;
    logic [3:0] nibble;
    always_comb begin
        shape = glyph(message[79 - 8*slot -: 8]);
        column = 0;
        if (offset < 10) column = shape[39 - 8*offset[3:1] -: 8];
        nibble = (addr[8:7] == 1) ? column[3:0] : column[7:4];
        pixel_byte = 0;
        if ((addr[8:7] == 1 || addr[8:7] == 2) && addr[6:0] >= 5 && addr[6:0] < 125)
            for (int k=0; k<4; k=k+1) pixel_byte[2*k +: 2] = {2{nibble[k]}};
    end
endmodule
