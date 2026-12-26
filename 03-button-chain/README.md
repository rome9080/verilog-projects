# 03: Button chain

A noisy, asynchronous button goes through four small blocks: a synchronizer, a debouncer, an edge detector and an 8-bit shift register. Each clean press gives exactly one pulse, and each pulse shifts one bit into the register. The testbench plays a button that bounces on press and on release, then checks the final register value.

## Files

| File | What it is |
|------|------------|
| `spec.txt` | The spec I wrote first: inputs, output and what each block must do |
| `button_chain.v` | Five modules: `sync2`, `debounce`, `edge_detect`, `shift8` and the top level `button_chain` |
| `tb_button_chain.v` | Self-checking testbench with a bouncing button; prints PASS or FAIL and writes `button_chain.vcd` |
| `waveforms/button-chain-waveform.png` | GTKWave screenshot of the whole run |

## Design

```
btn -> synchronizer -> debouncer -> edge detector -> shift register -> q[7:0]
                                                          ^
                                                         din
```

- **`sync2`**: two D flip-flops in series. The button is not tied to the clock, so the first flip-flop can catch it at a bad moment. The second one samples it a full clock later, when it has settled.
- **`debounce`**: a counter that clears whenever the input differs from the previous clock. The output only copies the input once the count reaches `DEBOUNCE_CYCLES - 1`, meaning the input has stayed the same long enough. The same rule applies to the press and the release.
- **`edge_detect`**: one flip-flop remembers the last value, and `pulse = sig_in & ~prev` is 1 only on a 0 to 1 change. Holding the button gives one pulse, not a stream, and releasing gives none.
- **`shift8`**: on each pulse, `q <= {q[6:0], din}`. Everything moves one place left and `din` enters bit 0.
- **`button_chain`**: wires the four together. `DEBOUNCE_CYCLES` is a parameter passed down to the debouncer.

The simulation uses `DEBOUNCE_CYCLES = 4` so the waveform is short. The counter is 20 bits wide, enough to count to about 500,000, which is roughly 10 ms at a 50 MHz clock.

## Run it

```
iverilog -o sim.vvp button_chain.v tb_button_chain.v
vvp sim.vvp
gtkwave button_chain.vcd
```

## Results

The testbench presses the button four times with `din` set to 1, 0, 1, 1, bouncing on every press and release, and ends with:

```
PASS: q = 00001011
```

In the waveform:

- `btn` flips several times at each press and release (those are the bounces). `btn_sync` is the same signal lined up with the clock.
- `btn_clean` rises once per press and stays high while the button is held. In the first press it rises 50 ns (5 clock ticks) after `btn_sync` finally settles.
- `press` is a single one-clock pulse, 10 ns wide, at the moment `btn_clean` rises. There is no pulse when the button is released.
- `q` changes once per press: `00`, `01`, `02`, `05`, `0B` (hex).

The top group of rows in the screenshot is the testbench's signals. The lower group repeats them and adds the three signals inside the chain (`btn_sync`, `btn_clean`, `press`), because I added both groups to GTKWave.

![Button chain waveform](waveforms/button-chain-waveform.png)

## Design notes

- The testbench bounce times (20, 10, 30 and 10 ns) are each shorter than the debounce wait. If any bounce got through as a real press, the register would shift extra times and the final value would not match.
- The debouncer needs about 5 ticks of a steady input before its output changes. That delay is the cost of ignoring bounces.
- The synchronizer fixes the timing only. It does not remove bounces, so the debouncer comes after it.

## Limits

- Simulation only. A simulator cannot show real metastability, so the synchronizer's value is not demonstrated here, only that the chain works when the input is aligned to a clock.
- Only the button goes through a synchronizer. `din` is not synchronized, and the testbench only changes it while the button is up. A real design would register it too.
- `sync2` has no reset, so its two flip-flops are unknown for the first two clock ticks. The testbench holds reset longer than that.
- The testbench checks the final register value after four presses with one bounce pattern. It does not check the width of every pulse, and it does not try bounces longer than the debounce wait.
- Real contact bounce is random and can last milliseconds. Here it is a fixed pattern.

## What I would do next

- Check that every `press` pulse is exactly one clock wide, inside the testbench.
- Try randomized bounce lengths, including one longer than the debounce wait.
- Synchronize `din` as well.
- Run it on an FPGA board with a real button.
