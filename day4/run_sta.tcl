# OpenSTA script for Day 4: Advanced SDC timing analysis
# Run from inside day4/:  sta run_sta.tcl

read_liberty ../day3/tutorial_day3/toy.lib
read_verilog ../day3/tutorial_day3/top.v
link_design top
read_sdc advanced.sdc

# Check for missing clocks, unconstrained endpoints, or loops
check_setup -verbose

# Confirm clock definitions and derived properties
report_clock_properties

# Global setup/hold slack summary
report_wns
report_tns

# Detailed worst setup (max) and hold (min) paths
report_checks -path_delay max -format full_clock_expanded -digits 2 -group_count 5
report_checks -path_delay min -format full_clock_expanded -digits 2 -group_count 5

# Specific check on the short shift path F2 -> F3 (prime hold candidate)
report_checks -path_delay min -from [get_cells F2] -to [get_cells F3] -format full_clock_expanded -digits 2
