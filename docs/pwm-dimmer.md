# 02 · PWM dimmer

[All projects](../README.md) · [RTL](../hw/rtl/pwm-dimmer/pwm_led.sv) · [XDC](../hw/constraints/pwm_led.xdc) · [Verification](../verification/README.md#pwm-dimmer)

At 50% duty, LED0 still looked bright. I lowered the threshold from 32,768 to 1,024, rebuilt the bitstream and programmed the board again. The drop in brightness was easy to see.

## What changed

The 16-bit counter runs from 0 to 65,535 and wraps. LED0 is high while the previous count is below `DUTY_COUNTS`. Registering the output shifts it by one clock and leaves the number of high cycles unchanged.

| `DUTY_COUNTS` | Time high per period | Duty cycle |
| ---: | ---: | ---: |
| 32,768 | 327.68 µs | 50% |
| 1,024 | 10.24 µs | 1.5625% |

The period stays at **655.36 µs** in both builds. That’s 65,536 clocks at 100 MHz, or about 1.526 kHz. I calculated the timing from the RTL and compared brightness by eye on the board.

## What I fixed

The first version held the LED at a constant level because the counter never incremented. I also had the LED assignment outside the reset branch, so it could overwrite the reset value on the same edge. Keeping the increment and comparison together inside `else` fixed both issues.

The version here uses 1,024. Set `DUTY_COUNTS` to `32768` and [rebuild](build.md) to try the brighter setting. SW0 resets the circuit. Changing brightness with switches is a future improvement.
