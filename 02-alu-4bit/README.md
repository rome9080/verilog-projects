# 02: 4-bit ALU

A parameterized ALU with 8 operations and a zero flag, checked in simulation with a simple testbench and a self-checking testbench that tries every input combination.

## Files

| File | What it is |
|------|------------|
| `alu.v` | The ALU. `WIDTH` parameter (default 4), 8 operations chosen by `op`, `zero` flag |
| `tb_alu.v` | Simple testbench: four hand-picked cases printed, and writes `alu.vcd` for GTKWave |
| `tb_alu_full.v` | Self-checking testbench: every `a`, `b` and `op` (16 x 16 x 8 = 2048 cases), prints PASS or FAIL |

## Design

The ALU is purely combinational: no clock and no memory, the output depends only on the current inputs. An `always @(*)` block with a `case` on `op` becomes a multiplexer that selects between the results of the add, subtract and logic operations.

| op | operation |
|----|-----------|
| 000 | a + b |
| 001 | a - b |
| 010 | a AND b |
| 011 | a OR b |
| 100 | a XOR b |
| 101 | NOT a |
| 110 | a shifted left by 1 |
| 111 | a shifted right by 1 |

`zero` is 1 when the result `y` is all zeros. It reports on the selected operation's result, so it acts as an equality check when subtract (or XOR) is selected. Results wrap, for example 15 + 1 = 0 in 4 bits.

The width is a parameter, `WIDTH`, so nothing in the design has a hard-coded 4. The testbenches instantiate it as `alu #(.WIDTH(4))`.

## Run it

```
iverilog -o tb_full tb_alu_full.v alu.v
vvp tb_full

iverilog -o tb_alu tb_alu.v alu.v
vvp tb_alu
gtkwave alu.vcd
```

## Results

The self-checking testbench ends with:

```
PASS: all 2048 cases correct
```

The simple testbench prints add 6 + 3 = 9, sub 6 - 3 = 3, and 0110 & 0011 = 0010, each with `zero=0`, then sub 6 - 6 = 0 with `zero=1`.

The waveform of the simple testbench shows four 10 ns steps. `y` goes 9, 3, 2, 0. `b` changes from 3 to 6 at 30 ns, and `zero` goes high at the same moment.

![ALU waveform](waveforms/alu-add-sub-and-zero.png)

## Design notes

- Each testbench instantiates the ALU as `dut` (device under test) with named ports, so the connections can't be mixed up.
- The `#10` delay after each change gives the simulator time to update `y` before it is read. Without it the first line prints `x`.
- I changed subtract to add on purpose to check that the self-checking testbench reports FAIL, then changed it back.

## Limits

- The reference model in `tb_alu_full.v` is written the same way as the design, so it catches typos but not a shared misunderstanding of the spec. A real project would use an independent reference.
- Exhaustive testing only works because the inputs are tiny. A wider ALU needs random and targeted tests.
- Simulation only: not synthesized and not run on an FPGA.

## What I would do next

- Add a carry-out and overflow flag.
- Synthesize it and look at the gate count.
- Rewrite the testbench in SystemVerilog with randomized inputs.
