# 03 · Reaction time game

[All projects](../README.md) · [RTL](../hw/rtl/reaction-game/) · [XDC](../hw/constraints/reaction_game.xdc) · [Simulation](../verification/README.md#reaction-time-game)

I wanted to see how close I could get to the instant the LEDs came on. **I predicted the cue and got 6 ms.** That’s the interval the FPGA counted between entering `GO` and accepting my press.

| Ready | 6 ms by prediction | Another round |
| :---: | :---: | :---: |
| [<img src="assets/reaction-game/ready.jpg" alt="READY and LED0 on" height="280">](assets/reaction-game/ready.jpg) | [<img src="assets/reaction-game/6ms.jpg" alt="6 MS result" height="280">](assets/reaction-game/6ms.jpg) | [<img src="assets/reaction-game/177ms.jpg" alt="177 MS result" height="280">](assets/reaction-game/177ms.jpg) |

## Play a round

1. When the OLED says `READY`, press **Left**. The LEDs go out and the [display shows WAIT](assets/reaction-game/wait.jpg).
2. Press **Centre** as soon as [all eight LEDs light up](assets/reaction-game/go.jpg). Four LEDs stay on while the OLED shows your score.
3. If you press early, alternating LEDs come on and the display reads `TOO EARLY!`.
4. Press **Left** once to return to `READY` and again to start. **Up** resets the game at any time.

## What counts as early?

The [state machine](../hw/rtl/reaction-game/game_fsm.sv) checks the press before it checks whether the wait has ended. A press accepted on the **last waiting tick** still counts as early. Once the state changes to `GO`, a press ends the round and the score stays on screen.

The [button circuit](../hw/rtl/reaction-game/button_debounce.sv) passes each input through two flip-flops, then checks it every millisecond. Five samples in a row confirm the new level. A stable press takes roughly 4–5 ms to register, depending on where it falls between ticks. That delay is included in the score. Holding the button generates a single press. Release it before trying again.

## Why the cue uses LEDs

![The game drives the LEDs directly and sends a copy of the state and score to the OLED driver](assets/reaction-game/architecture.svg)

The [millisecond tick](../hw/rtl/reaction-game/ms_tick.sv) is high for one clock every 100,000 cycles. All the logic still runs at 100 MHz.

When I press Left, the FSM samples the [16-bit LFSR](../hw/rtl/reaction-game/lfsr.sv) and sets the wait to `1000 + (random_num % 2001)` milliseconds. I save that value once so the target stays fixed while the LFSR keeps shifting.

On `GO`, the LEDs turn on and the 12-bit timer starts. It stops at 4095 ms if I leave it running. It then holds that value until I press Centre, so a late press can’t roll the score back to zero.

## How the score reaches the screen

The [OLED controller](../hw/rtl/reaction-game/oled_controller.sv) saves the state and score together. It converts the score to decimal by subtracting thousands, hundreds and tens. The remainder gives the units digit.

One frame is 128 × 32 pixels at one bit per pixel, or 512 bytes. At [10 MHz SPI](../hw/rtl/reaction-game/spi_master.sv), the 4096 data bits take 409.6 µs before gaps between bytes. The LED cue goes straight from the FSM to the board, so the player doesn’t have to wait for a frame.

I kept the resets separate in [top.sv](../hw/rtl/reaction-game/top.sv). At power-up, the game waits for the first OLED frame. Pressing Up resets the game while the screen stays powered. If the display also waited for its own `ready` signal to leave reset, neither circuit would start.

[Build in Vivado](build.md) · [Check the 6 ms result in simulation](../verification/reaction-game/test_game.sv)
