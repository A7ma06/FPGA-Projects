# Project 03 · Reaction time game

I built this on the Nexys Video in SystemVerilog. Press **Left** to start, wait for all eight LEDs to light up, then hit **Centre**. The OLED shows the time in milliseconds. Press too soon and you get `TOO EARLY!`.

| Waiting for the cue | All eight LEDs on | Result on the OLED |
| :---: | :---: | :---: |
| [![WAIT with all user LEDs off](media/wait.jpg)](media/wait.jpg) | [![GO with all eight LEDs on](media/go.jpg)](media/go.jpg) | [![6 MS with four LEDs on](media/6ms.jpg)](media/6ms.jpg) |

The 6 ms photo shows how close a press can land to the cue. The game timestamps the debounced button event, so a player can anticipate the lights. [More photos and test results](RESULTS.md)

## Playing another round

Press **Left** once to return to `READY` after a result or false start, then again to play. **Up** resets the game at any point.

## How it works

I used the LEDs as the cue so the timer starts on the same clock edge as the lights. The OLED takes longer to draw, so it gets a copy of the state and score and updates independently.

- [Tick generator](rtl/ms_tick.sv) and [buttons](rtl/button_debounce.sv) share the 100 MHz clock. A one-cycle enable every 100,000 clocks gives the game its 1 ms time base. Each button has its own synchroniser and needs five samples to register a change.
- [Game FSM](rtl/game_fsm.sv) samples the [16-bit LFSR](rtl/lfsr.sv) once at the start of a round. The target is `1000 + (random_num % 2001)` ticks. A press on the last waiting tick still counts as early.
- On `GO` the counter runs until a press or the 4095 ms limit. It holds at the limit until a press ends the round.
- [OLED controller](rtl/oled_controller.sv) sends a 512-byte frame to the 128 × 32 display over [10 MHz SPI](rtl/spi_master.sv). It draws the score once the round ends.
- [Top](rtl/top.sv) keeps the game in reset until the first frame is ready. The reset button leaves the display powered, so a new round skips the OLED startup sequence.

## Build in Vivado

1. Create an RTL project for the Nexys Video, part `xc7a200tsbg484-1`.
2. Add the seven SystemVerilog files in [rtl](rtl/) as design sources. Select `top` as the top module.
3. Add [reaction_game.xdc](constraints/reaction_game.xdc) as the only constraints file. It includes the clock, three buttons, eight LEDs and OLED.
4. Run synthesis and implementation. Check timing and generate the bitstream.
5. Program the FPGA over USB-JTAG in Hardware Manager. Look for `READY` and LED0.

## Run the tests

From this directory on Linux or WSL with Verilator 5, Make and a C++20 compiler installed, run

```sh
sh tb/run.sh
```

The testbench uses the board clock divider. It checks the LED patterns and reads the pixels back from the simulated SPI pins. [Test details](RESULTS.md#simulation)
