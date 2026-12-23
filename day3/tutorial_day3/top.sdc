# Day 3: Minimal SDC constraints for top.v
# Units from toy.lib: time_unit = 1ps, capacitive_load_unit = 1ff

create_clock -name CLK -period 1000 [get_ports clk]  ;# 1000 ps = 1 ns (1 GHz)
set_input_delay 5 -clock CLK [get_ports a]          ;# 5 ps external arrival delay on 'a'
set_input_delay 5 -clock CLK [get_ports b]          ;# 5 ps external arrival delay on 'b'
set_output_delay 5 -clock CLK [get_ports out]       ;# 5 ps external required time before capture on 'out'
# See day4/advanced.sdc for virtual clocks, uncertainty, drive/load, and exceptions.
