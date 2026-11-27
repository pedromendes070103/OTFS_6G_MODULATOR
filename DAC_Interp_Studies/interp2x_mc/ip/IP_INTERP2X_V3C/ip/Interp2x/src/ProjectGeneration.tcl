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
	set FPGAClockPeriod 26.0417
	set GenerateTestBench 0
	set HDLLanguage {vhdl}
	set IPOOCCacheRootPath [file join $::env(LOCALAPPDATA) Xilinx/Sysgen/SysgenVivado/win64.o/ip]
	set IP_Auto_Infer {1}
	set IP_Categories_Text {Vitis Model Composer}
	set IP_Common_Repos {0}
	set IP_Description {2x interpolator 153.6 -> 307.2 MSps (251 coef.), 8 samples per word in at 19.2 MHz, out at 38.4 MHz; input word registered, mux select from the clock enable, FIR reset (v3c)}
	set IP_Dir {}
	set IP_Library_Text {VMC}
	set IP_LifeCycle_Menu {1}
	set IP_Logo {sysgen_icon_100.png}
	set IP_Name {Interp2x}
	set IP_Revision {423663158}
	set IP_Socket_IP {0}
	set IP_Socket_IP_Proj_Path {}
	set IP_Vendor_Text {User Company}
	set IP_Version_Text {1.0}
	set ImplStrategyName {Vivado Implementation Defaults}
	set PostProjectCreationProc {dsp_package_for_vivado_ip_integrator}
	set Project {interp2x}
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
		{{interp2x_entity_declarations.vhd} -lib {xil_defaultlib}}
		{{interp2x.vhd} -lib {xil_defaultlib}}
		{{interp2x_clock.xdc}}
		{{interp2x.xdc}}
	}
	set SimPeriod 2.60417e-08
	set SimTime 0
	set SimulationTime {226.04166667 ns}
	set SynthStrategyName {Vivado Synthesis Defaults}
	set SynthesisTool {Vivado}
	set TargetDir {C:/OTFS_Repo/DAC_Interp_Studies/interp2x_mc/ip/IP_INTERP2X_V3C/ip/Interp2x/src}
	set TopLevelModule {interp2x}
	set TopLevelSimulinkHandle 154
	set VHDLLib {xil_defaultlib}
	set TopLevelPortInterface {}
	dict set TopLevelPortInterface gw_aresetn Name {gw_aresetn}
	dict set TopLevelPortInterface gw_aresetn Type UFix_1_0
	dict set TopLevelPortInterface gw_aresetn ArithmeticType xlUnsigned
	dict set TopLevelPortInterface gw_aresetn BinaryPoint 0
	dict set TopLevelPortInterface gw_aresetn Width 1
	dict set TopLevelPortInterface gw_aresetn DatFile {interp2x_ip_v3c_interp2x_gw_aresetn.dat}
	dict set TopLevelPortInterface gw_aresetn IconText {gw_aresetn}
	dict set TopLevelPortInterface gw_aresetn Direction in
	dict set TopLevelPortInterface gw_aresetn Period 1
	dict set TopLevelPortInterface gw_aresetn Interface 0
	dict set TopLevelPortInterface gw_aresetn InterfaceName {}
	dict set TopLevelPortInterface gw_aresetn InterfaceString {DATA}
	dict set TopLevelPortInterface gw_aresetn ClockDomain {interp2x}
	dict set TopLevelPortInterface gw_aresetn Locs {}
	dict set TopLevelPortInterface gw_aresetn IOStandard {}
	dict set TopLevelPortInterface gw_data Name {gw_data}
	dict set TopLevelPortInterface gw_data Type UFix_256_0
	dict set TopLevelPortInterface gw_data ArithmeticType xlUnsigned
	dict set TopLevelPortInterface gw_data BinaryPoint 0
	dict set TopLevelPortInterface gw_data Width 256
	dict set TopLevelPortInterface gw_data DatFile {interp2x_ip_v3c_interp2x_gw_data.dat}
	dict set TopLevelPortInterface gw_data IconText {gw_data}
	dict set TopLevelPortInterface gw_data Direction in
	dict set TopLevelPortInterface gw_data Period 2
	dict set TopLevelPortInterface gw_data Interface 0
	dict set TopLevelPortInterface gw_data InterfaceName {}
	dict set TopLevelPortInterface gw_data InterfaceString {DATA}
	dict set TopLevelPortInterface gw_data ClockDomain {interp2x}
	dict set TopLevelPortInterface gw_data Locs {}
	dict set TopLevelPortInterface gw_data IOStandard {}
	dict set TopLevelPortInterface gw_m_tdata Name {gw_m_tdata}
	dict set TopLevelPortInterface gw_m_tdata Type UFix_256_0
	dict set TopLevelPortInterface gw_m_tdata ArithmeticType xlUnsigned
	dict set TopLevelPortInterface gw_m_tdata BinaryPoint 0
	dict set TopLevelPortInterface gw_m_tdata Width 256
	dict set TopLevelPortInterface gw_m_tdata DatFile {interp2x_ip_v3c_interp2x_gw_m_tdata.dat}
	dict set TopLevelPortInterface gw_m_tdata IconText {gw_m_tdata}
	dict set TopLevelPortInterface gw_m_tdata Direction out
	dict set TopLevelPortInterface gw_m_tdata Period 1
	dict set TopLevelPortInterface gw_m_tdata Interface 0
	dict set TopLevelPortInterface gw_m_tdata InterfaceName {}
	dict set TopLevelPortInterface gw_m_tdata InterfaceString {DATA}
	dict set TopLevelPortInterface gw_m_tdata ClockDomain {interp2x}
	dict set TopLevelPortInterface gw_m_tdata Locs {}
	dict set TopLevelPortInterface gw_m_tdata IOStandard {}
	dict set TopLevelPortInterface gw_m_tvalid Name {gw_m_tvalid}
	dict set TopLevelPortInterface gw_m_tvalid Type Bool
	dict set TopLevelPortInterface gw_m_tvalid ArithmeticType xlUnsigned
	dict set TopLevelPortInterface gw_m_tvalid BinaryPoint 0
	dict set TopLevelPortInterface gw_m_tvalid Width 1
	dict set TopLevelPortInterface gw_m_tvalid DatFile {interp2x_ip_v3c_interp2x_gw_m_tvalid.dat}
	dict set TopLevelPortInterface gw_m_tvalid IconText {gw_m_tvalid}
	dict set TopLevelPortInterface gw_m_tvalid Direction out
	dict set TopLevelPortInterface gw_m_tvalid Period 1
	dict set TopLevelPortInterface gw_m_tvalid Interface 0
	dict set TopLevelPortInterface gw_m_tvalid InterfaceName {}
	dict set TopLevelPortInterface gw_m_tvalid InterfaceString {DATA}
	dict set TopLevelPortInterface gw_m_tvalid ClockDomain {interp2x}
	dict set TopLevelPortInterface gw_m_tvalid Locs {}
	dict set TopLevelPortInterface gw_m_tvalid IOStandard {}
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
	dict set TopLevelPortInterface clk ClockDomain {interp2x}
	dict set TopLevelPortInterface clk Locs {}
	dict set TopLevelPortInterface clk IOStandard {}
	dict set TopLevelPortInterface clk AssociatedInterfaces {}
	dict set TopLevelPortInterface clk AssociatedResets {}
	set MemoryMappedPort {}
}

source SgPaProject.tcl
::xilinx::dsp::planaheadworker::dsp_create_project