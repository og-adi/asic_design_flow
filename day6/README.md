[← Day 5](../day5/README.md) · [Main README](../README.md) · [Next: Day 7 →](../day7/README.md)

# Day 6: Yosys Synthesis Deep Dive

**Stage:** Logic Synthesis (RTL → Gate-Level Netlist)  
**Goal:** Understand every pass inside a real ASIC Yosys synthesis script—from elaboration and FSM encoding to standard-cell technology mapping (`dfflibmap` + `abc`), flattening, area/cell stats, and Liberty `.lib` timing arcs.

---

## Files in This Folder

| File | Role |
|---|---|
| [`fsm_example.v`](fsm_example.v) | Small 3-state synthesizable FSM with active-low async reset (`rst_n`) matching `toy.lib`'s `DFFRNQ` |
| [`synth_deep.ys`](synth_deep.ys) | Portable Yosys synthesis script (uses full-line `#` comments) targeting `../day3/tutorial_day3/toy.lib` |

---

## Yosys ASIC Synthesis Pipeline

Remember from [Day 2](../day2/README.md) that `synth -top top` alone left `day2/tutorial_day2/synth.v` unmapped. A real ASIC synthesis run explicitly maps sequential and combinational logic to a Liberty (`.lib`) cell library:

```text
  [RTL Verilog]        [Elaboration]          [FSM & High-Level Opt]
   fsm_example.v  ───▶  hierarchy -check  ───▶  proc; opt; fsm; opt
                                                       │
                                                       ▼
  [Gate-Level .v]      [Tech Mapping]         [Generic Mapping]
  mapped netlist  ◀───  dfflibmap (.lib)  ◀───  flatten; techmap; opt
   + stat/check         abc (.lib, -D ps)
```

---

## Pass-by-Pass Walkthrough

| Command | What It Does | Why It Matters |
|---|---|---|
| `read_verilog -sv` | Parses RTL into Yosys RTLIL | Catches syntax errors early |
| `hierarchy -check -top` | Sets top module & checks port widths/blackboxes | Prevents dangling module references |
| `proc` | Converts `always` blocks into RTLIL muxes and DFFs | Replaces behavioral control flow with hardware primitives |
| `fsm` | Detects FSMs, optimizes unreachable states, chooses encoding | Controls flip-flop count & decode-logic depth |
| `flatten` | Removes hierarchy boundaries across submodules | Enables cross-boundary optimization (trade-off: harder debug/ECO) |
| `techmap` | Breaks coarse operators (`+`, `==`, muxes) into 1-bit gates | Prepares logic for Boolean optimization |
| `dfflibmap -liberty` | Maps abstract flip-flops to real `.lib` FF cells (`DFFRNQ`) | Matches clock edge & reset polarity/sync-vs-async |
| `abc -liberty -D` | Maps combinational cones to `.lib` gates within delay target `-D` | Balances area vs. critical-path delay |
| `clean` / `opt_clean -purge` | Deletes unused wires and dead cells | Shrinks netlist before P&R |
| `check -assert` | Fails if undriven wires, loops, or latches remain | Stops bad netlists before STA/floorplanning |
| `stat -liberty` | Reports cell counts and total mapped chip area | Baseline metric for PPA comparison |

---

## FSM Encoding Trade-Offs

| Encoding | FFs for 3 States | Pros | Cons |
|---|---|---|---|
| **Binary** | 2 FFs (`ceil(log2(N))`) | Minimum flip-flop area | Needs combinational decode logic; slower next-state |
| **One-hot** | 3 FFs (`N`) | Simple, fast next-state decode; low glitching | More flip-flops (better for small/fast FSMs or FPGAs) |
| **Gray** | 2 FFs | Only 1 bit flips between adjacent states → lower switching power | Works best for sequential state progressions |

---

## Liberty `.lib` Timing Arcs (from `day3/tutorial_day3/toy.lib`)

Synthesis (`abc`) and STA (OpenSTA) read timing arcs directly from the Liberty library:

| Cell | Arc (`related_pin → pin`) | `timing_type` / `timing_sense` | Meaning |
|---|---|---|---|
| `BUF` | `I → Z` | `positive_unate` | Rising input causes rising output (non-inverting) |
| `INV` | `I → ZN` | `negative_unate` | Rising input causes falling output (inverting) |
| `NAND2` | `A1/A2 → ZN` | `negative_unate` | Holding other input high, output inverts the switching input |
| `MUX2` | `S → Z` | *(non-unate / omitted)* | Output direction depends on values of `I0` and `I1` |
| `DFFRNQ` | `CLK → Q` | `rising_edge` (`non_unate`) | Clock-to-Q propagation delay |
| `DFFRNQ` | `CLK → D` | `setup_rising` / `hold_rising` | Sequential constraint tables |
| `DFFRNQ` | `RN → Q` | `clear` (`positive_unate`) | Active-low async reset clears `Q` to `0` |

> **Why `fsm_example.v` uses `negedge rst_n`:** `toy.lib` only provides `DFFRNQ` (active-low asynchronous clear: `clear : "!RN"`). Matching your RTL reset style to available `.lib` cells avoids unmapped FF errors during `dfflibmap`!

---

## Common Pitfalls

1. **Forgetting `dfflibmap` and `abc`:** Running only `synth -top` leaves generic cells or behavioral constructs instead of real standard cells.
2. **Reset polarity mismatch:** A flip-flop with synchronous reset or active-high async reset will fail to map cleanly if the `.lib` only contains `DFFRNQ` (active-low async clear).
3. **Wrong delay unit in `abc -D`:** `abc -D` expects **picoseconds** (`1000` = 1 ns). Always match your target clock period from the `.sdc` file.
4. **Flattening too early on large chips:** `flatten` improves small-block optimization, but makes ECOs, hierarchical P&R, and timing debug much harder on large SoCs.
5. **Unintended latches:** Missing `default` or incomplete `if`/`case` assignments infer latches during `proc`; `check -assert` helps catch surprises.

---

## Try It Locally

```bash
cd day6
# If Yosys is installed:
yosys -s synth_deep.ys
# Inspect the mapped netlist:
head -n 60 traffic_fsm_mapped.v
```

---

## Self-Check Questions

1. Why does `synth_deep.ys` run `dfflibmap` **before** `abc`?
2. What is the difference between `positive_unate`, `negative_unate`, and `non_unate` timing arcs in a Liberty `.lib` file?
3. When would you prefer **binary** FSM encoding over **one-hot** encoding in an ASIC design?
