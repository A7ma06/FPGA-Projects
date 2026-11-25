# Project 02 — PWM LED Dimmer Results

**Target:** Digilent Nexys Video Artix-7 xc7a200tsbg484-1; 100 MHz input clock.

| Measurement or observation | Value | Confidence / evidence |
| --- | --- | --- |
| Counter width | 16 bits | Source design |
| PWM counter range | 0–65535 | By construction |
| Nominal PWM period | 655.36 µs | **Calculated**, 65,536 / 100 MHz |
| Nominal PWM rate | 1,525.8789 Hz | **Calculated**, not measured on scope |
| 50% duty threshold | 32,768 | Initially used on board; appeared bright |
| 1.5625% duty threshold | 1,024 | **Hardware confirmed:** visibly dimmer after rebuilding and programming |
| LED0 pin | T14, LVCMOS25 | Nexys Video XDC |
| Reset switch pin | E22, LVCMOS12 | Nexys Video XDC |
| System clock pin | R4, LVCMOS33 | Nexys Video XDC |
| Hardware programming | Vivado bitstream | Developer reported working output on physical LED0 |
| Self-checking testbench | — | **Not run** (deliberately skipped for this visible-output build) |
| Timing WNS/TNS and resource use | — | **Not recorded** |
| Power / current / actual optical brightness | — | **Not measured** |
| Waveform screenshots / board photos | — | Not yet uploaded |

**Scope note:** The files in this commit were reconstructed from the development conversation and have not been separately re-run through Vivado after committing.

## Hardware troubleshooting record

The first version incremented neither counter nor behaved as PWM. A corrected counter increment and reset/LED branch structure enabled the design. An implementation attempt then produced invalid pin/clock placement diagnostics due to project/constraints mismatch; implementation was subsequently fixed. With threshold changed from 32768 to 1024, developer explicitly confirmed the visible PWM dimming worked.

## Claims suitable for a portfolio

- Implemented and programmed a 16-bit counter-driven PWM LED output on a Nexys Video FPGA.
- Demonstrated a visibly dimmer output by reducing the PWM duty cycle from 50% to 1.5625%.

Do not claim oscilloscopic duty-cycle measurement, simulation pass, timing closure metrics or a switch-adjustable dimmer until those are documented.
