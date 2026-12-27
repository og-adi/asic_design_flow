[← Day 6](../day6/README.md) · [Main README](../README.md) · [Next: Day 8 →](../day8/README.md)

# Day 7: Gate-Level Simulation (GLS) & SDF Back-Annotation

**Stage:** Verification — Post-Synthesis / Post-P&R (GLS & SDF)  
**Goal:** Understand why Gate-Level Simulation is run after synthesis and physical design, how SDF (Standard Delay Format) back-annotates real cell and interconnect delays onto a gate-level netlist, and how to debug X-propagation and timing violations.

---

## Files in This Folder

| File | Role |
|---|---|
| [`top_gls.sdf`](top_gls.sdf) | Annotated IEEE 1497 SDF 3.0 delay file targeting `../day3/tutorial_day3/top.v` (`1ps`, `min:typ:max` triplets) |
| [`tb_gls.v`](tb_gls.v) | GLS testbench showing `$sdf_annotate`, reset sequencing, `1000 ps` clock, and `a`/`b` stimulus |

---

## Where GLS Fits in RTL → GDSII

```text
  [Gate-Level Netlist .v]   [Std-Cell Sim Models .v]   [SDF File .sdf]
   (from Yosys / P&R)        (with specify blocks)      (from OpenSTA / P&R)
            │                         │                        │
            └─────────────────────────┴────────────────────────┘
                                      ▼
                    [Simulator: VCS / Xcelium / Questa / Icarus]
                     + Same Testbench (tb_gls.v)
                                      │
                                      ▼
                Functional Match  +  Timing Check Warnings  +  X-Prop Check
```

STA verifies **every timing path** structurally, while **GLS** verifies that the actual **synthesized/routed netlist** behaves correctly under real delays—catching issues STA alone cannot see (e.g., reset initialization bugs, X-propagation, bad false paths, or DFT/test-mode mux mistakes).

---

## Zero-Delay vs. Timing-Annotated GLS

| Mode | Delays Used | Main Purpose | Speed |
|---|---|---|---|
| **Zero-delay GLS** | `0` (or tiny unit delay `#1`) | Quickly verify synthesis netlist matches RTL & catch reset/X-init bugs | Fast |
| **Post-synth timing GLS** | Cell delays + estimated wire delays (SDF) | Sanity-check early timing exceptions & multi-cycle paths | Moderate |
| **Post-P&R signoff GLS** | Real extracted cell + RC interconnect delays (SDF) | Catch real silicon setup/hold/recovery/removal issues & glitches | Slow |

> **Industry practice:** Because full SDF GLS is slow, teams run targeted smoke/boot/power-mode/reset/CDC tests across **min (fast/hold)** and **max (slow/setup)** corners rather than the entire RTL regression suite.

---

## Anatomy of an SDF File (`top_gls.sdf`)

Every delay value uses a **`(min:typ:max)`** triplet (selected via `$sdf_annotate`'s `mtm_spec`: `"MINIMUM"`, `"TYPICAL"`, or `"MAXIMUM"`):

```lisp
(CELL
  (CELLTYPE "INV")
  (INSTANCE I1)
  (DELAY
    (ABSOLUTE
      ;; Rising output delay (0->1) and falling output delay (1->0)
      (IOPATH I ZN (12:18:26) (10:15:22))
    )
  )
)
```

Key SDF constructs:
- **`TIMESCALE 1ps;`**: Unit for every number in the SDF (matches `day3/tutorial_day3/toy.lib`!).
- **`IOPATH`**: Pin-to-pin propagation delay through a cell (e.g., `I → ZN`, `CLK → Q`).
- **`INTERCONNECT`**: Wire RC delay from a driver pin to a sink pin (dominant post-P&R!).
- **`TIMINGCHECK`**: `SETUP`, `HOLD`, `RECOVERY`, `REMOVAL`, and `WIDTH` checks enforced on flip-flops during simulation.

---

## Common GLS Pitfalls

1. **X-propagation at reset or on synchronizers:** In RTL, uninitialized regs may start cleanly or bypass glitches; in GLS, a single timing violation on a flip-flop forces `Q = X`, which spreads across downstream logic. For real CDC synchronizer flops, teams disable timing checks *only* on the verified first sync stage (`tcheck` / notifier override).
2. **Missing `specify` blocks in cell models:** Behavioral `.v` stubs without `specify` tables silently ignore `$sdf_annotate` `IOPATH` / `TIMINGCHECK` entries.
3. **Timescale mismatch:** Always keep `` `timescale `` in your testbench and cell models consistent with `TIMESCALE` in the SDF (here, `1ps/1fs` or `1ps/1ps`).
4. **Treating zero-delay GLS as signoff:** Zero-delay GLS cannot catch setup/hold races, glitches, or bad `set_multicycle_path` constraints—run SDF-annotated GLS with real `min` and `max` corners before tapeout.
5. **Forgetting to check `sdf.log`:** Unmatched instance names or missing arcs produce warnings in `sdf.log` and leave paths unannotated (`0` delay!).

---

## Try It Locally

```bash
cd day7
# Note: running GLS needs Verilog simulation models for BUF, INV, NAND2, DFFRNQ
# (matching ../day3/tutorial_day3/toy.lib). With Icarus Verilog (zero-delay):
iverilog -g2012 -o gls_sim tb_gls.v ../day3/tutorial_day3/top.v <toy_cells.v>
vvp gls_sim

# With SDF annotation enabled in a simulator supporting specify/SDF:
iverilog -g2012 -DUSE_SDF -o gls_sdf tb_gls.v ../day3/tutorial_day3/top.v <toy_cells.v>
vvp gls_sdf
```

---

## Self-Check Questions

1. If STA already checks **every** timing path, why do ASIC teams still run **Gate-Level Simulation (GLS)**?
2. What is the difference between `IOPATH` and `INTERCONNECT` entries in an SDF file, and which one becomes much more important after routing?
3. Why should you run SDF-annotated GLS with **both** `"MINIMUM"` and `"MAXIMUM"` delay corners?

**Next up (Day 8):** Entering Physical Design — **Floorplanning** (die/core area, utilization, aspect ratio, macro placement, IO pins, and halos).
