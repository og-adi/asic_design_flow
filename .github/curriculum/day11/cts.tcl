# Day 11: Clock Tree Synthesis (CTS) Script (OpenROAD Tcl)
# Illustrative template run after legal placement (Day 10).

# ---------------------------------------------------------------------------
# 1. Build the clock tree using balanced clock buffer cells
#    -sink_clustering_enable reduces total wire capacitance & power.
# ---------------------------------------------------------------------------
clock_tree_synthesis \
    -root_buf CLKBUF_X4 \
    -buf_list {CLKBUF_X2 CLKBUF_X4 CLKBUF_X8} \
    -sink_clustering_enable \
    -sink_clustering_size 20 \
    -sink_clustering_max_diameter 60

# ---------------------------------------------------------------------------
# 2. Switch STA from ideal clock to real propagated clock delays
# ---------------------------------------------------------------------------
set_propagated_clock [all_clocks]

# Re-tighten uncertainty post-CTS: skew is now modeled directly,
# so setup uncertainty mainly covers PLL jitter + OCV margin.
set_clock_uncertainty -setup 30 [all_clocks]
set_clock_uncertainty -hold  10 [all_clocks]

# ---------------------------------------------------------------------------
# 3. Repair clock-tree slew/cap and run legal placement for inserted buffers
# ---------------------------------------------------------------------------
repair_clock_nets
detailed_placement

# ---------------------------------------------------------------------------
# 4. Post-CTS timing optimization (setup AND hold now use real clock skew!)
# ---------------------------------------------------------------------------
estimate_parasitics -placement
repair_timing -setup
repair_timing -hold
detailed_placement

# ---------------------------------------------------------------------------
# 5. Inspect clock skew & post-CTS setup/hold summary
# ---------------------------------------------------------------------------
report_clock_skew -setup
report_clock_skew -hold
report_wns
report_tns

# write_db results/4_cts.odb
