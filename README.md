# ChipRun

**Ongoing · Long-term series**

[ChipRun](#) is a slide series on digital IC design & verification — each episode breaks down one topic end-to-end, practical and visual, so you actually learn the concept instead of just skimming it.

**This repo is the code companion to the series.** Every episode's slides walk through a concept; this is where you'll find the matching code so you can try it yourself instead of just reading along.

## What's inside

The repo is split into two series, each in its own top-level folder. Every topic lives in a subfolder with runnable-style examples and the companion slides (PDF) in a `Docs/` subfolder.

### Design series — [`Design-tutorial/`](./Design-tutorial)

| Topic | Folder | What the examples cover | Key files |
|---|---|---|---|
| **Verilog fundamentals** | [`Verilog/`](./Design-tutorial/Verilog/examples) | Lexical conventions, numbers, modules & ports, data types, parameters, procedural blocks, blocking vs. non-blocking, conditionals & loops, combinational & sequential logic, FSMs (Moore/Mealy), testbenches | 50 numbered examples, `00`–`49` |
| **Static Timing Analysis (STA)** | [`STA/`](./Design-tutorial/STA/examples) | Clock creation & generated clocks, clock uncertainty/latency, input/output delays, false paths & multicycle paths, min/max delay, load & drive specification | `Basic_Clock_Creation.tcl`, `False_Paths_and_Multicycle_Paths.tcl`, `Input_and_Output_Delays.tcl` |
| **Clock Domain Crossing (CDC)** | [`CDC/`](./Design-tutorial/CDC/examples) | 2-FF and 3-FF synchronizers, pulse & edge handling, gray-code conversion and counters, MUX synchronizers, async FIFOs, multi-bit crossing hazards, CDC timing constraints | `00_two_flop_synchronizer.v`, `10_async_fifo.v`, `11_cdc_constraints.tcl` |
| **Reset / Reset Domain Crossing (RDC)** | [`RDC/`](./Design-tutorial/RDC/examples) | Sync vs. async reset flops, reset synchronizers (+ testbench), soft resets, safe vs. unsafe reset crossings, RDC fixes (sequencing, clock-gate & data isolation), reset glitch filtering, RDC STA constraints | `04_reset_synchronizer.v`, `11_rdc_fix_reset_sequencing.v`, `RDC_STA_Constraints.tcl` |
| **Low power** | [`Power/`](./Design-tutorial/Power/examples) | Clock gating (coarse & integrated cell), UPF power domains, multi-voltage design, power shutoff, isolation & retention strategies, supply sets & networks, power states, dual-edge-triggered flops | `clock_gating_ICG.v`, `Power_Domains.tcl`, `Retention_Strategies.tcl` |

### Verification series — [`Verification-SystemVerilog-tutorial/`](./Verification-SystemVerilog-tutorial)

| Topic | Folder | What the examples cover | Key files |
|---|---|---|---|
| **Fundamentals of Verification** | [`Fundamentals of Verification/`](./Verification-SystemVerilog-tutorial/Fundamentals%20of%20Verification/examples) | What verification is and why it dominates project effort, testbench structure, directed vs. random vs. self-checking testbenches, bug reports | `00_polarity_bug.v`, `01_adder_linear_tb.v` → `03_adder_selfcheck_tb.v`, `04_bug_report.txt` |
| **SystemVerilog part 1 — Syntax** | [`SystemVerilog-part1-Syntax/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part1-Syntax/examples) | `logic` & data types, two-state vs. four-state, signed/unsigned, strings, enums, packed/unpacked structs & unions, arrays (fixed, dynamic, associative, queues) & array methods, loops, `fork/join` process control, interfaces & modports, virtual interfaces, packages | `01_logic_mixed_drivers.sv`, `20_queues.sv`, `30_virtual_interface.sv` |
| **SystemVerilog part 2 — OOP** | [`SystemVerilog-part2-OOP/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part2-OOP/examples) | Classes, handles & objects, constructors, `this`, static & const members, scope resolution, extern methods, copying (shallow vs. deep), inheritance, virtual methods, `super`, casting, abstract & parameterized classes | `01_handle_object.sv`, `13_virtual_methods.sv`, `10_copying.sv` |
| **SystemVerilog part 3 — Randomization** | [`SystemVerilog-part3-Randomization/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part3-Randomization/examples) | Constrained-random verification, `rand`/`randc`, pre/post-randomize callbacks, `rand_mode`, constraint blocks, inline & external constraints, `inside`/`dist`/implication/`unique`, `solve...before`, randomizing bus protocols & memory partitions | `00_crv_basics.sv`, `10_dist.sv`, `19_bus_protocol.sv` |
| **SystemVerilog part 4 — Coverage** | [`SystemVerilog-part4-Coverage/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part4-Coverage/examples) | Code coverage types, FSM coverage, covergroups, bins, cross coverage, coverage options, collecting coverage in Questa & VCS | `02_covergroup_basics.sv`, `04_cross_coverage.sv`, `06_questa_coverage.do`, `07_vcs_coverage.sh` |

There's no required order — jump into whatever's relevant to you.

## Folder structure

```
Digital-IC-Tutorial/
├── Design-tutorial/                    # Design series
│   ├── Verilog/                        #   Verilog fundamentals
│   │   ├── examples/                   #     00–49 numbered .v examples
│   │   └── docs/                       #     verilog.pdf (slides)
│   ├── STA/                            #   Static Timing Analysis
│   │   ├── examples/                   #     SDC constraint examples (.tcl)
│   │   └── docs/                       #     Static Timing Analysis.pdf (slides)
│   ├── CDC/                            #   Clock Domain Crossing
│   │   ├── examples/                   #     .v examples + cdc_constraints.tcl
│   │   └── docs/                       #     CDC.pdf (slides)
│   ├── RDC/                            #   Reset / Reset Domain Crossing
│   │   ├── examples/                   #     .v examples + RDC_STA_Constraints.tcl
│   │   └── docs/                       #     RDC.pdf (slides)
│   └── Power/                          #   Low power
│       ├── examples/                   #     .v + UPF .tcl examples
│       └── docs/                       #     Power.pdf (slides)
├── Verification-SystemVerilog-tutorial/ # Verification series
│   ├── Fundamentals of Verification/   #   Testbench fundamentals
│   │   ├── examples/                   #     .v testbench examples + bug report
│   │   └── Docs/                       #     Fundamentals_Of_Verification.pdf
│   ├── SystemVerilog-part1-Syntax/     #   SV syntax & data types
│   │   ├── examples/                   #     numbered .sv examples
│   │   └── Docs/                       #     SystemVerilog-part1-Syntax.pdf
│   ├── SystemVerilog-part2-OOP/        #   SV classes & OOP
│   │   ├── examples/                   #     numbered .sv examples
│   │   └── Docs/                       #     SystemVerilog-part2-OOP.pdf
│   ├── SystemVerilog-part3-Randomization/ # SV constrained-random
│   │   ├── examples/                   #     numbered .sv examples
│   │   └── Docs/                       #     SystemVerilog-part3-Randomization.pdf
│   └── SystemVerilog-part4-Coverage/   #   SV functional coverage
│       ├── examples/                   #     .sv examples + Questa/VCS scripts
│       └── Docs/                       #     SystemVerilog-part4-Coverage.pdf
└── README.md
```

## Reading the examples

- **Every example file is standalone** — one self-contained module (or module + testbench pair, e.g. `Design-tutorial/RDC/examples/04_reset_synchronizer.v` with `05_reset_synchronizer_tb.v`). They're written to be read as reference snippets, not compiled as a project.
- **Design examples use `.v` (Verilog-2001 style); verification examples use `.sv` (SystemVerilog).** The Fundamentals of Verification testbenches are plain `.v` so they run on any Verilog simulator.
- **Some examples are intentionally WRONG.** Files named `*_bad.v`, `*unsafe*`, or `*_bug` deliberately show a failure mode (e.g. `Design-tutorial/CDC/examples/08_unsafe_multi_bit_crossing.v`, `Design-tutorial/Verilog/examples/39_combinational_latch_bug.v`, `Verification-SystemVerilog-tutorial/Fundamentals of Verification/examples/00_polarity_bug.v`). The header comments explain the hazard and the fix — don't copy them into a design. Where a bug example exists, a numbered companion shows the corrected version (`39_combinational_latch_bug.v` → `40_combinational_latch_fixed.v`).
- **`.tcl` files are constraint syntax references**, not runnable scripts: SDC/PrimeTime-style timing constraints for `STA/`, `CDC/`, and `RDC/`; IEEE 1801 UPF power-intent commands for `Power/`. Read them alongside the matching slides.
- **Coverage collection scripts** (`06_questa_coverage.do`, `07_vcs_coverage.sh`) are vendor-tool examples — adapt the paths and compile commands to your own setup.

## Tools

- **Simulation:** any IEEE 1364/1800-compliant Verilog simulator (Questa/ModelSim, VCS, Xcelium, Icarus, Verilator) for the `.v` examples; a SystemVerilog-capable simulator (Questa/ModelSim, VCS, Xcelium) for the `.sv` examples. Each example compiles on its own; testbench pairs are the only case that needs two files.
- **Constraints:** SDC (Synopsys Design Constraints) for timing examples; IEEE 1801 UPF for the low-power `.tcl` examples.
- **Coverage:** Questa (`do` script) and VCS (`sh` script) examples for the coverage episode.

## Roadmap

| Series | Folder | Topic | Status |
|---|---|---|---|
| Design | [`Verilog/`](./Design-tutorial/Verilog) | Verilog fundamentals | ✅ Complete |
| Design | [`STA/`](./Design-tutorial/STA) | STA & timing constraints | ✅ Complete |
| Design | [`Power/`](./Design-tutorial/Power) | Power analysis | ✅ Complete |
| Design | [`CDC/`](./Design-tutorial/CDC) | Clock Domain Crossing | ✅ Complete |
| Design | [`RDC/`](./Design-tutorial/RDC) | Reset Domain Crossing | ✅ Complete |
| Design | [`DFT/`](./Design-tutorial/DFT) | Design for Test | ⬜ Queued |
| Design | [`Synth/`](./Design-tutorial/Synth) | Synthesis | ⬜ Queued |
| Verification | [`Fundamentals of Verification/`](./Verification-SystemVerilog-tutorial/Fundamentals%20of%20Verification) | Verification fundamentals | ✅ Complete |
| Verification | [`SystemVerilog-part1-Syntax/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part1-Syntax) | SystemVerilog syntax | ✅ Complete |
| Verification | [`SystemVerilog-part2-OOP/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part2-OOP) | SystemVerilog OOP | ✅ Complete |
| Verification | [`SystemVerilog-part3-Randomization/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part3-Randomization) | SystemVerilog randomization | ✅ Complete |
| Verification | [`SystemVerilog-part4-Coverage/`](./Verification-SystemVerilog-tutorial/SystemVerilog-part4-Coverage) | SystemVerilog coverage | ✅ Complete |
| ... | | more topics pending | |

> It's been a long run, but we haven't **arrived** yet.

## Links

- 🎞️ **Slides & full files** — [Drive](https://drive.google.com/drive/folders/1l8bWQybrDCg8ZBG7z3o4k7dL57InzhZm?usp=drive_link)
- 💼 **Follow for new episodes** — [LinkedIn](https://lnkd.in/p/egmrH6wr)

---

New episodes get added over time — star/watch the repo to catch new code drops as they land.
