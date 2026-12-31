[← Day 9](../day9/README.md) · [Main README](../README.md) · [Next: Day 11 →](../day11/README.md)

# Day 10: Standard-Cell Placement (Global, Legalization & Detailed)

**Stage:** Physical Design — Placement  
**Goal:** Place every standard cell onto legal power-rail sites while minimizing wirelength (**HPWL**), timing slack violations, and routing congestion.

---

## Files in This Folder

| File | Role |
|---|---|
| [`placement.tcl`](placement.tcl) | Annotated OpenROAD placement script (`global_placement`, `detailed_placement`, resizing & congestion check) |

---

## The Three Placement Phases

```text
  [Unplaced Netlist]
         │
         ▼
  1. Global Placement       Spreads cells smoothly (overlaps allowed) to cut wirelength
         │                  & estimate timing/congestion (e.g., RePlAce)
         ▼
  2. Legalization           Snaps every cell onto legal row sites & eliminates overlaps
         │                  without shifting cells far from their global location
         ▼
  3. Detailed Placement     Micro-swaps / shifts neighboring cells locally to shorten
                            wirelength & clear local pin/routing congestion
```

---

## Key Concepts

### 1. Half-Perimeter Wire Length (HPWL)
Fast placement cost estimate for any net connecting pins with bounding box `(x_min..x_max, y_min..y_max)`:

$$\text{HPWL} = (x_{\max} - x_{\min}) + (y_{\max} - y_{\min})$$

Exact for 2- and 3-pin nets; strong proxy for multi-pin nets before routing.

### 2. Congestion vs. Cell Density
- **Cell density:** Fraction of placement site area occupied by standard cells in a bin.
- **Routing congestion:** Demand vs. available routing tracks across global-routing bins (often driven by high-pin-count cells like muxes/AOIs clustered together!).
- Fix congestion by adding **placement padding**, **partial blockages**, or spreading logic (`-density`).

### 3. Special Physical-Only Cells
| Cell Type | Purpose |
|---|---|
| **Tap cells** | Tie N-well to VDD and P-well to VSS periodically to prevent **latch-up** |
| **Endcap cells** | Terminate standard-cell rows cleanly (well/implant continuity & DRC) |
| **Tie-high / Tie-low** | Provide safe constant `1`/`0` connections instead of wiring gate inputs directly to noisy rails |
| **Filler / Decap** | Inserted post-route to keep N-well/OD/M1 continuous and supply local dynamic charge |

---

## Common Pitfalls

1. **Ignoring timing-driven placement:** Pure wirelength placement may pull non-critical nets tight while leaving critical paths stretched across the die. Always pass `-timing_driven` and updated SDC constraints.
2. **Skipping `check_placement`:** Unlegalized overlaps cause illegal shorts and crash CTS/routing.
3. **High local density (`> 80%`):** Causes massive detouring and DRC shorts later during detailed routing (Day 12).
4. **High-fanout nets left unbuffered:** Reset or scan-enable nets can stall optimization if not properly constrained or buffered (`repair_design`).

---

## Try It Locally

```bash
cd day10
# In OpenROAD (after PDN in Day 9):
# openroad -exit placement.tcl
```

---

## Self-Check Questions

1. Why does **global placement** temporarily allow cells to overlap?
2. What is **HPWL**, and why do placers optimize it before actual routes exist?
3. What problem do **tie-high / tie-low** cells solve compared to connecting logic inputs directly to VDD/VSS rails?
