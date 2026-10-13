-- Generated from Simulink block OTFS_4096/QAM_Mapper_struct
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity qam_mapper_struct is
  port (
    s_tdata : in std_logic_vector( 96-1 downto 0 );
    s_tvalid : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_tdata : out std_logic_vector( 256-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end qam_mapper_struct;
architecture structural of qam_mapper_struct is 
  signal s_tvalid_net : std_logic_vector( 1-1 downto 0 );
  signal rom7_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom5_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom3_data_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal rom6_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom4_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom2_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom1_data_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal rom_data_net : std_logic_vector( 32-1 downto 0 );
  signal concat_y_net : std_logic_vector( 256-1 downto 0 );
  signal s_tdata_net : std_logic_vector( 96-1 downto 0 );
  signal slice_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice6_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice4_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice7_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice1_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice5_y_net : std_logic_vector( 12-1 downto 0 );
  signal slice3_y_net : std_logic_vector( 12-1 downto 0 );
begin
  m_tdata <= concat_y_net;
  m_tvalid <= s_tvalid_net;
  s_tdata_net <= s_tdata;
  s_tvalid_net <= s_tvalid;
  clk_net <= clk_1;
  ce_net <= ce_1;
  concat : entity xil_defaultlib.sysgen_concat_a4e2802bca 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => rom7_data_net,
    in1 => rom6_data_net,
    in2 => rom5_data_net,
    in3 => rom4_data_net,
    in4 => rom3_data_net,
    in5 => rom2_data_net,
    in6 => rom1_data_net,
    in7 => rom_data_net,
    y => concat_y_net
  );
  rom : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom_data_net
  );
  rom1 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice1_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom1_data_net
  );
  rom2 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice2_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom2_data_net
  );
  rom3 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice3_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom3_data_net
  );
  rom4 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice4_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom4_data_net
  );
  rom5 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice5_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom5_data_net
  );
  rom6 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice6_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom6_data_net
  );
  rom7 : entity xil_defaultlib.qam_mapper_xlsprom_dist 
  generic map (
    addr_width => 12,
    c_address_width => 12,
    c_width => 32,
    core_name0 => "qam_mapper_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => slice7_y_net,
    clk => clk_net,
    ce => ce_net,
    data => rom7_data_net
  );
  slice : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 11,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice_y_net
  );
  slice1 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 12,
    new_msb => 23,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice1_y_net
  );
  slice2 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 24,
    new_msb => 35,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice2_y_net
  );
  slice3 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 36,
    new_msb => 47,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice3_y_net
  );
  slice4 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 48,
    new_msb => 59,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice4_y_net
  );
  slice5 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 60,
    new_msb => 71,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice5_y_net
  );
  slice6 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 72,
    new_msb => 83,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice6_y_net
  );
  slice7 : entity xil_defaultlib.qam_mapper_xlslice 
  generic map (
    new_lsb => 84,
    new_msb => 95,
    x_width => 96,
    y_width => 12
  )
  port map (
    x => s_tdata_net,
    y => slice7_y_net
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity qam_mapper_default_clock_driver is
  port (
    qam_mapper_sysclk : in std_logic;
    qam_mapper_sysce : in std_logic;
    qam_mapper_sysclr : in std_logic;
    qam_mapper_clk1 : out std_logic;
    qam_mapper_ce1 : out std_logic
  );
end qam_mapper_default_clock_driver;
architecture structural of qam_mapper_default_clock_driver is 
begin
  clockdriver : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 1,
    log_2_period => 1
  )
  port map (
    sysclk => qam_mapper_sysclk,
    sysce => qam_mapper_sysce,
    sysclr => qam_mapper_sysclr,
    clk => qam_mapper_clk1,
    ce => qam_mapper_ce1
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity qam_mapper is
  port (
    s_tdata : in std_logic_vector( 96-1 downto 0 );
    s_tvalid : in std_logic_vector( 1-1 downto 0 );
    clk : in std_logic;
    m_tdata : out std_logic_vector( 256-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end qam_mapper;
architecture structural of qam_mapper is 
  attribute core_generation_info : string;
  attribute core_generation_info of structural : architecture is "qam_mapper,sysgen_core_2025_1,{,compilation=IP Catalog,block_icon_display=Default,family=zynquplusRFSOC,part=xczu48dr,speed=-2-e,package=fsvg1517,synthesis_language=vhdl,hdl_library=xil_defaultlib,synthesis_strategy=Vivado Synthesis Defaults,implementation_strategy=Vivado Implementation Defaults,testbench=0,interface_doc=0,ce_clr=0,clock_period=52.0833,system_simulink_period=5.20833e-08,waveform_viewer=1,axilite_interface=0,ip_catalog_plugin=0,hwcosim_burst_mode=0,simulation_time=0,concat=1,reinterpret=1,slice=9,sprom=8,}";
  signal clk_1_net : std_logic;
  signal ce_1_net : std_logic;
begin
  qam_mapper_default_clock_driver : entity xil_defaultlib.qam_mapper_default_clock_driver 
  port map (
    qam_mapper_sysclk => clk,
    qam_mapper_sysce => '1',
    qam_mapper_sysclr => '0',
    qam_mapper_clk1 => clk_1_net,
    qam_mapper_ce1 => ce_1_net
  );
  qam_mapper_struct : entity xil_defaultlib.qam_mapper_struct 
  port map (
    s_tdata => s_tdata,
    s_tvalid => s_tvalid,
    clk_1 => clk_1_net,
    ce_1 => ce_1_net,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
end structural;
