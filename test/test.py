import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer

def pack_inputs(a, b, op):
    return (op << 6) | (b << 3) | a

@cocotb.test()
async def test_alu_2bit(dut):
    clock = Clock(dut.clk, 10, units="us")
    cocotb.start_soon(clock.start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    test_cases = [
        # (a, b, op, expected_y, expected_c, expected_z, expected_e, descripción)
        (1, 2, 0b00, 3, 0, 0, 0, "1+2=3"),
        (3, 4, 0b00, 7, 0, 0, 0, "3+4=7"),
        (0, 0, 0b00, 0, 0, 1, 0, "0+0=0"),
        (5, 2, 0b01, 3, 0, 0, 0, "5-2=3"),
        (2, 5, 0b01, 13, 1, 0, 0, "2-5 (borrow)"),
        (4, 4, 0b01, 0, 0, 1, 0, "4-4=0"),
        (2, 3, 0b10, 6, 0, 0, 0, "2*3=6"),
        (3, 3, 0b10, 9, 0, 0, 0, "3*3=9"),
        (5, 5, 0b10, 9, 1, 0, 0, "5*5 overflow"),
        (6, 2, 0b11, 3, 0, 0, 0, "6/2=3"),
        (7, 3, 0b11, 2, 0, 0, 0, "7/3=2"),
        (4, 0, 0b11, 0, 0, 0, 1, "4/0 error"),
        (0, 5, 0b11, 0, 0, 1, 0, "0/5=0"),
    ]

    for a, b, op, exp_y, exp_c, exp_z, exp_e, desc in test_cases:
        dut.ui_in.value = pack_inputs(a, b, op)
        await Timer(2, units="us")
        await ClockCycles(dut.clk, 1)

        y = int(dut.uo_out.value) & 0x0F
        c = (int(dut.uo_out.value) >> 4) & 1
        z = (int(dut.uo_out.value) >> 5) & 1
        e = (int(dut.uo_out.value) >> 6) & 1

        assert y == exp_y, f"[{desc}] Y: got {y}, expected {exp_y}"
        assert c == exp_c, f"[{desc}] C: got {c}, expected {exp_c}"
        assert z == exp_z, f"[{desc}] Z: got {z}, expected {exp_z}"
        assert e == exp_e, f"[{desc}] E: got {e}, expected {exp_e}"

        dut._log.info(f"PASS → {desc}")

    dut._log.info("=== Todas las pruebas pasaron correctamente ===")
