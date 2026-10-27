# Creates a throw-away project, generates the FIR Compiler IP (fir_interp2x), simulates pl_interp2x with the test
# vectors and runs an out-of-context synthesis of the FIR to report its DSP count.
# Usage: vivado -mode batch -source sim_pl_interp2x.tcl -tclargs <work_dir>
set src  [file normalize [file dirname [info script]]]
set work [file normalize [lindex $argv 0]]
file mkdir $work
create_project -force fir_sim $work/fir_sim -part xczu48dr-fsvg1517-2-e

create_ip -name fir_compiler -vendor xilinx.com -library ip -module_name fir_interp2x
set_property -dict [list \
    CONFIG.CoefficientSource {COE_File} \
    CONFIG.Coefficient_File $src/pl_interp2x_251.coe \
    CONFIG.Filter_Type {Interpolation} \
    CONFIG.Interpolation_Rate {2} \
    CONFIG.Decimation_Rate {1} \
    CONFIG.Number_Paths {2} \
    CONFIG.RateSpecification {Frequency_Specification} \
    CONFIG.Sample_Frequency {153.6} \
    CONFIG.Clock_Frequency {307.2} \
    CONFIG.Coefficient_Sign {Signed} \
    CONFIG.Quantization {Integer_Coefficients} \
    CONFIG.Coefficient_Width {18} \
    CONFIG.Coefficient_Structure {Inferred} \
    CONFIG.Data_Sign {Signed} \
    CONFIG.Data_Width {16} \
    CONFIG.Data_Fractional_Bits {0} \
    CONFIG.Output_Rounding_Mode {Full_Precision} \
    CONFIG.Has_ARESETn {true} \
] [get_ips fir_interp2x]
puts "FIR_OUTPUT_WIDTH [get_property CONFIG.Output_Width [get_ips fir_interp2x]]"
generate_target all [get_ips fir_interp2x]

add_files -norecurse $src/pl_interp2x.v
add_files -fileset sim_1 -norecurse $src/tb_pl_interp2x.v
set_property top tb_pl_interp2x [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
file copy -force $src/tb_in.hex $work/tb_in.hex
launch_simulation -simset sim_1 -mode behavioral
set simdir $work/fir_sim/fir_sim.sim/sim_1/behav/xsim
if {[file exists $simdir/tb_rtl_out.hex]} { file copy -force $simdir/tb_rtl_out.hex $src/tb_rtl_out.hex }
close_sim

# out-of-context synthesis of the FIR alone (resources)
create_ip_run [get_ips fir_interp2x]
launch_runs fir_interp2x_synth_1 -jobs 4
wait_on_run fir_interp2x_synth_1
open_run fir_interp2x_synth_1
report_utilization -file $src/fir_interp2x_utilization.rpt
puts "FIR_SYNTH_DONE"
