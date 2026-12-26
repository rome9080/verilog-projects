# Verilog Projects

One small Verilog design at a time, simulated with Icarus Verilog and checked in GTKWave. These are practice for the FPGA logic on my [machine health node](https://github.com/rome9080/machine-health-node), a 4-layer FPGA board for monitoring machine vibration. Each folder has its own README with the design, the commands to run it, and what the waveforms show.

My KiCad boards are in [pcb-design-projects](https://github.com/rome9080/pcb-design-projects).

| # | Project | What I practiced | Status |
|---|---------|------------------|--------|
| 1 | [Counter and LED blinker](01-counter-blinker/) | Clocked logic, synchronous reset, module hierarchy, testbenches, reading waveforms | Done, simulated |
| 2 | [4-bit ALU](02-alu-4bit/) | Combinational logic, case statements, parameters, self-checking testbench over all 2048 inputs | Done, simulated |
| 3 | [Button chain](03-button-chain/) | Synchronizer, debouncer, edge detector, shift register, testbench with a bouncing button | Done, simulated |

More projects will be added to this table as they are finished.

## Tools

- Icarus Verilog 12.0 (`iverilog`, `vvp`)
- GTKWave 3.3.126
- Ubuntu on WSL
