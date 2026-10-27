# Usage: vivado -mode batch -source run_phase.tcl -tclargs <ip_repo> <tag> <phase 0|1>
set repo [lindex $argv 0]; set tag [lindex $argv 1]; set ph [lindex $argv 2]
set here [file normalize [file dirname [info script]]]
set pd $here/proj_${tag}_$ph
create_project -force p_$tag $pd -part xczu48dr-fsvg1517-2-e
set_property ip_repo_paths [file normalize $repo] [current_project]
update_ip_catalog
create_ip -vlnv [lindex [get_ipdefs -all *Interp2x*] 0] -module_name dut_ip
generate_target all [get_ips dut_ip]
add_files -fileset sim_1 $here/tb_phase.v
set_property top tb_phase [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
set_property generic "PH=$ph" [get_filesets sim_1]
launch_simulation
close_sim
file copy -force $pd/p_$tag.sim/sim_1/behav/xsim/out_ph$ph.txt $here/out_${tag}_ph$ph.txt
puts "PHASE_TEST_DONE $tag"
