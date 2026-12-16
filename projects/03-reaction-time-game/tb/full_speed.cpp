// Independent test at the board divider. Each step is one full clock.
#include "Vreaction_game.h"
#include <cstdint>
#include <iostream>
#include <stdexcept>

int main() {
    Vreaction_game game;
    auto step = [&]() {
        game.clk = 0;
        game.eval();
        game.clk = 1;
        game.eval();
    };
    auto run = [&](uint32_t n) { while (n--) step(); };
    const uint32_t ms = 100000, latency = 5 * ms + 3;
    game.btnu = 1;
    game.btnl = game.btnc = game.sw0 = 0;
    run(10);
    game.btnu = 0;
    run(10);
    if (game.led != 0x80) throw std::runtime_error("Reset");
    game.btnl = 1;
    run(latency);
    if (game.led != 0) throw std::runtime_error("Start");
    game.btnl = 0;
    uint32_t delay = 0;
    while (game.led == 0 && delay < 3047 * ms) {
        step();
        ++delay;
    }
    if (game.led != 255 || delay < 1000 * ms || delay % ms)
        throw std::runtime_error("Cue timing");
    run(237 * ms - latency);
    game.btnc = 1;
    run(latency - 1);
    if (game.led != 255) throw std::runtime_error("Premature hit");
    step();
    if (game.led != 23) throw std::runtime_error("Tens");
    game.sw0 = 1;
    run(3);
    if (game.led != 7) throw std::runtime_error("Units");
    std::cout << "PASS: wait " << delay << " clocks, hit 23700000 clocks, LEDs 23 / 7\n";
    game.final();
}
