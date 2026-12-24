# ChipRun

**Ongoing · Long-term series**

[ChipRun](#) is a slide series on digital IC design — each episode breaks down one topic end-to-end, practical and visual, so you actually learn the concept instead of just skimming it.

**This repo is the code companion to the series.** Every episode's slides walk through a concept; this is where you'll find the matching code so you can try it yourself instead of just reading along.

## What's inside

Five topics, each in its own folder with runnable-style Verilog examples, constraint scripts (`.tcl`), and the companion slides (PDF) in a `docs/` subfolder:

| Topic | Folder | What the examples cover | Key files |
|---|---|---|---|
| **Verilog fundamentals** | [`Verilog/`](./Verilog/examples) | Lexical conventions, numbers, modules & ports, data types, parameters, procedural blocks, blocking vs. non-blocking, conditionals & loops, combinational & sequential logic, FSMs (Moore/Mealy), testbenches | 50 numbered examples, `00`–`49` |
| **Static Timing Analysis (STA)** | [`STA/`](./STA/examples) | Clock creation & generated clocks, clock uncertainty/latency, input/output delays, false paths & multicycle paths, min/max delay, load & drive specification | `Basic_Clock_Creation.tcl`, `False_Paths_and_Multicycle_Paths.tcl`, `Input_and_Output_Delays.tcl` |
| **Clock Domain Crossing (CDC)** | [`CDC/`](./CDC/examples) | 2-FF and 3-FF synchronizers, pulse & edge handling, gray-code conversion and counters, MUX synchronizers, async FIFOs, multi-bit crossing hazards, CDC timing constraints | `00_two_flop_synchronizer.v`, `10_async_fifo.v`, `11_cdc_constraints.tcl` |
| **Reset / Reset Domain Crossing (RDC)** | [`RDC/`](./RDC/examples) | Sync vs. async reset flops, reset synchronizers (+ testbench), soft resets, safe vs. unsafe reset crossings, RDC fixes (sequencing, clock-gate & data isolation), reset glitch filtering, RDC STA constraints | `04_reset_synchronizer.v`, `11_rdc_fix_reset_sequencing.v`, `RDC_STA_Constraints.tcl` |
| **Low power** | [`Power/`](./Power/examples) | Clock gating (coarse & integrated cell), UPF power domains, multi-voltage design, power shutoff, isolation & retention strategies, supply sets & networks, power states, dual-edge-triggered flops | `clock_gating_ICG.v`, `Power_Domains.tcl`, `Retention_Strategies.tcl` |

There's no required order — jump into whatever's relevant to you.

## Folder structure

```
Digital-Design-Tutorial/
├── Verilog/                  # Verilog fundamentals
│   ├── examples/             #   00–49 numbered .v examples
│   └── docs/                 #   verilog.pdf (slides)
├── STA/                      # Static Timing Analysis
│   ├── examples/             #   SDC constraint examples (.tcl)
│   └── docs/                 #   Static Timing Analysis.pdf (slides)
├── CDC/                      # Clock Domain Crossing
│   ├── examples/             #   .v examples + cdc_constraints.tcl
│   └── docs/                 #   CDC.pdf (slides)
├── RDC/                      # Reset / Reset Domain Crossing
│   ├── examples/             #   .v examples + RDC_STA_Constraints.tcl
│   └── docs/                 #   RDC.pdf (slides)
├── Power/                    # Low power
│   ├── examples/             #   .v + UPF .tcl examples
│   └── docs/                 #   Power.pdf (slides)
└── README.md
```

## Reading the examples

- **Every `.v` file is standalone** — one self-contained module (or module + testbench pair, e.g. `RDC/examples/04_reset_synchronizer.v` with `05_reset_synchronizer_tb.v`). They're written to be read as reference snippets, not compiled as a project.
- **Some examples are intentionally WRONG.** Files named `*_bad.v`, `*unsafe*`, or `*_bug` deliberately show a failure mode (e.g. `CDC/examples/08_unsafe_multi_bit_crossing.v`, `CDC/examples/12_comb_fanin_bad.v`, `Verilog/examples/39_combinational_latch_bug.v`). The header comments explain the hazard and the fix — don't copy them into a design. Where a bug example exists, a numbered companion shows the corrected version (`39_combinational_latch_bug.v` → `40_combinational_latch_fixed.v`).
- **`.tcl` files are constraint syntax references**, not runnable scripts: SDC/PrimeTime-style timing constraints for `STA/`, `CDC/`, and `RDC/`; IEEE 1801 UPF power-intent commands for `Power/`. Read them alongside the matching slides.

## Tools

- **Simulation:** any IEEE 1364/1800-compliant Verilog simulator (Questa/ModelSim, VCS, Xcelium, Icarus, Verilator). Each `.v` example can be compiled on its own; the testbench pair is the only case that needs two files.
- **Constraints:** SDC (Synopsys Design Constraints) for timing examples; IEEE 1801 UPF for the low-power `.tcl` examples.

## Roadmap

| Folder | Topic | Status |
|---|---|---|
| [`Verilog/`](./Verilog) | Verilog fundamentals | ✅ Complete |
| [`STA/`](./STA) | STA & timing constraints | ✅ Complete |
| [`Power/`](./Power) | Power analysis | ✅ Complete |
| [`CDC/`](./CDC) | Clock Domain Crossing | ✅ Complete |
| [`RDC/`](./RDC) | Reset Domain Crossing | ✅ Complete |
| [`DFT/`](./DFT) | Design for Test | ⬜ Queued |
| [`Synth/`](./Synth) | Synthesis | ⬜ Queued |
| ... | more topics pending | |

> It's been a long run, but we haven't **arrived** yet.

## Links

- 🎞️ **Slides & full files** — [Drive](https://drive.google.com/drive/folders/1l8bWQybrDCg8ZBG7z3o4k7dL57InzhZm?usp=drive_link)
- 💼 **Follow for new episodes** — [LinkedIn](https://lnkd.in/p/egmrH6wr)

---

New episodes get added over time — star/watch the repo to catch new code drops as they land.
