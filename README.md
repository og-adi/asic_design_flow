# ASIC Design Flow (RTL → GDSII)

A hands-on, day-by-day study repository for learning the **digital ASIC design flow from RTL to GDSII**.

- **Completed foundation:** Tcl scripting, basic RTL simulation/coverage, Verilog basics
- **Current focus:** **Logic Synthesis**, **Static Timing Analysis (STA)**, and **Physical Design → Signoff/GDSII**
- **How to use this repo:** Every `dayN/` folder pairs a concise study guide (`README.md`) with annotated scripts, constraints, or small netlist/layout examples so you can follow along directly from GitHub commits.

---

## RTL → GDSII Pipeline Overview

```text
  [1. RTL & Sim]        [2. Synthesis]         [3. Timing (STA)]
  Verilog + TB    ───▶  Yosys + .lib     ───▶  OpenSTA + .sdc
  (Done / Day 2)        (Day 2, Day 6+)        (Day 3–5, 15+)
                                                     │
                                                     ▼
  [6. GDSII Tapeout]    [5. Verification]      [4. Physical Design]
  Signoff / Fill  ◀───  DRC / LVS / RC   ◀───  Floorplan → PDN →
  (Day 14+)             (Day 13–14)            Place → CTS → Route
                                               (Day 8–12)
```

---

## Day-by-Day Study Index

| Day | Stage | Topic | Key Files | Status |
|---|---|---|---|---|
| [Day 1](day1/README.md) | Foundations | Tcl scripting for EDA automation (lists, files, procs, `exec`, strings) | `ex1.tcl`–`ex5.tcl`, `input.txt` | Done |
| [Day 2](day2/README.md) | RTL Sim & Synthesis | 4-bit counter simulation, VCD/coverage & intro Yosys synthesis | `Mycounter.v`, `Testbench.v`, `top.v`, `yosys_commands.tcl`, `synth.v`, `toy.lib` | Done |
| [Day 3](day3/README.md) | STA (Basics) | First OpenSTA timing run with Liberty `.lib` and minimal `.sdc` | `top.v`, `top.sdc`, `toy.lib`, `test.tcl` | Done |
| [Day 4](day4/README.md) | STA (Constraints) | Advanced SDC: virtual clocks, uncertainty, IO bounds, exceptions | `advanced.sdc`, `run_sta.tcl` | Done |
| [Day 5](day5/README.md) | STA (Setup & Hold) | Setup vs. hold slack equations, path groups, violation fixes, OpenSTA flags | `check_timing.tcl`, `slack_calc.py` | Done |
| [Day 6](day6/README.md) | Synthesis (Yosys) | Yosys deep dive: FSM encoding, tech mapping (`dfflibmap` + `abc`), `.lib` arcs | `fsm_example.v`, `synth_deep.ys` | Done |
| [Day 7](day7/README.md) | Verification (GLS) | Gate-level simulation & SDF 3.0 back-annotation (`IOPATH`, `INTERCONNECT`, X-prop) | `top_gls.sdf`, `tb_gls.v` | Done |
| [Day 8](day8/README.md) | Physical Design | Floorplanning: die/core area, utilization, aspect ratio, macros, IO pins, halos | `floorplan.tcl`, `floorplan_calc.py` | Done |
| [Day 9](day9/README.md) | Physical Design | Power planning (PDN): rings, stripes, rails, IR drop, EM & decaps | `pdn.tcl`, `ir_drop_calc.py` | Done |
| [Day 10](day10/README.md) | Physical Design | Placement: global, legalization, detailed, HPWL congestion & physical cells | `placement.tcl` | Done |
| [Day 11](day11/README.md) | Physical Design | CTS: skew, insertion delay, H-tree/mesh, NDR rules & post-CTS hold fixing | `cts.tcl` | Done |
| [Day 12](day12/README.md) | Physical Design | Routing: global vs. detailed, metal stack, antenna diodes & crosstalk/SI | `route.tcl` | Done |
| [Day 13](day13/README.md) | Signoff Prep | Parasitic extraction: RC extraction, SPEF format walkthrough & WLM vs. extracted RC | `top_sample.spef` | Done |

---

## Upcoming Study Roadmap (Synthesis, STA & Physical Design)

Because RTL fundamentals are already covered, upcoming daily commits focus on turning RTL into silicon:

- [x] **Day 5 — STA:** Setup vs. hold slack equations, path groups, fixing violations, OpenSTA reporting
- [x] **Day 6 — Synthesis:** Yosys deep dive — elaboration, tech mapping (`dfflibmap` + `abc`), FSMs, area/cell stats
- [x] **Day 7 — Verification:** Gate-Level Simulation (GLS) & SDF back-annotation concepts
- [x] **Day 8 — Physical Design:** Floorplanning (die/core area, utilization, aspect ratio, macros, IO pins, halos)
- [x] **Day 9 — Physical Design:** Power planning / PDN (rings, stripes, rails, IR drop, EM, decaps)
- [x] **Day 10 — Physical Design:** Placement (global, legalization, detailed, HPWL congestion, tap/tie/endcap cells)
- [x] **Day 11 — Physical Design:** Clock Tree Synthesis (CTS — skew, latency, H-tree/mesh, NDR rules, post-CTS STA)
- [x] **Day 12 — Physical Design:** Routing (global vs. detailed, metal stack/vias, antenna diodes, crosstalk/SI)
- [x] **Day 13 — Signoff Prep:** Parasitic extraction (RC extraction, SPEF walkthrough, WLM vs. extracted RC)
- [ ] **Day 14 — Signoff Prep:** Physical verification (DRC, LVS, ERC, metal density/fill)
- [ ] **Day 15+ — Advanced Topics:** PVT corners & MCMM, OCV/AOCV/POCV, ECO flows, DFT/scan chains/ATPG, SRAM macros, OpenROAD Tcl flow scripts, UPF low-power & clock gating, CDC/RDC synchronizers, IO pads & tapeout signoff checklist

---

## How to Study Along With Each Commit

1. Open the day's folder (`dayN/`) from the latest commit or the table above.
2. Read `dayN/README.md` top to bottom (concepts → annotated walkthrough → pitfalls).
3. Inspect the companion scripts/constraints (`.tcl`, `.sdc`, `.v`, `.spef`, `.upf`) — inline comments explain each line.
4. Answer the **Self-Check Questions** at the bottom of the day's README before moving on.
5. *(Optional)* Run the commands locally if you have the open-source toolchain (`tclsh`, `iverilog`, `yosys`, `sta`, `openroad`).

---

## Repository Conventions

- `dayN/` contains a self-contained `README.md` plus small, readable text artifacts (`.tcl`, `.sdc`, `.v`, `.spef`, `.upf`).
- Avoid committing large generated binaries, wave dumps, or duplicate Liberty `.lib` files — reuse `day3/tutorial_day3/toy.lib` where possible.
- Note on `day2/tutorial_day2/`: `NangateOpenCellLibrary_typical.lib` (6.4 MB) and `tutorial_day2.zip` are kept from the initial tutorial setup.
