# Day 2: Starter Yosys script (generic RTL synthesis, unmapped)
# Run from day2/tutorial_day2/:  yosys -s yosys_commands.tcl

# Load RTL design
read_verilog top.v
# Elaborate & run generic synthesis (not yet mapped to a .lib!)
synth -top top
# Write resulting netlist
write_verilog synth.v

# Next step (see day2/README.md) — map to a real standard-cell Liberty library:
# dfflibmap -liberty NangateOpenCellLibrary_typical.lib
# abc -liberty NangateOpenCellLibrary_typical.lib
# clean
# stat -liberty NangateOpenCellLibrary_typical.lib
# write_verilog -noattr synth_mapped.v
