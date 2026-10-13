-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
entity lfsr_tx_stub is
  port (
    load : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    seed : in std_logic_vector( 16-1 downto 0 );
    clk : in std_logic;
    m_tdata : out std_logic_vector( 16-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end lfsr_tx_stub;
architecture structural of lfsr_tx_stub is 
begin
  sysgen_dut : entity xil_defaultlib.LFSR_Tx_0 
  port map (
    load => load,
    m_ready => m_ready,
    reset => reset,
    seed => seed,
    clk => clk,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
end structural;
