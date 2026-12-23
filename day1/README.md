[← Back to main README](../README.md) · [Next: Day 2 →](../day2/README.md)

# Day 1: Tcl Scripting Foundations for EDA Tools

**Stage:** Foundations (EDA Automation)  
**Why this matters in RTL → GDSII:** Almost every synthesis, STA, and physical design tool (**Yosys**, **OpenSTA**, **OpenROAD**, **Synopsys DC/PrimeTime**, **Cadence Innovus**) is driven by **Tcl** scripts. Reading constraints (`.sdc`), filtering pins/cells, automating flows, and parsing reports all rely on the exact basics practiced here.

---

## Files in This Folder

| File | Concept | Key Tcl Commands |
|---|---|---|
| [`ex1.tcl`](ex1.tcl) | Lists, loops, conditionals, math expressions | `set`, `foreach`, `incr`, `if`, `lset`, `expr` |
| [`ex2.tcl`](ex2.tcl) | File I/O (write then read back) | `open`, `puts`, `read`, `close` |
| [`ex3.tcl`](ex3.tcl) | Procedures & early `return` | `proc`, `return`, `expr` |
| [`ex4.tcl`](ex4.tcl) | Calling shell commands from Tcl | `exec` |
| [`ex5.tcl`](ex5.tcl) | Strings, dynamic lists, pattern matching | `string length/toupper/range/match`, `lappend`, `llength` |
| [`input.txt`](input.txt) | Generated sample output from `ex2.tcl` | Contains `test` |
| `test.tcl` | Empty scratch file | — |

---

## Key Concepts & EDA Connections

1. **Everything is a string, and `{}` vs `""` matters:**
   - Braces `{...}` prevent premature substitution (always wrap `expr {...}` in braces for safety and speed).
   - Brackets `[...]` execute a command and substitute its result (e.g., `set sum [expr {$x + $y}]`, just like `[get_ports clk]` in SDC!).
2. **Lists mirror EDA object collections:**
   - Loops like `foreach elem $List { ... }` and `lappend` prepare you for iterating over clocks, nets, cells, and report files in OpenSTA/OpenROAD.
3. **File I/O (`ex2.tcl`):**
   - Always `close $fp` after writing so buffered data flushes to disk before reopening for read.
4. **Procedures (`ex3.tcl`):**
   - Notice `printSumProduct` returns with no value (`return`), so `puts [printSumProduct 10 50]` prints an extra blank line at the end — code after `return` is unreachable.
   - In ASIC scripts, `proc` lets you write reusable helpers for corner sweeps, report parsing, or macro placement.
5. **Pattern matching (`ex5.tcl`):**
   - `string match "*i*" $t` uses glob patterns (`*`, `?`), similar to how SDC/STA filters pins and nets (e.g., `get_pins */CLK`).

---

## Try It Locally

```bash
cd day1
tclsh ex1.tcl
tclsh ex2.tcl
tclsh ex3.tcl
tclsh ex4.tcl
tclsh ex5.tcl
```

---

## Self-Check Questions

1. In `ex3.tcl`, why is `"This line will not be printed"` skipped, and why does `puts [printSumProduct 10 50]` print a blank line?
2. Why is `expr {$x + $y}` preferred over `expr $x + $y` in Tcl?
3. How does `[string match "*i*" $t]` in `ex5.tcl` relate to filtering signals in OpenSTA or OpenROAD?
