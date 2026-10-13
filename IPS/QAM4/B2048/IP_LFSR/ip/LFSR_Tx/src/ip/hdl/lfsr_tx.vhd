-- Generated from Simulink block OTFS_4_maxfreq/LFSR_Tx_struct
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity lfsr_tx_struct is
  port (
    load : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    seed : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_tdata : out std_logic_vector( 16-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end lfsr_tx_struct;
architecture structural of lfsr_tx_struct is 
  signal counter_end_op_net : std_logic_vector( 1-1 downto 0 );
  signal fifo_empty_net : std_logic;
  signal not_reset_del_y_net : std_logic_vector( 1-1 downto 0 );
  signal or_reset_y_net : std_logic_vector( 1-1 downto 0 );
  signal fifo_full_net : std_logic;
  signal register_q_net : std_logic_vector( 1-1 downto 0 );
  signal fifo_af_net : std_logic;
  signal lfsr_dout_net : std_logic_vector( 16-1 downto 0 );
  signal end_seq_op_net : std_logic_vector( 16-1 downto 0 );
  signal not_af_y_net : std_logic_vector( 1-1 downto 0 );
  signal reset_delayed_y_net : std_logic_vector( 1-1 downto 0 );
  signal fifo_dout_net : std_logic_vector( 16-1 downto 0 );
  signal clk_net : std_logic;
  signal delay2_q_net : std_logic_vector( 1-1 downto 0 );
  signal counter_op_net : std_logic_vector( 16-1 downto 0 );
  signal seed_net : std_logic_vector( 16-1 downto 0 );
  signal ce_net : std_logic;
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal delay1_q_net : std_logic_vector( 1-1 downto 0 );
  signal m_ready_net : std_logic_vector( 1-1 downto 0 );
  signal and_read_y_net : std_logic_vector( 1-1 downto 0 );
  signal not_af_not_rst_y_net : std_logic_vector( 1-1 downto 0 );
  signal load_net : std_logic_vector( 1-1 downto 0 );
  signal not_empty_y_net : std_logic_vector( 1-1 downto 0 );
  signal resetn_y_net : std_logic_vector( 1-1 downto 0 );
begin
  load_net <= load;
  m_ready_net <= m_ready;
  m_tdata <= fifo_dout_net;
  m_tvalid <= not_empty_y_net;
  reset_net <= reset;
  seed_net <= seed;
  clk_net <= clk_1;
  ce_net <= ce_1;
  and_read : entity xil_defaultlib.sysgen_logical_202e94f680 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => resetn_y_net,
    d1 => m_ready_net,
    d2 => not_empty_y_net,
    y => and_read_y_net
  );
  counter : entity xil_defaultlib.lfsr_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 63487,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "lfsr_tx_c_counter_binary_v12_0_i0",
    count_limited => 1,
    op_arith => xlUnsigned,
    op_width => 16
  )
  port map (
    clr => '0',
    rst => reset_net,
    en => not_af_not_rst_y_net,
    clk => clk_net,
    ce => ce_net,
    op => counter_op_net
  );
  delay1 : entity xil_defaultlib.lfsr_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => reset_net,
    clk => clk_net,
    ce => ce_net,
    q => delay1_q_net
  );
  delay2 : entity xil_defaultlib.lfsr_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => delay1_q_net,
    clk => clk_net,
    ce => ce_net,
    q => delay2_q_net
  );
  fifo : entity xil_defaultlib.lfsr_tx_xlfifogen_u 
  generic map (
    core_name0 => "lfsr_tx_fifo_generator_i0",
    data_count_width => 5,
    data_width => 16,
    extra_registers => 1,
    has_ae => 0,
    has_af => 1,
    has_rst => true,
    ignore_din_for_gcd => false,
    percent_full_width => 1
  )
  port map (
    en => '1',
    din => lfsr_dout_net,
    we => not_af_not_rst_y_net(0),
    re => and_read_y_net(0),
    rst => reset_net(0),
    clk => clk_net,
    ce => ce_net,
    we_ce => ce_net,
    re_ce => ce_net,
    dout => fifo_dout_net,
    empty => fifo_empty_net,
    full => fifo_full_net,
    af => fifo_af_net
  );
  lfsr : entity xil_defaultlib.sysgen_lfsr_560ee4bd9b 
  port map (
    clr => '0',
    din => seed_net,
    load => load_net,
    rst => or_reset_y_net,
    en => not_af_not_rst_y_net,
    clk => clk_net,
    ce => ce_net,
    dout => lfsr_dout_net
  );
  or_reset : entity xil_defaultlib.sysgen_logical_2b1fb3cdc7 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => counter_end_op_net,
    y => or_reset_y_net
  );
  register_x0 : entity xil_defaultlib.lfsr_tx_xlregister 
  generic map (
    d_width => 1,
    init_value => b"0"
  )
  port map (
    en => "1",
    rst => "0",
    d(0) => fifo_af_net,
    clk => clk_net,
    ce => ce_net,
    q => register_q_net
  );
  counter_end : entity xil_defaultlib.sysgen_relational_5c8825f979 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => counter_op_net,
    b => end_seq_op_net,
    op => counter_end_op_net
  );
  end_seq : entity xil_defaultlib.sysgen_constant_293027eeeb 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => end_seq_op_net
  );
  not_af : entity xil_defaultlib.sysgen_logical_30b2418485 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => register_q_net,
    d1 => register_q_net,
    y => not_af_y_net
  );
  not_af_not_rst : entity xil_defaultlib.sysgen_logical_737349e513 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => not_af_y_net,
    d1 => not_reset_del_y_net,
    y => not_af_not_rst_y_net
  );
  not_empty : entity xil_defaultlib.sysgen_logical_30b2418485 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => fifo_empty_net,
    d1(0) => fifo_empty_net,
    y => not_empty_y_net
  );
  not_reset_del : entity xil_defaultlib.sysgen_logical_30b2418485 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_delayed_y_net,
    d1 => reset_delayed_y_net,
    y => not_reset_del_y_net
  );
  reset_delayed : entity xil_defaultlib.sysgen_logical_bc6cb488e0 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => delay1_q_net,
    d1 => delay2_q_net,
    d2 => reset_net,
    y => reset_delayed_y_net
  );
  resetn : entity xil_defaultlib.sysgen_logical_30b2418485 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => reset_net,
    y => resetn_y_net
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity lfsr_tx_default_clock_driver is
  port (
    lfsr_tx_sysclk : in std_logic;
    lfsr_tx_sysce : in std_logic;
    lfsr_tx_sysclr : in std_logic;
    lfsr_tx_clk1 : out std_logic;
    lfsr_tx_ce1 : out std_logic
  );
end lfsr_tx_default_clock_driver;
architecture structural of lfsr_tx_default_clock_driver is 
begin
  clockdriver : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 1,
    log_2_period => 1
  )
  port map (
    sysclk => lfsr_tx_sysclk,
    sysce => lfsr_tx_sysce,
    sysclr => lfsr_tx_sysclr,
    clk => lfsr_tx_clk1,
    ce => lfsr_tx_ce1
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity lfsr_tx is
  port (
    load : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    seed : in std_logic_vector( 16-1 downto 0 );
    clk : in std_logic;
    m_tdata : out std_logic_vector( 16-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end lfsr_tx;
architecture structural of lfsr_tx is 
  attribute core_generation_info : string;
  attribute core_generation_info of structural : architecture is "lfsr_tx,sysgen_core_2025_1,{,compilation=IP Catalog,block_icon_display=Default,family=zynquplusRFSOC,part=xczu48dr,speed=-2-e,package=fsvg1517,synthesis_language=vhdl,hdl_library=xil_defaultlib,synthesis_strategy=Vivado Synthesis Defaults,implementation_strategy=Vivado Implementation Defaults,testbench=0,interface_doc=0,ce_clr=0,clock_period=3.90625,system_simulink_period=3.90625e-09,waveform_viewer=0,axilite_interface=0,ip_catalog_plugin=0,hwcosim_burst_mode=0,simulation_time=0.00058541,constant=1,counter=1,delay=2,fifo=1,lfsr=1,logical=8,register=1,relational=1,}";
  signal clk_1_net : std_logic;
  signal ce_1_net : std_logic;
begin
  lfsr_tx_default_clock_driver : entity xil_defaultlib.lfsr_tx_default_clock_driver 
  port map (
    lfsr_tx_sysclk => clk,
    lfsr_tx_sysce => '1',
    lfsr_tx_sysclr => '0',
    lfsr_tx_clk1 => clk_1_net,
    lfsr_tx_ce1 => ce_1_net
  );
  lfsr_tx_struct : entity xil_defaultlib.lfsr_tx_struct 
  port map (
    load => load,
    m_ready => m_ready,
    reset => reset,
    seed => seed,
    clk_1 => clk_1_net,
    ce_1 => ce_1_net,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
end structural;
