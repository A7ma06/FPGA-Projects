# FPGA Projects

I built these three projects in SystemVerilog on the **Digilent Nexys Video**. I started by blinking one LED, used PWM to control its brightness, then built a reaction game with all eight LEDs and the OLED. Each design uses the board’s 100 MHz clock to drive the Artix-7.

[SystemVerilog](hw/rtl/) · [Pin constraints](hw/constraints/) · [Build in Vivado](docs/build.md) · [Verification](verification/)

| Project | What I tested on the board | Source |
| --- | --- | --- |
| [03 · Reaction time game](docs/reaction-game.md) | Wait for the lights, press Centre and read the score in milliseconds | [RTL](hw/rtl/reaction-game/) |
| [02 · PWM dimmer](docs/pwm-dimmer.md) | Compare LED0 at 50% and 1.5625% duty | [RTL](hw/rtl/pwm-dimmer/) |
| [01 · LED blinker](docs/led-blinker.md) | Toggle LED0 every half second | [RTL](hw/rtl/led-blinker/) |

## Reaction time game

**I scored 6 ms by predicting when the lights would come on.** The game starts counting as it lights all eight LEDs and stops when it registers the button press. If it registers the press before the cue, the OLED shows `TOO EARLY!`.

| Wait | Go | My 6 ms score |
| :---: | :---: | :---: |
| [![WAIT with all LEDs off](docs/assets/reaction-game/wait.jpg)](docs/assets/reaction-game/wait.jpg) | [![GO with all eight LEDs on](docs/assets/reaction-game/go.jpg)](docs/assets/reaction-game/go.jpg) | [![The board showing 6 MS and four lit LEDs](docs/assets/reaction-game/6ms.jpg)](docs/assets/reaction-game/6ms.jpg) |

## How I timed it

![Game inputs and counters, direct LED cue and SPI display path](docs/assets/reaction-game/architecture.svg)

I used the LEDs for the cue because I wanted the timer and the lights to start on the same clock edge. The OLED takes 512 bytes to redraw. It can update in the background while the game checks the button.

The [full simulation](verification/reaction-game/check_top.cpp) drives the buttons and reads the simulated SPI pins. It catches an early press, starts another round and decodes `177 MS` from the pixels.

[Play a round](docs/reaction-game.md) · [See the test results](verification/reaction-game/simulation.txt) · [Run the tests](verification/README.md#reaction-time-game)
