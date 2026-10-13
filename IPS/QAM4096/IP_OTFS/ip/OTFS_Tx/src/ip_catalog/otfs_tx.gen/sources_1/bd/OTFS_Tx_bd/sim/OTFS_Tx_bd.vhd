--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct  9 22:32:35 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target OTFS_Tx_bd.bd
--Design      : OTFS_Tx_bd
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity OTFS_Tx_bd is
  port (
    clk : in STD_LOGIC;
    dac_im_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out7 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    data_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    digital_gain : in STD_LOGIC_VECTOR ( 15 downto 0 );
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tready : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 255 downto 0 );
    s_tready : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of OTFS_Tx_bd : entity is "OTFS_Tx_bd,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=OTFS_Tx_bd,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=1,numReposBlks=1,numNonXlnxBlks=1,numHierBlks=0,maxHierDepth=0,numSysgenBlks=1,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=SYSGEN,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of OTFS_Tx_bd : entity is "OTFS_Tx_bd.hwdef";
end OTFS_Tx_bd;

architecture STRUCTURE of OTFS_Tx_bd is
  component OTFS_Tx_bd_OTFS_Tx_1_0 is
  port (
    data_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    digital_gain : in STD_LOGIC_VECTOR ( 15 downto 0 );
    m_tready : in STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 255 downto 0 );
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    s_tready : out STD_LOGIC_VECTOR ( 0 to 0 );
    dac_im_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out7 : out STD_LOGIC_VECTOR ( 15 downto 0 )
  );
  end component OTFS_Tx_bd_OTFS_Tx_1_0;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 CLK.CLK CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME CLK.CLK, ASSOCIATED_BUSIF m:s, ASSOCIATED_RESET reset, CLK_DOMAIN OTFS_Tx_bd_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0";
  attribute X_INTERFACE_INFO of dac_im_out0 : signal is "xilinx.com:signal:data:1.0 DATA.DAC_IM_OUT0 DATA";
  attribute X_INTERFACE_PARAMETER of dac_im_out0 : signal is "XIL_INTERFACENAME DATA.DAC_IM_OUT0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 16} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 15} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value true}}}}}}";
  attribute X_INTERFACE_INFO of dac_re_out0 : signal is "xilinx.com:signal:data:1.0 DATA.DAC_RE_OUT0 DATA";
  attribute X_INTERFACE_PARAMETER of dac_re_out0 : signal is "XIL_INTERFACENAME DATA.DAC_RE_OUT0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 16} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 15} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value true}}}}}}";
  attribute X_INTERFACE_INFO of dac_re_out7 : signal is "xilinx.com:signal:data:1.0 DATA.DAC_RE_OUT7 DATA";
  attribute X_INTERFACE_PARAMETER of dac_re_out7 : signal is "XIL_INTERFACENAME DATA.DAC_RE_OUT7, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 16} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 15} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value true}}}}}}";
  attribute X_INTERFACE_INFO of data_tvalid : signal is "xilinx.com:signal:data:1.0 DATA.DATA_TVALID DATA";
  attribute X_INTERFACE_PARAMETER of data_tvalid : signal is "XIL_INTERFACENAME DATA.DATA_TVALID, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of digital_gain : signal is "xilinx.com:signal:data:1.0 DATA.DIGITAL_GAIN DATA";
  attribute X_INTERFACE_PARAMETER of digital_gain : signal is "XIL_INTERFACENAME DATA.DIGITAL_GAIN, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of m_tdata : signal is "xilinx.com:interface:axis:1.0 m TDATA";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of m_tdata : signal is "Master";
  attribute X_INTERFACE_PARAMETER of m_tdata : signal is "XIL_INTERFACENAME m, CLK_DOMAIN OTFS_Tx_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 1, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 256} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 32, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of m_tready : signal is "xilinx.com:interface:axis:1.0 m TREADY";
  attribute X_INTERFACE_INFO of m_tvalid : signal is "xilinx.com:interface:axis:1.0 m TVALID";
  attribute X_INTERFACE_INFO of reset : signal is "xilinx.com:signal:reset:1.0 RST.RESET RST";
  attribute X_INTERFACE_PARAMETER of reset : signal is "XIL_INTERFACENAME RST.RESET, INSERT_VIP 0, POLARITY ACTIVE_LOW";
  attribute X_INTERFACE_INFO of s_tdata : signal is "xilinx.com:interface:axis:1.0 s TDATA";
  attribute X_INTERFACE_MODE of s_tdata : signal is "Slave";
  attribute X_INTERFACE_PARAMETER of s_tdata : signal is "XIL_INTERFACENAME s, CLK_DOMAIN OTFS_Tx_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 1, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 256} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 32, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of s_tready : signal is "xilinx.com:interface:axis:1.0 s TREADY";
begin
OTFS_Tx_1: component OTFS_Tx_bd_OTFS_Tx_1_0
     port map (
      clk => clk,
      dac_im_out0(15 downto 0) => dac_im_out0(15 downto 0),
      dac_re_out0(15 downto 0) => dac_re_out0(15 downto 0),
      dac_re_out7(15 downto 0) => dac_re_out7(15 downto 0),
      data_tvalid(0) => data_tvalid(0),
      digital_gain(15 downto 0) => digital_gain(15 downto 0),
      m_tdata(255 downto 0) => m_tdata(255 downto 0),
      m_tready(0) => m_tready(0),
      m_tvalid(0) => m_tvalid(0),
      reset(0) => reset(0),
      s_tdata(255 downto 0) => s_tdata(255 downto 0),
      s_tready(0) => s_tready(0)
    );
end STRUCTURE;
