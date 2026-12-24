# Day 5: Setup vs. Hold Timing Analysis with OpenSTA
# Run from inside day5/:  sta check_timing.tcl
# Reuses Day 3 netlist/library and Day 4 advanced SDC constraints.

read_liberty ../day3/tutorial_day3/toy.lib
read_verilog ../day3/tutorial_day3/top.v
link_design top
read_sdc ../day4/advanced.sdc

# ---------------------------------------------------------------------------
# 1. Organize paths into logical path groups for targeted timing closure
#    (Prevents a single IO violation from hiding internal reg2reg paths.)
# ---------------------------------------------------------------------------
group_path -name in2reg  -from [all_inputs]  -to [all_registers]
group_path -name reg2reg -from [all_registers] -to [all_registers]
group_path -name reg2out -from [all_registers] -to [all_outputs]

# ---------------------------------------------------------------------------
# 2. Global slack summary (WNS = worst negative slack, TNS = total neg. slack)
# ---------------------------------------------------------------------------
puts "=== Global Setup / Hold Summary ==="
report_wns
report_tns

# ---------------------------------------------------------------------------
# 3. Design Rule Violations (DRVs): bad slew/cap degrades cell delays
# ---------------------------------------------------------------------------
puts "=== DRV Checks (max slew / max cap / max fanout) ==="
report_check_types -max_slew -max_capacitance -max_fanout -violators

# ---------------------------------------------------------------------------
# 4. Worst setup (max) and hold (min) paths across all groups
# ---------------------------------------------------------------------------
puts "=== Worst Setup Paths (max delay) ==="
report_checks -path_delay max -group_count 5 -endpoint_count 1 \
  -format full_clock_expanded -fields {slew cap input_pins fanout} -digits 2

puts "=== Worst Hold Paths (min delay) ==="
report_checks -path_delay min -group_count 5 -endpoint_count 1 \
  -format full_clock_expanded -fields {slew cap input_pins fanout} -digits 2

# ---------------------------------------------------------------------------
# 5. Filter only failing paths (slack <= 0.0) if any exist
# ---------------------------------------------------------------------------
puts "=== Failing Setup Endpoints (slack <= 0) ==="
report_checks -path_delay max -slack_max 0.0 -endpoint_count 10 -digits 2

puts "=== Failing Hold Endpoints (slack <= 0) ==="
report_checks -path_delay min -slack_max 0.0 -endpoint_count 10 -digits 2

# ---------------------------------------------------------------------------
# 6. Targeted path inspection on top.v's two classic textbook paths
# ---------------------------------------------------------------------------
puts "=== Setup Focus: F1 -> F2 (4 combinational gates) ==="
report_checks -path_delay max -from [get_cells F1] -to [get_cells F2] \
  -format full_clock_expanded -digits 2

puts "=== Hold Focus: F2 -> F3 (direct flop-to-flop, zero logic) ==="
report_checks -path_delay min -from [get_cells F2] -to [get_cells F3] \
  -format full_clock_expanded -digits 2
