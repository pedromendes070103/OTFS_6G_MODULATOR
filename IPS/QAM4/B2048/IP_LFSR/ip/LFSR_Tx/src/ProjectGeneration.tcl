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
	set IP_Name {LFSR_Tx}
	set IP_Revision {422494487}
	set IP_Socket_IP {0}
	set IP_Socket_IP_Proj_Path {}
	set IP_Vendor_Text {User Company}
	set IP_Version_Text {1.0}
	set ImplStrategyName {Vivado Implementation Defaults}
	set PostProjectCreationProc {dsp_package_for_vivado_ip_integrator}
	set Project {lfsr_tx}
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
		{{lfsr_tx_entity_declarations.vhd} -lib {xil_defaultlib}}
		{{lfsr_tx.vhd} -lib {xil_defaultlib}}
		{{lfsr_tx_clock.xdc}}
		{{lfsr_tx.xdc}}
	}
	set SimPeriod 3.90625e-09
	set SimTime 0.00058541
	set SimulationTime {585613.90625000 ns}
	set SynthStrategyName {Vivado Synthesis Defaults}
	set SynthesisTool {Vivado}
	set TargetDir {C:/OTFS_Repo/IPS/QAM4/B2048/IP_LFSR/ip/LFSR_Tx/src}
	set TopLevelModule {lfsr_tx}
	set TopLevelSimulinkHandle 339.01
	set VHDLLib {xil_defaultlib}
	set TopLevelPortInterface {}
	dict set TopLevelPortInterface seed Name {seed}
	dict set TopLevelPortInterface seed Type UFix_16_0
	dict set TopLevelPortInterface seed ArithmeticType xlUnsigned
	dict set TopLevelPortInterface seed BinaryPoint 0
	dict set TopLevelPortInterface seed Width 16
	dict set TopLevelPortInterface seed DatFile {otfs_4_maxfreq_lfsr_tx_seed.dat}
	dict set TopLevelPortInterface seed IconText {seed}
	dict set TopLevelPortInterface seed Direction in
	dict set TopLevelPortInterface seed Period 1
	dict set TopLevelPortInterface seed Interface 0
	dict set TopLevelPortInterface seed InterfaceName {}
	dict set TopLevelPortInterface seed InterfaceString {DATA}
	dict set TopLevelPortInterface seed ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface seed Locs {}
	dict set TopLevelPortInterface seed IOStandard {}
	dict set TopLevelPortInterface reset Name {reset}
	dict set TopLevelPortInterface reset Type Bool
	dict set TopLevelPortInterface reset ArithmeticType xlUnsigned
	dict set TopLevelPortInterface reset BinaryPoint 0
	dict set TopLevelPortInterface reset Width 1
	dict set TopLevelPortInterface reset DatFile {otfs_4_maxfreq_lfsr_tx_reset.dat}
	dict set TopLevelPortInterface reset IconText {reset}
	dict set TopLevelPortInterface reset Direction in
	dict set TopLevelPortInterface reset Period 1
	dict set TopLevelPortInterface reset Interface 0
	dict set TopLevelPortInterface reset InterfaceName {}
	dict set TopLevelPortInterface reset InterfaceString {DATA}
	dict set TopLevelPortInterface reset ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface reset Locs {}
	dict set TopLevelPortInterface reset IOStandard {}
	dict set TopLevelPortInterface m_ready Name {m_ready}
	dict set TopLevelPortInterface m_ready Type Bool
	dict set TopLevelPortInterface m_ready ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_ready BinaryPoint 0
	dict set TopLevelPortInterface m_ready Width 1
	dict set TopLevelPortInterface m_ready DatFile {otfs_4_maxfreq_lfsr_tx_m_ready.dat}
	dict set TopLevelPortInterface m_ready IconText {m_ready}
	dict set TopLevelPortInterface m_ready Direction in
	dict set TopLevelPortInterface m_ready Period 1
	dict set TopLevelPortInterface m_ready Interface 0
	dict set TopLevelPortInterface m_ready InterfaceName {}
	dict set TopLevelPortInterface m_ready InterfaceString {DATA}
	dict set TopLevelPortInterface m_ready ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface m_ready Locs {}
	dict set TopLevelPortInterface m_ready IOStandard {}
	dict set TopLevelPortInterface load Name {load}
	dict set TopLevelPortInterface load Type Bool
	dict set TopLevelPortInterface load ArithmeticType xlUnsigned
	dict set TopLevelPortInterface load BinaryPoint 0
	dict set TopLevelPortInterface load Width 1
	dict set TopLevelPortInterface load DatFile {otfs_4_maxfreq_lfsr_tx_load.dat}
	dict set TopLevelPortInterface load IconText {load}
	dict set TopLevelPortInterface load Direction in
	dict set TopLevelPortInterface load Period 1
	dict set TopLevelPortInterface load Interface 0
	dict set TopLevelPortInterface load InterfaceName {}
	dict set TopLevelPortInterface load InterfaceString {DATA}
	dict set TopLevelPortInterface load ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface load Locs {}
	dict set TopLevelPortInterface load IOStandard {}
	dict set TopLevelPortInterface m_tdata Name {m_tdata}
	dict set TopLevelPortInterface m_tdata Type UFix_16_0
	dict set TopLevelPortInterface m_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tdata BinaryPoint 0
	dict set TopLevelPortInterface m_tdata Width 16
	dict set TopLevelPortInterface m_tdata DatFile {otfs_4_maxfreq_lfsr_tx_m_tdata.dat}
	dict set TopLevelPortInterface m_tdata IconText {m_tdata}
	dict set TopLevelPortInterface m_tdata Direction out
	dict set TopLevelPortInterface m_tdata Period 1
	dict set TopLevelPortInterface m_tdata Interface 0
	dict set TopLevelPortInterface m_tdata InterfaceName {}
	dict set TopLevelPortInterface m_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface m_tdata ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface m_tdata Locs {}
	dict set TopLevelPortInterface m_tdata IOStandard {}
	dict set TopLevelPortInterface m_tvalid Name {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Type Bool
	dict set TopLevelPortInterface m_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface m_tvalid BinaryPoint 0
	dict set TopLevelPortInterface m_tvalid Width 1
	dict set TopLevelPortInterface m_tvalid DatFile {otfs_4_maxfreq_lfsr_tx_m_tvalid.dat}
	dict set TopLevelPortInterface m_tvalid IconText {m_tvalid}
	dict set TopLevelPortInterface m_tvalid Direction out
	dict set TopLevelPortInterface m_tvalid Period 1
	dict set TopLevelPortInterface m_tvalid Interface 0
	dict set TopLevelPortInterface m_tvalid InterfaceName {}
	dict set TopLevelPortInterface m_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface m_tvalid ClockDomain {lfsr_tx}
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
	dict set TopLevelPortInterface clk ClockDomain {lfsr_tx}
	dict set TopLevelPortInterface clk Locs {}
	dict set TopLevelPortInterface clk IOStandard {}
	dict set TopLevelPortInterface clk AssociatedInterfaces {}
	dict set TopLevelPortInterface clk AssociatedResets {}
	set MemoryMappedPort {}
}

source SgPaProject.tcl
::xilinx::dsp::planaheadworker::dsp_create_project