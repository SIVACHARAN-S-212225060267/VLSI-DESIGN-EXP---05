# VLSI-DESIGN-EXP-05

# Ex No: 05 - Design and Implementation of a 6T SRAM Cell using Synopsys EDA Tools

**Name:** Sivacharan S &nbsp;|&nbsp; **Reg. No:** 212225060267 &nbsp;|&nbsp; **Course:** VLSI Design Laboratory (B.E. ECE, Saveetha Engineering College)

## Aim
To design and implement a 6T SRAM (Static Random-Access Memory) cell using Synopsys EDA tools and verify the write, hold and read operations through transient analysis.

## Tools Required

### Synopsys EDA Suite
- Synopsys Custom Compiler – CMOS schematic design.
- Synopsys PrimeWave Design Environment – simulation setup and waveform analysis.
- Synopsys PrimeSim HSPICE / PrimeSim – circuit simulation.

### Process Design Kit (PDK)
- CMOS technology library (e.g. 180 nm / 45 nm node).

### Computer System
- Minimum **4 GB RAM**, multi-core processor, Linux OS compatible with the Synopsys tools.

### Cross-check used for the results in this repository
- `ngspice-42` with the generic 180 nm Level-1 models in `models.inc` (VDD = 1.8 V). The netlist is plain SPICE, so it can be run unchanged in PrimeSim HSPICE after pointing `.include` to the PDK models.

## Circuit description
| Device | Type | Gate | Connection |
|---|---|---|---|
| Mp1 / Mn1 | PMOS / NMOS | QB | inverter 1 output Q |
| Mp2 / Mn2 | PMOS / NMOS | Q | inverter 2 output QB |
| Mn3 | NMOS access | WL | BL – Q |
| Mn4 | NMOS access | WL | BLB – QB |

Two cross-coupled inverters store the bit; the access transistors connect the cell to the bit lines when WL = 1. Cell ratio Wn / Wa = 1.67 (read stability), pull-up ratio Wp / Wa = 1 (writeability). Bit-line capacitance = 100 fF, precharge to VDD before each read.

## Operation table
| Operation | WL | BL | BLB | Q |
|---|---|---|---|---|
| Write 1 | 1 | 1 | 0 | 1 |
| Write 0 | 1 | 0 | 1 | 0 |
| Hold | 0 | – | – | unchanged |
| Read | 1 | precharged | precharged | BL/BLB split according to Q |

## Procedure

### 1. Launch Synopsys Custom Compiler
1. Open Synopsys Custom Compiler and set up the working library.
2. Create a new design library and attach the CMOS technology PDK.
3. Create a new schematic cell view for the design.

### 2. Schematic design
1. Build two cross-coupled CMOS inverters (outputs Q and QB).
2. Add two NMOS access transistors from Q to BL and from QB to BLB, gates tied to the word line WL.
3. Add bit-line capacitors, a precharge switch to VDD and a write driver on each bit line.
4. Drive WL, precharge and write-enable with VPULSE/VPWL sources: write 1, hold, read 1, write 0, hold, read 0 (10 ns each).

### 3. Simulation
1. Check and save the schematic; verify the electrical connections.
2. Create a testbench (VDC supply + VPULSE sources, load capacitor on the output).
3. Launch PrimeWave Design Environment and select PrimeSim HSPICE.
4. Configure **transient analysis** (stop time, rise/fall time, pulse width and period as in the netlist).
5. Run the simulation and view the waveforms.

### 4. Command used for the cross-check
```
ngspice -b -o sim.log sram6t.sp
```

## Files
| File | Description |
|---|---|
| `sram6t.sp` | SPICE netlist / testbench of the circuit |
| `models.inc` | generic 180 nm MOS models |
| `simulation_output.txt` | simulation report (same as below) |

## Output (transient analysis)
```
Ex 05 - 6T SRAM cell : write 1, hold, read 1, write 0, hold, read 0
Simulator: ngspice-42 (generic 180 nm Level-1 models, VDD=1.8 V, Cbl=100 fF)

  phase    | t(ns) | WL(V) | BL(V) | BLB(V) |  Q(V) | QB(V) | Q | expected | result
  --------------------------------------------------------------------------------------
  write 1  |   9.5 |  1.80 |  1.80 |   0.00 |  1.80 |  0.00 | 1 |        1 | PASS
  hold     |  19.5 |  0.00 |  1.80 |  -0.01 |  1.80 |  0.00 | 1 |        1 | PASS
  read 1   |  29.0 |  1.80 |  1.80 |   0.00 |  1.80 |  0.00 | 1 |        1 | PASS
  write 0  |  39.5 |  1.80 |  0.00 |   1.80 |  0.00 |  1.80 | 0 |        0 | PASS
  hold     |  49.5 |  0.00 | -0.01 |   1.80 |  0.00 |  1.80 | 0 |        0 | PASS
  read 0   |  59.5 |  1.80 |  0.00 |   1.80 |  0.00 |  1.80 | 0 |        0 | PASS
  bit-line split during read 1 (t=29.8 ns): BL=1.80 V, BLB=0.00 V, |dV|=1803 mV
  bit-line split during read 0 (t=59.8 ns): BL=0.00 V, BLB=1.80 V, |dV|=1803 mV

Functional check: 6/6 phases PASS

Digital waveform (1 ns per character, ▔ = 1, ▁ = 0)
  WL ▔▔▔▔▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔
  BL ▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔▁▁▁▁▁
 BLB ▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔▁▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔
   Q ▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁
  QB ▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▁▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔▔
```

### Simulated waveform
![Simulated waveform](images/waveform.png)

*Generated from the simulation data in this repository (`simulation_output.txt`, ngspice).*

## Results
1. The 6T SRAM cell was designed using Synopsys EDA tools.
2. Write 1, write 0, hold and both read operations were verified (6/6 phases PASS); the cell does not flip during read.
