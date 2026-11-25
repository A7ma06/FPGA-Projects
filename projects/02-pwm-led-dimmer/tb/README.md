# Verification status

A self-checking PWM testbench was intentionally skipped during the original physical demonstration. No passing simulation or exhaustive edge-case verification is claimed.

Recommended future tests:
1. Reset asserted → LED off, counter zero.
2. Over a full 65,536-cycle PWM period, count HIGH cycles = `DUTY_COUNTS`.
3. Confirm wraparound and stable PWM frequency.
4. Exercise boundary duty values 0 and 65,536, as well as 25/50/75%.
5. Check that reset takes effect on the next rising edge.

Hardware visual inspection supports basic operation, not these exhaustive properties.
