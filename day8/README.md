[← Day 7](../day7/README.md) · [Main README](../README.md) · [Next: Day 9 →](../day9/README.md)

# Day 8: Floorplanning (Die, Core, Macros, IO & Halos)

**Stage:** Physical Design — Floorplanning  
**Goal:** Define the chip's physical canvas before power planning and placement—calculating die/core area, utilization, aspect ratio, macro orientation & halos, and IO pin placement.

---

## Files in This Folder

| File | Role |
|---|---|
| [`floorplan.tcl`](floorplan.tcl) | Annotated OpenROAD floorplanning script (`initialize_floorplan`, tap/endcap notes, macro halo, IO pin placement) |
| [`floorplan_calc.py`](floorplan_calc.py) | Runnable Python calculator for core area, die dimensions, aspect ratio, and utilization |

---

## Floorplan Geometry Picture

```text
  ┌────────────────────────────────────────────┐  ▲
  │                  DIE AREA                  │  │ Die Margin
  │   ┌────────────────────────────────────┐   │  ▼ (IO ring / pads)
  │   │              CORE AREA             │   │
  │   │  ┌───────────┐                     │   │
  │   │  │  Macro    │◀─ Halo (keepout)    │   │
  │   │  │  (SRAM)   │   for PDN/routing   │   │
  │   │  └───────────┘                     │   │
  │   │   Standard-cell placement rows     │   │  Pins placed along
  │   │  (VDD/VSS rails alternate rows)    │   │  die/core perimeter
  │   └────────────────────────────────────┘   │
  └────────────────────────────────────────────┘
       ◄─────────── Aspect Ratio W/H ──────────►
```

---

## Key Formulas

$$\text{Core Area} = \frac{\text{Total Standard-Cell Area}}{\text{Target Utilization}} + \text{Macro Area} + \text{Halo/Channel Overhead}$$

$$\text{Aspect Ratio} = \frac{\text{Core Height}}{\text{Core Width}} \quad (\text{1.0 = square, ideal for balanced wirelength})$$

$$\text{Die Size} = \text{Core Size} + 2 \times \text{Core-to-Die Margin}$$

- **Typical initial utilization:** **55%–70%** (lower = easier routing & buffer insertion later; higher = smaller die, higher congestion risk!).
- Leave breathing room for **CTS clock buffers**, **hold-fix delay buffers**, **decap/tap/filler cells**, and **routing detour**.

---

## Core Floorplanning Guidelines

1. **Macro placement (SRAMs, PLLs, analog blocks):**
   - Place large macros along the **core edges/corners** so the center stays a large, contiguous standard-cell sea (avoids routing bottlenecks).
   - Keep **data-facing pins oriented toward the center** (logic they talk to), not jammed against the die wall.
   - Leave **channels** between neighboring macros wide enough for PDN stripes and signal routing.
   - Always apply a **placement halo (keepout margin)** around macros so standard cells don't touch macro pins and cause DRC/congestion.
2. **IO pin placement:**
   - Group related buses (`data[31:0]`, `axi_*`) together on the side facing their external consumer.
   - Spread pins cleanly across preferred metal layers (e.g., horizontal pins on M3/M5, vertical pins on M2/M4).
3. **Physical-only cells:**
   - Insert **endcaps** at row ends and **tap cells** periodically across rows to prevent latch-up (tie N-well/P-well).

---

## Common Pitfalls

1. **Setting initial utilization too high (85%+):** Routing congestion explodes once CTS, hold buffers, and fanout buffering add 10–15% more cells.
2. **Macro "donut" or narrow channels:** Creating skinny gaps between two macros traps standard cells and causes massive congestion hotspots.
3. **Ignoring pin orientation:** Facing an SRAM's address/data pins toward the die boundary forces wires to detour all the way around the macro.
4. **Skipping halos / routing blockages:** Without keepout margins, legalization packs cells right onto macro boundaries and blocks pin access.

---

## Try It Locally

```bash
cd day8
python3 floorplan_calc.py
# In OpenROAD (with a real PDK LEF/DEF & netlist loaded):
# openroad -exit floorplan.tcl
```

---

## Self-Check Questions

1. If standard-cell area is `40,000 µm²` and you start at `60%` utilization instead of `80%`, how much core area do you reserve—and why is the extra space valuable?
2. Why are SRAM macros usually pushed to the **edges/corners** with pins facing **inward**?
3. What is the difference between **macro placement halo** and **routing blockage**?
