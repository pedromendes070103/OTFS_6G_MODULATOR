-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
entity otfs_tx_stub is
  port (
    data_tvalid : in std_logic_vector( 1-1 downto 0 );
    digital_gain : in std_logic_vector( 16-1 downto 0 );
    m_tready : in std_logic_vector( 1-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    s_tdata : in std_logic_vector( 256-1 downto 0 );
    clk : in std_logic;
    m_tdata : out std_logic_vector( 256-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 );
    s_tready : out std_logic_vector( 1-1 downto 0 );
    dac_im_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out7 : out std_logic_vector( 16-1 downto 0 )
  );
end otfs_tx_stub;
architecture structural of otfs_tx_stub is 
begin
  sysgen_dut : entity xil_defaultlib.OTFS_Tx_0 
  port map (
    data_tvalid => data_tvalid,
    digital_gain => digital_gain,
    m_tready => m_tready,
    reset => reset,
    s_tdata => s_tdata,
    clk => clk,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid,
    s_tready => s_tready,
    dac_im_out0 => dac_im_out0,
    dac_re_out0 => dac_re_out0,
    dac_re_out7 => dac_re_out7
  );
end structural;
