# 01: Counter and LED blinker

An 8-bit synchronous counter with a synchronous reset, and a blinker that drives an LED from the counter's top bit. Checked in simulation with testbenches.

## Files

| File | What it is |
|------|------------|
| `counter.v` | 8-bit up counter, wraps from 255 to 0, synchronous reset |
| `counter_tb.v` | Testbench for the counter: clock, reset, wrap-around, second reset |
| `blinker.v` | Top module: contains the counter, `led = count[7]` |
| `blinker_tb.v` | Testbench for the blinker |

## Design

On every rising clock edge the counter either loads 0 (if `rst` is 1) or adds 1. The 8 bits are 8 D flip-flops sharing one clock, so it is a synchronous counter. The adder and the reset select are combinational logic in front of the flip-flops' D inputs.

The blinker places the counter inside a top module and connects only bit 7 to the `led` output. Bit 7 is 0 for counts 0 to 127 and 1 for 128 to 255, so it toggles every 128 clock cycles. One full blink is 256 cycles.

```
 rst --+
       v
   [ Adder ] -> [ Reset select ] -> [ 8 D flip-flops ] --> count[7:0]
   count + 1     rst: 1 gives 0      clocked by clk   |
       ^                                              |
       +----------------------------------------------+
```

## Run it

```
iverilog -o counter_sim counter.v counter_tb.v
vvp counter_sim
gtkwave counter.vcd

iverilog -o blinker_sim counter.v blinker.v blinker_tb.v
vvp blinker_sim
gtkwave blinker.vcd
```

## Results

Clock period is 10 ns. Reset is held for 22 ns at the start, so the first counting edge is at 25 ns.

**Counter.** `count` is unknown (X) until the first clock edge loads 0. It then counts up by one each edge, wraps from 255 to 0 near 2575 ns, and returns to 0 on the edge after `rst` goes high near 2722 ns.

![Counter wrap and reset](waveforms/counter-wrap-and-reset.png)

**Blinker.** `led` goes high at about 1.3 us (count reaches 128), low at about 2.6 us (count wraps to 0), and repeats. The period is 2560 ns, which is 256 clock cycles.

![Blinker LED](waveforms/blinker-led.png)

## Design notes

- The reset is synchronous: it is checked inside `always @(posedge clk)`, so it only acts on a clock edge.
- Non-blocking assignments (`<=`) are used in the clocked block so every register updates at the same instant.
- The 8-bit counter blinks far too fast to see on a real board. The blink frequency is the clock frequency divided by 256, so a real design needs a wider counter, or a counter that produces a one-cycle tick at the wanted rate.
- A real design would use one fast clock and a counter-generated enable, not a clock derived from a counter bit. The top-bit version is used here to keep the example small.

## What I would do next

- Add a compare value so the counter can count to any number, not only powers of 2.
- Make the counter width a parameter.
- Run it on an FPGA board.
