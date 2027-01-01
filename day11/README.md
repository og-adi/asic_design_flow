[← Day 10](../day10/README.md) · [Main README](../README.md) · [Next: Day 12 →](../day12/README.md)

# Day 11: Clock Tree Synthesis (CTS)

**Stage:** Physical Design — Clock Tree Synthesis  
**Goal:** Distribute the clock signal from the root port/PLL to every flip-flop `CLK` pin with balanced **skew**, controlled **latency (insertion delay)**, sharp **slew**, and low dynamic power.

---

## Files in This Folder

| File | Role |
|---|---|
| [`cts.tcl`](cts.tcl) | Annotated OpenROAD CTS script (`clock_tree_synthesis`, `set_propagated_clock`, post-CTS setup/hold repair) |

---

## Ideal Clock vs. Propagated Clock

- **Pre-CTS (Days 3–10):** The clock is modeled as **ideal** (zero skew, fixed `set_clock_uncertainty` estimate).
- **Post-CTS (Day 11+):** Real clock buffers/inverters exist on the die! Call `set_propagated_clock [all_clocks]` so STA uses **real buffer + wire delays** to compute skew and launch/capture arrival times.

```text
                      [CLK Root]
                          │
                    [CLK_BUF_L1]         ── Balanced H-Tree / Spine
                   ┌──────┴──────┐
             [CLK_BUF_L2A]  [CLK_BUF_L2B]
              ┌────┴────┐    ┌────┴────┐
             F1        F2   F3        F4   (similar insertion delay -> low skew)
```

---

## Key CTS Metrics

| Metric | Definition | Target / Why It Matters |
|---|---|---|
| **Insertion delay (latency)** | Delay from clock root to FF `CLK` pin | Keep small — long trees amplify OCV variation & burn power |
| **Global skew** | `max(latency) − min(latency)` across the whole clock | Minimize to protect both setup and hold margins |
| **Local skew** | Latency difference between two *communicating* flops | Most critical for real timing paths |
| **Useful skew** | Deliberately delaying capture FF clock slightly | Trades spare slack on next stage to help a tight setup path |
| **Clock slew / transition** | Rise/fall edge sharpness on clock pins | Sharp edges reduce jitter, short-circuit power & delay variation |

---

## Clock Tree Best Practices

1. **Symmetric inverter/buffer cells:** Use dedicated clock cells (`CLKBUF`, `CLKINV`) with balanced rise/fall delays so duty cycle stays near 50%.
2. **Non-Default Rules (NDR):** Route clock nets with **double width / double spacing** (2W2S) on upper metal layers to lower resistance, reduce crosstalk coupling, and suppress EM.
3. **Shielding:** Optionally flank high-speed clocks with VSS shield wires to isolate them from noisy data signals.
4. **Always fix hold *after* CTS:** Before CTS, clock skew wasn't real—fixing hold too early wastes buffers! Once `set_propagated_clock` is active, real clock skew reveals true hold violations.

---

## Common Pitfalls

1. **Forgetting `set_propagated_clock` post-CTS:** Leaves STA analyzing an imaginary ideal clock instead of the real clock tree you just built!
2. **Over-fixing skew to 0 ps:** Chasing zero global skew inserts tons of extra buffers, ballooning insertion delay, dynamic power (~30–40% of chip power is the clock!), and OCV penalty.
3. **Mixing regular data buffers into the clock tree:** Unbalanced rise/fall times distort duty cycle and cause half-cycle timing failures.
4. **Fixing hold aggressively before setup stabilizes:** Adding hold delay buffers on paths that later become setup-critical creates unnecessary ping-pong iterations.

---

## Try It Locally

```bash
cd day11
# In OpenROAD (after placement in Day 10):
# openroad -exit cts.tcl
```

---

## Self-Check Questions

1. What is the difference between **clock latency (insertion delay)** and **clock skew**?
2. Why do ASIC flows wait until **post-CTS** (with `set_propagated_clock`) to run serious **hold-timing fixing**?
3. Why are clock nets commonly routed with **2W2S NDR rules** (double width, double spacing)?
