[← Day 12](../day12/README.md) · [Main README](../README.md)

# Day 13: Parasitic Extraction (RC Extraction & SPEF)

**Stage:** Signoff Prep — Parasitic Extraction (RCX)  
**Goal:** Understand how extracted wire resistance (`R`) and capacitance (`C`, including coupling `Cc`) are written into **SPEF (Standard Parasitic Exchange Format)** and fed back into STA for signoff timing.

---

## Files in This Folder

| File | Role |
|---|---|
| [`top_sample.spef`](top_sample.spef) | Annotated IEEE 1481 SPEF snippet modeling routed nets (`y1`, `y2`, `y4`, `y7`) from `../day3/tutorial_day3/top.v` |

---

## Wire Load Models vs. Extracted Parasitics

| Stage | How Wire RC Is Modeled | Accuracy |
|---|---|---|
| **Synthesis (pre-layout)** | **Wire Load Models (WLM)** — fanout lookup guess from past chips | Rough |
| **Placement / CTS** | **Steiner tree / global-route estimate** (`estimate_parasitics`) | Moderate |
| **Post-route signoff** | **Full 2.5D/3D RC Extraction → `.spef`** fed to OpenSTA / PrimeTime | Signoff-accurate |

> **Why interconnect dominates modern nodes:** Below 28 nm, narrow metal lines mean **wire RC delay** often exceeds gate delay on long paths—and coupling capacitance (`Cc`) between neighbors drives crosstalk (Day 12).

---

## Anatomy of a SPEF File (`top_sample.spef`)

1. **Header:** Units (`*T_UNIT 1 PS`, `*C_UNIT 1 FF`, `*R_UNIT 1 OHM`, `*L_UNIT 1 HENRY`), design name, delimiter (`/`).
2. **`*NAME_MAP`:** Compresses long hierarchical net/instance names into short IDs (`*1 y4`) to shrink multi-GB signoff files.
3. **`*D_NET <net_id> <total_cap>`:** One distributed RC network per routed net, containing:
   - **`*CONN`**: Ports (`*P`) and instance pins (`*I`), marked `I` (input) or `O` (output).
   - **`*CAP`**: Grounded node caps (`1 <node> <C>`) and **coupling caps** between two nets (`2 <nodeA> <nodeB> <Cc>`).
   - **`*RES`**: Wire & via resistor segments between intermediate routing nodes (`1 <nodeA> <nodeB> <R>`).

Reading a SPEF in OpenSTA is a single command:

```tcl
read_spef ../day13/top_sample.spef
report_checks -path_delay max -format full_clock_expanded
```

---

## RC Delay Intuition (Elmore Delay)

For a simple wire with distributed resistance `R` and capacitance `C`:

$$\tau_{\text{Elmore}} \approx 0.5 \, R C \quad (\text{scales quadratically with wire length } L^2\text{!})$$

That $L^2$ growth is why **repeater (buffer) insertion** splits a long wire of length $L$ into $k$ segments—turning quadratic delay into **linear** delay!

---

## Common Pitfalls

1. **Unit mismatch between `.spef` and `.lib`:** Always verify `*T_UNIT`, `*C_UNIT`, and `*R_UNIT` match what STA expects (OpenSTA converts automatically, though reading raw numbers without checking units fools humans!).
2. **Missing coupling caps (lumped-C only):** Lumping `Cc` to ground hides crosstalk/SI timing pushes; use coupled extraction for signoff.
3. **Unannotated nets in STA:** Check `report_annotated_parasitics` (or `read_spef` warnings) so critical nets aren't silently left at zero wire delay!

---

## Try It Locally

```bash
cd day13
# In OpenSTA (using the Day 3 netlist + Day 4 SDC + this SPEF):
# sta -eval "read_liberty ../day3/tutorial_day3/toy.lib; read_verilog ../day3/tutorial_day3/top.v; link_design top; read_sdc ../day4/advanced.sdc; read_spef top_sample.spef; report_checks -path_delay max"
```

---

## Self-Check Questions

1. Why does wire **RC delay** grow roughly with **$L^2$** (length squared), and how does inserting a repeater buffer break that curve?
2. What is the purpose of `*NAME_MAP` inside a large signoff `.spef` file?
3. What is the difference between a **grounded capacitance** line and a **coupling capacitance** line in the `*CAP` section?
