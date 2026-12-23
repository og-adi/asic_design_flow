# Day 1 - ex3.tcl: Procedures (proc) and early return
# Note: bare `return` yields an empty string, so `puts [printSumProduct ...]` prints a blank line.
proc printSumProduct {x y} {
set sum [expr {$x + $y}]
set prod [expr {$x * $y}]
puts "Sum is : $sum"
puts "Product is : $prod"
return
puts "This line will not be printed"
}
puts [printSumProduct 10 50]
