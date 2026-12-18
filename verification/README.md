# Verification

[Projects](../README.md) · [Vivado build](../docs/build.md) · [Simulation log](reaction-game/simulation.txt)

I ran all three designs on the Nexys Video. The hardware results describe what I saw on the board. The tests below check the source in this repo.

## Reaction time game

From the repository root on Linux or WSL, run the following with Verilator 5, Make and a C++20 compiler installed. The [script](reaction-game/run.sh) builds in a temporary directory and removes it on exit.

```sh
sh verification/reaction-game/run.sh
```

| Test | What it checks |
| --- | --- |
| [Full design](reaction-game/check_top.cpp) | Reject a 2 ms pulse, register an early press, replay, wait for GO, capture 177 ms and reset the game without restarting the display |
| [State machine](reaction-game/test_game.sv) | Wait targets of 1,000 and 3,000 ticks, a press on the last waiting tick, saturation at 4,095 ms and a held 6 ms score |
| [OLED controller](reaction-game/check_oled.cpp) | Power sequence, 26 setup bytes, display RAM clear, all five messages, decimal boundaries and an update during a frame |

**Why 177 ms?** The full test raises the raw Centre input 172.5 ms after GO. The debouncer samples it at 173, 174, 175, 176 and 177 ms. The FSM accepts the pulse one 100 MHz clock later. The [SPI monitor](reaction-game/display_check.h) reconstructs the 512-byte frame and checks that the pixels spell `177 MS`.

The [Verilator 5.054 run](reaction-game/simulation.txt) passed all three tests. The full design ran for **202,172,177 clocks** with the normal 100 MHz divider. The simulated wait was 1,692 ms.

[Board photos and controls](../docs/reaction-game.md) · [Game RTL](../hw/rtl/reaction-game/)

## LED blinker

Add [TB_LED.sv](led-blinker/TB_LED.sv) to **Simulation Sources** in the [blinker project](../docs/build.md). Select `tb_led_blink` as simulation top and run behavioural simulation for 210 ns. The test overrides the toggle interval to ten clocks. It checks that the LED is high after ten rising edges and low after twenty.

The original XSim run showed transitions at 105 ns and 205 ns. The same checks passed in Verilator with the current files.

## PWM dimmer

I tried 50% and 1.5625% duty on the board. The lower setting looked visibly dimmer. A separate local simulation counted 32,768 and 1,024 high clocks respectively in each of two 65,536-clock periods. It also checked that reset cleared both outputs. The PWM check was a one-off run.

For both LED designs, Verilator reports `WIDTHEXPAND` when the counter is compared with a 32-bit integer parameter. The blinker uses 26 bits and the dimmer uses 16. The comparisons extend the counter values without dropping any bits.

## Source notes

The first two designs and four game modules (`ms_tick.sv`, `button_debounce.sv`, `lfsr.sv` and `game_fsm.sv`) were reconstructed from my notes, screenshots and final fixes. The photos show my original Vivado build on 18 December 2026. The 100 MHz figure is the input clock. I haven’t included post-route timing or utilisation reports.
