# Project 01 — LED Pattern Generator
**Completed milestone:** 1 Hz single-LED blinker on Nexys Video. **Full multi-pattern / 8-LED generator remains TODO.**

## What it does

A synchronous 26-bit counter divides the Nexys Video 100 MHz board clock down to an LED toggle every **50,000,000** rising edges. LED0 switches state every 0.5 s, producing a **1 Hz full ON/OFF period**. An active-high reset on slide switch SW0 clears the counter and turns LED0 off.

```text
100 MHz oscillator (R4) --> 26-bit counter --> toggle LED0 (T14)
                                 ^
                       active-high SW0 reset (E22)
```

## Implementation

| Item | Value |
| --- | --- |
| Board / FPGA | Digilent Nexys Video / xc7a200tsbg484-1 |
| RTL | [rtl/LedSequentialBlinker.sv](rtl/LedSequentialBlinker.sv) |
| Top module | `LedSequentialBlinker` |
| Clock | 100 MHz external |
| Default parameter | `TOGGLE_CYCLES = 50_000_000` |
| Reset | Synchronous active-high; SW0 |
| Output | LED0 |
| Implementation | 1 LED, no FSM, no multi-LED sequence yet |

`counter` counts 0 through `TOGGLE_CYCLES-1`; when terminal count is reached it returns to zero and toggles `led`. The counter is wide enough for 50 million states. `TOGGLE_CYCLES` is configurable for simulation; it is fixed to the default on hardware.

## Verification and demonstrated behaviour

A Vivado XSim run used `TOGGLE_CYCLES = 10` and 10 ns clock period. The shared waveform showed reset asserted initially, the LED rising at **105 ns** and falling at **205 ns**. The testbench completed at 210 ns without visible test failures in the shared console. The developer subsequently programmed the Nexys Video and confirmed the LED blinked on board.

See [RESULTS.md](RESULTS.md). The supplied [TB_LED.sv](tb/TB_LED.sv) is a clean reconstruction of the discussed testbench, not a byte-for-byte export; rerun it after syncing your originals.

## Rebuild on hardware

1. In Vivado create an RTL project for `xc7a200tsbg484-1`, add `rtl/LedSequentialBlinker.sv` as Design Source, set `LedSequentialBlinker` as design top.
2. Add [constraints/led_blink.xdc](constraints/led_blink.xdc) as a constraint source; verify it is the only active pin assignment for these ports.
3. Run synthesis, implementation, generate bitstream. Review timing and utilisation reports.
4. Connect board 12V power and data-capable Micro-USB to **PROG USB-JTAG**. Power board, Hardware Manager → Open Target → Auto Connect → Program Device.
5. SW0 OFF: LED0 alternates approximately every 0.5 s. SW0 ON: LED0 OFF.
6. For simulation, add `tb/TB_LED.sv` as Simulation Source, set `tb_led_blink` as simulation top, run behavioral simulation.

## Lessons learned

- Nonblocking assignments in `always_ff`.
- Synchronous reset, counters, and clock division using enables/toggle conditions without creating a new physical clock.
- Parameter overrides in module instantiation, not procedural assignments.
- Difference between behavioral simulation, timing-constrained implementation and hardware demonstration.
- Vivado source sets, top module, XDC, programming.

## Remaining tasks for the full manual project

- [ ] Add eight-LED chaser and selectable patterns.
- [ ] Verify pattern sequencing and wraparound.
- [ ] Export original screenshot and board demonstration into `media/`.
- [ ] Save post-route timing and utilisation reports.
- [ ] Sync exact local RTL/TB sources and rerun committed versions.
