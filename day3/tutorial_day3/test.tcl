# Day 3: Basic OpenSTA script
# Run from day3/tutorial_day3/:  sta test.tcl

read_liberty toy.lib                          ;# Load cell timing/power/area LUTs (1ps, 1ff)
read_verilog top.v                            ;# Load gate-level netlist
link_design top                               ;# Elaborate & resolve cell references against toy.lib
read_sdc top.sdc                              ;# Apply clock and IO timing constraints
report_checks -path_delay max -format full    ;# Setup check (worst late/slow path)
report_checks -path_delay min -format full    ;# Hold check (worst early/fast path)
