# Day 1 - ex1.tcl: Lists, foreach loops, conditionals, and braced expr
# EDA relevance: iterating over collections of cells, nets, or timing paths.
set List {0 1 2 3 4 5 6}
set index -1
foreach elem $List {
incr index
puts "Index: $index"
if {$elem % 2 == 0} {
lset List $index [expr {-$elem}]
}
puts "Updated list: $List"
}
