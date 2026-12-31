import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_smoke(dut):
    clock = Clock(dut.clk, 28, units="ns")  # ~35.7 MHz
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)

    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)

    # Select status view (dbg_sel = 6) at host_addr 0x7F
    dut.ui_in.value = 6
    dut.uio_in.value = 0xFF
    await ClockCycles(dut.clk, 2)
    dut.uio_in.value = 0x00
    await ClockCycles(dut.clk, 2)

    assert int(dut.uio_oe.value) == 0, "All uio pins must stay in input mode"
    assert int(dut.uio_out.value) == 0, "uio_out must stay tied low"
