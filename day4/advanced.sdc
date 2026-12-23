# Advanced SDC constraints for day3/tutorial_day3/top.v
# Library units (from toy.lib): time_unit = 1ps, capacitive_load_unit = 1ff

# ---------------------------------------------------------------------------
# 1. Primary and virtual clocks (1000 ps = 1 GHz)
# ---------------------------------------------------------------------------
create_clock -name CLK -period 1000 [get_ports clk]
create_clock -name VCLK -period 1000

set_clock_uncertainty -setup 50 [get_clocks {CLK VCLK}]
set_clock_uncertainty -hold  15 [get_clocks {CLK VCLK}]
set_clock_latency -source 100 [get_clocks {CLK VCLK}]
set_clock_transition 20 [get_clocks CLK]

# ---------------------------------------------------------------------------
# 2. IO delays (separate max/min bounds for setup and hold)
# ---------------------------------------------------------------------------
set_input_delay  -max 120 -clock VCLK [get_ports {a b}]
set_input_delay  -min  20 -clock VCLK [get_ports {a b}]
set_output_delay -max 150 -clock VCLK [get_ports out]
set_output_delay -min -10 -clock VCLK [get_ports out]

# ---------------------------------------------------------------------------
# 3. External drive and load assumptions (slew & capacitance for NLDM lookup)
# ---------------------------------------------------------------------------
set_driving_cell -lib_cell BUF [get_ports {a b reset}]
set_load 20 [get_ports out]

# ---------------------------------------------------------------------------
# 4. Timing exceptions (illustrative examples on the top.v paths)
# ---------------------------------------------------------------------------
# Exclude async reset pin from synchronous data setup/hold checks
# (Analyze reset deassertion separately using recovery/removal checks.)
set_false_path -from [get_ports reset]

# Example: if F1 -> F2 were architecturally a 2-cycle path, always pair
# setup N with hold N-1 so hold remains anchored at the launch edge.
# Uncomment to observe the slack shift in OpenSTA:
# set_multicycle_path 2 -setup -from [get_cells F1] -to [get_cells F2]
# set_multicycle_path 1 -hold  -from [get_cells F1] -to [get_cells F2]

# Example: cap combinational feed-in delay from port 'a' to F2/D
set_max_delay 600 -from [get_ports a] -to [get_pins F2/D]
