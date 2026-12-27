[← Day 13](../day13/README.md) · [Main README](../README.md)

# Day 14: Physical Verification (DRC, LVS, ERC & Metal Density Fill)

**Stage:** Signoff Prep — Physical Verification  
**Goal:** Verify that the final GDSII layout is **manufacturable** (DRC & density fill), **electrically identical to the netlist** (LVS), and free of **electrical hookup defects** (ERC) before tapeout.

---

## Files in This Folder

| File | Role |
|---|---|
| [`signoff_checks.py`](signoff_checks.py) | Quick CLI checklist & metal-density window checker illustrating foundry signoff gates |

---

## The Big Four Signoff Checks

```text
  [Final Routed GDSII] + [Routed Netlist .v] + [Foundry Rule Deck]
            │
            ├──▶ DRC  (Geometry rules: min width, spacing, via enclosure, off-grid)
            ├──▶ LVS  (Layout-vs-Schematic: extracts SPICE from GDSII & compares to .v)
            ├──▶ ERC  (Electrical rules: floating gates, well-tie gaps, PG shorts)
            └──▶ Metal Fill (CMP planarity: keeps metal density in e.g. 20%–70% window)
```

| Check | Question It Answers | Common Tools |
|---|---|---|
| **DRC** (Design Rule Check) | Can the fab print this geometry reliably without opens/shorts? | Magic, KLayout, Calibre |
| **LVS** (Layout vs. Schematic) | Does the drawn layout implement the exact same circuit & connections as the netlist? | Netgen, Calibre, Pegasus |
| **ERC** (Electrical Rule Check) | Are there floating inputs, missing well taps, or VDD–VSS shorts? | Calibre, KLayout, OpenROAD |
| **Antenna** | Will plasma etching blow out a gate oxide? | OpenROAD `check_antennas`, Calibre |
| **Density / CMP Fill** | Is metal evenly distributed across the chip so polishing stays flat? | KLayout fill script, Calibre SmartFill |

---

## Typical DRC & LVS Debugging Patterns

- **DRC spacing violation:** Two wires/vias are too close → re-route locally, nudge track, or widen halo.
- **DRC enclosure / min-area violation:** Via metal pad is too tiny or a short stub falls below minimum metal area → extend metal notch slightly.
- **LVS short / open:** Power stripe touches a signal wire (short) or a macro PG pin wasn't connected (open) → inspect net extraction report & highlighted coordinates.
- **LVS device/parameter mismatch:** Swapped cell pin order, wrong filler/tap blackbox settings, or dummy cell mistakenly included in netlist.

---

## Why Metal Density Fill Comes *Last*

Foundries polish each metal layer with **CMP (Chemical Mechanical Polishing)**. Sparse areas dish downward; dense areas mound upward—ruining lithography focus! Inserting floating dummy metal squares brings every window into the foundry's target density band (e.g., **20%–70%**).  
Because dummy metal adds tiny parasitic capacitance, **run final RC extraction (SPEF) + STA *after* metal fill** when tightening signoff!

---

## Common Pitfalls

1. **Running LVS with mismatched PG pins:** Standard-cell Verilog netlists often omit `VDD`/`VSS` pins until a powered netlist (`write_verilog -include_pwr_gnd`) is exported for LVS.
2. **Ignoring "small" floating metal warnings:** Floating gates can cause huge crowbar leakage current in silicon.
3. **Treating empty space as harmless:** Too little metal density triggers CMP dishing; too much adds unnecessary coupling capacitance.

---

## Try It Locally

```bash
cd day14
python3 signoff_checks.py
# With KLayout / Magic / Netgen on a real PDK:
# klayout -b -r <pdk_drc.lydrc> -rd input=chip.gds -rd report=drc.lyrdb
# netgen -batch lvs "layout.spice top" "netlist_pg.v top" <setup.tcl> lvs.rpt
```

---

## Self-Check Questions

1. Explain the difference between **DRC** and **LVS** in one sentence each.
2. Why does a foundry require **metal density fill** on every routing layer, and when should final **RC extraction** be re-run relative to fill?
3. What causes an **LVS mismatch** even when your layout passes **DRC** with zero violations?
