# Usage: vivado -mode batch -source run_ila.tcl -tclargs <ip_repo> <tag> <PH> <RST_CYC> <has_rst 0|1>
set repo [lindex $argv 0]; set tag [lindex $argv 1]; set ph [lindex $argv 2]; set rc [lindex $argv 3]; set hr [lindex $argv 4]
set here [file normalize [file dirname [info script]]]
set pd $here/proj_ila_$tag
create_project -force p_$tag $pd -part xczu48dr-fsvg1517-2-e
set_property ip_repo_paths [file normalize $repo] [current_project]
update_ip_catalog
create_ip -vlnv [lindex [get_ipdefs -all *Interp2x*] 0] -module_name dut_ip
generate_target all [get_ips dut_ip]
add_files -fileset sim_1 [list $here/tb_ila.v $here/ila4096_words.hex]
set_property top tb_ila [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
set_property generic "PH=$ph RST_CYC=$rc" [get_filesets sim_1]
if {$hr} { set_property verilog_define {HAS_RST=1} [get_filesets sim_1] }
launch_simulation
close_sim
file copy -force $pd/p_$tag.sim/sim_1/behav/xsim/out_tb_ila.txt $here/out_ila_$tag.txt
puts "ILA_TEST_DONE $tag"
