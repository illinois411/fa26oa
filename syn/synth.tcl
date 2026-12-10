set target_library [list [file join $env(FREEPDK45) stdcells.db]]
set link_library [concat "*" $target_library]
define_design_lib WORK -path ./work

if {![analyze -format sverilog $env(RTL_SOURCES)] || ![elaborate arbiter]} { exit 1 }
current_design arbiter
if {![link]} { exit 1 }
# The course standard-cell library uses nanoseconds.
create_clock -name clk -period [expr {$env(CLOCK_PERIOD_PS) / 1000.0}] [get_ports clk]
if {![compile]} { exit 1 }
report_area > area.rpt
report_timing > timing.rpt
if {![write_file -format verilog -hierarchy -output arbiter.gate.v]} { exit 1 }
exit 0
