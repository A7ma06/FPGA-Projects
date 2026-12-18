# 01 · LED blinker

[All projects](../README.md) · [RTL](../hw/rtl/led-blinker/LedSequentialBlinker.sv) · [XDC](../hw/constraints/led_blink.xdc) · [Testbench](../verification/led-blinker/TB_LED.sv)

This was my first build on the Nexys Video. I wanted LED0 to blink once a second. The detail that matters is that **one blink takes two toggles**.

At 100 MHz, half a second is 50,000,000 clock cycles. The 26-bit counter starts at zero, so I compare it with `49_999_999`. On that edge I clear the counter and invert the LED. A full on/off cycle takes one second.

## How I checked it

I set `TOGGLE_CYCLES` to 10 in the testbench so I could see both edges in a short simulation. My first attempt tried to change the parameter after the simulation started. Moving the override to the module instance fixed it.

| XSim time | What happened |
| ---: | --- |
| 10 ns | Reset went low |
| 105 ns | LED0 turned on after ten rising edges |
| 205 ns | LED0 turned off after another ten |
| 210 ns | The testbench checked the low level and finished |

On the board I restored the 50,000,000-cycle setting and saw LED0 blink. **SW0** resets the counter and turns the LED off on the next rising edge. The 1 Hz rate comes from the clock and counter settings.

[Build the blinker](build.md) · [Run the simulation](../verification/README.md#led-blinker)
