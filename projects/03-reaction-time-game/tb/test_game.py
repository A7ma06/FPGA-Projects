"""Black-box checks on the same pins connected to the Nexys Video."""
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, ReadOnly, RisingEdge

MS = 4
FILTER = 5 * MS
LATENCY = FILTER + 3  # two synchronizer flops and one FSM sampling edge
IDLE, DARK, GO, EARLY, TIMEOUT = 0x80, 0, 0xFF, 0xFE, 0xFD


async def cycles(dut, n):
    await ClockCycles(dut.clk, n)
    await ReadOnly()
    return int(dut.led.value)


async def drive(dut, **values):
    await FallingEdge(dut.clk)
    for pin, value in values.items():
        getattr(dut, pin).value = value


async def boot(dut):
    dut.btnu.value = 1
    dut.btnc.value = dut.btnl.value = dut.sw0.value = 0
    Clock(dut.clk, 10, unit="ns").start(start_high=False)
    assert await cycles(dut, 6) == IDLE
    await drive(dut, btnu=0)
    assert await cycles(dut, 5) == IDLE


async def start(dut):
    await drive(dut, btnl=1)
    assert await cycles(dut, LATENCY) == DARK
    await drive(dut, btnl=0)


async def cue(dut):
    await start(dut)
    for i in range(1, 3047 * MS + 1):
        await RisingEdge(dut.clk)
        await ReadOnly()
        display = int(dut.led.value)
        if display == GO:
            assert i % MS == 0 and 1000 <= i // MS <= 3047
            return i // MS
        assert display == DARK
    raise AssertionError("No cue in the permitted window")


async def read_score(dut, expected):
    tens = int(dut.led.value)
    await drive(dut, sw0=1)
    units = await cycles(dut, 3)
    assert (tens, units) == divmod(expected, 10), (expected, tens, units)
    await drive(dut, sw0=0)
    assert await cycles(dut, 3) == tens


@cocotb.test()
async def bounce_held_and_early(dut):
    await boot(dut)
    for pin in ("btnl", "btnc"):
        for level in (1, 0, 1, 0):
            await drive(dut, **{pin: level})
            assert await cycles(dut, FILTER - 1) == IDLE
    await drive(dut, btnc=1)
    await cycles(dut, LATENCY)
    await drive(dut, btnl=1)
    assert await cycles(dut, LATENCY) == EARLY
    await drive(dut, btnc=0)
    assert await cycles(dut, 3 * LATENCY) == EARLY  # held start cannot retrigger
    await drive(dut, btnl=0)
    await cycles(dut, LATENCY)
    await start(dut)
    await cycles(dut, 50 * MS)
    await drive(dut, btnc=1)
    assert await cycles(dut, LATENCY) == EARLY


@cocotb.test()
async def reset_and_restart(dut):
    await boot(dut)
    await start(dut)
    await drive(dut, btnu=1)
    assert await cycles(dut, 5) == IDLE
    await drive(dut, btnu=0)
    await cycles(dut, 6)
    await cue(dut)
    await drive(dut, btnu=1)
    assert await cycles(dut, 5) == IDLE


@cocotb.test()
async def timed_rounds(dut):
    await boot(dut)
    rng = random.Random(42)
    waits = []
    for target in [100, 237, 999, 1000, 2499] + [rng.randrange(20, 2400) for _ in range(8)]:
        waits.append(await cue(dut))
        await cycles(dut, target * MS - LATENCY)
        await drive(dut, btnc=1)
        await cycles(dut, LATENCY)
        await read_score(dut, target)
        await cycles(dut, 50)  # score must stay latched
        await read_score(dut, target)
        await drive(dut, btnc=0)
        await cycles(dut, LATENCY + rng.randrange(50))
    assert len(set(waits)) > 1
    dut._log.info("Cue waits (game ms) %s", waits)


@cocotb.test()
async def timeout_and_bouncing_hit(dut):
    await boot(dut)
    await cue(dut)
    await drive(dut, btnc=1)
    assert await cycles(dut, FILTER - 1) == GO
    await drive(dut, btnc=0)
    assert await cycles(dut, 2500 * MS - FILTER) == GO
    assert await cycles(dut, 1) == TIMEOUT
    await start(dut)
    assert await cycles(dut, 50) == DARK
