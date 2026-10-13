-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
entity qam_mapper_stub is
  port (
    s_tdata : in std_logic_vector( 96-1 downto 0 );
    s_tvalid : in std_logic_vector( 1-1 downto 0 );
    clk : in std_logic;
    m_tdata : out std_logic_vector( 256-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end qam_mapper_stub;
architecture structural of qam_mapper_stub is 
begin
  sysgen_dut : entity xil_defaultlib.QAM_Mapper_0 
  port map (
    s_tdata => s_tdata,
    s_tvalid => s_tvalid,
    clk => clk,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
end structural;
