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
	set IP_Name {QAM_Mapper}
	set IP_Revision {422494607}
	set IP_Socket_IP {0}
	set IP_Socket_IP_Proj_Path {}
	set IP_Vendor_Text {User Company}
	set IP_Version_Text {1.0}
	set ImplStrategyName {Vivado Implementation Defaults}
	set PostProjectCreationProc {dsp_package_for_vivado_ip_integrator}
	set Project {qam_mapper}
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
		{{qam_mapper_dist_mem_gen_i0_vivado.coe}}
		{{qam_mapper_entity_declarations.vhd} -lib {xil_defaultlib}}
		{{qam_mapper.vhd} -lib {xil_defaultlib}}
		{{qam_mapper_clock.xdc}}
		{{qam_mapper.xdc}}
	}
	set SimPeriod 3.90625e-09
	set SimTime 0.00058541
	set SimulationTime {585613.90625000 ns}
	set SynthStrategyName {Vivado Synthesis Defaults}
	set SynthesisTool {Vivado}
	set TargetDir {C:/OTFS_Repo/IPS/QAM4/B2048/IP_QAM/ip/QAM_Mapper/src}
	set TopLevelModule {qam_mapper}
	set TopLevelSimulinkHandle 1270
	set VHDLLib {xil_defaultlib}
	set TopLevelPortInterface {}
	dict set TopLevelPortInterface s_tvalid Name {s_tvalid}
	dict set TopLevelPortInterface s_tvalid Type Bool
	dict set TopLevelPortInterface s_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface s_tvalid BinaryPoint 0
	dict set TopLevelPortInterface s_tvalid Width 1
	dict set TopLevelPortInterface s_tvalid DatFile {otfs_4_maxfreq_qam_mapper_s_tvalid.dat}
	dict set TopLevelPortInterface s_tvalid IconText {s_tvalid}
	dict set TopLevelPortInterface s_tvalid Direction in
	dict set TopLevelPortInterface s_tvalid Period 1
	dict set TopLevelPortInterface s_tvalid Interface 0
	dict set TopLevelPortInterface s_tvalid InterfaceName {}
	dict set TopLevelPortInterface s_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface s_tvalid ClockDomain {qam_mapper}
	dict set TopLevelPortInterface s_tvalid Locs {}
	dict set TopLevelPortInterface s_tvalid IOStandard {}
	dict set TopLevelPortInterface s_tdata Name {s_tdata}
	dict set TopLevelPortInterface s_tdata Type UFix_16_0
	dict set TopLevelPortInterface s_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface s_tdata BinaryPoint 0
	dict set TopLevelPortInterface s_tdata Width 16
	dict set TopLevelPortInterface s_tdata DatFile {otfs_4_maxfreq_qam_mapper_s_tdata.dat}
	dict set TopLevelPortInterface s_tdata IconText {s_tdata}
	dict set TopLevelPortInterface s_tdata Direction in
	dict set TopLevelPortInterface s_tdata Period 1
	dict set TopLevelPortInterface s_tdata Interface 0
	dict set TopLevelPortInterface s_tdata InterfaceName {}
	dict set TopLevelPortInterface s_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface s_tdata ClockDomain {qam_mapper}
	dict set TopLevelPortInterface s_tdata Locs {}
	dict set TopLevelPortInterface s_tdata IOStandard {}
	dict set TopLevelPortInterface m_tdata Name {m_tdata}
	dict set TopLevelPortInterface m_tdata Type UFix_256_0
	dict set TopLevelPortInterface m_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tdata BinaryPoint 0
	dict set TopLevelPortInterface m_tdata Width 256
	dict set TopLevelPortInterface m_tdata DatFile {otfs_4_maxfreq_qam_mapper_m_tdata.dat}
	dict set TopLevelPortInterface m_tdata IconText {m_tdata}
	dict set TopLevelPortInterface m_tdata Direction out
	dict set TopLevelPortInterface m_tdata Period 1
	dict set TopLevelPortInterface m_tdata Interface 0
	dict set TopLevelPortInterface m_tdata InterfaceName {}
	dict set TopLevelPortInterface m_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface m_tdata ClockDomain {qam_mapper}
	dict set TopLevelPortInterface m_tdata Locs {}
	dict set TopLevelPortInterface m_tdata IOStandard {}
	dict set TopLevelPortInterface m_tvalid Name {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Type Bool
	dict set TopLevelPortInterface m_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tvalid BinaryPoint 0
	dict set TopLevelPortInterface m_tvalid Width 1
	dict set TopLevelPortInterface m_tvalid DatFile {otfs_4_maxfreq_qam_mapper_m_tvalid.dat}
	dict set TopLevelPortInterface m_tvalid IconText {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Direction out
	dict set TopLevelPortInterface m_tvalid Period 1
	dict set TopLevelPortInterface m_tvalid Interface 0
	dict set TopLevelPortInterface m_tvalid InterfaceName {}
	dict set TopLevelPortInterface m_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface m_tvalid ClockDomain {qam_mapper}
	dict set TopLevelPortInterface m_tvalid Locs {}
	dict set TopLevelPortInterface m_tvalid IOStandard {}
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
	dict set TopLevelPortInterface clk ClockDomain {qam_mapper}
	dict set TopLevelPortInterface clk Locs {}
	dict set TopLevelPortInterface clk IOStandard {}
	dict set TopLevelPortInterface clk AssociatedInterfaces {}
	dict set TopLevelPortInterface clk AssociatedResets {}
	set MemoryMappedPort {}
}

source SgPaProject.tcl
::xilinx::dsp::planaheadworker::dsp_create_project