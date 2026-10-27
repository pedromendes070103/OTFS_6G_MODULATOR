--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct 23 12:13:06 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target Interp2x_bd_wrapper.bd
--Design      : Interp2x_bd_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity Interp2x_bd_wrapper is
  port (
    clk : in STD_LOGIC;
    gw_aresetn : in STD_LOGIC_VECTOR ( 0 to 0 );
    gw_data : in STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
end Interp2x_bd_wrapper;

architecture STRUCTURE of Interp2x_bd_wrapper is
  component Interp2x_bd is
  port (
    clk : in STD_LOGIC;
    gw_aresetn : in STD_LOGIC_VECTOR ( 0 to 0 );
    gw_data : in STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    gw_m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component Interp2x_bd;
begin
Interp2x_bd_i: component Interp2x_bd
     port map (
      clk => clk,
      gw_aresetn(0) => gw_aresetn(0),
      gw_data(255 downto 0) => gw_data(255 downto 0),
      gw_m_tdata(255 downto 0) => gw_m_tdata(255 downto 0),
      gw_m_tvalid(0) => gw_m_tvalid(0)
    );
end STRUCTURE;
