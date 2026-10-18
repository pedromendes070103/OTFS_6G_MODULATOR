--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct 16 17:00:44 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target QAM_Mapper_bd_wrapper.bd
--Design      : QAM_Mapper_bd_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity QAM_Mapper_bd_wrapper is
  port (
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 95 downto 0 );
    s_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 )
  );
end QAM_Mapper_bd_wrapper;

architecture STRUCTURE of QAM_Mapper_bd_wrapper is
  component QAM_Mapper_bd is
  port (
    clk : in STD_LOGIC;
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 95 downto 0 );
    s_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component QAM_Mapper_bd;
begin
QAM_Mapper_bd_i: component QAM_Mapper_bd
     port map (
      clk => clk,
      m_tdata(255 downto 0) => m_tdata(255 downto 0),
      m_tvalid(0) => m_tvalid(0),
      s_tdata(95 downto 0) => s_tdata(95 downto 0),
      s_tvalid(0) => s_tvalid(0)
    );
end STRUCTURE;
