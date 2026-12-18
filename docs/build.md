# Build on the Nexys Video

[Projects](../README.md) · [Simulation](../verification/) · [Board constraints](../hw/constraints/)

I use one Vivado project per design. All three use the **Artix-7 XC7A200T** (`xc7a200tsbg484-1`) and the board’s **100 MHz** oscillator on R4. Each constraints file defines a 10 ns period.

## Pick a design

| Design | SystemVerilog sources | Top module | Constraints |
| --- | --- | --- | --- |
| [LED blinker](led-blinker.md) | [LedSequentialBlinker.sv](../hw/rtl/led-blinker/LedSequentialBlinker.sv) | `LedSequentialBlinker` | [led_blink.xdc](../hw/constraints/led_blink.xdc) |
| [PWM dimmer](pwm-dimmer.md) | [pwm_led.sv](../hw/rtl/pwm-dimmer/pwm_led.sv) | `pwm_led` | [pwm_led.xdc](../hw/constraints/pwm_led.xdc) |
| [Reaction time game](reaction-game.md) | [All seven .sv files](../hw/rtl/reaction-game/) | `top` | [reaction_game.xdc](../hw/constraints/reaction_game.xdc) |

## Build and program

1. Create an RTL project in Vivado. Select the Nexys Video or enter the part number above.
2. Add the design sources from one row and set the top module. Keep the files in `verification/` out of the synthesis source set.
3. Add the matching XDC. The game file already includes the six OLED pins.
4. Run synthesis and implementation. Review the timing summary and check the pin assignments before generating the bitstream.
5. Power the board and connect the **PROG USB-JTAG** port. In Hardware Manager, select **Open Target → Auto Connect → Program Device** and choose the generated bitstream.

## First check on the board

| Design | What to do | What to look for |
| --- | --- | --- |
| LED blinker | Leave SW0 off | LED0 changes every half second |
| PWM dimmer | Leave SW0 off | LED0 looks dim and steady |
| Reaction time game | Wait for `READY`, press Left, then Centre when the lights come on | The OLED holds the score in ms |

The first two designs use SW0 on E22 for reset and LED0 on T14. I got a `T14 is not a valid site` error when my project part and pin constraints didn’t match. If that happens, check the part before changing the pins.

For the game I use **Up** (F15) for reset, **Left** (C22) to start and **Centre** (B22) to react. The pin assignments come from [Digilent’s Nexys Video master XDC](https://github.com/Digilent/digilent-xdc/blob/master/Nexys-Video-Master.xdc).

If you have an older Vivado project, point its source sets at `hw/rtl/<design>/` and `hw/constraints/`. The testbenches now live under `verification/`.
