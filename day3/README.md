[← Day 2](../day2/README.md) · [Main README](../README.md) · [Next: Day 4 →](../day4/README.md)

# Day 3: Static Timing Analysis (STA) Basics with OpenSTA

**Stage:** Static Timing Analysis (STA) — Introduction  
**Goal:** Run your first timing check on a gate-level netlist (`top.v`) using a Liberty library (`toy.lib`), a minimal constraint file (`top.sdc`), and an OpenSTA Tcl script (`test.tcl`).

---

## Files in This Folder

Inside `tutorial_day3/`:

| File | Role |
|---|---|
| [`top.v`](tutorial_day3/top.v) | Gate-level netlist using `toy.lib` cells (`INV`, `BUF`, `NAND2`, `DFFRNQ`) |
| [`toy.lib`](tutorial_day3/toy.lib) | Teaching Liberty library (`time_unit: 1ps`, `capacitive_load_unit: 1ff`) |
| [`top.sdc`](tutorial_day3/top.sdc) | Minimal SDC: clock period (`1000 ps`) and basic input/output delays (`5 ps`) |
| [`test.tcl`](tutorial_day3/test.tcl) | OpenSTA commands to load design/constraints and report max (setup) & min (hold) paths |

---

## Circuit Schematic (`tutorial_day3/top.v`)

```text
  b ──► [I1: INV] ──► (y1) ──► [F1: DFFRNQ] ──► (y2)
                                                   │
                                 ┌─────────────────┘
                                 ▼
                             [I2: INV] ──► (y3) ──► [B1: BUF] ──► (y4) ──┐
                                                                         ▼
                                 a ────────────────────────────────► [N1: NAND2]
                                                                         │
                                                                        (y5)
                                                                         ▼
                                                                     [I3: INV]
                                                                         │
                                                                        (y6)
                                                                         ▼
  out ◄── [B2: BUF] ◄── (y8) ◄── [F3: DFFRNQ] ◄── (y7) ◄── [F2: DFFRNQ] ┘

  clk   ──► F1/CLK, F2/CLK, F3/CLK
  reset ──► F1/RN,  F2/RN,  F3/RN   (active-low asynchronous clear)
```

> **Verilog cleanliness note:** `top.v` declares `wire y; wire y1; wire y2;` but uses `y3`–`y8` implicitly (and never uses `y`). Most tools treat undeclared 1-bit nets as implicit `wire`, though explicitly declaring every wire avoids subtle width bugs in larger designs.

---

## How STA Works (Big Picture)

Unlike simulation, **STA checks every timing path statically without input test vectors**:

1. **Break the design into timing paths** (each starts at a launch FF `CLK` or input port and ends at a capture FF `D` or output port):
   - **Input → Reg:** `b → I1 → F1/D` and `a → N1 → I3 → F2/D`
   - **Reg → Reg:** `F1/Q → I2 → B1 → N1 → I3 → F2/D` (longer combinational path → setup focus)
   - **Reg → Reg (back-to-back):** `F2/Q → F3/D` (zero combinational gates → classic hold risk!)
   - **Reg → Output:** `F3/Q → B2 → out`
2. **Look up cell delays & output slews** from `toy.lib`'s 2D NLDM tables (`index_1` = input transition, `index_2` = output capacitance).
3. **Compare arrival time vs. required time:**
   - **Max delay (`-path_delay max`) = Setup check:** data must arrive *before* the next rising clock edge minus setup time.
   - **Min delay (`-path_delay min`) = Hold check:** data must stay stable *after* the current rising clock edge plus hold time.

---

## Understanding the Liberty Units (`toy.lib`)

Always check the header of any `.lib` file before trusting numbers in `.sdc` or reports:

- `time_unit`: `"1ps"` → `period 1000` in `top.sdc` means **1000 ps = 1 ns (1 GHz)**.
- `capacitive_load_unit`: `(1, ff)` → load values are in **femtofarads**.
- `voltage_map`: `VDD = 1.0 V`, `GND = 0.0 V`.

---

## Try It Locally

```bash
cd day3/tutorial_day3
sta test.tcl
```

---

## Self-Check Questions

1. In `top.v`, which path is most likely to have the **tightest setup slack**, and which is most likely to have the **tightest hold slack**?
2. What does `-path_delay max` vs. `-path_delay min` check in `test.tcl`?
3. Why is `top.sdc` missing `set_load`, `set_driving_cell`, `set_clock_uncertainty`, and a reset exception? (See [Day 4](../day4/README.md)!)
