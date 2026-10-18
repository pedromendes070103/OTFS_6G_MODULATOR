--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct 16 17:00:44 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target QAM_Mapper_bd.bd
--Design      : QAM_Mapper_bd
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity QAM_Mapper_bd is
  port (
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 95 downto 0 );
    s_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of QAM_Mapper_bd : entity is "QAM_Mapper_bd,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=QAM_Mapper_bd,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=1,numReposBlks=1,numNonXlnxBlks=1,numHierBlks=0,maxHierDepth=0,numSysgenBlks=1,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=SYSGEN,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of QAM_Mapper_bd : entity is "QAM_Mapper_bd.hwdef";
end QAM_Mapper_bd;

architecture STRUCTURE of QAM_Mapper_bd is
  component QAM_Mapper_bd_QAM_Mapper_1_0 is
  port (
    s_tdata : in STD_LOGIC_VECTOR ( 95 downto 0 );
    s_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component QAM_Mapper_bd_QAM_Mapper_1_0;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 CLK.CLK CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME CLK.CLK, ASSOCIATED_BUSIF m:s, CLK_DOMAIN QAM_Mapper_bd_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0";
  attribute X_INTERFACE_INFO of m_tdata : signal is "xilinx.com:interface:axis:1.0 m TDATA";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of m_tdata : signal is "Master";
  attribute X_INTERFACE_PARAMETER of m_tdata : signal is "XIL_INTERFACENAME m, CLK_DOMAIN QAM_Mapper_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 0, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 256} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 32, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of m_tvalid : signal is "xilinx.com:interface:axis:1.0 m TVALID";
  attribute X_INTERFACE_INFO of s_tdata : signal is "xilinx.com:interface:axis:1.0 s TDATA";
  attribute X_INTERFACE_MODE of s_tdata : signal is "Slave";
  attribute X_INTERFACE_PARAMETER of s_tdata : signal is "XIL_INTERFACENAME s, CLK_DOMAIN QAM_Mapper_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 1, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 96} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 12, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of s_tvalid : signal is "xilinx.com:interface:axis:1.0 s TVALID";
begin
QAM_Mapper_1: component QAM_Mapper_bd_QAM_Mapper_1_0
     port map (
      clk => clk,
      m_tdata(255 downto 0) => m_tdata(255 downto 0),
      m_tvalid(0) => m_tvalid(0),
      s_tdata(95 downto 0) => s_tdata(95 downto 0),
      s_tvalid(0) => s_tvalid(0)
    );
end STRUCTURE;
