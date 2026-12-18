# CV evidence bank

Use only claims supported by actual simulation, hardware or measured reports. Small LED exercises are useful as evidence of tool and board fluency; advanced projects may deserve more CV space.

## Evidence register

| Project | Demonstrated result | Supporting evidence | CV-ready? |
| --- | --- | --- | --- |
| [01 · LED blinker milestone](../projects/01-led-pattern-generator/) | 100 MHz counter-based LED toggle; XSim 10-cycle verification and Nexys Video LED blink | [Results](../projects/01-led-pattern-generator/RESULTS.md) | Yes, modest foundational claim |
| [02 · PWM LED dimmer](../projects/02-pwm-led-dimmer/) | 16-bit PWM hardware output visibly dimmed after reducing duty from 50% to 1.5625% | [Results](../projects/02-pwm-led-dimmer/RESULTS.md) | Yes, modest foundational claim; no TB/measurement claim |
| [03 · Reaction time game](../projects/03-reaction-time-game/) | Nexys Video game with two debounced inputs, a random delay and an SPI OLED score | [Photos and tests](../projects/03-reaction-time-game/RESULTS.md) | Yes, for RTL and board integration |

## Possible concise statements

- **LED blinker:** Developed a parameterised SystemVerilog counter-based LED blinker for the Nexys Video Artix-7, checked reset/toggle behaviour in Vivado simulation and demonstrated operation on hardware.
- **PWM LED dimmer:** Implemented a 16-bit counter-driven PWM LED output on an Artix-7 FPGA and demonstrated visible brightness control by changing the PWM duty cycle.

Projects 01 and 02 were developed through a manual Vivado workflow. These are small introductory builds, not evidence of high-speed clock optimisation, complex pipelines or measured timing closure.

## Evidence still to upload

- Local Vivado source files and original simulation waveform screenshot for Project 01.
- Post-route clock timing and LUT/FF/BRAM reports for projects 01 and 02.
- Physical-board photos/video, ideally showing the PWM brightness comparison.
- Exact hardware-tested commit hashes after rebuilding the repository versions.

## Template for future projects

Project/date; what was built; direct contribution; methods and checks; measured result with units; evidence links; key bug/design trade-off; concise CV bullet.
