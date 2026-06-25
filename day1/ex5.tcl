# String operations
set name "ASIC Design"
puts "Length : [string length $name]"
puts "Uppercase : [string toupper $name]"
puts "Substring : [string range $name 0 3]"
# Build a list dynamically and search it
set tools {}
lappend tools "iverilog"
lappend tools "verilator"
lappend tools "bambu"
puts "Tools : $tools"
puts "Count : [llength $tools]"
foreach t $tools {
if {[string match "*i*" $t]} {
puts "$t contains the letter i"
}
}
