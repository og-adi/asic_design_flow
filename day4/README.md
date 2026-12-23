# Day 4: Advanced SDC & STA Timing Constraints

Building directly on the `day3/tutorial_day3/top.v` netlist and `toy.lib` (`time_unit: 1ps`, `capacitive_load_unit: 1ff`), this note expands a minimal clock + IO delay file into realistic Synopsys Design Constraints (SDC) for Static Timing Analysis (OpenSTA).

## Paths in `day3/tutorial_day3/top.v`

| Path Type | Example Path |
|---|---|
| Input → Register | `b -> I1 (INV) -> F1/D` |
| Input → Register | `a -> N1/A1 (NAND2) -> I3 (INV) -> F2/D` |
| Register → Register | `F1/Q -> I2 -> B1 -> N1/A2 -> I3 -> F2/D` |
| Register → Register (short) | `F2/Q -> F3/D` (critical for hold checks) |
| Register → Output | `F3/Q -> B2 (BUF) -> out` |
| Async Reset | `reset -> F1/RN, F2/RN, F3/RN` |

## Key Constraints Explained

### 1. Clock Uncertainty & Latency
Real clock trees are neither ideal nor jitter-free:
- **Setup uncertainty** = clock jitter + skew margin (pre-CTS).
- **Hold uncertainty** = skew margin (hold checks are single-edge, so cycle-to-cycle jitter cancels on the same clock edge in common-path analysis).
- **Source latency** = delay from the off-chip/PLL clock source to the `clk` port.
- **Network latency** = delay from the `clk` port to flop `CLK` pins (replaced by propagated clocks post-CTS).

```tcl
set_clock_uncertainty -setup 50 [get_clocks CLK]
set_clock_uncertainty -hold  15 [get_clocks CLK]
set_clock_latency -source 100 [get_clocks CLK]
```

### 2. Virtual Clocks for IO Modeling
When external logic launching `a`/`b` or capturing `out` is clocked by a sibling clock outside the block, a **virtual clock** (no target port) lets you apply independent external latency or uncertainty without distorting internal reg-to-reg paths:

```tcl
create_clock -name VCLK -period 1000
set_input_delay  -max 120 -clock VCLK [get_ports {a b}]
set_input_delay  -min 20  -clock VCLK [get_ports {a b}]
set_output_delay -max 150 -clock VCLK [get_ports out]
set_output_delay -min -10 -clock VCLK [get_ports out]
```

### 3. Input Drive & Output Load
Cell delays in `toy.lib` are 2D LUTs indexed by **input slew** and **output capacitance** (`index_1`, `index_2`). Leaving IO transition/load unconstrained gives optimistic delays:

```tcl
set_driving_cell -lib_cell BUF [get_ports {a b reset}]
set_load 20 [get_ports out]
```

### 4. Timing Exceptions
Use exceptions sparingly and always justify them:
- **`set_false_path`**: Excludes paths that cannot propagate logically or are handled outside synchronous STA (e.g., an asynchronous reset `reset` when analyzed separately with recovery/removal checks).
- **`set_multicycle_path`**: Relaxes setup to `N` cycles when a path is architecturally allowed `N` clock cycles. Always pair with the matching `-hold` shift `N - 1` so hold stays at the launch edge rather than moving forward to cycle `N - 1`.
- **`set_max_delay` / `set_min_delay`**: Bounds combinational or asynchronous paths that lack a synchronous capture relationship.

```tcl
# Setup = 2 cycles, Hold shifted back by 1 cycle to remain at launch edge
set_multicycle_path 2 -setup -from [get_cells F1] -to [get_cells F2]
set_multicycle_path 1 -hold  -from [get_cells F1] -to [get_cells F2]
```

## Common Pitfalls
1. **Forgetting `-hold` after `-setup` multicycle**: Setting `set_multicycle_path 2 -setup` alone shifts the hold check forward by 1 cycle, creating huge artificial hold violations.
2. **Overusing `set_false_path`**: Hiding real setup/hold bugs instead of fixing them. Always document why a path is false.
3. **Unit mismatch**: `toy.lib` uses `1ps` and `1ff` — always verify `time_unit` and `capacitive_load_unit` in the Liberty header before writing numbers in SDC.
4. **Ignoring `-min` IO delays**: Supplying only a single `set_input_delay` value applies the same bound to both setup and hold, which can hide min-delay/hold problems.

## Quick Takeaways
- `advanced.sdc` applies these constraints to the Day 3 circuit.
- `run_sta.tcl` runs OpenSTA with summary checks (`check_setup`, `report_wns`, `report_tns`, setup and hold path reports).
- Next topic (Day 5): setup vs. hold slack equations and how to fix violations.
