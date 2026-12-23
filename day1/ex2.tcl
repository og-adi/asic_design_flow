# Day 1 - ex2.tcl: File I/O (write, close to flush, reopen, read)
# EDA relevance: generating SDC snippets or parsing synthesis/STA reports.
set fp [open "input.txt" w+]
puts $fp "test"
close $fp
set fp [open "input.txt" r]
set file_data [read $fp]
puts $file_data
close $fp
