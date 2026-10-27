--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct 23 12:13:06 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target Interp2x_bd.bd
--Design      : Interp2x_bd
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity Interp2x_bd is
  port (
    clk : in STD_LOGIC;
    gw_aresetn : in STD_LOGIC_VECTOR ( 0 to 0 );
    gw_data : in STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of Interp2x_bd : entity is "Interp2x_bd,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=Interp2x_bd,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=1,numReposBlks=1,numNonXlnxBlks=1,numHierBlks=0,maxHierDepth=0,numSysgenBlks=1,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=SYSGEN,synth_mode=Hierarchical}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of Interp2x_bd : entity is "Interp2x_bd.hwdef";
end Interp2x_bd;

architecture STRUCTURE of Interp2x_bd is
  component Interp2x_bd_Interp2x_1_0 is
  port (
    gw_data : in STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_aresetn : in STD_LOGIC_VECTOR ( 0 to 0 );
    clk : in STD_LOGIC;
    gw_m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component Interp2x_bd_Interp2x_1_0;
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_INFO of clk : signal is "xilinx.com:signal:clock:1.0 CLK.CLK CLK";
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_PARAMETER of clk : signal is "XIL_INTERFACENAME CLK.CLK, ASSOCIATED_BUSIF gw_m, CLK_DOMAIN Interp2x_bd_clk, FREQ_HZ 100000000, FREQ_TOLERANCE_HZ 0, INSERT_VIP 0, PHASE 0.0";
  attribute X_INTERFACE_INFO of gw_aresetn : signal is "xilinx.com:signal:reset:1.0 RST.GW_ARESETN RST";
  attribute X_INTERFACE_PARAMETER of gw_aresetn : signal is "XIL_INTERFACENAME RST.GW_ARESETN, INSERT_VIP 0, POLARITY ACTIVE_LOW";
  attribute X_INTERFACE_INFO of gw_data : signal is "xilinx.com:signal:data:1.0 DATA.GW_DATA DATA";
  attribute X_INTERFACE_PARAMETER of gw_data : signal is "XIL_INTERFACENAME DATA.GW_DATA, LAYERED_METADATA undef";
  attribute X_INTERFACE_INFO of gw_m_tdata : signal is "xilinx.com:interface:axis:1.0 gw_m TDATA";
  attribute X_INTERFACE_MODE : string;
  attribute X_INTERFACE_MODE of gw_m_tdata : signal is "Master";
  attribute X_INTERFACE_PARAMETER of gw_m_tdata : signal is "XIL_INTERFACENAME gw_m, CLK_DOMAIN Interp2x_bd_clk, FREQ_HZ 100000000, HAS_TKEEP 0, HAS_TLAST 0, HAS_TREADY 0, HAS_TSTRB 0, INSERT_VIP 0, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {TDATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value {}} bitwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 256} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} real {fixed {fractwidth {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} signed {attribs {resolve_type immediate dependency {} format bool minimum {} maximum {}} value false}}}}}}, PHASE 0.0, TDATA_NUM_BYTES 32, TDEST_WIDTH 0, TID_WIDTH 0, TUSER_WIDTH 0";
  attribute X_INTERFACE_INFO of gw_m_tvalid : signal is "xilinx.com:interface:axis:1.0 gw_m TVALID";
begin
Interp2x_1: component Interp2x_bd_Interp2x_1_0
     port map (
      clk => clk,
      gw_aresetn(0) => gw_aresetn(0),
      gw_data(255 downto 0) => gw_data(255 downto 0),
      gw_m_tdata(255 downto 0) => gw_m_tdata(255 downto 0),
      gw_m_tvalid(0) => gw_m_tvalid(0)
    );
end STRUCTURE;
