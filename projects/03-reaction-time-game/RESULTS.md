# Project 03 · Hardware and simulation

## Nexys Video · 18 December 2026

I programmed the Artix-7 in Vivado and played the game on the board. The photos below show LED0 on at startup and the four low LEDs on when the score is held.

| Ready | Recorded score |
| :---: | :---: |
| [<img src="media/ready.jpg" alt="Nexys Video displaying READY" height="350">](media/ready.jpg) | [<img src="media/177ms.jpg" alt="OLED displaying 177 MS" height="350">](media/177ms.jpg) |

[WAIT](media/wait.jpg) · [GO](media/go.jpg) · [6 ms result](media/6ms.jpg)

The timer counts 1 ms ticks from the LED cue to the accepted button press. The five-sample debounce adds roughly 4–5 ms to a stable physical press. A press can start just before the lights and still register after them. The 6 ms reading shows the displayed score. It cannot establish human reflex time.

## Simulation

The tests run with Verilator 5.054. The [run log](results/simulation.txt) contains the individual checks.

| Test | Checks |
| --- | --- |
| [Full design](tb/check_top.cpp) | Reject a 2 ms pulse, detect a false start, replay, wait 1692 ms for the cue, latch 177 ms, hold the result and reset without restarting the OLED. The run takes 202,172,177 clocks. |
| [FSM](tb/test_game.sv) | Both delay limits, an early press on the final wait tick, the 4095 ms cap, restarting and holding a 6 ms result. |
| [OLED](tb/check_oled.cpp) | Supply sequencing, 26 setup bytes, RAM clear, each message, digit boundaries from 0 to 4095 and a state change during a frame. The [monitor](tb/display_check.h) decodes the pixels from SPI. |

For the simulated 177 ms result, the test raises the raw input 172.5 ms after GO. The fifth sample is at 177 ms. The FSM reads the registered press one 100 MHz clock later.

## Source notes

The board photos are from the original Vivado build. This copy reconstructs `ms_tick.sv`, `button_debounce.sv`, `lfsr.sv` and `game_fsm.sv` from the development screenshots with the final fixes applied. The simulations cover the source in this folder. The original Vivado timing and utilisation reports are unavailable.
