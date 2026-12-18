#include "Vtop.h"
static Vtop dut;
#include "display_check.h"

constexpr int ms = 100000;  // 100 MHz
static void wait_led(int led, int timeout) {
    int deadline = cycle + timeout;
    while (dut.led != led && cycle < deadline) tick();
    check(dut.led == led, "LED timeout for " + to_string(led));
}

int main() {
    dut.rst = 1;
    dut.btn_start = 0;
    dut.btn_reaction = 0;
    check(receive() == Frame{}, "Display clear");
    expect("  READY   ");
    dut.rst = 0;
    advance(ms);

    // Reject a short start pulse and count a held press once.
    dut.btn_start = 1;
    advance(2 * ms);
    dut.btn_start = 0;
    advance(6 * ms);
    check(dut.led == 1 && pixels.empty(), "Start bounce");

    dut.btn_start = 1;
    wait_led(0, 6 * ms);
    expect("   WAIT   ");
    dut.btn_reaction = 1;
    wait_led(0xaa, 6 * ms);
    expect("TOO EARLY!");
    dut.btn_reaction = 0;
    dut.btn_start = 0;
    advance(6 * ms);

    // Return to READY, then start a new round.
    dut.btn_start = 1;
    wait_led(1, 6 * ms);
    expect("  READY   ");
    dut.btn_start = 0;
    advance(6 * ms);
    dut.btn_start = 1;
    wait_led(0, 6 * ms);
    int start = cycle;
    expect("   WAIT   ");
    dut.btn_start = 0;
    wait_led(0xff, 3000 * ms);
    int go = cycle;
    // The FSM sees the debouncer pulse one system clock after tick_ms.
    int wait_cycles = go - start + 1;
    check(wait_cycles >= 1000 * ms && wait_cycles <= 3000 * ms && wait_cycles % ms == 0, "Wait interval");
    cout << "PASS wait " << wait_cycles / ms << " ms\n";
    expect("    GO    ");

    // Set BTNC halfway through millisecond 173. The fifth sample is at 177.
    advance(go + 172 * ms + ms / 2 - cycle);
    dut.btn_reaction = 1;
    wait_led(0x0f, 6 * ms);
    check(cycle - go == 177 * ms + 1, "Press timing");
    expect("  177 MS  ");
    advance(10 * ms);
    check(dut.led == 0x0f && pixels.empty(), "Result hold");
    dut.btn_reaction = 0;
    dut.rst = 1;
    wait_led(1, 5);
    expect("  READY   ");
    check(!dut.oled_vdd && !dut.oled_vbat && dut.oled_res && commands.size()==27,
          "Game reset restarted OLED");
    cout << "PASS top at 100 MHz, " << cycle << " cycles\n";
    dut.final();
}
