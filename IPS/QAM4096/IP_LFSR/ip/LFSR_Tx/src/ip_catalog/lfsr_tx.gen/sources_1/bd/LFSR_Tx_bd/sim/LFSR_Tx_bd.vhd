--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct  9 22:29:19 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target LFSR_Tx_bd.bd
--Design      : LFSR_Tx_bd
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity LFSR_Tx_bd is
  port (
    clk : in STD_LOGIC;
    load : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_ready : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_tdata : out STD_LOGIC_VECTOR ( 95 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    seed : in STD_LOGIC_VECTOR ( 95 downto 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of LFSR_Tx_bd : entity is "LFSR_Tx_bd,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=LFSR_Tx_bd,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=1,numReposBlks=1,numNonXlnxBlks=1,numHierBlks=0,maxHierDepth=0,numSysgenBlks=1,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=SYSGEN,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of LFSR_Tx_bd : entity is "LFSR_Tx_bd.hwdef";
end LFSR_Tx_bd;

architecture STRUCTURE of LFSR_Tx_bd is
  component LFSR_Tx_bd_LFSR_Tx_1_0 is
  port (
    load : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_ready : in STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    seed : in STD_LOGIC_VECTOR ( 95 downto 0 );
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 95 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component LFSR_Tx_bd_LFSR_Tx_1_0;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 CLK.CLK CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME CLK.CLK, ASSOCIATED_BUSIF m, ASSOCIATED_RESET reset, CLK_DOMAIN LFSR_Tx_bd_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0";
  attribute X_INTERFACE_INFO of load : signal is "xilinx.com:signal:data:1.0 DATA.LOAD DATA";
  attribute X_INTERFACE_PARAMETER of load : signal is "XIL_INTERFACENAME DATA.LOAD, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of m_ready : signal is "xilinx.com:signal:data:1.0 DATA.M_READY DATA";
  attribute X_INTERFACE_PARAMETER of m_ready : signal is "XIL_INTERFACENAME DATA.M_READY, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of m_tdata : signal is "xilinx.com:interface:axis:1.0 m TDATA";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of m_tdata : signal is "Master";
  attribute X_INTERFACE_PARAMETER of m_tdata : signal is "XIL_INTERFACENAME m, CLK_DOMAIN LFSR_Tx_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 0, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 96} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 12, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of m_tvalid : signal is "xilinx.com:interface:axis:1.0 m TVALID";
  attribute X_INTERFACE_INFO of reset : signal is "xilinx.com:signal:reset:1.0 RST.RESET RST";
  attribute X_INTERFACE_PARAMETER of reset : signal is "XIL_INTERFACENAME RST.RESET, INSERT_VIP 0, POLARITY ACTIVE_LOW";
  attribute X_INTERFACE_INFO of seed : signal is "xilinx.com:signal:data:1.0 DATA.SEED DATA";
  attribute X_INTERFACE_PARAMETER of seed : signal is "XIL_INTERFACENAME DATA.SEED, LAYERED_METADATA undef";
begin
LFSR_Tx_1: component LFSR_Tx_bd_LFSR_Tx_1_0
     port map (
      clk => clk,
      load(0) => load(0),
      m_ready(0) => m_ready(0),
      m_tdata(95 downto 0) => m_tdata(95 downto 0),
      m_tvalid(0) => m_tvalid(0),
      reset(0) => reset(0),
      seed(95 downto 0) => seed(95 downto 0)
    );
end STRUCTURE;
