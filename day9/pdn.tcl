# Day 9: Power Distribution Network (PDN) Script (OpenROAD Tcl)
# Illustrative template run after floorplanning (Day 8).

# ---------------------------------------------------------------------------
# 1. Connect logical power/ground nets to standard-cell & macro PG pins
# ---------------------------------------------------------------------------
add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VDD$} -power
add_global_connection -net VDD -inst_pattern {.*} -pin_pattern {^VPWR$} -power
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VSS$} -ground
add_global_connection -net VSS -inst_pattern {.*} -pin_pattern {^VGND$} -ground
global_connect

# ---------------------------------------------------------------------------
# 2. Define voltage domain tied to global VDD / VSS nets
# ---------------------------------------------------------------------------
set_voltage_domain -name CORE -power VDD -ground VSS

# ---------------------------------------------------------------------------
# 3. Define standard-cell grid: follow-pin rails (met1) + stripes (met4/met5)
#    Adjust layer names, widths, and pitches for your PDK tech LEF.
# ---------------------------------------------------------------------------
define_pdn_grid -name core_grid -voltage_domains CORE

# Horizontal standard-cell power rails on met1
add_pdn_stripe -grid core_grid -layer met1 -width 0.48 -followpins

# Optional core ring around the entire block
add_pdn_ring -grid core_grid \
    -layers {met4 met5} \
    -widths {2.0 2.0} \
    -spacings {1.5 1.5} \
    -core_offsets {2.0 2.0}

# Vertical and horizontal power stripes across the core
add_pdn_stripe -grid core_grid -layer met4 -width 1.6 -pitch 40.0 -offset 10.0
add_pdn_stripe -grid core_grid -layer met5 -width 1.6 -pitch 40.0 -offset 10.0

# Drop stacked vias wherever PDN layers intersect
add_pdn_connect -grid core_grid -layers {met1 met4}
add_pdn_connect -grid core_grid -layers {met4 met5}

# ---------------------------------------------------------------------------
# 4. Generate PDN geometry & check IR drop / EM after placement
# ---------------------------------------------------------------------------
pdngen
# analyze_power_grid -net VDD
# write_db results/2_pdn.odb
