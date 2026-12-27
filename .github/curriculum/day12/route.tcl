# Day 12: Global & Detailed Routing Script (OpenROAD Tcl)
# Illustrative template run after CTS (Day 11).

# ---------------------------------------------------------------------------
# 1. Restrict signal routing to legal metal layers (keep met1 mostly for rails)
# ---------------------------------------------------------------------------
set_routing_layers -signal met2-met5 -clock met3-met5

# ---------------------------------------------------------------------------
# 2. Global Routing (with congestion report & antenna repair)
# ---------------------------------------------------------------------------
global_route \
    -guide_file results/route.guide \
    -congestion_iterations 50 \
    -verbose

# Insert antenna diodes or metal jumpers where process antenna ratio fails
repair_antennas

# ---------------------------------------------------------------------------
# 3. Detailed Routing (exact DRC-clean polygons & vias)
# ---------------------------------------------------------------------------
detailed_route \
    -output_drc results/5_route_drc.rpt \
    -output_maze results/maze.log \
    -droute_end_iter 64 \
    -verbose 1

# ---------------------------------------------------------------------------
# 4. Insert filler cells ONLY after routing completes (keeps N-well/OD continuous)
# ---------------------------------------------------------------------------
# filler_placement {FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1}

# ---------------------------------------------------------------------------
# 5. Export routed DEF/ODB for Parasitic Extraction (Day 13) & DRC/LVS (Day 14)
# ---------------------------------------------------------------------------
check_antennas
# write_def results/5_routed.def
# write_db  results/5_routed.odb
