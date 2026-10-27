#-----------------------------------------------------------------
# Vitis Model Composer version 2025.1 IP Tcl source file.
#
# Copyright(C) 1995-2022 by Xilinx, Inc. All rights reserved.
# Copyright(C) 2022-2025 by Advanced Micro Devices, Inc. All rights reserved.
#
# This text/file contains proprietary, confidential information of Xilinx,
# Inc., is distributed under license from Xilinx, Inc., and may be used,
# copied and/or disclosed only pursuant to the terms of a valid license
# agreement with Xilinx, Inc.  Xilinx hereby grants you a license to use
# this text/file solely for design, simulation, implementation and
# creation of design files limited to Xilinx devices or technologies.
# Use with non-Xilinx devices or technologies is expressly prohibited
# and immediately terminates your license unless covered by a separate
# agreement.
#
# Xilinx is providing this design, code, or information "as is" solely
# for use in developing programs and solutions for Xilinx devices.  By
# providing this design, code, or information as one possible
# implementation of this feature, application or standard, Xilinx is
# making no representation that this implementation is free from any
# claims of infringement.  You are responsible for obtaining any rights
# you may require for your implementation.  Xilinx expressly disclaims
# any warranty whatsoever with respect to the adequacy of the
# implementation, including but not limited to warranties of
# merchantability or fitness for a particular purpose.
#
# Xilinx products are not intended for use in life support appliances,
# devices, or systems.  Use in such applications is expressly prohibited.
#
# Any modifications that are made to the source code are done at the user's
# sole risk and will be unsupported.
#
# This copyright and support notice must be retained as part of this
# text at all times.
#-----------------------------------------------------------------

set existingipslist [get_ips]
if {[lsearch $existingipslist interp2x_fir_compiler_v7_2_i0] < 0} {
create_ip -name fir_compiler -version 7.2 -vendor xilinx.com -library ip -module_name interp2x_fir_compiler_v7_2_i0
set params_list [list]
lappend params_list CONFIG.Component_Name {interp2x_fir_compiler_v7_2_i0}
lappend params_list CONFIG.BestPrecision {false}
lappend params_list CONFIG.Blank_Output {false}
lappend params_list CONFIG.Channel_Sequence {Basic}
lappend params_list CONFIG.Clock_Frequency {300.0}
lappend params_list CONFIG.CoefficientSource {Vector}
lappend params_list CONFIG.CoefficientVector {binary:0000000000002E3F00000000000053BF00000000000032BF000000000000353F000000000000183F0000000000003BBF00000000000014BF000000000000403F000000000000083F00000000000042BF0000000000000000000000000080443F00000000000010BF00000000000047BF000000000000203F000000000000493F0000000000002CBF0000000000804BBF000000000000343F0000000000804D3F0000000000003BBF00000000000050BF000000000000423F0000000000C0503F00000000008046BF00000000008051BF0000000000004C3F000000000000523F0000000000C050BF00000000008052BF000000000000543F000000000080523F00000000008057BF00000000000052BF0000000000005B3F000000000080513F0000000000005FBF00000000004050BF000000000080613F0000000000804D3F0000000000A063BF00000000000049BF0000000000C0653F000000000000443F00000000000068BF0000000000003ABF0000000000406A3F000000000000263F0000000000606CBF000000000000203F0000000000806E3F0000000000003DBF00000000005070BF0000000000804A3F000000000040713F00000000004054BF00000000001072BF0000000000C05B3F0000000000D0723F00000000002062BF00000000007073BF0000000000C0663F0000000000E0733F0000000000C06BBF00000000002074BF000000000090703F000000000030743F00000000007073BF00000000000074BF000000000090763F000000000080733F0000000000C079BF0000000000B072BF0000000000307D3F000000000090713F00000000006080BF00000000000070BF000000000038823F0000000000206C3F00000000002084BF00000000006067BF000000000018863F0000000000A0613F00000000001888BF00000000008055BF0000000000208A3F000000000000353F0000000000288CBF0000000000804A3F0000000000308E3F00000000008061BF00000000001C90BF0000000000E06D3F000000000020913F00000000000076BF00000000001C92BF0000000000207E3F000000000014933F0000000000B083BF00000000000094BF0000000000F8883F0000000000E8943F0000000000188FBF0000000000C095BF00000000001C933F000000000090963F00000000005097BF00000000004C97BF0000000000589C3F0000000000FC973F000000000040A1BF00000000009898BF000000000024A53F000000000024993F000000000046AABF00000000009C99BF0000000000BAB03F0000000000009A3F000000000036B6BF00000000004C9ABF0000000000D7BF3F0000000000849A3F0000000000F4CABF0000000000A89ABF00000000805FE43F00000000006FF03F00000000805FE43F0000000000A89ABF0000000000F4CABF0000000000849A3F0000000000D7BF3F00000000004C9ABF000000000036B6BF0000000000009A3F0000000000BAB03F00000000009C99BF000000000046AABF000000000024993F000000000024A53F00000000009898BF000000000040A1BF0000000000FC973F0000000000589C3F00000000004C97BF00000000005097BF000000000090963F00000000001C933F0000000000C095BF0000000000188FBF0000000000E8943F0000000000F8883F00000000000094BF0000000000B083BF000000000014933F0000000000207E3F00000000001C92BF00000000000076BF000000000020913F0000000000E06D3F00000000001C90BF00000000008061BF0000000000308E3F0000000000804A3F0000000000288CBF000000000000353F0000000000208A3F00000000008055BF00000000001888BF0000000000A0613F000000000018863F00000000006067BF00000000002084BF0000000000206C3F000000000038823F00000000000070BF00000000006080BF000000000090713F0000000000307D3F0000000000B072BF0000000000C079BF000000000080733F000000000090763F00000000000074BF00000000007073BF000000000030743F000000000090703F00000000002074BF0000000000C06BBF0000000000E0733F0000000000C0663F00000000007073BF00000000002062BF0000000000D0723F0000000000C05B3F00000000001072BF00000000004054BF000000000040713F0000000000804A3F00000000005070BF0000000000003DBF0000000000806E3F000000000000203F0000000000606CBF000000000000263F0000000000406A3F0000000000003ABF00000000000068BF000000000000443F0000000000C0653F00000000000049BF0000000000A063BF0000000000804D3F000000000080613F00000000004050BF0000000000005FBF000000000080513F0000000000005B3F00000000000052BF00000000008057BF000000000080523F000000000000543F00000000008052BF0000000000C050BF000000000000523F0000000000004C3F00000000008051BF00000000008046BF0000000000C0503F000000000000423F00000000000050BF0000000000003BBF0000000000804D3F000000000000343F0000000000804BBF0000000000002CBF000000000000493F000000000000203F00000000000047BF00000000000010BF000000000080443F000000000000000000000000000042BF000000000000083F000000000000403F00000000000014BF0000000000003BBF000000000000183F000000000000353F00000000000032BF00000000000053BF0000000000002E3F}
lappend params_list CONFIG.Coefficient_Buffer_Type {Automatic}
lappend params_list CONFIG.Coefficient_Fanout {false}
lappend params_list CONFIG.Coefficient_File {no_coe_file_loaded}
lappend params_list CONFIG.Coefficient_Fractional_Bits {16}
lappend params_list CONFIG.Coefficient_Reload {false}
lappend params_list CONFIG.Coefficient_Sets {1}
lappend params_list CONFIG.Coefficient_Sign {Signed}
lappend params_list CONFIG.Coefficient_Structure {Inferred}
lappend params_list CONFIG.Coefficient_Width {18}
lappend params_list CONFIG.ColumnConfig {63}
lappend params_list CONFIG.Control_Broadcast_Fanout {false}
lappend params_list CONFIG.Control_Column_Fanout {false}
lappend params_list CONFIG.Control_LUT_Pipeline {false}
lappend params_list CONFIG.Control_Path_Fanout {false}
lappend params_list CONFIG.DATA_Has_TLAST {Not_Required}
lappend params_list CONFIG.DATA_TUSER_Width {1}
lappend params_list CONFIG.Data_Buffer_Type {Automatic}
lappend params_list CONFIG.Data_Fractional_Bits {15}
lappend params_list CONFIG.Data_Path_Broadcast {false}
lappend params_list CONFIG.Data_Path_Fanout {false}
lappend params_list CONFIG.Data_Sign {Signed}
lappend params_list CONFIG.Data_Width {16}
lappend params_list CONFIG.Decimation_Rate {1}
lappend params_list CONFIG.Disable_Half_Band_Centre_Tap {false}
lappend params_list CONFIG.DisplayReloadOrder {false}
lappend params_list CONFIG.Filter_Architecture {Systolic_Multiply_Accumulate}
lappend params_list CONFIG.Filter_Selection {1}
lappend params_list CONFIG.Filter_Type {Interpolation}
lappend params_list CONFIG.GUI_Behaviour {Sysgen_uUPP}
lappend params_list CONFIG.Gen_MIF_Files {false}
lappend params_list CONFIG.Gen_MIF_from_COE {false}
lappend params_list CONFIG.Gen_MIF_from_Spec {false}
lappend params_list CONFIG.HardwareOversamplingRate {1}
lappend params_list CONFIG.Has_ACLKEN {true}
lappend params_list CONFIG.Has_ARESETn {true}
lappend params_list CONFIG.Input_Buffer_Type {Automatic}
lappend params_list CONFIG.Inter_Column_Pipe_Length {4}
lappend params_list CONFIG.Interpolation_Rate {2}
lappend params_list CONFIG.M_DATA_Has_TREADY {false}
lappend params_list CONFIG.M_DATA_Has_TUSER {Not_Required}
lappend params_list CONFIG.Multi_Column_Support {Automatic}
lappend params_list CONFIG.No_BRAM_Read_First_Mode {false}
lappend params_list CONFIG.No_SRL_Attributes {false}
lappend params_list CONFIG.Num_Reload_Slots {1}
lappend params_list CONFIG.Number_Channels {1}
lappend params_list CONFIG.Number_Paths {1}
lappend params_list CONFIG.Optimal_Column_Lengths {false}
lappend params_list CONFIG.Optimization_Goal {Area}
lappend params_list CONFIG.Optimization_List {None}
lappend params_list CONFIG.Optimization_Selection {None}
lappend params_list CONFIG.Other {false}
lappend params_list CONFIG.Output_Buffer_Type {Automatic}
lappend params_list CONFIG.Output_Rounding_Mode {Non_Symmetric_Rounding_Up}
lappend params_list CONFIG.Output_Width {18}
lappend params_list CONFIG.Passband_Max {0.50000000}
lappend params_list CONFIG.Passband_Min {0.00000000}
lappend params_list CONFIG.Pattern_List {P4-0,P4-1,P4-2,P4-3,P4-4}
lappend params_list CONFIG.Pre_Adder_Pipeline {false}
lappend params_list CONFIG.Preference_For_Other_Storage {Automatic}
lappend params_list CONFIG.Quantization {Quantize_Only}
lappend params_list CONFIG.RateSpecification {Input_Sample_Period}
lappend params_list CONFIG.Rate_Change_Type {Integer}
lappend params_list CONFIG.Reload_File {no_coe_file_loaded}
lappend params_list CONFIG.Reset_Data_Vector {true}
lappend params_list CONFIG.S_CONFIG_Method {Single}
lappend params_list CONFIG.S_CONFIG_Sync_Mode {On_Vector}
lappend params_list CONFIG.S_DATA_Has_FIFO {false}
lappend params_list CONFIG.S_DATA_Has_TUSER {Not_Required}
lappend params_list CONFIG.SamplePeriod {0.25000000}
lappend params_list CONFIG.Sample_Frequency {0.001}
lappend params_list CONFIG.Select_Pattern {All}
lappend params_list CONFIG.Stopband_Max {1.00000000}
lappend params_list CONFIG.Stopband_Min {0.50000000}
lappend params_list CONFIG.Zero_Pack_Factor {1}

set_property -dict $params_list [get_ips interp2x_fir_compiler_v7_2_i0]
}


validate_ip [get_ips]
