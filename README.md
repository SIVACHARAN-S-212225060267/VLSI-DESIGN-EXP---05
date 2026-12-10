# Ex No: 05 - Design & Implementation of 6T SRAM Cell Using Synopsys EDA Tools

**Name:** Sivacharan S  |  **Register No.:** 212225060267  |  **Course:** 19EC410 - VLSI Design

## Aim
To design and implement a 6T SRAM (Static Random-Access Memory) cell using Synopsys EDA tools and verify its functionality through transient analysis simulation.

## Tools Required

### Synopsys EDA Suite
- Synopsys Custom Compiler – For CMOS schematic design.
- Synopsys PrimeWave Design Environment – For simulation setup and waveform analysis.
- Synopsys PrimeSim HSPICE / PrimeSim – For circuit simulation and analysis.

### Process Design Kit (PDK)
- CMOS technology library (e.g., 180nm, 45nm node)

### Computer System
- Minimum **4GB RAM** and a **multi-core processor**
- Linux-based operating system compatible with the installed Synopsys tools.

## Procedure
### 1. Launch Synopsys Custom Compiler Environment
1. Open Synopsys Custom Compiler and set up the working library.
2. Create a new design library and associate it with the appropriate CMOS technology PDK.
3. Create a new schematic cell view for the SRAM cell.

### 2. Schematic Design
1. Place two CMOS inverters and connect them back-to-back (cross-coupled) to form the storage nodes Q and Q'.
2. Place two NMOS access transistors; connect one between the bit line (BL) and Q, and the other between the complementary bit line (BLB) and Q'.
3. Connect the gates of both access transistors to the word line (WL).
4. Connect the PMOS sources and bulks to VDD and the NMOS sources and bulks to GND.
5. Connect a DC voltage source (VDC) for VDD and pulse/PWL voltage sources for WL, BL and BLB.
6. Save the schematic and perform Check and Save to verify the circuit connectivity.

### 3. Simulation
1. Check the schematic for errors and verify the electrical connections.
2. Create a testbench for the CMOS design.
3. Launch Synopsys PrimeWave Design Environment.
4. Select the appropriate simulator, such as PrimeSim HSPICE.
5. Configure transient analysis to study the time-domain response.
6. Set the simulation parameters, including supply voltage, input pulse period, rise time, fall time, and simulation stop time.
7. Run the simulation and verify the simulation results.

### 4. Waveform Analysis
1. Observe the input and output voltage waveforms using the PrimeWave waveform viewer.
2. Verify the circuit operation by comparing the output with the expected truth table.

## Circuit Diagram
### 1. Transistor-level schematic
![Schematic](images/schematic.png)

### 2. Transient simulation setup
```spice
.option post
.ic v(q)=0 v(qb)=1.8
.tran 10p 40n uic
.probe v(wl) v(bl) v(blb) v(q) v(qb)
```

## 6T SRAM Truth Table

| WL | BL | BLB | Operation | Q after |
|:---:|:---:|:---:|:---|:---:|
| 1 | 1 | 0 | Write 1 | 1 |
| 1 | 0 | 1 | Write 0 | 0 |
| 0 | X | X | Hold | previous Q |
| 1 | precharged | precharged | Read | unchanged |

## HSPICE Netlist (equivalent of the schematic)
Also available as [`netlist/sram_6t.sp`](netlist/sram_6t.sp). The generic level-1 models let it run standalone; in the lab, replace them with the PDK `.lib` include.

```spice
* Ex 05 - 6T SRAM cell : write 1, hold, write 0, hold
* bit lines are driven by ideal write drivers in this testbench
.option post
.param supply=1.8
* generic 180 nm level-1 models (replace with the PDK .lib include in the lab)
.model nmos1 nmos level=1 vto=0.45  kp=170u lambda=0.05 gamma=0.4 phi=0.8
.model pmos1 pmos level=1 vto=-0.45 kp=60u  lambda=0.05 gamma=0.4 phi=0.8

vdd  vdd 0 'supply'
vwl  wl  0 pwl(0 0  2n 0  2.1n 1.8  8n 1.8  8.1n 0  22n 0  22.1n 1.8  28n 1.8  28.1n 0)
vbl  bl  0 pwl(0 1.8  20n 1.8  20.1n 0)
vblb blb 0 pwl(0 0    20n 0    20.1n 1.8)

* cross-coupled inverters (storage)
mp1 q  qb vdd vdd pmos1 w=1u   l=0.18u
mn1 q  qb 0   0   nmos1 w=2u   l=0.18u
mp2 qb q  vdd vdd pmos1 w=1u   l=0.18u
mn2 qb q  0   0   nmos1 w=2u   l=0.18u

* access transistors
mna bl  wl q  0 nmos1 w=1.5u l=0.18u
mnb blb wl qb 0 nmos1 w=1.5u l=0.18u

.ic v(q)=0 v(qb)=1.8
.tran 10p 40n uic
.probe v(wl) v(bl) v(blb) v(q) v(qb)
.end
```

## Output
### 1. Transient Analysis Output
![Simulated waveform](images/waveform.png)

*Simulated waveform of this circuit. It was produced by an ngspice cross-check run (netlist, models and full log in [`crosscheck/`](crosscheck/)); the cross-check uses its own device sizes, so absolute delays differ slightly from the HSPICE netlist above, while the logic behaviour is identical.*

<details><summary>Simulation log (functional check)</summary>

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
```
</details>

## Repository Structure
```
.
├── README.md
├── netlist/        HSPICE netlist for the Synopsys flow (sram_6t.sp)
├── images/         schematic and waveform images
└── crosscheck/     ngspice cross-check: netlist, models and simulation log
```

## Results
1. Successfully designed the 6T SRAM cell schematic using Synopsys EDA tools.
2. Performed transient analysis, verifying the write and hold operations of the SRAM cell.
3. Observed correct switching behaviour of the storage nodes in response to the word line and bit line signals.
