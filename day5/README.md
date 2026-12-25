[← Day 4](../day4/README.md) · [Main README](../README.md) · [Next: Day 6 →](../day6/README.md)

# Day 5: Setup vs. Hold Timing Analysis

**Stage:** Static Timing Analysis (STA) — Setup & Hold  
**Goal:** Understand the exact setup and hold slack equations, organize timing paths into path groups, learn how to fix violations without breaking the opposite check, and master OpenSTA `report_checks` flags.

---

## Files in This Folder

| File | Role |
|---|---|
| [`check_timing.tcl`](check_timing.tcl) | OpenSTA script with path groups, `report_checks` flags, DRV checks, and targeted `F1→F2` / `F2→F3` reports |
| [`slack_calc.py`](slack_calc.py) | Standalone Python calculator demonstrating setup slack, hold slack, and `F_max` on example paths |

---

## Launch-to-Capture Timing Picture

```text
  Launch FF (F1)                 Capture FF (F2)
  CLK ──┬───────┐                CLK ──┬───────┐
        │  D Q  ├──[ Comb Logic ]──►   │  D Q  │
        └───────┘     (T_comb)         └───────┘
        T_launch                       T_capture

  Cycle 0 (launch edge)                        Cycle 1 (capture edge)
  │◄──────────────────── T_clk ────────────────────►│
  ├────►│ T_cq + T_comb (data arrival)              │
  │     ├──►│ Hold window (T_hold after launch)     │
  │                                          │◄─────┤ Setup window (T_setup before capture)
```

Define clock skew consistently as:

$$T_{\text{skew}} = T_{\text{capture}} - T_{\text{launch}}$$

- **Positive skew** (`T_capture > T_launch`): capture edge arrives *later* → **helps setup**, **hurts hold**.
- **Negative skew** (`T_capture < T_launch`): capture edge arrives *earlier* → **hurts setup**, **helps hold**.

---

## Setup vs. Hold Slack Equations

### Setup (Max Delay — Slow / Late Path)
Data launched at edge `0` must arrive at the capture FF's `D` pin **before** edge `1` minus `T_setup` and uncertainty:

$$\text{Arrival}_{\text{max}} = T_{\text{launch}} + T_{cq,\max} + T_{\text{comb},\max}$$

$$\text{Required}_{\text{max}} = T_{\text{capture}} + T_{\text{clk}} - T_{\text{setup}} - T_{\text{unc,setup}}$$

$$\text{Slack}_{\text{setup}} = \text{Required}_{\text{max}} - \text{Arrival}_{\text{max}} = T_{\text{clk}} + T_{\text{skew}} - T_{cq,\max} - T_{\text{comb},\max} - T_{\text{setup}} - T_{\text{unc,setup}}$$

- `Slack >= 0`: setup **PASS**
- `Slack < 0`: setup **VIOLATION** (data arrives too late!)

### Hold (Min Delay — Fast / Early Path)
Data launched at edge `0` must **not** overwrite the capture FF's previous value during the hold window after edge `0`:

$$\text{Arrival}_{\text{min}} = T_{\text{launch}} + T_{cq,\min} + T_{\text{comb},\min}$$

$$\text{Required}_{\text{min}} = T_{\text{capture}} + T_{\text{hold}} + T_{\text{unc,hold}}$$

$$\text{Slack}_{\text{hold}} = \text{Arrival}_{\text{min}} - \text{Required}_{\text{min}} = T_{cq,\min} + T_{\text{comb},\min} - T_{\text{skew}} - T_{\text{hold}} - T_{\text{unc,hold}}$$

> **Key insight:** `T_clk` does **not** appear in the hold equation! Slowing down the clock fixes setup violations, **never** hold violations.

---

## Applied to `day3/tutorial_day3/top.v`

- **Setup-critical candidate:** `F1/Q → I2 (INV) → B1 (BUF) → N1/A2 (NAND2) → I3 (INV) → F2/D` (deepest combinational chain, 4 gates).
- **Hold-critical candidate:** `F2/Q → F3/D` (direct flip-flop-to-flip-flop connection with **zero** combinational logic — `T_comb ≈ 0`, so positive skew can easily violate hold!).

---

## Fixing Setup vs. Hold Violations

| Technique | Setup Effect | Hold Effect | When Used |
|---|---|---|---|
| Increase clock period (`T_clk`) | Helps | No effect | Last resort / spec change |
| Upsize cell / lower `V_t` (LVT/ULVT) | Helps | Hurts (faster path) | Pre/post-route opt |
| Reduce logic depth / restructure RTL | Helps | Hurts (shorter path) | Synthesis / RTL |
| Pipeline / add register stage | Helps (splits path) | Neutral | Architecture / RTL |
| Insert delay buffer on data path | Hurts | Helps | Post-CTS hold fixing |
| Downsize cell / higher `V_t` (HVT) | Hurts | Helps | Low-power & hold fix |
| Useful skew (delay capture clock) | Helps | Hurts | CTS / post-CTS opt |

---

## Key OpenSTA Reporting Flags

- `-path_delay max` / `min` — setup (late) vs. hold (early) analysis.
- `-group_count N` / `-endpoint_count N` — control how many paths/endpoints are printed.
- `-slack_max 0.0` — filter to show **only failing** (or zero-slack) paths.
- `-fields {slew cap input_pins nets fanout}` — inspect slew/cap bottlenecks driving delay.
- `-format full_clock_expanded` — display full launch and capture clock network arrival times.
- `report_check_types -max_slew -max_capacitance -max_fanout` — catch Design Rule Violations (DRVs) that blow up cell delays.

---

## Common Pitfalls

1. **Expecting a slower clock to fix hold violations:** Hold is a single-edge race (`T_clk` cancels out). Only slowing down the data path or adjusting skew fixes hold.
2. **Fixing setup blindly without re-checking hold:** Swapping to LVT or upsizing cells speeds up min paths too, potentially creating new hold violations.
3. **Mixing up the skew sign convention:** Some textbooks define `T_skew = T_launch - T_capture` instead of `T_capture - T_launch`. Always verify which clock arrives later!
4. **Ignoring path groups:** One huge IO violation can dominate `report_checks` and hide internal `reg2reg` failures. Use `group_path` to debug `in2reg`, `reg2reg`, and `reg2out` separately.

---

## Try It Locally

```bash
cd day5
python3 slack_calc.py
# If OpenSTA is installed:
sta check_timing.tcl
```

---

## Self-Check Questions

1. A chip fails **hold** timing on `F2 → F3` by `-25 ps` at 1 GHz (`T_clk = 1000 ps`). Will dropping the clock to 500 MHz (`T_clk = 2000 ps`) fix it? Why or why not?
2. If `T_capture > T_launch` (positive skew of `+40 ps`), how does that shift setup slack and hold slack?
3. Why does separating paths into `in2reg`, `reg2reg`, and `reg2out` path groups help during timing closure?
