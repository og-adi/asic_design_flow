[← Day 11](../day11/README.md) · [Main README](../README.md) · [Next: Day 13 →](../day13/README.md)

# Day 12: Routing (Global, Detailed, Antenna & Crosstalk)

**Stage:** Physical Design — Signal Routing  
**Goal:** Connect every logical net using physical metal tracks and vias with **zero DRC violations**, manageable **antenna risk**, and controlled **crosstalk / signal integrity (SI)**.

---

## Files in This Folder

| File | Role |
|---|---|
| [`route.tcl`](route.tcl) | Annotated OpenROAD routing script (`global_route`, `repair_antennas`, `detailed_route`, filler notes) |

---

## Global Routing vs. Detailed Routing

```text
  [Post-CTS Placed Netlist]
            │
            ▼
  1. Global Routing (GRT)      Partitions die into G-cells; assigns nets to metal
            │                  layers & channels, avoiding congestion hotspots
            ▼
  2. Track Assignment          Places long straight segments onto exact metal tracks
            │
            ▼
  3. Detailed Routing (DRT)    Draws exact polygons & vias following every DRC spacing,
                               width, enclosure, and end-of-line rule (e.g., TritonRoute)
```

---

## Preferred Metal Stack Strategy

- **Alternating directions** minimize parallel-plate overlap and routing blockage:
  - `M1`: Standard-cell internal routing & horizontal VDD/VSS rails
  - `M2`, `M4`: Vertical signal routing
  - `M3`, `M5`: Horizontal signal routing
  - `M6+`: Thick low-R layers for global clocks, buses, and power grid
- **Lower metals** are thin/narrow → high resistance (`R`), great for short local hops.
- **Upper metals** are thick/wide → low `R`, great for long nets & clocks.

---

## Two Major Routing Hazards

### 1. Antenna Effect (Process Charge Damage)
During plasma etching, a long floating metal wire collects electric charge and discharges through a tiny transistor gate oxide, permanently damaging it!
- **Fixes:**
  1. **Layer jumping (metal hopping):** Route up to a higher metal briefly near the sink gate so the lower metal length attached to the gate stays short.
  2. **Insert an antenna diode:** Gives accumulated plasma charge a safe reverse-biased path to substrate.

### 2. Crosstalk & Signal Integrity (SI)
Coupling capacitance (`Cc`) between tightly packed adjacent wires causes:
- **Crosstalk delay:** Opposite-direction switching slows a victim net (Miller effect doubles effective `Cc`!) → setup hit; same-direction switching speeds it up → hold hit.
- **Crosstalk glitch:** A quiet victim net spikes above/below the switching threshold when a neighbor toggles.
- **Fixes:** Increase wire spacing, insert shielding (VSS wires), upsize victim driver, or break long parallel runs onto different layers.

---

## Common Pitfalls

1. **Ignoring global-routing congestion reports:** Pushing a 105% congested G-cell into detailed route leads to hours of runtime and thousands of stubborn DRC shorts.
2. **Skipping `repair_antennas`:** Antenna violations are manufacturing reliability defects that block tapeout signoff.
3. **Inserting filler cells before routing finishes:** Filler cells lock up space needed for late ECOs, antenna diodes, or hold buffers (add them last!).

---

## Try It Locally

```bash
cd day12
# In OpenROAD (after CTS in Day 11):
# openroad -exit route.tcl
```

---

## Self-Check Questions

1. Why do adjacent metal layers in an ASIC stack alternate between **horizontal** and **vertical** preferred directions?
2. Give **two** physical fixes for an **antenna rule violation**.
3. How can **opposite-direction** vs. **same-direction** switching on an aggressor wire affect a victim net's setup and hold timing?
