-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
entity interp2x_stub is
  port (
    gw_data : in std_logic_vector( 256-1 downto 0 );
    gw_aresetn : in std_logic_vector( 1-1 downto 0 );
    clk : in std_logic;
    gw_m_tdata : out std_logic_vector( 256-1 downto 0 );
    gw_m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end interp2x_stub;
architecture structural of interp2x_stub is 
begin
  sysgen_dut : entity xil_defaultlib.Interp2x_0 
  port map (
    gw_data => gw_data,
    gw_aresetn => gw_aresetn,
    clk => clk,
    gw_m_tdata => gw_m_tdata,
    gw_m_tvalid => gw_m_tvalid
  );
end structural;
