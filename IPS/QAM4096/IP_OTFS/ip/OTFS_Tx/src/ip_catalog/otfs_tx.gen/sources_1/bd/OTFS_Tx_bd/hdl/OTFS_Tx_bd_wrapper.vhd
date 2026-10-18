--Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
--Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2025.1 (win64) Build 6140274 Thu May 22 00:12:29 MDT 2025
--Date        : Fri Oct 16 17:01:28 2026
--Host        : pedromendes running 64-bit major release  (build 9200)
--Command     : generate_target OTFS_Tx_bd_wrapper.bd
--Design      : OTFS_Tx_bd_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity OTFS_Tx_bd_wrapper is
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
end OTFS_Tx_bd_wrapper;

architecture STRUCTURE of OTFS_Tx_bd_wrapper is
  component OTFS_Tx_bd is
  port (
    clk : in STD_LOGIC;
    dac_im_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out0 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    dac_re_out7 : out STD_LOGIC_VECTOR ( 15 downto 0 );
    data_tvalid : in STD_LOGIC_VECTOR ( 0 to 0 );
    digital_gain : in STD_LOGIC_VECTOR ( 15 downto 0 );
    reset : in STD_LOGIC_VECTOR ( 0 to 0 );
    m_tdata : out STD_LOGIC_VECTOR ( 255 downto 0 );
    m_tvalid : out STD_LOGIC_VECTOR ( 0 to 0 );
    m_tready : in STD_LOGIC_VECTOR ( 0 to 0 );
    s_tdata : in STD_LOGIC_VECTOR ( 255 downto 0 );
    s_tready : out STD_LOGIC_VECTOR ( 0 to 0 )
  );
  end component OTFS_Tx_bd;
begin
OTFS_Tx_bd_i: component OTFS_Tx_bd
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
