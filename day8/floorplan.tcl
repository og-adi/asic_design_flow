# Day 8: Floorplanning Template Script (OpenROAD Tcl)
# Illustrative template showing the exact commands used in an OpenROAD flow.
# Adjust LEF/LIB/netlist/layer names to match your target PDK (e.g., sky130, nangate45).

# ---------------------------------------------------------------------------
# 1. Load technology LEFs, Liberty libraries, gate-level netlist, and SDC
# ---------------------------------------------------------------------------
# read_lef  tech.lef
# read_lef  stdcells.lef
# read_liberty typical.lib
# read_verilog ../day6/traffic_fsm_mapped.v
# link_design traffic_fsm
# read_sdc ../day4/advanced.sdc

# ---------------------------------------------------------------------------
# 2. Initialize die & core area using target utilization and aspect ratio
#    -utilization 60   : reserve 40% free space for CTS/buffering/routing
#    -aspect_ratio 1.0 : square core minimizes worst-case Manhattan distance
#    -core_space 10    : 10 um margin between core boundary and die boundary
# ---------------------------------------------------------------------------
initialize_floorplan \
    -utilization 60 \
    -aspect_ratio 1.0 \
    -core_space 10 \
    -site unithd

# (Alternative: specify explicit coordinates in micrometers)
# initialize_floorplan -die_area "0 0 220 220" -core_area "10 10 210 210" -site unithd

# ---------------------------------------------------------------------------
# 3. Generate metal routing tracks (pitch & offset come from tech LEF)
# ---------------------------------------------------------------------------
make_tracks

# ---------------------------------------------------------------------------
# 4. Macro placement & keepout halo (when SRAM / PLL hard macros exist)
#    Leaves breathing room around macro edges for pin access and PDN straps.
# ---------------------------------------------------------------------------
# place_macro -macro_name u_sram0 -location {20 20} -orientation R0
# add_macro_placement_halo -all_macros -halo {5 5 5 5}

# ---------------------------------------------------------------------------
# 5. IO pin placement on preferred horizontal/vertical routing layers
# ---------------------------------------------------------------------------
place_pins \
    -hor_layers met3 \
    -ver_layers met2 \
    -corner_avoidance 5

# ---------------------------------------------------------------------------
# 6. Insert tap cells (well ties) and endcaps (row-boundary protection)
# ---------------------------------------------------------------------------
# tapcell \
#     -distance 14 \
#     -tapcell_master TAPCELL_X1 \
#     -endcap_master ENDCAP_X1

# ---------------------------------------------------------------------------
# 7. Save floorplan checkpoint (DEF / ODB) for Day 9 Power Planning (PDN)
# ---------------------------------------------------------------------------
# write_def results/1_floorplan.def
# write_db  results/1_floorplan.odb
