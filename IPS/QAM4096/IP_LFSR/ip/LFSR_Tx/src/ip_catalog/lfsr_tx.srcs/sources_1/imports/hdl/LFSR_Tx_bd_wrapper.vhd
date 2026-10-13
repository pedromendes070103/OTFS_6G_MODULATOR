--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct  9 22:29:19 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target LFSR_Tx_bd_wrapper.bd
--Design      : LFSR_Tx_bd_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity LFSR_Tx_bd_wrapper is
  port (
    clk : in STD_LOGIC;
    load : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_ready : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_tdata : out STD_LOGIC_VECTOR ( 95 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    seed : in STD_LOGIC_VECTOR ( 95 downto 0 )
  );
end LFSR_Tx_bd_wrapper;

architecture STRUCTURE of LFSR_Tx_bd_wrapper is
  component LFSR_Tx_bd is
  port (
    clk : in STD_LOGIC;
    load : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_ready : in STD_LOGIC_VECTOR ( 0 to 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    seed : in STD_LOGIC_VECTOR ( 95 downto 0 );
    m_tdata : out STD_LOGIC_VECTOR ( 95 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component LFSR_Tx_bd;
begin
LFSR_Tx_bd_i: component LFSR_Tx_bd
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
