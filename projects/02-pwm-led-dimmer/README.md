# Project 02 — PWM LED Dimmer

**Status:** Fixed-duty PWM demonstrated on Nexys Video. User-selectable brightness is the next upgrade.

## Function

The FPGA generates a pulse-width-modulated output on LED0 using a free-running 16-bit counter. Each PWM period lasts `2^16 = 65,536` clock cycles. At the board's 100 MHz clock:

- Period: **655.36 microseconds**
- PWM frequency: **1,525.8789 Hz** (calculated)
- Initially tried threshold `32768`: **50% duty cycle**, which appeared bright.
- Hardware subsequently tested with threshold `1024`: **1.5625% duty cycle**, which visibly dimmed the LED.

```text
100 MHz clock --> 16-bit free-running counter --> compare counter < 1024 --> LED0
                            ^
                      SW0 reset
```

The current RTL uses a **registered LED output**. The comparison reads the old counter value at each rising edge, so the signal is delayed by one clock edge versus an unregistered comparator; the duty-cycle ratio is unaffected in steady state. Counter overflow is intentional 16-bit modular arithmetic. The reset clears both counter and LED.

## Files

- [rtl/pwm_led.sv](rtl/pwm_led.sv) — current fixed duty-cycle hardware design, default threshold `1024`.
- [constraints/pwm_led.xdc](constraints/pwm_led.xdc) — 100 MHz clock, SW0 reset, LED0 pins.
- [RESULTS.md](RESULTS.md) — known observations and missing measurements.
- [tb/README.md](tb/README.md) — verification status (simulation deliberately skipped during this mini build).

The RTL source is reconstructed from the working code shared during the build. Check it against the original local Vivado source before treating it as an exact archive.

## Build and program

1. In Vivado choose **xc7a200tsbg484-1** (Digilent Nexys Video).
2. Add `rtl/pwm_led.sv` as Design Source and set `pwm_led` as top; add `constraints/pwm_led.xdc`.
3. Remove any other active conflicting pin assignments. Ensure 100 MHz clock is assigned to R4, switch SW0 to E22 and LED0 to T14.
4. Synthesize, implement and generate bitstream. In Hardware Manager connect/program via PROG USB-JTAG while the board has 12V power.
5. Set SW0 OFF. LED0 should appear steady but comparatively dim at the default 1.5625% duty. SW0 ON clears LED0.
6. To experiment with a fixed 50% duty, change `DUTY_COUNTS` from `1024` to `32768`, rebuild and program.

## Debugging lessons

- A counter reset without incrementing the counter produces a constant level, not PWM.
- An `end` in the wrong position caused reset and LED assignment to be independent, making the LED assignment override reset.
- Board-specific XDC pins must match the selected FPGA part. During development, an incorrect part/pin configuration caused `T14 is not a valid site` and clock placer errors, later resolved.
- A 50% duty cycle can appear quite bright; comparing 50% against ~1.6% made the PWM effect visually obvious.

## Next revision

- [ ] Two switches select brightness: 00 → off, 01 → 25%, 10 → 50%, 11 → 75%.
- [ ] Add a self-checking testbench for 0%, 25%, 50%, 75%, 100% duty and reset behaviour.
- [ ] Export actual timing/utilisation reports and waveform captures.
- [ ] Capture a board demonstration of switching brightness levels.
