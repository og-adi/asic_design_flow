# Day 10: Standard-Cell Placement Script (OpenROAD Tcl)
# Illustrative template run after PDN generation (Day 9).

# ---------------------------------------------------------------------------
# 1. Global Placement (timing-driven + routability-driven)
#    -density 0.65 leaves space for CTS buffers, hold fixes, and routing.
# ---------------------------------------------------------------------------
global_placement \
    -density 0.65 \
    -timing_driven \
    -routability_driven \
    -pad_left 2 \
    -pad_right 2

# ---------------------------------------------------------------------------
# 2. Repair design rule violations (max slew, max cap, max fanout)
#    Buffers long/high-fanout nets before final legalization.
# ---------------------------------------------------------------------------
estimate_parasitics -placement
repair_design

# ---------------------------------------------------------------------------
# 3. Legalization & Detailed Placement
#    Snaps every cell onto a valid site with zero overlaps.
# ---------------------------------------------------------------------------
detailed_placement

# Optional: optimize local cell order to shave extra HPWL & improve timing
optimize_mirroring

# ---------------------------------------------------------------------------
# 4. Sanity checks & pre-CTS timing snapshot (ideal clock)
# ---------------------------------------------------------------------------
check_placement -verbose
estimate_parasitics -placement
report_wns
report_tns
report_checks -path_delay max -group_count 5 -digits 2

# write_db results/3_placed.odb
