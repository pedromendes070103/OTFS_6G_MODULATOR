# Note: This file is produced automatically, and will be overwritten the next
# time you press "Generate" in the Vitis Model Composer Hub block. 
#


namespace eval ::xilinx::dsp::planaheaddriver {
	set VHDL2008Support 1
	set Compilation {IP Catalog}
	set CompilationFlow {IP}
	set CreateInterfaceDocument {off}
	set DSPDevice {xczu48dr}
	set DSPFamily {zynquplus}
	set DSPPackage {fsvg1517}
	set DSPSpeed {-2-e}
	set FPGAClockPeriod 3.90625
	set GenerateTestBench 0
	set HDLLanguage {vhdl}
	set IPOOCCacheRootPath [file join $::env(LOCALAPPDATA) Xilinx/Sysgen/SysgenVivado/win64.o/ip]
	set IP_Auto_Infer {1}
	set IP_Categories_Text {Vitis Model Composer}
	set IP_Common_Repos {0}
	set IP_Description {}
	set IP_Dir {}
	set IP_Library_Text {VMC}
	set IP_LifeCycle_Menu {1}
	set IP_Logo {sysgen_icon_100.png}
	set IP_Name {OTFS_Tx}
	set IP_Revision {422494711}
	set IP_Socket_IP {0}
	set IP_Socket_IP_Proj_Path {}
	set IP_Vendor_Text {User Company}
	set IP_Version_Text {1.0}
	set ImplStrategyName {Vivado Implementation Defaults}
	set PostProjectCreationProc {dsp_package_for_vivado_ip_integrator}
	set Project {otfs_tx}
	set ProjectFiles {
		{{conv_pkg.vhd} -lib {xil_defaultlib}}
		{{synth_reg.vhd} -lib {xil_defaultlib}}
		{{synth_reg_w_init.vhd} -lib {xil_defaultlib}}
		{{srl17e.vhd} -lib {xil_defaultlib}}
		{{srl33e.vhd} -lib {xil_defaultlib}}
		{{synth_reg_reg.vhd} -lib {xil_defaultlib}}
		{{single_reg_w_init.vhd} -lib {xil_defaultlib}}
		{{xlclockdriver_rd.vhd} -lib {xil_defaultlib}}
		{{vivado_ip.tcl}}
		{{xpm_f79b36_vivado.mem}}
		{{otfs_tx_dist_mem_gen_i0_vivado.coe}}
		{{otfs_tx_dist_mem_gen_i1_vivado.coe}}
		{{otfs_tx_entity_declarations.vhd} -lib {xil_defaultlib}}
		{{otfs_tx.vhd} -lib {xil_defaultlib}}
		{{otfs_tx_clock.xdc}}
		{{otfs_tx.xdc}}
	}
	set SimPeriod 3.90625e-09
	set SimTime 0.00058541
	set SimulationTime {585613.90625000 ns}
	set SynthStrategyName {Vivado Synthesis Defaults}
	set SynthesisTool {Vivado}
	set TargetDir {C:/OTFS_Repo/IPS/QAM4/B2048/IP_OTFS/ip/OTFS_Tx/src}
	set TopLevelModule {otfs_tx}
	set TopLevelSimulinkHandle 3624.14
	set VHDLLib {xil_defaultlib}
	set TopLevelPortInterface {}
	dict set TopLevelPortInterface s_tdata Name {s_tdata}
	dict set TopLevelPortInterface s_tdata Type UFix_256_0
	dict set TopLevelPortInterface s_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface s_tdata BinaryPoint 0
	dict set TopLevelPortInterface s_tdata Width 256
	dict set TopLevelPortInterface s_tdata DatFile {otfs_4_maxfreq_otfs_tx_s_tdata.dat}
	dict set TopLevelPortInterface s_tdata IconText {s_tdata}
	dict set TopLevelPortInterface s_tdata Direction in
	dict set TopLevelPortInterface s_tdata Period 1
	dict set TopLevelPortInterface s_tdata Interface 0
	dict set TopLevelPortInterface s_tdata InterfaceName {}
	dict set TopLevelPortInterface s_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface s_tdata ClockDomain {otfs_tx}
	dict set TopLevelPortInterface s_tdata Locs {}
	dict set TopLevelPortInterface s_tdata IOStandard {}
	dict set TopLevelPortInterface reset Name {reset}
	dict set TopLevelPortInterface reset Type Bool
	dict set TopLevelPortInterface reset ArithmeticType xlUnsigned
	dict set TopLevelPortInterface reset BinaryPoint 0
	dict set TopLevelPortInterface reset Width 1
	dict set TopLevelPortInterface reset DatFile {otfs_4_maxfreq_otfs_tx_reset.dat}
	dict set TopLevelPortInterface reset IconText {reset}
	dict set TopLevelPortInterface reset Direction in
	dict set TopLevelPortInterface reset Period 1
	dict set TopLevelPortInterface reset Interface 0
	dict set TopLevelPortInterface reset InterfaceName {}
	dict set TopLevelPortInterface reset InterfaceString {DATA}
	dict set TopLevelPortInterface reset ClockDomain {otfs_tx}
	dict set TopLevelPortInterface reset Locs {}
	dict set TopLevelPortInterface reset IOStandard {}
	dict set TopLevelPortInterface m_tready Name {m_tready}
	dict set TopLevelPortInterface m_tready Type Bool
	dict set TopLevelPortInterface m_tready ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tready BinaryPoint 0
	dict set TopLevelPortInterface m_tready Width 1
	dict set TopLevelPortInterface m_tready DatFile {otfs_4_maxfreq_otfs_tx_m_tready.dat}
	dict set TopLevelPortInterface m_tready IconText {m_tready}
	dict set TopLevelPortInterface m_tready Direction in
	dict set TopLevelPortInterface m_tready Period 1
	dict set TopLevelPortInterface m_tready Interface 0
	dict set TopLevelPortInterface m_tready InterfaceName {}
	dict set TopLevelPortInterface m_tready InterfaceString {DATA}
	dict set TopLevelPortInterface m_tready ClockDomain {otfs_tx}
	dict set TopLevelPortInterface m_tready Locs {}
	dict set TopLevelPortInterface m_tready IOStandard {}
	dict set TopLevelPortInterface digital_gain Name {digital_gain}
	dict set TopLevelPortInterface digital_gain Type UFix_16_15
	dict set TopLevelPortInterface digital_gain ArithmeticType xlUnsigned
	dict set TopLevelPortInterface digital_gain BinaryPoint 15
	dict set TopLevelPortInterface digital_gain Width 16
	dict set TopLevelPortInterface digital_gain DatFile {otfs_4_maxfreq_otfs_tx_digital_gain.dat}
	dict set TopLevelPortInterface digital_gain IconText {digital_gain}
	dict set TopLevelPortInterface digital_gain Direction in
	dict set TopLevelPortInterface digital_gain Period 1
	dict set TopLevelPortInterface digital_gain Interface 0
	dict set TopLevelPortInterface digital_gain InterfaceName {}
	dict set TopLevelPortInterface digital_gain InterfaceString {DATA}
	dict set TopLevelPortInterface digital_gain ClockDomain {otfs_tx}
	dict set TopLevelPortInterface digital_gain Locs {}
	dict set TopLevelPortInterface digital_gain IOStandard {}
	dict set TopLevelPortInterface data_tvalid Name {data_tvalid}
	dict set TopLevelPortInterface data_tvalid Type Bool
	dict set TopLevelPortInterface data_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface data_tvalid BinaryPoint 0
	dict set TopLevelPortInterface data_tvalid Width 1
	dict set TopLevelPortInterface data_tvalid DatFile {otfs_4_maxfreq_otfs_tx_data_tvalid.dat}
	dict set TopLevelPortInterface data_tvalid IconText {data_tvalid}
	dict set TopLevelPortInterface data_tvalid Direction in
	dict set TopLevelPortInterface data_tvalid Period 1
	dict set TopLevelPortInterface data_tvalid Interface 0
	dict set TopLevelPortInterface data_tvalid InterfaceName {}
	dict set TopLevelPortInterface data_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface data_tvalid ClockDomain {otfs_tx}
	dict set TopLevelPortInterface data_tvalid Locs {}
	dict set TopLevelPortInterface data_tvalid IOStandard {}
	dict set TopLevelPortInterface m_tdata Name {m_tdata}
	dict set TopLevelPortInterface m_tdata Type UFix_256_0
	dict set TopLevelPortInterface m_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tdata BinaryPoint 0
	dict set TopLevelPortInterface m_tdata Width 256
	dict set TopLevelPortInterface m_tdata DatFile {otfs_4_maxfreq_otfs_tx_m_tdata.dat}
	dict set TopLevelPortInterface m_tdata IconText {m_tdata}
	dict set TopLevelPortInterface m_tdata Direction out
	dict set TopLevelPortInterface m_tdata Period 1
	dict set TopLevelPortInterface m_tdata Interface 0
	dict set TopLevelPortInterface m_tdata InterfaceName {}
	dict set TopLevelPortInterface m_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface m_tdata ClockDomain {otfs_tx}
	dict set TopLevelPortInterface m_tdata Locs {}
	dict set TopLevelPortInterface m_tdata IOStandard {}
	dict set TopLevelPortInterface m_tvalid Name {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Type Bool
	dict set TopLevelPortInterface m_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tvalid BinaryPoint 0
	dict set TopLevelPortInterface m_tvalid Width 1
	dict set TopLevelPortInterface m_tvalid DatFile {otfs_4_maxfreq_otfs_tx_m_tvalid.dat}
	dict set TopLevelPortInterface m_tvalid IconText {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Direction out
	dict set TopLevelPortInterface m_tvalid Period 1
	dict set TopLevelPortInterface m_tvalid Interface 0
	dict set TopLevelPortInterface m_tvalid InterfaceName {}
	dict set TopLevelPortInterface m_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface m_tvalid ClockDomain {otfs_tx}
	dict set TopLevelPortInterface m_tvalid Locs {}
	dict set TopLevelPortInterface m_tvalid IOStandard {}
	dict set TopLevelPortInterface s_tready Name {s_tready}
	dict set TopLevelPortInterface s_tready Type Bool
	dict set TopLevelPortInterface s_tready ArithmeticType xlUnsigned
	dict set TopLevelPortInterface s_tready BinaryPoint 0
	dict set TopLevelPortInterface s_tready Width 1
	dict set TopLevelPortInterface s_tready DatFile {otfs_4_maxfreq_otfs_tx_s_tready.dat}
	dict set TopLevelPortInterface s_tready IconText {s_tready}
	dict set TopLevelPortInterface s_tready Direction out
	dict set TopLevelPortInterface s_tready Period 1
	dict set TopLevelPortInterface s_tready Interface 0
	dict set TopLevelPortInterface s_tready InterfaceName {}
	dict set TopLevelPortInterface s_tready InterfaceString {DATA}
	dict set TopLevelPortInterface s_tready ClockDomain {otfs_tx}
	dict set TopLevelPortInterface s_tready Locs {}
	dict set TopLevelPortInterface s_tready IOStandard {}
	dict set TopLevelPortInterface dac_im_out0 Name {dac_im_out0}
	dict set TopLevelPortInterface dac_im_out0 Type Fix_16_15
	dict set TopLevelPortInterface dac_im_out0 ArithmeticType xlSigned
	dict set TopLevelPortInterface dac_im_out0 BinaryPoint 15
	dict set TopLevelPortInterface dac_im_out0 Width 16
	dict set TopLevelPortInterface dac_im_out0 DatFile {otfs_4_maxfreq_otfs_tx_dac_out_dac_im_out0.dat}
	dict set TopLevelPortInterface dac_im_out0 IconText {dac_im_out0}
	dict set TopLevelPortInterface dac_im_out0 Direction out
	dict set TopLevelPortInterface dac_im_out0 Period 1
	dict set TopLevelPortInterface dac_im_out0 Interface 0
	dict set TopLevelPortInterface dac_im_out0 InterfaceName {}
	dict set TopLevelPortInterface dac_im_out0 InterfaceString {DATA}
	dict set TopLevelPortInterface dac_im_out0 ClockDomain {otfs_tx}
	dict set TopLevelPortInterface dac_im_out0 Locs {}
	dict set TopLevelPortInterface dac_im_out0 IOStandard {}
	dict set TopLevelPortInterface dac_re_out0 Name {dac_re_out0}
	dict set TopLevelPortInterface dac_re_out0 Type Fix_16_15
	dict set TopLevelPortInterface dac_re_out0 ArithmeticType xlSigned
	dict set TopLevelPortInterface dac_re_out0 BinaryPoint 15
	dict set TopLevelPortInterface dac_re_out0 Width 16
	dict set TopLevelPortInterface dac_re_out0 DatFile {otfs_4_maxfreq_otfs_tx_dac_out_dac_re_out0.dat}
	dict set TopLevelPortInterface dac_re_out0 IconText {dac_re_out0}
	dict set TopLevelPortInterface dac_re_out0 Direction out
	dict set TopLevelPortInterface dac_re_out0 Period 1
	dict set TopLevelPortInterface dac_re_out0 Interface 0
	dict set TopLevelPortInterface dac_re_out0 InterfaceName {}
	dict set TopLevelPortInterface dac_re_out0 InterfaceString {DATA}
	dict set TopLevelPortInterface dac_re_out0 ClockDomain {otfs_tx}
	dict set TopLevelPortInterface dac_re_out0 Locs {}
	dict set TopLevelPortInterface dac_re_out0 IOStandard {}
	dict set TopLevelPortInterface dac_re_out7 Name {dac_re_out7}
	dict set TopLevelPortInterface dac_re_out7 Type Fix_16_15
	dict set TopLevelPortInterface dac_re_out7 ArithmeticType xlSigned
	dict set TopLevelPortInterface dac_re_out7 BinaryPoint 15
	dict set TopLevelPortInterface dac_re_out7 Width 16
	dict set TopLevelPortInterface dac_re_out7 DatFile {otfs_4_maxfreq_otfs_tx_dac_out_dac_re_out7.dat}
	dict set TopLevelPortInterface dac_re_out7 IconText {dac_re_out7}
	dict set TopLevelPortInterface dac_re_out7 Direction out
	dict set TopLevelPortInterface dac_re_out7 Period 1
	dict set TopLevelPortInterface dac_re_out7 Interface 0
	dict set TopLevelPortInterface dac_re_out7 InterfaceName {}
	dict set TopLevelPortInterface dac_re_out7 InterfaceString {DATA}
	dict set TopLevelPortInterface dac_re_out7 ClockDomain {otfs_tx}
	dict set TopLevelPortInterface dac_re_out7 Locs {}
	dict set TopLevelPortInterface dac_re_out7 IOStandard {}
	dict set TopLevelPortInterface clk Name {clk}
	dict set TopLevelPortInterface clk Type -
	dict set TopLevelPortInterface clk ArithmeticType xlUnsigned
	dict set TopLevelPortInterface clk BinaryPoint 0
	dict set TopLevelPortInterface clk Width 1
	dict set TopLevelPortInterface clk DatFile {}
	dict set TopLevelPortInterface clk Direction in
	dict set TopLevelPortInterface clk Period 1
	dict set TopLevelPortInterface clk Interface 6
	dict set TopLevelPortInterface clk InterfaceName {}
	dict set TopLevelPortInterface clk InterfaceString {CLOCK}
	dict set TopLevelPortInterface clk ClockDomain {otfs_tx}
	dict set TopLevelPortInterface clk Locs {}
	dict set TopLevelPortInterface clk IOStandard {}
	dict set TopLevelPortInterface clk AssociatedInterfaces {}
	dict set TopLevelPortInterface clk AssociatedResets {}
	set MemoryMappedPort {}
}

source SgPaProject.tcl
::xilinx::dsp::planaheadworker::dsp_create_project