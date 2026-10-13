-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/BufCtrlDD
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_bufctrldd is
  port (
    reset : in std_logic_vector( 1-1 downto 0 );
    wr_frame_done : in std_logic_vector( 1-1 downto 0 );
    rd_frame_done : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    can_read : out std_logic_vector( 1-1 downto 0 );
    bank_to_write : out std_logic_vector( 1-1 downto 0 );
    bank_to_read : out std_logic_vector( 1-1 downto 0 );
    can_write : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_bufctrldd;
architecture structural of otfs_tx_bufctrldd is 
  signal rel_can_write_op_net : std_logic_vector( 1-1 downto 0 );
  signal wr_end_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal convert_dout_net : std_logic_vector( 2-1 downto 0 );
  signal convert1_dout_net : std_logic_vector( 2-1 downto 0 );
  signal slice3_y_net : std_logic_vector( 1-1 downto 0 );
  signal rel_can_read_op_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal ce_net : std_logic;
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal addsub_s_net : std_logic_vector( 2-1 downto 0 );
  signal constant_op_net : std_logic_vector( 16-1 downto 0 );
  signal frames_in_buffer_q_net : std_logic_vector( 2-1 downto 0 );
  signal addsub1_s_net : std_logic_vector( 2-1 downto 0 );
  signal constant1_op_net : std_logic_vector( 2-1 downto 0 );
  signal rd_buf_cntr_op_net : std_logic_vector( 1-1 downto 0 );
  signal wr_buf_cntr_op_net : std_logic_vector( 1-1 downto 0 );
begin
  can_read <= rel_can_read_op_net;
  bank_to_write <= slice3_y_net;
  bank_to_read <= slice2_y_net;
  can_write <= rel_can_write_op_net;
  reset_net <= reset;
  wr_end_y_net <= wr_frame_done;
  logical2_y_net <= rd_frame_done;
  clk_net <= clk_1;
  ce_net <= ce_1;
  addsub : entity xil_defaultlib.otfs_tx_xladdsub 
  generic map (
    a_arith => xlUnsigned,
    a_bin_pt => 0,
    a_width => 2,
    b_arith => xlUnsigned,
    b_bin_pt => 0,
    b_width => 2,
    c_has_c_out => 0,
    c_latency => 0,
    c_output_width => 3,
    core_name0 => "otfs_tx_c_addsub_v12_0_i0",
    extra_registers => 0,
    full_s_arith => 1,
    full_s_width => 3,
    latency => 0,
    overflow => 2,
    quantization => 1,
    s_arith => xlUnsigned,
    s_bin_pt => 0,
    s_width => 2
  )
  port map (
    clr => '0',
    en => "1",
    a => convert1_dout_net,
    b => frames_in_buffer_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addsub_s_net
  );
  addsub1 : entity xil_defaultlib.otfs_tx_xladdsub 
  generic map (
    a_arith => xlUnsigned,
    a_bin_pt => 0,
    a_width => 2,
    b_arith => xlUnsigned,
    b_bin_pt => 0,
    b_width => 2,
    c_has_c_out => 0,
    c_latency => 0,
    c_output_width => 3,
    core_name0 => "otfs_tx_c_addsub_v12_0_i1",
    extra_registers => 0,
    full_s_arith => 2,
    full_s_width => 3,
    latency => 0,
    overflow => 2,
    quantization => 1,
    s_arith => xlUnsigned,
    s_bin_pt => 0,
    s_width => 2
  )
  port map (
    clr => '0',
    en => "1",
    a => addsub_s_net,
    b => convert_dout_net,
    clk => clk_net,
    ce => ce_net,
    s => addsub1_s_net
  );
  constant_x0 : entity xil_defaultlib.sysgen_constant_d973b73c5e 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant_op_net
  );
  constant1 : entity xil_defaultlib.sysgen_constant_68a74e3847 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant1_op_net
  );
  convert : entity xil_defaultlib.otfs_tx_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 1,
    din_bin_pt => 0,
    din_width => 1,
    dout_arith => 1,
    dout_bin_pt => 0,
    dout_width => 2,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => logical2_y_net,
    clk => clk_net,
    ce => ce_net,
    dout => convert_dout_net
  );
  convert1 : entity xil_defaultlib.otfs_tx_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 1,
    din_bin_pt => 0,
    din_width => 1,
    dout_arith => 1,
    dout_bin_pt => 0,
    dout_width => 2,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => wr_end_y_net,
    clk => clk_net,
    ce => ce_net,
    dout => convert1_dout_net
  );
  slice2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 0,
    x_width => 1,
    y_width => 1
  )
  port map (
    x => rd_buf_cntr_op_net,
    y => slice2_y_net
  );
  slice3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 0,
    x_width => 1,
    y_width => 1
  )
  port map (
    x => wr_buf_cntr_op_net,
    y => slice3_y_net
  );
  frames_in_buffer : entity xil_defaultlib.otfs_tx_xlregister 
  generic map (
    d_width => 2,
    init_value => b"00"
  )
  port map (
    en => "1",
    d => addsub1_s_net,
    rst => reset_net,
    clk => clk_net,
    ce => ce_net,
    q => frames_in_buffer_q_net
  );
  rd_buf_cntr : entity xil_defaultlib.sysgen_counter_d9cc763c78 
  port map (
    clr => '0',
    rst => reset_net,
    en => logical2_y_net,
    clk => clk_net,
    ce => ce_net,
    op => rd_buf_cntr_op_net
  );
  rel_can_read : entity xil_defaultlib.sysgen_relational_3923499333 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => frames_in_buffer_q_net,
    b => constant_op_net,
    op => rel_can_read_op_net
  );
  rel_can_write : entity xil_defaultlib.sysgen_relational_8b3913cf24 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => frames_in_buffer_q_net,
    b => constant1_op_net,
    op => rel_can_write_op_net
  );
  wr_buf_cntr : entity xil_defaultlib.sysgen_counter_d9cc763c78 
  port map (
    clr => '0',
    rst => reset_net,
    en => wr_end_y_net,
    clk => clk_net,
    ce => ce_net,
    op => wr_buf_cntr_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/BufCtrlDT
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_bufctrldt is
  port (
    reset : in std_logic_vector( 1-1 downto 0 );
    wr_frame_done : in std_logic_vector( 1-1 downto 0 );
    rd_frame_done : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    can_read : out std_logic_vector( 1-1 downto 0 );
    bank_to_write : out std_logic_vector( 1-1 downto 0 );
    bank_to_read : out std_logic_vector( 1-1 downto 0 );
    can_write : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_bufctrldt;
architecture structural of otfs_tx_bufctrldt is 
  signal frames_in_buffer_q_net : std_logic_vector( 2-1 downto 0 );
  signal addsub_s_net : std_logic_vector( 3-1 downto 0 );
  signal convert1_dout_net : std_logic_vector( 2-1 downto 0 );
  signal addsub1_s_net : std_logic_vector( 2-1 downto 0 );
  signal convert_dout_net : std_logic_vector( 2-1 downto 0 );
  signal constant_op_net : std_logic_vector( 2-1 downto 0 );
  signal rd_bank_op_net : std_logic_vector( 2-1 downto 0 );
  signal wr_bank_sel_op_net : std_logic_vector( 2-1 downto 0 );
  signal constant1_op_net : std_logic_vector( 2-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal ce_net : std_logic;
  signal slice3_y_net : std_logic_vector( 1-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal relational1_op_net : std_logic_vector( 1-1 downto 0 );
  signal wr_end_rst_y_net : std_logic_vector( 1-1 downto 0 );
begin
  can_read <= relational_op_net;
  bank_to_write <= slice3_y_net;
  bank_to_read <= slice2_y_net;
  can_write <= relational1_op_net;
  reset_net <= reset;
  wr_end_rst_y_net <= wr_frame_done;
  logical6_y_net <= rd_frame_done;
  clk_net <= clk_1;
  ce_net <= ce_1;
  addsub : entity xil_defaultlib.otfs_tx_xladdsub 
  generic map (
    a_arith => xlUnsigned,
    a_bin_pt => 0,
    a_width => 2,
    b_arith => xlUnsigned,
    b_bin_pt => 0,
    b_width => 2,
    c_has_c_out => 0,
    c_latency => 0,
    c_output_width => 3,
    core_name0 => "otfs_tx_c_addsub_v12_0_i0",
    extra_registers => 0,
    full_s_arith => 1,
    full_s_width => 3,
    latency => 0,
    overflow => 2,
    quantization => 1,
    s_arith => xlSigned,
    s_bin_pt => 0,
    s_width => 3
  )
  port map (
    clr => '0',
    en => "1",
    a => convert1_dout_net,
    b => frames_in_buffer_q_net,
    clk => clk_net,
    ce => ce_net,
    s => addsub_s_net
  );
  addsub1 : entity xil_defaultlib.otfs_tx_xladdsub 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 0,
    a_width => 3,
    b_arith => xlUnsigned,
    b_bin_pt => 0,
    b_width => 2,
    c_has_c_out => 0,
    c_latency => 0,
    c_output_width => 4,
    core_name0 => "otfs_tx_c_addsub_v12_0_i2",
    extra_registers => 0,
    full_s_arith => 2,
    full_s_width => 4,
    latency => 0,
    overflow => 2,
    quantization => 1,
    s_arith => xlUnsigned,
    s_bin_pt => 0,
    s_width => 2
  )
  port map (
    clr => '0',
    en => "1",
    a => addsub_s_net,
    b => convert_dout_net,
    clk => clk_net,
    ce => ce_net,
    s => addsub1_s_net
  );
  constant_x0 : entity xil_defaultlib.sysgen_constant_6689d4a69b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant_op_net
  );
  constant1 : entity xil_defaultlib.sysgen_constant_68a74e3847 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant1_op_net
  );
  convert : entity xil_defaultlib.otfs_tx_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 1,
    din_bin_pt => 0,
    din_width => 1,
    dout_arith => 1,
    dout_bin_pt => 0,
    dout_width => 2,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => logical6_y_net,
    clk => clk_net,
    ce => ce_net,
    dout => convert_dout_net
  );
  convert1 : entity xil_defaultlib.otfs_tx_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 1,
    din_bin_pt => 0,
    din_width => 1,
    dout_arith => 1,
    dout_bin_pt => 0,
    dout_width => 2,
    latency => 0,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => wr_end_rst_y_net,
    clk => clk_net,
    ce => ce_net,
    dout => convert1_dout_net
  );
  relational : entity xil_defaultlib.sysgen_relational_24caacce51 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => frames_in_buffer_q_net,
    b => constant_op_net,
    op => relational_op_net
  );
  relational1 : entity xil_defaultlib.sysgen_relational_8b3913cf24 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => frames_in_buffer_q_net,
    b => constant1_op_net,
    op => relational1_op_net
  );
  slice2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 0,
    x_width => 2,
    y_width => 1
  )
  port map (
    x => rd_bank_op_net,
    y => slice2_y_net
  );
  slice3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 0,
    x_width => 2,
    y_width => 1
  )
  port map (
    x => wr_bank_sel_op_net,
    y => slice3_y_net
  );
  frames_in_buffer : entity xil_defaultlib.otfs_tx_xlregister 
  generic map (
    d_width => 2,
    init_value => b"00"
  )
  port map (
    en => "1",
    d => addsub1_s_net,
    rst => reset_net,
    clk => clk_net,
    ce => ce_net,
    q => frames_in_buffer_q_net
  );
  rd_bank : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 1,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i0",
    count_limited => 1,
    op_arith => xlUnsigned,
    op_width => 2
  )
  port map (
    clr => '0',
    rst => reset_net,
    en => logical6_y_net,
    clk => clk_net,
    ce => ce_net,
    op => rd_bank_op_net
  );
  wr_bank_sel : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 1,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i0",
    count_limited => 1,
    op_arith => xlUnsigned,
    op_width => 2
  )
  port map (
    clr => '0',
    rst => reset_net,
    en => wr_end_rst_y_net,
    clk => clk_net,
    ce => ce_net,
    op => wr_bank_sel_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/DAC_out
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_dac_out is
  port (
    is_zp : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    s_valid : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    gain : in std_logic_vector( 16-1 downto 0 );
    bank_to_read : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_valid : out std_logic_vector( 1-1 downto 0 );
    data_out : out std_logic_vector( 256-1 downto 0 );
    s_ready : out std_logic_vector( 1-1 downto 0 );
    dac_im_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out7 : out std_logic_vector( 16-1 downto 0 )
  );
end otfs_tx_dac_out;
architecture structural of otfs_tx_dac_out is 
  signal delay_q_net : std_logic_vector( 1-1 downto 0 );
  signal concat_y_net : std_logic_vector( 256-1 downto 0 );
  signal reg_1_q_net : std_logic_vector( 1-1 downto 0 );
  signal not_zp1_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal ce_net : std_logic;
  signal mux1_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal m_tready_net : std_logic_vector( 1-1 downto 0 );
  signal data_zp_mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal reinterpret3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal data_zp_mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal data_zp_mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal digital_gain_net : std_logic_vector( 16-1 downto 0 );
  signal delay1_q_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret22_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret15_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret20_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret27_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret9_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret29_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal concat_ifft_out_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal concat_ifft_out6_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out5_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret21_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal concat_ifft_out1_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out3_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out2_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret17_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret10_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret19_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal concat_ifft_out4_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret35_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal concat_ifft_out7_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret32_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal data_ready_y_net : std_logic_vector( 1-1 downto 0 );
  signal reinterpret31_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux_y_net : std_logic_vector( 1-1 downto 0 );
  signal zp_op_net : std_logic_vector( 32-1 downto 0 );
  signal delay_1_q_net : std_logic_vector( 1-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal first_im_y_net : std_logic_vector( 16-1 downto 0 );
  signal delay1_q_net : std_logic_vector( 1-1 downto 0 );
  signal first_re_y_net : std_logic_vector( 16-1 downto 0 );
  signal first_re2_y_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret8_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux10_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal shift7_op_net : std_logic_vector( 16-1 downto 0 );
  signal not_valid_op_net : std_logic_vector( 1-1 downto 0 );
  signal reinterpret23_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift11_op_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret33_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift10_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux12_y_net : std_logic_vector( 16-1 downto 0 );
  signal shift12_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux11_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux13_y_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret28_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret24_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift13_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux14_y_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret30_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal mux2_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal reinterpret12_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux16_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux15_y_net : std_logic_vector( 16-1 downto 0 );
  signal shift1_op_net : std_logic_vector( 16-1 downto 0 );
  signal shift2_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux4_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal reinterpret11_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret26_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift3_op_net : std_logic_vector( 16-1 downto 0 );
  signal shift15_op_net : std_logic_vector( 16-1 downto 0 );
  signal shift16_op_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret25_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift14_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux5_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal shift5_op_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret13_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift8_op_net : std_logic_vector( 16-1 downto 0 );
  signal shift6_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux7_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal shift4_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux8_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux9_y_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret34_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret14_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret18_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret16_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal shift9_op_net : std_logic_vector( 16-1 downto 0 );
  signal mux6_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal mult_re_14_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_1_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_7_p_net : std_logic_vector( 16-1 downto 0 );
  signal im_2_y_net : std_logic_vector( 16-1 downto 0 );
  signal re_2_y_net : std_logic_vector( 16-1 downto 0 );
  signal re_1_y_net : std_logic_vector( 16-1 downto 0 );
  signal re_3_y_net : std_logic_vector( 16-1 downto 0 );
  signal im_1_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_13_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_2_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_3_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_16_p_net : std_logic_vector( 16-1 downto 0 );
  signal im_3_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_12_p_net : std_logic_vector( 16-1 downto 0 );
  signal im_5_y_net : std_logic_vector( 16-1 downto 0 );
  signal re_5_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_6_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_10_p_net : std_logic_vector( 16-1 downto 0 );
  signal re_4_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_4_p_net : std_logic_vector( 16-1 downto 0 );
  signal im_4_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_8_p_net : std_logic_vector( 16-1 downto 0 );
  signal re_6_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_11_p_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_5_p_net : std_logic_vector( 16-1 downto 0 );
  signal im_8_y_net : std_logic_vector( 16-1 downto 0 );
  signal im_6_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_9_p_net : std_logic_vector( 16-1 downto 0 );
  signal re_8_y_net : std_logic_vector( 16-1 downto 0 );
  signal re_7_y_net : std_logic_vector( 16-1 downto 0 );
  signal im_7_y_net : std_logic_vector( 16-1 downto 0 );
  signal mult_re_15_p_net : std_logic_vector( 16-1 downto 0 );
begin
  m_valid <= delay_q_net;
  data_out <= concat_y_net;
  s_ready <= not_zp1_y_net;
  reg_1_q_net <= is_zp;
  mux_y_net_x0 <= data_in0;
  mux1_y_net_x0 <= data_in1;
  mux2_y_net <= data_in2;
  mux3_y_net <= data_in3;
  mux4_y_net <= data_in4;
  mux5_y_net <= data_in5;
  mux6_y_net <= data_in6;
  mux7_y_net <= data_in7;
  delay1_q_net_x0 <= s_valid;
  m_tready_net <= m_ready;
  digital_gain_net <= gain;
  slice2_y_net <= bank_to_read;
  dac_im_out0 <= reinterpret5_output_port_net;
  dac_re_out0 <= reinterpret4_output_port_net;
  dac_re_out7 <= reinterpret3_output_port_net;
  clk_net <= clk_1;
  ce_net <= ce_1;
  concat : entity xil_defaultlib.sysgen_concat_7d7e885216 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => data_zp_mux7_y_net,
    in1 => data_zp_mux6_y_net,
    in2 => data_zp_mux5_y_net,
    in3 => data_zp_mux4_y_net,
    in4 => data_zp_mux3_y_net,
    in5 => data_zp_mux2_y_net,
    in6 => data_zp_mux1_y_net,
    in7 => data_zp_mux_y_net,
    y => concat_y_net
  );
  concat_ifft_out : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret_output_port_net,
    in1 => reinterpret17_output_port_net,
    y => concat_ifft_out_y_net
  );
  concat_ifft_out1 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret9_output_port_net,
    in1 => reinterpret10_output_port_net,
    y => concat_ifft_out1_y_net
  );
  concat_ifft_out2 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret1_output_port_net,
    in1 => reinterpret15_output_port_net,
    y => concat_ifft_out2_y_net
  );
  concat_ifft_out3 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret19_output_port_net,
    in1 => reinterpret2_output_port_net,
    y => concat_ifft_out3_y_net
  );
  concat_ifft_out4 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret20_output_port_net,
    in1 => reinterpret29_output_port_net,
    y => concat_ifft_out4_y_net
  );
  concat_ifft_out5 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret35_output_port_net,
    in1 => reinterpret22_output_port_net,
    y => concat_ifft_out5_y_net
  );
  concat_ifft_out6 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret21_output_port_net,
    in1 => reinterpret27_output_port_net,
    y => concat_ifft_out6_y_net
  );
  concat_ifft_out7 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret31_output_port_net,
    in1 => reinterpret32_output_port_net,
    y => concat_ifft_out7_y_net
  );
  delay_1 : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 3,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => data_ready_y_net,
    clk => clk_net,
    ce => ce_net,
    q => delay_1_q_net
  );
  data_zp_mux : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out7_y_net,
    y => data_zp_mux_y_net
  );
  data_zp_mux1 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out6_y_net,
    y => data_zp_mux1_y_net
  );
  data_zp_mux2 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out5_y_net,
    y => data_zp_mux2_y_net
  );
  data_zp_mux3 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out4_y_net,
    y => data_zp_mux3_y_net
  );
  data_zp_mux4 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out3_y_net,
    y => data_zp_mux4_y_net
  );
  data_zp_mux5 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out2_y_net,
    y => data_zp_mux5_y_net
  );
  data_zp_mux6 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out1_y_net,
    y => data_zp_mux6_y_net
  );
  data_zp_mux7 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => mux_y_net,
    d0 => zp_op_net,
    d1 => concat_ifft_out_y_net,
    y => data_zp_mux7_y_net
  );
  delay : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 2,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => delay1_q_net_x0,
    clk => clk_net,
    ce => ce_net,
    q => delay_q_net
  );
  delay1 : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => logical6_y_net,
    clk => clk_net,
    ce => ce_net,
    q => delay1_q_net
  );
  first_im : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => data_zp_mux_y_net,
    y => first_im_y_net
  );
  first_re : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => data_zp_mux_y_net,
    y => first_re_y_net
  );
  first_re2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => data_zp_mux7_y_net,
    y => first_re2_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => slice2_y_net,
    d1 => slice2_y_net,
    y => logical6_y_net
  );
  mux : entity xil_defaultlib.sysgen_mux_d3a117e483 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay_q_net,
    d0 => not_valid_op_net,
    d1 => delay_1_q_net,
    y => mux_y_net
  );
  mux1 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret8_output_port_net,
    d1 => shift7_op_net,
    y => mux1_y_net
  );
  mux10 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret33_output_port_net,
    d1 => shift10_op_net,
    y => mux10_y_net
  );
  mux11 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret23_output_port_net,
    d1 => shift11_op_net,
    y => mux11_y_net
  );
  mux12 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret24_output_port_net,
    d1 => shift12_op_net,
    y => mux12_y_net
  );
  mux13 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret28_output_port_net,
    d1 => shift13_op_net,
    y => mux13_y_net
  );
  mux14 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret30_output_port_net,
    d1 => shift14_op_net,
    y => mux14_y_net
  );
  mux15 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret25_output_port_net,
    d1 => shift15_op_net,
    y => mux15_y_net
  );
  mux16 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret26_output_port_net,
    d1 => shift16_op_net,
    y => mux16_y_net
  );
  mux2 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret7_output_port_net,
    d1 => shift1_op_net,
    y => mux2_y_net_x0
  );
  mux3 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret12_output_port_net,
    d1 => shift2_op_net,
    y => mux3_y_net_x0
  );
  mux4 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret11_output_port_net,
    d1 => shift3_op_net,
    y => mux4_y_net_x0
  );
  mux5 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret18_output_port_net,
    d1 => shift4_op_net,
    y => mux5_y_net_x0
  );
  mux6 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret16_output_port_net,
    d1 => shift5_op_net,
    y => mux6_y_net_x0
  );
  mux7 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret14_output_port_net,
    d1 => shift6_op_net,
    y => mux7_y_net_x0
  );
  mux8 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret13_output_port_net,
    d1 => shift8_op_net,
    y => mux8_y_net
  );
  mux9 : entity xil_defaultlib.sysgen_mux_050a867209 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => delay1_q_net,
    d0 => reinterpret34_output_port_net,
    d1 => shift9_op_net,
    y => mux9_y_net
  );
  reinterpret : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_7_p_net,
    output_port => reinterpret_output_port_net
  );
  reinterpret1 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_14_p_net,
    output_port => reinterpret1_output_port_net
  );
  reinterpret10 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_1_p_net,
    output_port => reinterpret10_output_port_net
  );
  reinterpret11 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_1_y_net,
    output_port => reinterpret11_output_port_net
  );
  reinterpret12 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_1_y_net,
    output_port => reinterpret12_output_port_net
  );
  reinterpret13 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_2_y_net,
    output_port => reinterpret13_output_port_net
  );
  reinterpret14 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_2_y_net,
    output_port => reinterpret14_output_port_net
  );
  reinterpret15 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_3_p_net,
    output_port => reinterpret15_output_port_net
  );
  reinterpret16 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_3_y_net,
    output_port => reinterpret16_output_port_net
  );
  reinterpret17 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_16_p_net,
    output_port => reinterpret17_output_port_net
  );
  reinterpret18 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_3_y_net,
    output_port => reinterpret18_output_port_net
  );
  reinterpret19 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_13_p_net,
    output_port => reinterpret19_output_port_net
  );
  reinterpret2 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_2_p_net,
    output_port => reinterpret2_output_port_net
  );
  reinterpret20 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_12_p_net,
    output_port => reinterpret20_output_port_net
  );
  reinterpret21 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_10_p_net,
    output_port => reinterpret21_output_port_net
  );
  reinterpret22 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_4_p_net,
    output_port => reinterpret22_output_port_net
  );
  reinterpret23 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_4_y_net,
    output_port => reinterpret23_output_port_net
  );
  reinterpret24 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_4_y_net,
    output_port => reinterpret24_output_port_net
  );
  reinterpret25 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_5_y_net,
    output_port => reinterpret25_output_port_net
  );
  reinterpret26 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_5_y_net,
    output_port => reinterpret26_output_port_net
  );
  reinterpret27 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_6_p_net,
    output_port => reinterpret27_output_port_net
  );
  reinterpret28 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_6_y_net,
    output_port => reinterpret28_output_port_net
  );
  reinterpret29 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_8_p_net,
    output_port => reinterpret29_output_port_net
  );
  reinterpret3 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => first_re2_y_net,
    output_port => reinterpret3_output_port_net
  );
  reinterpret30 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_6_y_net,
    output_port => reinterpret30_output_port_net
  );
  reinterpret31 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_9_p_net,
    output_port => reinterpret31_output_port_net
  );
  reinterpret32 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_5_p_net,
    output_port => reinterpret32_output_port_net
  );
  reinterpret33 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_8_y_net,
    output_port => reinterpret33_output_port_net
  );
  reinterpret34 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_8_y_net,
    output_port => reinterpret34_output_port_net
  );
  reinterpret35 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_11_p_net,
    output_port => reinterpret35_output_port_net
  );
  reinterpret4 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => first_re_y_net,
    output_port => reinterpret4_output_port_net
  );
  reinterpret5 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => first_im_y_net,
    output_port => reinterpret5_output_port_net
  );
  reinterpret7 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => re_7_y_net,
    output_port => reinterpret7_output_port_net
  );
  reinterpret8 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => im_7_y_net,
    output_port => reinterpret8_output_port_net
  );
  reinterpret9 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => mult_re_15_p_net,
    output_port => reinterpret9_output_port_net
  );
  shift1 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret7_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift1_op_net
  );
  shift10 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret33_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift10_op_net
  );
  shift11 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret23_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift11_op_net
  );
  shift12 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret24_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift12_op_net
  );
  shift13 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret28_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift13_op_net
  );
  shift14 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret30_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift14_op_net
  );
  shift15 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret25_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift15_op_net
  );
  shift16 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret26_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift16_op_net
  );
  shift2 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret12_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift2_op_net
  );
  shift3 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret11_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift3_op_net
  );
  shift4 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret18_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift4_op_net
  );
  shift5 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret16_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift5_op_net
  );
  shift6 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret14_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift6_op_net
  );
  shift7 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret8_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift7_op_net
  );
  shift8 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret13_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift8_op_net
  );
  shift9 : entity xil_defaultlib.sysgen_shift_cd365ae267 
  port map (
    clr => '0',
    ip => reinterpret34_output_port_net,
    clk => clk_net,
    ce => ce_net,
    op => shift9_op_net
  );
  zp : entity xil_defaultlib.sysgen_constant_6354fb532b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => zp_op_net
  );
  data_ready : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reg_1_q_net,
    d1 => reg_1_q_net,
    y => data_ready_y_net
  );
  im_1 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux6_y_net,
    y => im_1_y_net
  );
  im_2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux4_y_net,
    y => im_2_y_net
  );
  im_3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux5_y_net,
    y => im_3_y_net
  );
  im_4 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux2_y_net,
    y => im_4_y_net
  );
  im_5 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux_y_net_x0,
    y => im_5_y_net
  );
  im_6 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux1_y_net_x0,
    y => im_6_y_net
  );
  im_7 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux7_y_net,
    y => im_7_y_net
  );
  im_8 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux3_y_net,
    y => im_8_y_net
  );
  mult_re_1 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux4_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_1_p_net
  );
  mult_re_10 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux14_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_10_p_net
  );
  mult_re_11 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux12_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_11_p_net
  );
  mult_re_12 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux9_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_12_p_net
  );
  mult_re_13 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux7_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_13_p_net
  );
  mult_re_14 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux5_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_14_p_net
  );
  mult_re_15 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux3_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_15_p_net
  );
  mult_re_16 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux2_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_16_p_net
  );
  mult_re_2 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux8_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_2_p_net
  );
  mult_re_3 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux6_y_net_x0,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_3_p_net
  );
  mult_re_4 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux11_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_4_p_net
  );
  mult_re_5 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux15_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_5_p_net
  );
  mult_re_6 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux13_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_6_p_net
  );
  mult_re_7 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux1_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_7_p_net
  );
  mult_re_8 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux10_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_8_p_net
  );
  mult_re_9 : entity xil_defaultlib.otfs_tx_xlmult 
  generic map (
    a_arith => xlSigned,
    a_bin_pt => 15,
    a_width => 16,
    b_arith => xlUnsigned,
    b_bin_pt => 15,
    b_width => 16,
    c_a_type => 0,
    c_a_width => 16,
    c_b_type => 1,
    c_b_width => 16,
    c_baat => 16,
    c_output_width => 32,
    c_type => 0,
    core_name0 => "otfs_tx_mult_gen_v12_0_i0",
    extra_registers => 1,
    multsign => 2,
    overflow => 2,
    p_arith => xlSigned,
    p_bin_pt => 15,
    p_width => 16,
    quantization => 1
  )
  port map (
    clr => '0',
    core_clr => '1',
    en => "1",
    rst => "0",
    a => mux16_y_net,
    b => digital_gain_net,
    clk => clk_net,
    ce => ce_net,
    core_clk => clk_net,
    core_ce => ce_net,
    p => mult_re_9_p_net
  );
  not_valid : entity xil_defaultlib.sysgen_constant_7b70780946 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => not_valid_op_net
  );
  not_zp1 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => m_tready_net,
    d1 => data_ready_y_net,
    y => not_zp1_y_net
  );
  re_1 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux6_y_net,
    y => re_1_y_net
  );
  re_2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux4_y_net,
    y => re_2_y_net
  );
  re_3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux5_y_net,
    y => re_3_y_net
  );
  re_4 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux2_y_net,
    y => re_4_y_net
  );
  re_5 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux_y_net_x0,
    y => re_5_y_net
  );
  re_6 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux1_y_net_x0,
    y => re_6_y_net
  );
  re_7 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux7_y_net,
    y => re_7_y_net
  );
  re_8 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => mux3_y_net,
    y => re_8_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/DD_rd
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_dd_rd is
  port (
    can_read : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    m_tready : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_valid : out std_logic_vector( 1-1 downto 0 );
    m_tlast : out std_logic;
    mem1_data_out0 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out1 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out2 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out3 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out4 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out5 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out6 : out std_logic_vector( 32-1 downto 0 );
    mem1_data_out7 : out std_logic_vector( 32-1 downto 0 );
    rd_frame_done : out std_logic_vector( 1-1 downto 0 );
    addr_rd : out std_logic_vector( 11-1 downto 0 );
    global_rd_en : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_dd_rd;
architecture structural of otfs_tx_dd_rd is 
  signal axi_fifo_m_axis_tlast_net : std_logic;
  signal valid_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo_m_axis_tvalid_net : std_logic;
  signal axi_fifo_s_axis_tready_net : std_logic;
  signal axi_fifo5_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo4_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo_axis_data_count_net : std_logic_vector( 5-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal logical7_y_net : std_logic;
  signal delay2_q_net : std_logic;
  signal logical1_y_net : std_logic;
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal rel_can_read_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal address_reorder_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal axi_fifo1_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo2_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo6_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal ready_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo3_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo7_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo3_s_axis_tready_net : std_logic;
  signal axi_fifo3_m_axis_tvalid_net : std_logic;
  signal axi_fifo4_m_axis_tvalid_net : std_logic;
  signal axi_fifo2_m_axis_tvalid_net : std_logic;
  signal axi_fifo2_s_axis_tready_net : std_logic;
  signal axi_fifo1_m_axis_tvalid_net : std_logic;
  signal axi_fifo1_s_axis_tready_net : std_logic;
  signal axi_fifo4_s_axis_tready_net : std_logic;
  signal axi_fifo5_m_axis_tvalid_net : std_logic;
  signal axi_fifo5_s_axis_tready_net : std_logic;
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical9_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo6_s_axis_tready_net : std_logic;
  signal addr_counter_mem1_32_op_net : std_logic_vector( 5-1 downto 0 );
  signal axi_fifo7_s_axis_tready_net : std_logic;
  signal grid_line_read_op_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo7_m_axis_tvalid_net : std_logic;
  signal rand1_y_net : std_logic_vector( 1-1 downto 0 );
  signal constant15_op_net : std_logic_vector( 11-1 downto 0 );
  signal constant_op_net : std_logic_vector( 5-1 downto 0 );
  signal addr_read_bram3_op_net : std_logic_vector( 11-1 downto 0 );
  signal axi_fifo6_m_axis_tvalid_net : std_logic;
  signal ready_y_net : std_logic_vector( 1-1 downto 0 );
  signal relational4_op_net : std_logic_vector( 1-1 downto 0 );
  signal n_1_op_net : std_logic_vector( 5-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
begin
  m_valid <= valid_y_net;
  m_tlast <= axi_fifo_m_axis_tlast_net;
  mem1_data_out0 <= axi_fifo_m_axis_tdata_net;
  mem1_data_out1 <= axi_fifo1_m_axis_tdata_net;
  mem1_data_out2 <= axi_fifo2_m_axis_tdata_net;
  mem1_data_out3 <= axi_fifo3_m_axis_tdata_net;
  mem1_data_out4 <= axi_fifo4_m_axis_tdata_net;
  mem1_data_out5 <= axi_fifo5_m_axis_tdata_net;
  mem1_data_out6 <= axi_fifo6_m_axis_tdata_net;
  mem1_data_out7 <= axi_fifo7_m_axis_tdata_net;
  rd_frame_done <= logical2_y_net;
  addr_rd <= address_reorder_out_x0_net;
  global_rd_en <= logical_y_net;
  rel_can_read_op_net <= can_read;
  mux_y_net <= data_in0;
  mux1_y_net <= data_in1;
  mux2_y_net <= data_in2;
  mux3_y_net <= data_in3;
  mux4_y_net <= data_in4;
  mux5_y_net <= data_in5;
  mux6_y_net <= data_in6;
  mux7_y_net <= data_in7;
  reset_net <= reset;
  ready_and_y_net <= m_tready;
  clk_net <= clk_1;
  ce_net <= ce_1;
  axi_fifo : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux_y_net,
    s_axis_tlast => logical1_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo_m_axis_tdata_net,
    m_axis_tlast => axi_fifo_m_axis_tlast_net,
    s_axis_tready => axi_fifo_s_axis_tready_net,
    axis_data_count => axi_fifo_axis_data_count_net
  );
  axi_fifo1 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux1_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo1_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo1_m_axis_tdata_net,
    s_axis_tready => axi_fifo1_s_axis_tready_net
  );
  axi_fifo2 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux2_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo2_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo2_m_axis_tdata_net,
    s_axis_tready => axi_fifo2_s_axis_tready_net
  );
  axi_fifo3 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux3_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo3_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo3_m_axis_tdata_net,
    s_axis_tready => axi_fifo3_s_axis_tready_net
  );
  axi_fifo4 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux4_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo4_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo4_m_axis_tdata_net,
    s_axis_tready => axi_fifo4_s_axis_tready_net
  );
  axi_fifo5 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux5_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo5_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo5_m_axis_tdata_net,
    s_axis_tready => axi_fifo5_s_axis_tready_net
  );
  axi_fifo6 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux6_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo6_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo6_m_axis_tdata_net,
    s_axis_tready => axi_fifo6_s_axis_tready_net
  );
  axi_fifo7 : entity xil_defaultlib.otfs_tx_xlaxis 
  generic map (
    depth => 16,
    depth_bits => 5,
    has_aresetn => 1,
    mem_type => "block",
    tdata_width => 32,
    tdata_width_net => 32,
    tdest_width => 4,
    tid_width => 8,
    tuser_width => 4
  )
  port map (
    aresetn => logical7_y_net,
    m_axis_tready => ready_and_y_net(0),
    s_axis_tvalid => delay2_q_net,
    s_axis_tdata => mux7_y_net,
    s_aclk => clk_net,
    ce => ce_net,
    m_axis_tvalid => axi_fifo7_m_axis_tvalid_net,
    m_axis_tdata => axi_fifo7_m_axis_tdata_net,
    s_axis_tready => axi_fifo7_s_axis_tready_net
  );
  addr_counter_mem1_32 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 31,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i1",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 5
  )
  port map (
    clr => '0',
    rst => rand1_y_net,
    en(0) => delay2_q_net,
    clk => clk_net,
    ce => ce_net,
    op => addr_counter_mem1_32_op_net
  );
  addr_read_bram3 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => logical6_y_net,
    en => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    op => addr_read_bram3_op_net
  );
  address_reorder : entity xil_defaultlib.sysgen_bitbasher_ca248402fe 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    b => addr_read_bram3_op_net,
    out_x0 => address_reorder_out_x0_net
  );
  constant_x0 : entity xil_defaultlib.sysgen_constant_8a51f67386 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant_op_net
  );
  constant15 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant15_op_net
  );
  delay2 : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    q(0) => delay2_q_net
  );
  logical : entity xil_defaultlib.sysgen_logical_e2f71b13be 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => rel_can_read_op_net,
    d1 => logical9_y_net,
    y => logical_y_net
  );
  logical1 : entity xil_defaultlib.sysgen_logical_e2f71b13be 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => delay2_q_net,
    d1 => grid_line_read_op_net,
    y(0) => logical1_y_net
  );
  logical2 : entity xil_defaultlib.sysgen_logical_e2f71b13be 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => relational4_op_net,
    y => logical2_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_8930d94f35 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => logical2_y_net,
    y => logical6_y_net
  );
  logical7 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => reset_net,
    y(0) => logical7_y_net
  );
  logical9 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => relational_op_net,
    d1 => ready_y_net,
    y => logical9_y_net
  );
  n_1 : entity xil_defaultlib.sysgen_constant_a2cc0ed256 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => n_1_op_net
  );
  ready : entity xil_defaultlib.sysgen_logical_e02a09ff57 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => axi_fifo_s_axis_tready_net,
    d1(0) => axi_fifo1_s_axis_tready_net,
    d2(0) => axi_fifo2_s_axis_tready_net,
    d3(0) => axi_fifo3_s_axis_tready_net,
    d4(0) => axi_fifo4_s_axis_tready_net,
    d5(0) => axi_fifo5_s_axis_tready_net,
    d6(0) => axi_fifo6_s_axis_tready_net,
    d7(0) => axi_fifo7_s_axis_tready_net,
    y => ready_y_net
  );
  relational : entity xil_defaultlib.sysgen_relational_dabee56f20 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => axi_fifo_axis_data_count_net,
    b => constant_op_net,
    op => relational_op_net
  );
  relational4 : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => constant15_op_net,
    b => addr_read_bram3_op_net,
    op => relational4_op_net
  );
  valid : entity xil_defaultlib.sysgen_logical_e02a09ff57 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => axi_fifo_m_axis_tvalid_net,
    d1(0) => axi_fifo1_m_axis_tvalid_net,
    d2(0) => axi_fifo2_m_axis_tvalid_net,
    d3(0) => axi_fifo3_m_axis_tvalid_net,
    d4(0) => axi_fifo4_m_axis_tvalid_net,
    d5(0) => axi_fifo5_m_axis_tvalid_net,
    d6(0) => axi_fifo6_m_axis_tvalid_net,
    d7(0) => axi_fifo7_m_axis_tvalid_net,
    y => valid_y_net
  );
  grid_line_read : entity xil_defaultlib.sysgen_relational_15cb656270 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => n_1_op_net,
    b => addr_counter_mem1_32_op_net,
    op => grid_line_read_op_net
  );
  rand1 : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1(0) => logical1_y_net,
    y => rand1_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/DD_wr
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_dd_wr is
  port (
    s_valid : in std_logic_vector( 1-1 downto 0 );
    data : in std_logic_vector( 256-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    can_write : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    wr_frame_done : out std_logic_vector( 1-1 downto 0 );
    addr_wr : out std_logic_vector( 11-1 downto 0 );
    global_wr_en : out std_logic_vector( 1-1 downto 0 );
    data_out0 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out7 : out std_logic_vector( 32-1 downto 0 )
  );
end otfs_tx_dd_wr;
architecture structural of otfs_tx_dd_wr is 
  signal slice3_y_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal slice_y_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal wr_end_rst_y_net : std_logic_vector( 1-1 downto 0 );
  signal wr_end_y_net : std_logic_vector( 1-1 downto 0 );
  signal slice4_y_net : std_logic_vector( 32-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal mux_y_net : std_logic_vector( 256-1 downto 0 );
  signal slice6_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice1_y_net : std_logic_vector( 32-1 downto 0 );
  signal constant8_op_net : std_logic_vector( 11-1 downto 0 );
  signal valid_can_write_y_net : std_logic_vector( 1-1 downto 0 );
  signal addr_write_counter_op_net : std_logic_vector( 11-1 downto 0 );
  signal slice5_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice7_y_net : std_logic_vector( 32-1 downto 0 );
  signal valid_or_y_net : std_logic_vector( 1-1 downto 0 );
  signal rel_can_write_op_net : std_logic_vector( 1-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 32-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
begin
  wr_frame_done <= wr_end_y_net;
  addr_wr <= addr_write_counter_op_net;
  global_wr_en <= valid_can_write_y_net;
  data_out0 <= slice_y_net;
  data_out1 <= slice1_y_net;
  data_out2 <= slice2_y_net;
  data_out3 <= slice3_y_net;
  data_out4 <= slice4_y_net;
  data_out5 <= slice5_y_net;
  data_out6 <= slice6_y_net;
  data_out7 <= slice7_y_net;
  valid_or_y_net <= s_valid;
  mux_y_net <= data;
  reset_net <= reset;
  rel_can_write_op_net <= can_write;
  clk_net <= clk_1;
  ce_net <= ce_1;
  addr_write_counter : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => wr_end_rst_y_net,
    en => valid_can_write_y_net,
    clk => clk_net,
    ce => ce_net,
    op => addr_write_counter_op_net
  );
  constant8 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant8_op_net
  );
  relational : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => constant8_op_net,
    b => addr_write_counter_op_net,
    op => relational_op_net
  );
  slice : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 31,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice_y_net
  );
  slice1 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 32,
    new_msb => 63,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice1_y_net
  );
  slice2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 64,
    new_msb => 95,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice2_y_net
  );
  slice3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 96,
    new_msb => 127,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice3_y_net
  );
  slice4 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 128,
    new_msb => 159,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice4_y_net
  );
  slice5 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 160,
    new_msb => 191,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice5_y_net
  );
  slice6 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 192,
    new_msb => 223,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice6_y_net
  );
  slice7 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 224,
    new_msb => 255,
    x_width => 256,
    y_width => 32
  )
  port map (
    x => mux_y_net,
    y => slice7_y_net
  );
  valid_can_write : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => rel_can_write_op_net,
    d1 => valid_or_y_net,
    y => valid_can_write_y_net
  );
  wr_end : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_can_write_y_net,
    d1 => relational_op_net,
    y => wr_end_y_net
  );
  wr_end_rst : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => wr_end_y_net,
    y => wr_end_rst_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/DT_rd
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_dt_rd is
  port (
    can_read : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_valid : out std_logic_vector( 1-1 downto 0 );
    rd_frame_done : out std_logic_vector( 1-1 downto 0 );
    global_rd_en : out std_logic_vector( 1-1 downto 0 );
    addr_rd : out std_logic_vector( 11-1 downto 0 )
  );
end otfs_tx_dt_rd;
architecture structural of otfs_tx_dt_rd is 
  signal delay1_q_net : std_logic_vector( 1-1 downto 0 );
  signal addr_read_bram3_op_net : std_logic_vector( 11-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal constant15_op_net : std_logic_vector( 11-1 downto 0 );
  signal ce_net : std_logic;
  signal relational4_op_net : std_logic_vector( 1-1 downto 0 );
  signal not_zp1_y_net : std_logic_vector( 1-1 downto 0 );
begin
  m_valid <= delay1_q_net;
  rd_frame_done <= logical6_y_net;
  global_rd_en <= logical_y_net;
  addr_rd <= addr_read_bram3_op_net;
  relational_op_net <= can_read;
  mux_y_net <= data_in0;
  mux1_y_net <= data_in1;
  mux2_y_net <= data_in2;
  mux3_y_net <= data_in3;
  mux4_y_net <= data_in4;
  mux5_y_net <= data_in5;
  mux6_y_net <= data_in6;
  mux7_y_net <= data_in7;
  reset_net <= reset;
  not_zp1_y_net <= m_ready;
  clk_net <= clk_1;
  ce_net <= ce_1;
  addr_read_bram3 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => logical6_y_net,
    en => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    op => addr_read_bram3_op_net
  );
  constant15 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant15_op_net
  );
  delay1 : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => relational_op_net,
    clk => clk_net,
    ce => ce_net,
    q => delay1_q_net
  );
  logical : entity xil_defaultlib.sysgen_logical_e2f71b13be 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => relational_op_net,
    d1 => not_zp1_y_net,
    y => logical_y_net
  );
  logical2 : entity xil_defaultlib.sysgen_logical_e2f71b13be 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => relational4_op_net,
    y => logical2_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_8930d94f35 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => logical2_y_net,
    y => logical6_y_net
  );
  relational4 : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => constant15_op_net,
    b => addr_read_bram3_op_net,
    op => relational4_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/DT_wr
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_dt_wr is
  port (
    s_valid : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    can_write : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    wr_frame_done : out std_logic_vector( 1-1 downto 0 );
    addr_wr : out std_logic_vector( 11-1 downto 0 );
    global_wr_en : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_dt_wr;
architecture structural of otfs_tx_dt_wr is 
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal constant8_op_net : std_logic_vector( 11-1 downto 0 );
  signal clk_net : std_logic;
  signal wr_end_y_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out3_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out4_y_net : std_logic_vector( 32-1 downto 0 );
  signal addr_write_bram2_1_op_net : std_logic_vector( 11-1 downto 0 );
  signal concat_ifft_out7_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out6_y_net : std_logic_vector( 32-1 downto 0 );
  signal relational1_op_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out5_y_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
  signal valid_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal wr_end_rst_y_net : std_logic_vector( 1-1 downto 0 );
  signal bitbasher_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal valid_not_zp_y_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out1_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out2_y_net : std_logic_vector( 32-1 downto 0 );
begin
  wr_frame_done <= wr_end_rst_y_net;
  addr_wr <= bitbasher_out_x0_net;
  global_wr_en <= valid_not_zp_y_net;
  valid_and_y_net <= s_valid;
  concat_ifft_out_y_net <= data_in0;
  concat_ifft_out1_y_net <= data_in1;
  concat_ifft_out2_y_net <= data_in2;
  concat_ifft_out3_y_net <= data_in3;
  concat_ifft_out4_y_net <= data_in4;
  concat_ifft_out5_y_net <= data_in5;
  concat_ifft_out6_y_net <= data_in6;
  concat_ifft_out7_y_net <= data_in7;
  reset_net <= reset;
  relational1_op_net <= can_write;
  clk_net <= clk_1;
  ce_net <= ce_1;
  addr_write_bram2_1 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => wr_end_rst_y_net,
    en => valid_not_zp_y_net,
    clk => clk_net,
    ce => ce_net,
    op => addr_write_bram2_1_op_net
  );
  bitbasher : entity xil_defaultlib.sysgen_bitbasher_ca248402fe 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    b => addr_write_bram2_1_op_net,
    out_x0 => bitbasher_out_x0_net
  );
  constant8 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant8_op_net
  );
  relational : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => constant8_op_net,
    b => addr_write_bram2_1_op_net,
    op => relational_op_net
  );
  valid_not_zp : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => relational1_op_net,
    d1 => valid_and_y_net,
    y => valid_not_zp_y_net
  );
  wr_end : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_not_zp_y_net,
    d1 => relational_op_net,
    y => wr_end_y_net
  );
  wr_end_rst : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => wr_end_y_net,
    y => wr_end_rst_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/IFFT_proc
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_ifft_proc is
  port (
    s_tvalid : in std_logic_vector( 1-1 downto 0 );
    s_tlast : in std_logic;
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    m_tready : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_tvalid : out std_logic_vector( 1-1 downto 0 );
    data_out0 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out7 : out std_logic_vector( 32-1 downto 0 );
    s_tready : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_ifft_proc;
architecture structural of otfs_tx_ifft_proc is 
  signal ifft9_1_m_axis_data_tlast_net : std_logic;
  signal ifft9_1_event_status_channel_halt_net : std_logic;
  signal ifft9_2_event_frame_started_net : std_logic;
  signal ifft9_2_event_tlast_missing_net : std_logic;
  signal ifft9_1_s_axis_data_tready_net : std_logic;
  signal ifft9_1_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_1_event_data_out_channel_halt_net : std_logic;
  signal ifft9_1_event_tlast_missing_net : std_logic;
  signal ifft9_1_m_axis_data_tvalid_net : std_logic;
  signal ifft9_1_event_data_in_channel_halt_net : std_logic;
  signal reinterpret6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_1_event_frame_started_net : std_logic;
  signal ifft9_1_s_axis_config_tready_net : std_logic;
  signal logical_y_net : std_logic;
  signal scale_val_op_net : std_logic_vector( 6-1 downto 0 );
  signal ifft9_1_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_2_s_axis_config_tready_net : std_logic;
  signal ifft9_2_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_2_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_2_m_axis_data_tvalid_net : std_logic;
  signal ifft9_2_m_axis_data_tlast_net : std_logic;
  signal ifft9_1_event_tlast_unexpected_net : std_logic;
  signal ifft9_2_event_tlast_unexpected_net : std_logic;
  signal ifft9_2_s_axis_data_tready_net : std_logic;
  signal ifft9_2_event_data_in_channel_halt_net : std_logic;
  signal ifft9_2_event_status_channel_halt_net : std_logic;
  signal reinterpret3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_3_m_axis_data_tvalid_net : std_logic;
  signal ifft9_3_event_data_in_channel_halt_net : std_logic;
  signal reinterpret4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_3_event_data_out_channel_halt_net : std_logic;
  signal ifft9_2_event_data_out_channel_halt_net : std_logic;
  signal ifft9_3_event_tlast_missing_net : std_logic;
  signal ifft9_3_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_3_event_tlast_unexpected_net : std_logic;
  signal ifft9_3_event_status_channel_halt_net : std_logic;
  signal ifft9_3_m_axis_data_tlast_net : std_logic;
  signal ifft9_3_s_axis_config_tready_net : std_logic;
  signal reinterpret1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_3_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_3_s_axis_data_tready_net : std_logic;
  signal ifft9_3_event_frame_started_net : std_logic;
  signal ifft9_4_s_axis_config_tready_net : std_logic;
  signal ifft9_5_event_frame_started_net : std_logic;
  signal ifft9_4_event_data_in_channel_halt_net : std_logic;
  signal ifft9_4_m_axis_data_tvalid_net : std_logic;
  signal ifft9_4_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_4_m_axis_data_tlast_net : std_logic;
  signal ifft9_5_event_data_in_channel_halt_net : std_logic;
  signal reinterpret5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_4_event_tlast_unexpected_net : std_logic;
  signal ifft9_5_m_axis_data_tlast_net : std_logic;
  signal reinterpret8_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_4_event_tlast_missing_net : std_logic;
  signal ifft9_5_event_data_out_channel_halt_net : std_logic;
  signal ifft9_4_s_axis_data_tready_net : std_logic;
  signal ifft9_4_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_5_m_axis_data_tvalid_net : std_logic;
  signal ifft9_5_event_tlast_unexpected_net : std_logic;
  signal reinterpret10_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_4_event_frame_started_net : std_logic;
  signal ifft9_4_event_data_out_channel_halt_net : std_logic;
  signal ifft9_4_event_status_channel_halt_net : std_logic;
  signal ifft9_5_s_axis_config_tready_net : std_logic;
  signal ifft9_5_s_axis_data_tready_net : std_logic;
  signal ifft9_5_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_5_event_status_channel_halt_net : std_logic;
  signal reinterpret9_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_5_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_5_event_tlast_missing_net : std_logic;
  signal reinterpret12_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_event_data_out_channel_halt_net : std_logic;
  signal ifft9_7_s_axis_config_tready_net : std_logic;
  signal ifft9_7_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_7_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_event_tlast_missing_net : std_logic;
  signal ifft9_6_s_axis_data_tready_net : std_logic;
  signal ifft9_7_m_axis_data_tvalid_net : std_logic;
  signal ifft9_7_event_frame_started_net : std_logic;
  signal ifft9_7_event_data_out_channel_halt_net : std_logic;
  signal ifft9_6_m_axis_data_tlast_net : std_logic;
  signal ifft9_6_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_event_frame_started_net : std_logic;
  signal ifft9_6_event_tlast_unexpected_net : std_logic;
  signal ifft9_6_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_s_axis_config_tready_net : std_logic;
  signal reinterpret11_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_event_status_channel_halt_net : std_logic;
  signal ifft9_7_s_axis_data_tready_net : std_logic;
  signal ifft9_7_m_axis_data_tlast_net : std_logic;
  signal ifft9_7_event_tlast_unexpected_net : std_logic;
  signal ifft9_7_event_tlast_missing_net : std_logic;
  signal ifft9_7_event_data_in_channel_halt_net : std_logic;
  signal ifft9_7_event_status_channel_halt_net : std_logic;
  signal reinterpret14_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_m_axis_data_tvalid_net : std_logic;
  signal reinterpret13_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_6_event_data_in_channel_halt_net : std_logic;
  signal reinterpret16_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_8_event_data_out_channel_halt_net : std_logic;
  signal ifft9_8_m_axis_data_tdata_xn_im_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_8_event_tlast_missing_net : std_logic;
  signal slice_real1_y_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_8_m_axis_data_tdata_xn_re_0_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_8_m_axis_data_tlast_net : std_logic;
  signal ifft9_8_event_frame_started_net : std_logic;
  signal ifft9_8_event_tlast_unexpected_net : std_logic;
  signal ifft9_8_s_axis_data_tready_net : std_logic;
  signal reinterpret15_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ifft9_8_s_axis_config_tready_net : std_logic;
  signal ifft9_8_event_status_channel_halt_net : std_logic;
  signal ifft9_8_m_axis_data_tvalid_net : std_logic;
  signal ifft9_8_event_data_in_channel_halt_net : std_logic;
  signal slice_imag1_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real7_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real8_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag8_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag7_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real6_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag5_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag6_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real3_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real4_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag3_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real2_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag4_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_real5_y_net : std_logic_vector( 16-1 downto 0 );
  signal slice_imag2_y_net : std_logic_vector( 16-1 downto 0 );
  signal valid_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out7_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out5_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out1_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo1_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out3_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal axi_fifo3_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo2_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo7_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal relational1_op_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal concat_ifft_out4_y_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal concat_ifft_out6_y_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret17_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal valid_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo6_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out_y_net : std_logic_vector( 32-1 downto 0 );
  signal ready_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo5_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out2_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo4_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal reinterpret18_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret19_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal axi_fifo_m_axis_tlast_net : std_logic;
  signal reinterpret28_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret26_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret29_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret24_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret31_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret27_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret25_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal config_valid_op_net : std_logic_vector( 1-1 downto 0 );
  signal reinterpret21_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret23_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret20_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal config_inv_op_net : std_logic_vector( 1-1 downto 0 );
  signal reinterpret22_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret30_output_port_net : std_logic_vector( 16-1 downto 0 );
begin
  m_tvalid <= valid_and_y_net;
  data_out0 <= concat_ifft_out_y_net;
  data_out1 <= concat_ifft_out1_y_net;
  data_out2 <= concat_ifft_out2_y_net;
  data_out3 <= concat_ifft_out3_y_net;
  data_out4 <= concat_ifft_out4_y_net;
  data_out5 <= concat_ifft_out5_y_net;
  data_out6 <= concat_ifft_out6_y_net;
  data_out7 <= concat_ifft_out7_y_net;
  s_tready <= ready_and_y_net;
  valid_y_net <= s_tvalid;
  axi_fifo_m_axis_tlast_net <= s_tlast;
  axi_fifo_m_axis_tdata_net <= data_in0;
  axi_fifo1_m_axis_tdata_net <= data_in1;
  axi_fifo2_m_axis_tdata_net <= data_in2;
  axi_fifo3_m_axis_tdata_net <= data_in3;
  axi_fifo4_m_axis_tdata_net <= data_in4;
  axi_fifo5_m_axis_tdata_net <= data_in5;
  axi_fifo6_m_axis_tdata_net <= data_in6;
  axi_fifo7_m_axis_tdata_net <= data_in7;
  reset_net <= reset;
  relational1_op_net <= m_tready;
  clk_net <= clk_1;
  ce_net <= ce_1;
  concat_ifft_out : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret_output_port_net,
    in1 => reinterpret17_output_port_net,
    y => concat_ifft_out_y_net
  );
  concat_ifft_out1 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret18_output_port_net,
    in1 => reinterpret19_output_port_net,
    y => concat_ifft_out1_y_net
  );
  concat_ifft_out2 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret20_output_port_net,
    in1 => reinterpret21_output_port_net,
    y => concat_ifft_out2_y_net
  );
  concat_ifft_out3 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret22_output_port_net,
    in1 => reinterpret23_output_port_net,
    y => concat_ifft_out3_y_net
  );
  concat_ifft_out4 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret24_output_port_net,
    in1 => reinterpret25_output_port_net,
    y => concat_ifft_out4_y_net
  );
  concat_ifft_out5 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret26_output_port_net,
    in1 => reinterpret27_output_port_net,
    y => concat_ifft_out5_y_net
  );
  concat_ifft_out6 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret28_output_port_net,
    in1 => reinterpret29_output_port_net,
    y => concat_ifft_out6_y_net
  );
  concat_ifft_out7 : entity xil_defaultlib.sysgen_concat_c6cdc55a8b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => reinterpret30_output_port_net,
    in1 => reinterpret31_output_port_net,
    y => concat_ifft_out7_y_net
  );
  config_inv : entity xil_defaultlib.sysgen_constant_7b70780946 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => config_inv_op_net
  );
  config_valid : entity xil_defaultlib.sysgen_constant_c0e515783d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => config_valid_op_net
  );
  ifft9_1 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret7_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret6_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_1_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_1_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_1_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_1_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_1_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_1_m_axis_data_tlast_net,
    event_frame_started => ifft9_1_event_frame_started_net,
    event_tlast_unexpected => ifft9_1_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_1_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_1_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_1_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_1_event_data_out_channel_halt_net
  );
  ifft9_2 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret2_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret1_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_2_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_2_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_2_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_2_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_2_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_2_m_axis_data_tlast_net,
    event_frame_started => ifft9_2_event_frame_started_net,
    event_tlast_unexpected => ifft9_2_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_2_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_2_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_2_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_2_event_data_out_channel_halt_net
  );
  ifft9_3 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret4_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret3_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_3_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_3_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_3_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_3_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_3_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_3_m_axis_data_tlast_net,
    event_frame_started => ifft9_3_event_frame_started_net,
    event_tlast_unexpected => ifft9_3_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_3_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_3_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_3_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_3_event_data_out_channel_halt_net
  );
  ifft9_4 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret8_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret5_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_4_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_4_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_4_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_4_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_4_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_4_m_axis_data_tlast_net,
    event_frame_started => ifft9_4_event_frame_started_net,
    event_tlast_unexpected => ifft9_4_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_4_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_4_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_4_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_4_event_data_out_channel_halt_net
  );
  ifft9_5 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret10_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret9_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_5_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_5_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_5_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_5_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_5_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_5_m_axis_data_tlast_net,
    event_frame_started => ifft9_5_event_frame_started_net,
    event_tlast_unexpected => ifft9_5_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_5_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_5_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_5_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_5_event_data_out_channel_halt_net
  );
  ifft9_6 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret12_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret11_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_6_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_6_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_6_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_6_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_6_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_6_m_axis_data_tlast_net,
    event_frame_started => ifft9_6_event_frame_started_net,
    event_tlast_unexpected => ifft9_6_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_6_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_6_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_6_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_6_event_data_out_channel_halt_net
  );
  ifft9_7 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret14_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret13_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_7_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_7_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_7_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_7_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_7_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_7_m_axis_data_tlast_net,
    event_frame_started => ifft9_7_event_frame_started_net,
    event_tlast_unexpected => ifft9_7_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_7_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_7_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_7_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_7_event_data_out_channel_halt_net
  );
  ifft9_8 : entity xil_defaultlib.xlfast_fourier_transform_7abfd82d4b83acad040db5e40ff2db69 
  port map (
    s_axis_config_tdata_scale_sch => scale_val_op_net,
    s_axis_config_tdata_fwd_inv => config_inv_op_net,
    s_axis_config_tvalid => config_valid_op_net(0),
    s_axis_data_tdata_xn_im_0 => reinterpret16_output_port_net,
    s_axis_data_tdata_xn_re_0 => reinterpret15_output_port_net,
    s_axis_data_tvalid => valid_y_net(0),
    s_axis_data_tlast => axi_fifo_m_axis_tlast_net,
    m_axis_data_tready => relational1_op_net(0),
    rst => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    s_axis_config_tready => ifft9_8_s_axis_config_tready_net,
    s_axis_data_tready => ifft9_8_s_axis_data_tready_net,
    m_axis_data_tdata_xn_im_0 => ifft9_8_m_axis_data_tdata_xn_im_0_net,
    m_axis_data_tdata_xn_re_0 => ifft9_8_m_axis_data_tdata_xn_re_0_net,
    m_axis_data_tvalid => ifft9_8_m_axis_data_tvalid_net,
    m_axis_data_tlast => ifft9_8_m_axis_data_tlast_net,
    event_frame_started => ifft9_8_event_frame_started_net,
    event_tlast_unexpected => ifft9_8_event_tlast_unexpected_net,
    event_tlast_missing => ifft9_8_event_tlast_missing_net,
    event_data_in_channel_halt => ifft9_8_event_data_in_channel_halt_net,
    event_status_channel_halt => ifft9_8_event_status_channel_halt_net,
    event_data_out_channel_halt => ifft9_8_event_data_out_channel_halt_net
  );
  logical : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => reset_net,
    y(0) => logical_y_net
  );
  ready_and : entity xil_defaultlib.sysgen_logical_e02a09ff57 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => ifft9_1_s_axis_data_tready_net,
    d1(0) => ifft9_2_s_axis_data_tready_net,
    d2(0) => ifft9_3_s_axis_data_tready_net,
    d3(0) => ifft9_4_s_axis_data_tready_net,
    d4(0) => ifft9_5_s_axis_data_tready_net,
    d5(0) => ifft9_6_s_axis_data_tready_net,
    d6(0) => ifft9_7_s_axis_data_tready_net,
    d7(0) => ifft9_8_s_axis_data_tready_net,
    y => ready_and_y_net
  );
  reinterpret : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_1_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret_output_port_net
  );
  reinterpret1 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real1_y_net,
    output_port => reinterpret1_output_port_net
  );
  reinterpret10 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag5_y_net,
    output_port => reinterpret10_output_port_net
  );
  reinterpret11 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real6_y_net,
    output_port => reinterpret11_output_port_net
  );
  reinterpret12 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag6_y_net,
    output_port => reinterpret12_output_port_net
  );
  reinterpret13 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real7_y_net,
    output_port => reinterpret13_output_port_net
  );
  reinterpret14 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag7_y_net,
    output_port => reinterpret14_output_port_net
  );
  reinterpret15 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real8_y_net,
    output_port => reinterpret15_output_port_net
  );
  reinterpret16 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag8_y_net,
    output_port => reinterpret16_output_port_net
  );
  reinterpret17 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_1_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret17_output_port_net
  );
  reinterpret18 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_2_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret18_output_port_net
  );
  reinterpret19 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_2_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret19_output_port_net
  );
  reinterpret2 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag1_y_net,
    output_port => reinterpret2_output_port_net
  );
  reinterpret20 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_3_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret20_output_port_net
  );
  reinterpret21 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_3_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret21_output_port_net
  );
  reinterpret22 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_4_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret22_output_port_net
  );
  reinterpret23 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_4_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret23_output_port_net
  );
  reinterpret24 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_5_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret24_output_port_net
  );
  reinterpret25 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_5_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret25_output_port_net
  );
  reinterpret26 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_6_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret26_output_port_net
  );
  reinterpret27 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_6_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret27_output_port_net
  );
  reinterpret28 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_7_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret28_output_port_net
  );
  reinterpret29 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_7_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret29_output_port_net
  );
  reinterpret3 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real3_y_net,
    output_port => reinterpret3_output_port_net
  );
  reinterpret30 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_8_m_axis_data_tdata_xn_im_0_net,
    output_port => reinterpret30_output_port_net
  );
  reinterpret31 : entity xil_defaultlib.sysgen_reinterpret_652da32474 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => ifft9_8_m_axis_data_tdata_xn_re_0_net,
    output_port => reinterpret31_output_port_net
  );
  reinterpret4 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag3_y_net,
    output_port => reinterpret4_output_port_net
  );
  reinterpret5 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real4_y_net,
    output_port => reinterpret5_output_port_net
  );
  reinterpret6 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real2_y_net,
    output_port => reinterpret6_output_port_net
  );
  reinterpret7 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag2_y_net,
    output_port => reinterpret7_output_port_net
  );
  reinterpret8 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_imag4_y_net,
    output_port => reinterpret8_output_port_net
  );
  reinterpret9 : entity xil_defaultlib.sysgen_reinterpret_5af9cb4f3b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => slice_real5_y_net,
    output_port => reinterpret9_output_port_net
  );
  scale_val : entity xil_defaultlib.sysgen_constant_1e6a64c3b6 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => scale_val_op_net
  );
  slice_imag1 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo1_m_axis_tdata_net,
    y => slice_imag1_y_net
  );
  slice_imag2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo_m_axis_tdata_net,
    y => slice_imag2_y_net
  );
  slice_imag3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo2_m_axis_tdata_net,
    y => slice_imag3_y_net
  );
  slice_imag4 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo3_m_axis_tdata_net,
    y => slice_imag4_y_net
  );
  slice_imag5 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo4_m_axis_tdata_net,
    y => slice_imag5_y_net
  );
  slice_imag6 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo5_m_axis_tdata_net,
    y => slice_imag6_y_net
  );
  slice_imag7 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo6_m_axis_tdata_net,
    y => slice_imag7_y_net
  );
  slice_imag8 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo7_m_axis_tdata_net,
    y => slice_imag8_y_net
  );
  slice_real1 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo1_m_axis_tdata_net,
    y => slice_real1_y_net
  );
  slice_real2 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo_m_axis_tdata_net,
    y => slice_real2_y_net
  );
  slice_real3 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo2_m_axis_tdata_net,
    y => slice_real3_y_net
  );
  slice_real4 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo3_m_axis_tdata_net,
    y => slice_real4_y_net
  );
  slice_real5 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo4_m_axis_tdata_net,
    y => slice_real5_y_net
  );
  slice_real6 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo5_m_axis_tdata_net,
    y => slice_real6_y_net
  );
  slice_real7 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo6_m_axis_tdata_net,
    y => slice_real7_y_net
  );
  slice_real8 : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 32,
    y_width => 16
  )
  port map (
    x => axi_fifo7_m_axis_tdata_net,
    y => slice_real8_y_net
  );
  valid_and : entity xil_defaultlib.sysgen_logical_e02a09ff57 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => ifft9_1_m_axis_data_tvalid_net,
    d1(0) => ifft9_2_m_axis_data_tvalid_net,
    d2(0) => ifft9_3_m_axis_data_tvalid_net,
    d3(0) => ifft9_4_m_axis_data_tvalid_net,
    d4(0) => ifft9_5_m_axis_data_tvalid_net,
    d5(0) => ifft9_6_m_axis_data_tvalid_net,
    d6(0) => ifft9_7_m_axis_data_tvalid_net,
    d7(0) => ifft9_8_m_axis_data_tvalid_net,
    y => valid_and_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Mem_DD/buf_rd_out
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_buf_rd_out is
  port (
    bank_rd_sel : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    data_in0_buf : in std_logic_vector( 32-1 downto 0 );
    data_in1_buf : in std_logic_vector( 32-1 downto 0 );
    data_in2_buf : in std_logic_vector( 32-1 downto 0 );
    data_in3_buf : in std_logic_vector( 32-1 downto 0 );
    data_in4_buf : in std_logic_vector( 32-1 downto 0 );
    data_in5_buf : in std_logic_vector( 32-1 downto 0 );
    data_in6_buf : in std_logic_vector( 32-1 downto 0 );
    data_in7_buf : in std_logic_vector( 32-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    data_out7 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out0 : out std_logic_vector( 32-1 downto 0 )
  );
end otfs_tx_buf_rd_out;
architecture structural of otfs_tx_buf_rd_out is 
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal bram2_2_buffering6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal delay_q_net : std_logic_vector( 1-1 downto 0 );
  signal logical5_y_net : std_logic_vector( 1-1 downto 0 );
begin
  data_out7 <= mux7_y_net;
  data_out6 <= mux6_y_net;
  data_out5 <= mux5_y_net;
  data_out4 <= mux4_y_net;
  data_out3 <= mux3_y_net;
  data_out2 <= mux2_y_net;
  data_out1 <= mux1_y_net;
  data_out0 <= mux_y_net;
  slice2_y_net <= bank_rd_sel;
  bram2_1_doutb_net <= data_in0;
  bram2_2_doutb_net <= data_in1;
  bram2_3_doutb_net <= data_in2;
  bram2_4_doutb_net <= data_in3;
  bram2_5_doutb_net <= data_in4;
  bram2_6_doutb_net <= data_in5;
  bram2_7_doutb_net <= data_in6;
  bram2_8_doutb_net <= data_in7;
  bram2_2_buffering_doutb_net <= data_in0_buf;
  bram2_2_buffering1_doutb_net <= data_in1_buf;
  bram2_2_buffering2_doutb_net <= data_in2_buf;
  bram2_2_buffering3_doutb_net <= data_in3_buf;
  bram2_2_buffering4_doutb_net <= data_in4_buf;
  bram2_2_buffering5_doutb_net <= data_in5_buf;
  bram2_2_buffering6_doutb_net <= data_in6_buf;
  bram2_2_buffering7_doutb_net <= data_in7_buf;
  clk_net <= clk_1;
  ce_net <= ce_1;
  delay : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => slice2_y_net,
    clk => clk_net,
    ce => ce_net,
    q => delay_q_net
  );
  logical5 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => delay_q_net,
    d1 => delay_q_net,
    y => logical5_y_net
  );
  mux : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering_doutb_net,
    d1 => bram2_1_doutb_net,
    y => mux_y_net
  );
  mux1 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering1_doutb_net,
    d1 => bram2_2_doutb_net,
    y => mux1_y_net
  );
  mux2 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering2_doutb_net,
    d1 => bram2_3_doutb_net,
    y => mux2_y_net
  );
  mux3 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering3_doutb_net,
    d1 => bram2_4_doutb_net,
    y => mux3_y_net
  );
  mux4 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering4_doutb_net,
    d1 => bram2_5_doutb_net,
    y => mux4_y_net
  );
  mux5 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering5_doutb_net,
    d1 => bram2_6_doutb_net,
    y => mux5_y_net
  );
  mux6 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering6_doutb_net,
    d1 => bram2_7_doutb_net,
    y => mux6_y_net
  );
  mux7 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering7_doutb_net,
    d1 => bram2_8_doutb_net,
    y => mux7_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Mem_DD
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_mem_dd is
  port (
    bank_wr_sel : in std_logic_vector( 1-1 downto 0 );
    bank_rd_sel : in std_logic_vector( 1-1 downto 0 );
    addra : in std_logic_vector( 11-1 downto 0 );
    global_wr_en : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    addr_rd : in std_logic_vector( 11-1 downto 0 );
    global_rd_en : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    data_out0 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out7 : out std_logic_vector( 32-1 downto 0 )
  );
end otfs_tx_mem_dd;
architecture structural of otfs_tx_mem_dd is 
  signal slice5_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal addr_write_counter_op_net : std_logic_vector( 11-1 downto 0 );
  signal slice_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice1_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal valid_can_write_y_net : std_logic_vector( 1-1 downto 0 );
  signal slice2_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal slice3_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal slice3_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice4_y_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal slice7_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal slice6_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal logical_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal dinb1_op_net : std_logic_vector( 32-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical3_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal web_op_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal address_reorder_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal bram2_2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_1_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering1_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical1_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical4_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering2_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering4_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering6_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering3_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_4_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering7_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_3_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_7_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
begin
  data_out0 <= mux_y_net;
  data_out1 <= mux1_y_net;
  data_out2 <= mux2_y_net;
  data_out3 <= mux3_y_net;
  data_out4 <= mux4_y_net;
  data_out5 <= mux5_y_net;
  data_out6 <= mux6_y_net;
  data_out7 <= mux7_y_net;
  slice3_y_net_x0 <= bank_wr_sel;
  slice2_y_net_x0 <= bank_rd_sel;
  addr_write_counter_op_net <= addra;
  valid_can_write_y_net <= global_wr_en;
  slice_y_net <= data_in0;
  slice1_y_net <= data_in1;
  slice2_y_net <= data_in2;
  slice3_y_net <= data_in3;
  slice4_y_net <= data_in4;
  slice5_y_net <= data_in5;
  slice6_y_net <= data_in6;
  slice7_y_net <= data_in7;
  reset_net <= reset;
  address_reorder_out_x0_net <= addr_rd;
  logical_y_net <= global_rd_en;
  clk_net <= clk_1;
  ce_net <= ce_1;
  buf_rd_out : entity xil_defaultlib.otfs_tx_buf_rd_out 
  port map (
    bank_rd_sel => slice2_y_net_x0,
    data_in0 => bram2_1_doutb_net,
    data_in1 => bram2_2_doutb_net,
    data_in2 => bram2_3_doutb_net,
    data_in3 => bram2_4_doutb_net,
    data_in4 => bram2_5_doutb_net,
    data_in5 => bram2_6_doutb_net,
    data_in6 => bram2_7_doutb_net,
    data_in7 => bram2_8_doutb_net,
    data_in0_buf => bram2_2_buffering_doutb_net,
    data_in1_buf => bram2_2_buffering1_doutb_net,
    data_in2_buf => bram2_2_buffering2_doutb_net,
    data_in3_buf => bram2_2_buffering3_doutb_net,
    data_in4_buf => bram2_2_buffering4_doutb_net,
    data_in5_buf => bram2_2_buffering5_doutb_net,
    data_in6_buf => bram2_2_buffering6_doutb_net,
    data_in7_buf => bram2_2_buffering7_doutb_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    data_out7 => mux7_y_net,
    data_out6 => mux6_y_net,
    data_out5 => mux5_y_net,
    data_out4 => mux4_y_net,
    data_out3 => mux3_y_net,
    data_out2 => mux2_y_net,
    data_out1 => mux1_y_net,
    data_out0 => mux_y_net
  );
  bram2_1 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_1_douta_net,
    doutb => bram2_1_doutb_net
  );
  bram2_2 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice1_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_douta_net,
    doutb => bram2_2_doutb_net
  );
  bram2_2_buffering : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering_douta_net,
    doutb => bram2_2_buffering_doutb_net
  );
  bram2_2_buffering1 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice1_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering1_douta_net,
    doutb => bram2_2_buffering1_doutb_net
  );
  bram2_2_buffering2 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice2_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering2_douta_net,
    doutb => bram2_2_buffering2_doutb_net
  );
  bram2_2_buffering3 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice3_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering3_douta_net,
    doutb => bram2_2_buffering3_doutb_net
  );
  bram2_2_buffering4 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice4_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering4_douta_net,
    doutb => bram2_2_buffering4_doutb_net
  );
  bram2_2_buffering5 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice5_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering5_douta_net,
    doutb => bram2_2_buffering5_doutb_net
  );
  bram2_2_buffering6 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice6_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering6_douta_net,
    doutb => bram2_2_buffering6_doutb_net
  );
  bram2_2_buffering7 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice7_y_net,
    wea => logical1_y_net,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering7_douta_net,
    doutb => bram2_2_buffering7_doutb_net
  );
  bram2_3 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice2_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_3_douta_net,
    doutb => bram2_3_doutb_net
  );
  bram2_4 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice3_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_4_douta_net,
    doutb => bram2_4_doutb_net
  );
  bram2_5 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice4_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_5_douta_net,
    doutb => bram2_5_doutb_net
  );
  bram2_6 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice5_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_6_douta_net,
    doutb => bram2_6_doutb_net
  );
  bram2_7 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice6_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_7_douta_net,
    doutb => bram2_7_doutb_net
  );
  bram2_8 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => addr_write_counter_op_net,
    dina => slice7_y_net,
    wea => logical_y_net_x0,
    addrb => address_reorder_out_x0_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_8_douta_net,
    doutb => bram2_8_doutb_net
  );
  logical : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_can_write_y_net,
    d1 => logical2_y_net,
    y => logical_y_net_x0
  );
  logical1 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_can_write_y_net,
    d1 => slice3_y_net_x0,
    y => logical1_y_net
  );
  logical2 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => slice3_y_net_x0,
    d1 => slice3_y_net_x0,
    y => logical2_y_net
  );
  logical3 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => logical6_y_net,
    y => logical3_y_net
  );
  logical4 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => slice2_y_net_x0,
    y => logical4_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => slice2_y_net_x0,
    d1 => slice2_y_net_x0,
    y => logical6_y_net
  );
  dinb1 : entity xil_defaultlib.sysgen_constant_6354fb532b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => dinb1_op_net
  );
  web : entity xil_defaultlib.sysgen_constant_7b70780946 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => web_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Mem_DT/buf_rd_out
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_buf_rd_out_x0 is
  port (
    bank_rd_sel : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    data_in0_buf : in std_logic_vector( 32-1 downto 0 );
    data_in1_buf : in std_logic_vector( 32-1 downto 0 );
    data_in2_buf : in std_logic_vector( 32-1 downto 0 );
    data_in3_buf : in std_logic_vector( 32-1 downto 0 );
    data_in4_buf : in std_logic_vector( 32-1 downto 0 );
    data_in5_buf : in std_logic_vector( 32-1 downto 0 );
    data_in6_buf : in std_logic_vector( 32-1 downto 0 );
    data_in7_buf : in std_logic_vector( 32-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    data_out7 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out0 : out std_logic_vector( 32-1 downto 0 )
  );
end otfs_tx_buf_rd_out_x0;
architecture structural of otfs_tx_buf_rd_out_x0 is 
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal delay_q_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal logical5_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal clk_net : std_logic;
  signal bram2_2_buffering7_doutb_net : std_logic_vector( 32-1 downto 0 );
begin
  data_out7 <= mux7_y_net;
  data_out6 <= mux6_y_net;
  data_out5 <= mux5_y_net;
  data_out4 <= mux4_y_net;
  data_out3 <= mux3_y_net;
  data_out2 <= mux2_y_net;
  data_out1 <= mux1_y_net;
  data_out0 <= mux_y_net;
  slice2_y_net <= bank_rd_sel;
  bram2_1_doutb_net <= data_in0;
  bram2_2_doutb_net <= data_in1;
  bram2_3_doutb_net <= data_in2;
  bram2_4_doutb_net <= data_in3;
  bram2_5_doutb_net <= data_in4;
  bram2_6_doutb_net <= data_in5;
  bram2_7_doutb_net <= data_in6;
  bram2_8_doutb_net <= data_in7;
  bram2_2_buffering_doutb_net <= data_in0_buf;
  bram2_2_buffering1_doutb_net <= data_in1_buf;
  bram2_2_buffering2_doutb_net <= data_in2_buf;
  bram2_2_buffering3_doutb_net <= data_in3_buf;
  bram2_2_buffering4_doutb_net <= data_in4_buf;
  bram2_2_buffering5_doutb_net <= data_in5_buf;
  bram2_2_buffering6_doutb_net <= data_in6_buf;
  bram2_2_buffering7_doutb_net <= data_in7_buf;
  clk_net <= clk_1;
  ce_net <= ce_1;
  delay : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => slice2_y_net,
    clk => clk_net,
    ce => ce_net,
    q => delay_q_net
  );
  logical5 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => delay_q_net,
    d1 => delay_q_net,
    y => logical5_y_net
  );
  mux : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering_doutb_net,
    d1 => bram2_1_doutb_net,
    y => mux_y_net
  );
  mux1 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering1_doutb_net,
    d1 => bram2_2_doutb_net,
    y => mux1_y_net
  );
  mux2 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering2_doutb_net,
    d1 => bram2_3_doutb_net,
    y => mux2_y_net
  );
  mux3 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering3_doutb_net,
    d1 => bram2_4_doutb_net,
    y => mux3_y_net
  );
  mux4 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering4_doutb_net,
    d1 => bram2_5_doutb_net,
    y => mux4_y_net
  );
  mux5 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering5_doutb_net,
    d1 => bram2_6_doutb_net,
    y => mux5_y_net
  );
  mux6 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering6_doutb_net,
    d1 => bram2_7_doutb_net,
    y => mux6_y_net
  );
  mux7 : entity xil_defaultlib.sysgen_mux_eaa30f5dae 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => logical5_y_net,
    d0 => bram2_2_buffering7_doutb_net,
    d1 => bram2_8_doutb_net,
    y => mux7_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Mem_DT
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_mem_dt is
  port (
    bank_wr_sel : in std_logic_vector( 1-1 downto 0 );
    bank_rd_sel : in std_logic_vector( 1-1 downto 0 );
    addra : in std_logic_vector( 11-1 downto 0 );
    global_wr_en : in std_logic_vector( 1-1 downto 0 );
    data_in0 : in std_logic_vector( 32-1 downto 0 );
    data_in1 : in std_logic_vector( 32-1 downto 0 );
    data_in2 : in std_logic_vector( 32-1 downto 0 );
    data_in3 : in std_logic_vector( 32-1 downto 0 );
    data_in4 : in std_logic_vector( 32-1 downto 0 );
    data_in5 : in std_logic_vector( 32-1 downto 0 );
    data_in6 : in std_logic_vector( 32-1 downto 0 );
    data_in7 : in std_logic_vector( 32-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    global_rd_en : in std_logic_vector( 1-1 downto 0 );
    addr_rd : in std_logic_vector( 11-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    data_out0 : out std_logic_vector( 32-1 downto 0 );
    data_out1 : out std_logic_vector( 32-1 downto 0 );
    data_out2 : out std_logic_vector( 32-1 downto 0 );
    data_out3 : out std_logic_vector( 32-1 downto 0 );
    data_out4 : out std_logic_vector( 32-1 downto 0 );
    data_out5 : out std_logic_vector( 32-1 downto 0 );
    data_out6 : out std_logic_vector( 32-1 downto 0 );
    data_out7 : out std_logic_vector( 32-1 downto 0 )
  );
end otfs_tx_mem_dt;
architecture structural of otfs_tx_mem_dt is 
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice3_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out2_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_1_douta_net : std_logic_vector( 32-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal logical_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out_y_net : std_logic_vector( 32-1 downto 0 );
  signal dinb1_op_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering1_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bitbasher_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal clk_net : std_logic;
  signal bram2_3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out5_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal addr_read_bram3_op_net : std_logic_vector( 11-1 downto 0 );
  signal bram2_2_buffering7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal valid_not_zp_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_7_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out4_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out6_y_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering2_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering3_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering6_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal ce_net : std_logic;
  signal bram2_4_doutb_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out7_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out3_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out1_y_net : std_logic_vector( 32-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal web_op_net : std_logic_vector( 1-1 downto 0 );
  signal logical1_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical4_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical3_y_net : std_logic_vector( 1-1 downto 0 );
  signal bram2_2_buffering1_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering5_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering4_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering2_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering3_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_3_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering6_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_4_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_2_buffering7_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_5_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_7_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_6_douta_net : std_logic_vector( 32-1 downto 0 );
  signal bram2_8_douta_net : std_logic_vector( 32-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
begin
  data_out0 <= mux_y_net;
  data_out1 <= mux1_y_net;
  data_out2 <= mux2_y_net;
  data_out3 <= mux3_y_net;
  data_out4 <= mux4_y_net;
  data_out5 <= mux5_y_net;
  data_out6 <= mux6_y_net;
  data_out7 <= mux7_y_net;
  slice3_y_net <= bank_wr_sel;
  slice2_y_net <= bank_rd_sel;
  bitbasher_out_x0_net <= addra;
  valid_not_zp_y_net <= global_wr_en;
  concat_ifft_out_y_net <= data_in0;
  concat_ifft_out1_y_net <= data_in1;
  concat_ifft_out2_y_net <= data_in2;
  concat_ifft_out3_y_net <= data_in3;
  concat_ifft_out4_y_net <= data_in4;
  concat_ifft_out5_y_net <= data_in5;
  concat_ifft_out6_y_net <= data_in6;
  concat_ifft_out7_y_net <= data_in7;
  reset_net <= reset;
  logical_y_net <= global_rd_en;
  addr_read_bram3_op_net <= addr_rd;
  clk_net <= clk_1;
  ce_net <= ce_1;
  buf_rd_out : entity xil_defaultlib.otfs_tx_buf_rd_out_x0 
  port map (
    bank_rd_sel => slice2_y_net,
    data_in0 => bram2_1_doutb_net,
    data_in1 => bram2_2_doutb_net,
    data_in2 => bram2_3_doutb_net,
    data_in3 => bram2_4_doutb_net,
    data_in4 => bram2_5_doutb_net,
    data_in5 => bram2_6_doutb_net,
    data_in6 => bram2_7_doutb_net,
    data_in7 => bram2_8_doutb_net,
    data_in0_buf => bram2_2_buffering_doutb_net,
    data_in1_buf => bram2_2_buffering1_doutb_net,
    data_in2_buf => bram2_2_buffering2_doutb_net,
    data_in3_buf => bram2_2_buffering3_doutb_net,
    data_in4_buf => bram2_2_buffering4_doutb_net,
    data_in5_buf => bram2_2_buffering5_doutb_net,
    data_in6_buf => bram2_2_buffering6_doutb_net,
    data_in7_buf => bram2_2_buffering7_doutb_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    data_out7 => mux7_y_net,
    data_out6 => mux6_y_net,
    data_out5 => mux5_y_net,
    data_out4 => mux4_y_net,
    data_out3 => mux3_y_net,
    data_out2 => mux2_y_net,
    data_out1 => mux1_y_net,
    data_out0 => mux_y_net
  );
  bram2_1 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_1_douta_net,
    doutb => bram2_1_doutb_net
  );
  bram2_2 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out1_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_douta_net,
    doutb => bram2_2_doutb_net
  );
  bram2_2_buffering : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering_douta_net,
    doutb => bram2_2_buffering_doutb_net
  );
  bram2_2_buffering1 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out1_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering1_douta_net,
    doutb => bram2_2_buffering1_doutb_net
  );
  bram2_2_buffering2 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out2_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering2_douta_net,
    doutb => bram2_2_buffering2_doutb_net
  );
  bram2_2_buffering3 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out3_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering3_douta_net,
    doutb => bram2_2_buffering3_doutb_net
  );
  bram2_2_buffering4 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out4_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering4_douta_net,
    doutb => bram2_2_buffering4_doutb_net
  );
  bram2_2_buffering5 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out5_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering5_douta_net,
    doutb => bram2_2_buffering5_doutb_net
  );
  bram2_2_buffering6 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out6_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering6_douta_net,
    doutb => bram2_2_buffering6_doutb_net
  );
  bram2_2_buffering7 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out7_y_net,
    wea => logical1_y_net,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical4_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_2_buffering7_douta_net,
    doutb => bram2_2_buffering7_doutb_net
  );
  bram2_3 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out2_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_3_douta_net,
    doutb => bram2_3_doutb_net
  );
  bram2_4 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out3_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_4_douta_net,
    doutb => bram2_4_doutb_net
  );
  bram2_5 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out4_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_5_douta_net,
    doutb => bram2_5_doutb_net
  );
  bram2_6 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out5_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_6_douta_net,
    doutb => bram2_6_doutb_net
  );
  bram2_7 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out6_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_7_douta_net,
    doutb => bram2_7_doutb_net
  );
  bram2_8 : entity xil_defaultlib.otfs_tx_xltdpram 
  generic map (
    addr_width_a => 11,
    addr_width_b => 11,
    clocking_mode => "common_clock",
    data_width_a => 32,
    data_width_b => 32,
    latency => 1,
    mem_init_file => "xpm_f79b36_vivado.mem",
    mem_size => 65536,
    mem_type => "block",
    read_reset_a => "0",
    read_reset_b => "0",
    write_mode_a => "write_first",
    write_mode_b => "write_first"
  )
  port map (
    ena => "1",
    addra => bitbasher_out_x0_net,
    dina => concat_ifft_out7_y_net,
    wea => logical_y_net_x0,
    addrb => addr_read_bram3_op_net,
    dinb => dinb1_op_net,
    web => web_op_net,
    rsta => reset_net,
    rstb => reset_net,
    enb => logical3_y_net,
    a_clk => clk_net,
    a_ce => ce_net,
    b_clk => clk_net,
    b_ce => ce_net,
    douta => bram2_8_douta_net,
    doutb => bram2_8_doutb_net
  );
  logical : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_not_zp_y_net,
    d1 => logical2_y_net,
    y => logical_y_net_x0
  );
  logical1 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => valid_not_zp_y_net,
    d1 => slice3_y_net,
    y => logical1_y_net
  );
  logical2 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => slice3_y_net,
    d1 => slice3_y_net,
    y => logical2_y_net
  );
  logical3 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => logical6_y_net,
    y => logical3_y_net
  );
  logical4 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical_y_net,
    d1 => slice2_y_net,
    y => logical4_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => slice2_y_net,
    d1 => slice2_y_net,
    y => logical6_y_net
  );
  dinb1 : entity xil_defaultlib.sysgen_constant_6354fb532b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => dinb1_op_net
  );
  web : entity xil_defaultlib.sysgen_constant_7b70780946 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => web_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Pilot_Data_Ctrl
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_pilot_data_ctrl is
  port (
    reset : in std_logic_vector( 1-1 downto 0 );
    data_valid : in std_logic_vector( 1-1 downto 0 );
    pilot_end : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    data_wr : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_pilot_data_ctrl;
architecture structural of otfs_tx_pilot_data_ctrl is 
  signal cast_to_bool_y_net : std_logic_vector( 1-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal data_tvalid_net : std_logic_vector( 1-1 downto 0 );
  signal pilot2_op_net : std_logic_vector( 1-1 downto 0 );
  signal data_and_ready_y_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal ce_net : std_logic;
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
  signal constant_op_net : std_logic_vector( 11-1 downto 0 );
  signal pilot_counter_op_net : std_logic_vector( 1-1 downto 0 );
  signal logical1_y_net : std_logic_vector( 1-1 downto 0 );
  signal data_counter_op_net : std_logic_vector( 11-1 downto 0 );
begin
  data_wr <= cast_to_bool_y_net;
  reset_net <= reset;
  data_tvalid_net <= data_valid;
  pilot2_op_net <= pilot_end;
  data_and_ready_y_net <= m_ready;
  clk_net <= clk_1;
  ce_net <= ce_1;
  constant_x0 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant_op_net
  );
  logical : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => relational_op_net,
    y => logical_y_net
  );
  logical1 : entity xil_defaultlib.sysgen_logical_8f177e10fd 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => cast_to_bool_y_net,
    d1 => data_tvalid_net,
    d2 => data_and_ready_y_net,
    y => logical1_y_net
  );
  relational : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => data_counter_op_net,
    b => constant_op_net,
    op => relational_op_net
  );
  cast_to_bool : entity xil_defaultlib.otfs_tx_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 0,
    x_width => 1,
    y_width => 1
  )
  port map (
    x => pilot_counter_op_net,
    y => cast_to_bool_y_net
  );
  data_counter : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => reset_net,
    en => logical1_y_net,
    clk => clk_net,
    ce => ce_net,
    op => data_counter_op_net
  );
  pilot_counter : entity xil_defaultlib.sysgen_counter_d9cc763c78 
  port map (
    clr => '0',
    rst => logical_y_net,
    en => pilot2_op_net,
    clk => clk_net,
    ce => ce_net,
    op => pilot_counter_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/Pilot_Insertion
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_pilot_insertion is
  port (
    data_valid : in std_logic_vector( 1-1 downto 0 );
    s_data : in std_logic_vector( 256-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    data_wr : in std_logic_vector( 1-1 downto 0 );
    m_ready : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_valid : out std_logic_vector( 1-1 downto 0 );
    m_data : out std_logic_vector( 256-1 downto 0 );
    pilot_end : out std_logic_vector( 1-1 downto 0 );
    s_ready : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_pilot_insertion;
architecture structural of otfs_tx_pilot_insertion is 
  signal rom6_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom2_data_net : std_logic_vector( 32-1 downto 0 );
  signal data_wr_valid_y_net : std_logic_vector( 1-1 downto 0 );
  signal rom4_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom3_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom5_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom7_data_net : std_logic_vector( 32-1 downto 0 );
  signal cast_to_bool_y_net : std_logic_vector( 1-1 downto 0 );
  signal data_tvalid_net : std_logic_vector( 1-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal rel_can_write_op_net : std_logic_vector( 1-1 downto 0 );
  signal data_and_ready_y_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal s_tdata_net : std_logic_vector( 256-1 downto 0 );
  signal valid_or_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux_y_net : std_logic_vector( 256-1 downto 0 );
  signal pilot2_op_net : std_logic_vector( 1-1 downto 0 );
  signal ce_net : std_logic;
  signal logical5_y_net : std_logic;
  signal register_q_net : std_logic_vector( 1-1 downto 0 );
  signal delay1_q_net : std_logic_vector( 1-1 downto 0 );
  signal logical4_y_net : std_logic;
  signal fifo_dout_net : std_logic_vector( 256-1 downto 0 );
  signal fifo_full_net : std_logic;
  signal fifo_empty_net : std_logic;
  signal logical3_y_net : std_logic_vector( 1-1 downto 0 );
  signal delay_q_net : std_logic_vector( 1-1 downto 0 );
  signal pilot_concat_y_net : std_logic_vector( 256-1 downto 0 );
  signal logical9_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal fifo_af_net : std_logic;
  signal pilot_counter_op_net : std_logic_vector( 11-1 downto 0 );
  signal rom_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom1_data_net : std_logic_vector( 32-1 downto 0 );
  signal rom_counter_op_net : std_logic_vector( 11-1 downto 0 );
  signal end_addr1_op_net : std_logic_vector( 11-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal pilot_wr_y_net : std_logic_vector( 1-1 downto 0 );
  signal logical8_y_net : std_logic_vector( 1-1 downto 0 );
begin
  m_valid <= valid_or_y_net;
  m_data <= mux_y_net;
  pilot_end <= pilot2_op_net;
  s_ready <= data_and_ready_y_net;
  data_tvalid_net <= data_valid;
  s_tdata_net <= s_data;
  reset_net <= reset;
  cast_to_bool_y_net <= data_wr;
  rel_can_write_op_net <= m_ready;
  clk_net <= clk_1;
  ce_net <= ce_1;
  delay : entity xil_defaultlib.otfs_tx_xldelay 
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
    q => delay_q_net
  );
  delay1 : entity xil_defaultlib.otfs_tx_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 1
  )
  port map (
    en => '1',
    rst => '0',
    d => delay_q_net,
    clk => clk_net,
    ce => ce_net,
    q => delay1_q_net
  );
  fifo : entity xil_defaultlib.otfs_tx_xlfifogen_u 
  generic map (
    core_name0 => "otfs_tx_fifo_generator_i0",
    data_count_width => 5,
    data_width => 256,
    extra_registers => 1,
    has_ae => 0,
    has_af => 1,
    has_rst => true,
    ignore_din_for_gcd => false,
    percent_full_width => 1
  )
  port map (
    en => '1',
    din => pilot_concat_y_net,
    we => logical4_y_net,
    re => logical5_y_net,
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
  logical2 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => register_q_net,
    d1 => register_q_net,
    y => logical2_y_net
  );
  logical3 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0(0) => fifo_empty_net,
    d1(0) => fifo_empty_net,
    y => logical3_y_net
  );
  logical4 : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical2_y_net,
    d1 => logical9_y_net,
    y(0) => logical4_y_net
  );
  logical5 : entity xil_defaultlib.sysgen_logical_7d894e9212 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => rel_can_write_op_net,
    d1 => logical3_y_net,
    d2 => logical6_y_net,
    d3 => pilot_wr_y_net,
    y(0) => logical5_y_net
  );
  logical6 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => reset_net,
    y => logical6_y_net
  );
  logical8 : entity xil_defaultlib.sysgen_logical_1c84248297 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => delay_q_net,
    d1 => delay1_q_net,
    d2 => reset_net,
    y => logical8_y_net
  );
  logical9 : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => logical8_y_net,
    d1 => logical8_y_net,
    y => logical9_y_net
  );
  mux : entity xil_defaultlib.sysgen_mux_29f9f5314e 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    sel => cast_to_bool_y_net,
    d0 => fifo_dout_net,
    d1 => s_tdata_net,
    y => mux_y_net
  );
  pilot2 : entity xil_defaultlib.sysgen_relational_1ed2c5637d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => end_addr1_op_net,
    b => pilot_counter_op_net,
    op => pilot2_op_net
  );
  rom : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i0",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom_data_net
  );
  rom1 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom1_data_net
  );
  rom2 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom2_data_net
  );
  rom3 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom3_data_net
  );
  rom4 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom4_data_net
  );
  rom5 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom5_data_net
  );
  rom6 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom6_data_net
  );
  rom7 : entity xil_defaultlib.otfs_tx_xlsprom_dist 
  generic map (
    addr_width => 11,
    c_address_width => 11,
    c_width => 32,
    core_name0 => "otfs_tx_dist_mem_gen_i1",
    latency => 0
  )
  port map (
    en => "1",
    addr => rom_counter_op_net,
    clk => clk_net,
    ce => ce_net,
    data => rom7_data_net
  );
  register_x0 : entity xil_defaultlib.otfs_tx_xlregister 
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
  data_and_ready : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => rel_can_write_op_net,
    d1 => cast_to_bool_y_net,
    y => data_and_ready_y_net
  );
  data_wr_valid : entity xil_defaultlib.sysgen_logical_69ddad7937 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => data_tvalid_net,
    d1 => cast_to_bool_y_net,
    y => data_wr_valid_y_net
  );
  end_addr1 : entity xil_defaultlib.sysgen_constant_8317625a98 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => end_addr1_op_net
  );
  pilot_concat : entity xil_defaultlib.sysgen_concat_7d7e885216 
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
    y => pilot_concat_y_net
  );
  pilot_counter : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => reset_net,
    en(0) => logical5_y_net,
    clk => clk_net,
    ce => ce_net,
    op => pilot_counter_op_net
  );
  pilot_wr : entity xil_defaultlib.sysgen_logical_eda83f758c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => cast_to_bool_y_net,
    d1 => cast_to_bool_y_net,
    y => pilot_wr_y_net
  );
  rom_counter : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 2047,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i2",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 11
  )
  port map (
    clr => '0',
    rst => reset_net,
    en(0) => logical4_y_net,
    clk => clk_net,
    ce => ce_net,
    op => rom_counter_op_net
  );
  valid_or : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => data_wr_valid_y_net,
    d1(0) => logical5_y_net,
    y => valid_or_y_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx/ZP_ctrl
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_zp_ctrl is
  port (
    reset : in std_logic_vector( 1-1 downto 0 );
    rd_en : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    is_zp : out std_logic_vector( 1-1 downto 0 )
  );
end otfs_tx_zp_ctrl;
architecture structural of otfs_tx_zp_ctrl is 
  signal m1_op_net : std_logic_vector( 6-1 downto 0 );
  signal counter_7_val1_op_net : std_logic_vector( 1-1 downto 0 );
  signal zp_length1_op_net : std_logic_vector( 3-1 downto 0 );
  signal zp_counter1_op_net : std_logic_vector( 3-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal counter_m_data1_op_net : std_logic_vector( 6-1 downto 0 );
  signal reg_1_q_net : std_logic_vector( 1-1 downto 0 );
  signal ce_net : std_logic;
  signal constant2_op_net : std_logic_vector( 1-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal clk_net : std_logic;
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal zp_end1_op_net : std_logic_vector( 1-1 downto 0 );
begin
  is_zp <= reg_1_q_net;
  reset_net <= reset;
  logical_y_net <= rd_en;
  clk_net <= clk_1;
  ce_net <= ce_1;
  constant2 : entity xil_defaultlib.sysgen_constant_c0e515783d 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => constant2_op_net
  );
  counter_m_data1 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 63,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i3",
    count_limited => 0,
    op_arith => xlUnsigned,
    op_width => 6
  )
  port map (
    clr => '0',
    rst => reset_net,
    en => logical_y_net,
    clk => clk_net,
    ce => ce_net,
    op => counter_m_data1_op_net
  );
  logical2 : entity xil_defaultlib.sysgen_logical_92b3bbbc00 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    d0 => reset_net,
    d1 => zp_end1_op_net,
    y => logical2_y_net
  );
  m1 : entity xil_defaultlib.sysgen_constant_1891882f11 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => m1_op_net
  );
  reg_1 : entity xil_defaultlib.otfs_tx_xlregister 
  generic map (
    d_width => 1,
    init_value => b"0"
  )
  port map (
    d => constant2_op_net,
    rst => logical2_y_net,
    en => counter_7_val1_op_net,
    clk => clk_net,
    ce => ce_net,
    q => reg_1_q_net
  );
  zp_counter1 : entity xil_defaultlib.otfs_tx_xlcounter_limit 
  generic map (
    cnt_15_0 => 4,
    cnt_31_16 => 0,
    cnt_47_32 => 0,
    cnt_63_48 => 0,
    core_name0 => "otfs_tx_c_counter_binary_v12_0_i4",
    count_limited => 1,
    op_arith => xlUnsigned,
    op_width => 3
  )
  port map (
    clr => '0',
    rst => logical2_y_net,
    en => reg_1_q_net,
    clk => clk_net,
    ce => ce_net,
    op => zp_counter1_op_net
  );
  zp_end1 : entity xil_defaultlib.sysgen_relational_dc27b99d4c 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => zp_counter1_op_net,
    b => zp_length1_op_net,
    op => zp_end1_op_net
  );
  zp_length1 : entity xil_defaultlib.sysgen_constant_5f07305533 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => zp_length1_op_net
  );
  counter_7_val1 : entity xil_defaultlib.sysgen_relational_d006e93f0b 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    a => counter_m_data1_op_net,
    b => m1_op_net,
    op => counter_7_val1_op_net
  );
end structural;
-- Generated from Simulink block OTFS_4_maxfreq/OTFS_Tx_struct
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_struct is
  port (
    data_tvalid : in std_logic_vector( 1-1 downto 0 );
    digital_gain : in std_logic_vector( 16-1 downto 0 );
    m_tready : in std_logic_vector( 1-1 downto 0 );
    reset : in std_logic_vector( 1-1 downto 0 );
    s_tdata : in std_logic_vector( 256-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    m_tdata : out std_logic_vector( 256-1 downto 0 );
    m_tvalid : out std_logic_vector( 1-1 downto 0 );
    s_tready : out std_logic_vector( 1-1 downto 0 );
    dac_im_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out0 : out std_logic_vector( 16-1 downto 0 );
    dac_re_out7 : out std_logic_vector( 16-1 downto 0 )
  );
end otfs_tx_struct;
architecture structural of otfs_tx_struct is 
  signal data_tvalid_net : std_logic_vector( 1-1 downto 0 );
  signal concat_y_net : std_logic_vector( 256-1 downto 0 );
  signal reinterpret4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal reinterpret3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal clk_net : std_logic;
  signal rel_can_read_op_net : std_logic_vector( 1-1 downto 0 );
  signal slice3_y_net_x1 : std_logic_vector( 1-1 downto 0 );
  signal slice2_y_net_x1 : std_logic_vector( 1-1 downto 0 );
  signal data_and_ready_y_net : std_logic_vector( 1-1 downto 0 );
  signal ce_net : std_logic;
  signal rel_can_write_op_net : std_logic_vector( 1-1 downto 0 );
  signal digital_gain_net : std_logic_vector( 16-1 downto 0 );
  signal m_tready_net : std_logic_vector( 1-1 downto 0 );
  signal delay_q_net : std_logic_vector( 1-1 downto 0 );
  signal reset_net : std_logic_vector( 1-1 downto 0 );
  signal s_tdata_net : std_logic_vector( 256-1 downto 0 );
  signal reinterpret5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo5_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal logical_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal mux1_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal ready_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal slice4_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal logical2_y_net : std_logic_vector( 1-1 downto 0 );
  signal valid_can_write_y_net : std_logic_vector( 1-1 downto 0 );
  signal valid_and_y_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out4_y_net : std_logic_vector( 32-1 downto 0 );
  signal not_zp1_y_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo_m_axis_tlast_net : std_logic;
  signal mux4_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux5_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal slice3_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal slice5_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux6_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal mux_y_net_x1 : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out5_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out6_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net : std_logic_vector( 32-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo1_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo3_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo2_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal relational1_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 32-1 downto 0 );
  signal address_reorder_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal mux_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal mux3_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal mux4_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal mux7_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal slice_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net : std_logic_vector( 32-1 downto 0 );
  signal axi_fifo4_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal slice3_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice6_y_net : std_logic_vector( 32-1 downto 0 );
  signal addr_read_bram3_op_net : std_logic_vector( 11-1 downto 0 );
  signal mux5_y_net : std_logic_vector( 32-1 downto 0 );
  signal relational_op_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo7_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal slice7_y_net : std_logic_vector( 32-1 downto 0 );
  signal wr_end_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux6_y_net : std_logic_vector( 32-1 downto 0 );
  signal valid_y_net : std_logic_vector( 1-1 downto 0 );
  signal wr_end_rst_y_net : std_logic_vector( 1-1 downto 0 );
  signal mux2_y_net_x0 : std_logic_vector( 32-1 downto 0 );
  signal addr_write_counter_op_net : std_logic_vector( 11-1 downto 0 );
  signal logical6_y_net : std_logic_vector( 1-1 downto 0 );
  signal reg_1_q_net : std_logic_vector( 1-1 downto 0 );
  signal delay1_q_net : std_logic_vector( 1-1 downto 0 );
  signal axi_fifo6_m_axis_tdata_net : std_logic_vector( 32-1 downto 0 );
  signal slice1_y_net : std_logic_vector( 32-1 downto 0 );
  signal valid_or_y_net : std_logic_vector( 1-1 downto 0 );
  signal bitbasher_out_x0_net : std_logic_vector( 11-1 downto 0 );
  signal mux_y_net : std_logic_vector( 256-1 downto 0 );
  signal logical_y_net : std_logic_vector( 1-1 downto 0 );
  signal valid_not_zp_y_net : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out1_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out2_y_net : std_logic_vector( 32-1 downto 0 );
  signal concat_ifft_out3_y_net : std_logic_vector( 32-1 downto 0 );
  signal slice2_y_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal concat_ifft_out7_y_net : std_logic_vector( 32-1 downto 0 );
  signal pilot2_op_net : std_logic_vector( 1-1 downto 0 );
  signal cast_to_bool_y_net : std_logic_vector( 1-1 downto 0 );
begin
  data_tvalid_net <= data_tvalid;
  digital_gain_net <= digital_gain;
  m_tdata <= concat_y_net;
  m_tready_net <= m_tready;
  m_tvalid <= delay_q_net;
  reset_net <= reset;
  s_tdata_net <= s_tdata;
  s_tready <= data_and_ready_y_net;
  dac_im_out0 <= reinterpret5_output_port_net;
  dac_re_out0 <= reinterpret4_output_port_net;
  dac_re_out7 <= reinterpret3_output_port_net;
  clk_net <= clk_1;
  ce_net <= ce_1;
  bufctrldd : entity xil_defaultlib.otfs_tx_bufctrldd 
  port map (
    reset => reset_net,
    wr_frame_done => wr_end_y_net,
    rd_frame_done => logical2_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    can_read => rel_can_read_op_net,
    bank_to_write => slice3_y_net_x1,
    bank_to_read => slice2_y_net_x1,
    can_write => rel_can_write_op_net
  );
  bufctrldt : entity xil_defaultlib.otfs_tx_bufctrldt 
  port map (
    reset => reset_net,
    wr_frame_done => wr_end_rst_y_net,
    rd_frame_done => logical6_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    can_read => relational_op_net,
    bank_to_write => slice3_y_net_x0,
    bank_to_read => slice2_y_net_x0,
    can_write => relational1_op_net
  );
  dac_out : entity xil_defaultlib.otfs_tx_dac_out 
  port map (
    is_zp => reg_1_q_net,
    data_in0 => mux_y_net_x0,
    data_in1 => mux1_y_net,
    data_in2 => mux2_y_net,
    data_in3 => mux3_y_net,
    data_in4 => mux4_y_net,
    data_in5 => mux5_y_net,
    data_in6 => mux6_y_net,
    data_in7 => mux7_y_net,
    s_valid => delay1_q_net,
    m_ready => m_tready_net,
    gain => digital_gain_net,
    bank_to_read => slice2_y_net_x0,
    clk_1 => clk_net,
    ce_1 => ce_net,
    m_valid => delay_q_net,
    data_out => concat_y_net,
    s_ready => not_zp1_y_net,
    dac_im_out0 => reinterpret5_output_port_net,
    dac_re_out0 => reinterpret4_output_port_net,
    dac_re_out7 => reinterpret3_output_port_net
  );
  dd_rd : entity xil_defaultlib.otfs_tx_dd_rd 
  port map (
    can_read => rel_can_read_op_net,
    data_in0 => mux_y_net_x1,
    data_in1 => mux1_y_net_x0,
    data_in2 => mux2_y_net_x0,
    data_in3 => mux3_y_net_x0,
    data_in4 => mux4_y_net_x0,
    data_in5 => mux5_y_net_x0,
    data_in6 => mux6_y_net_x0,
    data_in7 => mux7_y_net_x0,
    reset => reset_net,
    m_tready => ready_and_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    m_valid => valid_y_net,
    m_tlast => axi_fifo_m_axis_tlast_net,
    mem1_data_out0 => axi_fifo_m_axis_tdata_net,
    mem1_data_out1 => axi_fifo1_m_axis_tdata_net,
    mem1_data_out2 => axi_fifo2_m_axis_tdata_net,
    mem1_data_out3 => axi_fifo3_m_axis_tdata_net,
    mem1_data_out4 => axi_fifo4_m_axis_tdata_net,
    mem1_data_out5 => axi_fifo5_m_axis_tdata_net,
    mem1_data_out6 => axi_fifo6_m_axis_tdata_net,
    mem1_data_out7 => axi_fifo7_m_axis_tdata_net,
    rd_frame_done => logical2_y_net,
    addr_rd => address_reorder_out_x0_net,
    global_rd_en => logical_y_net_x0
  );
  dd_wr : entity xil_defaultlib.otfs_tx_dd_wr 
  port map (
    s_valid => valid_or_y_net,
    data => mux_y_net,
    reset => reset_net,
    can_write => rel_can_write_op_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    wr_frame_done => wr_end_y_net,
    addr_wr => addr_write_counter_op_net,
    global_wr_en => valid_can_write_y_net,
    data_out0 => slice_y_net,
    data_out1 => slice1_y_net,
    data_out2 => slice2_y_net,
    data_out3 => slice3_y_net,
    data_out4 => slice4_y_net,
    data_out5 => slice5_y_net,
    data_out6 => slice6_y_net,
    data_out7 => slice7_y_net
  );
  dt_rd : entity xil_defaultlib.otfs_tx_dt_rd 
  port map (
    can_read => relational_op_net,
    data_in0 => mux_y_net_x0,
    data_in1 => mux1_y_net,
    data_in2 => mux2_y_net,
    data_in3 => mux3_y_net,
    data_in4 => mux4_y_net,
    data_in5 => mux5_y_net,
    data_in6 => mux6_y_net,
    data_in7 => mux7_y_net,
    reset => reset_net,
    m_ready => not_zp1_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    m_valid => delay1_q_net,
    rd_frame_done => logical6_y_net,
    global_rd_en => logical_y_net,
    addr_rd => addr_read_bram3_op_net
  );
  dt_wr : entity xil_defaultlib.otfs_tx_dt_wr 
  port map (
    s_valid => valid_and_y_net,
    data_in0 => concat_ifft_out_y_net,
    data_in1 => concat_ifft_out1_y_net,
    data_in2 => concat_ifft_out2_y_net,
    data_in3 => concat_ifft_out3_y_net,
    data_in4 => concat_ifft_out4_y_net,
    data_in5 => concat_ifft_out5_y_net,
    data_in6 => concat_ifft_out6_y_net,
    data_in7 => concat_ifft_out7_y_net,
    reset => reset_net,
    can_write => relational1_op_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    wr_frame_done => wr_end_rst_y_net,
    addr_wr => bitbasher_out_x0_net,
    global_wr_en => valid_not_zp_y_net
  );
  ifft_proc : entity xil_defaultlib.otfs_tx_ifft_proc 
  port map (
    s_tvalid => valid_y_net,
    s_tlast => axi_fifo_m_axis_tlast_net,
    data_in0 => axi_fifo_m_axis_tdata_net,
    data_in1 => axi_fifo1_m_axis_tdata_net,
    data_in2 => axi_fifo2_m_axis_tdata_net,
    data_in3 => axi_fifo3_m_axis_tdata_net,
    data_in4 => axi_fifo4_m_axis_tdata_net,
    data_in5 => axi_fifo5_m_axis_tdata_net,
    data_in6 => axi_fifo6_m_axis_tdata_net,
    data_in7 => axi_fifo7_m_axis_tdata_net,
    reset => reset_net,
    m_tready => relational1_op_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    m_tvalid => valid_and_y_net,
    data_out0 => concat_ifft_out_y_net,
    data_out1 => concat_ifft_out1_y_net,
    data_out2 => concat_ifft_out2_y_net,
    data_out3 => concat_ifft_out3_y_net,
    data_out4 => concat_ifft_out4_y_net,
    data_out5 => concat_ifft_out5_y_net,
    data_out6 => concat_ifft_out6_y_net,
    data_out7 => concat_ifft_out7_y_net,
    s_tready => ready_and_y_net
  );
  mem_dd : entity xil_defaultlib.otfs_tx_mem_dd 
  port map (
    bank_wr_sel => slice3_y_net_x1,
    bank_rd_sel => slice2_y_net_x1,
    addra => addr_write_counter_op_net,
    global_wr_en => valid_can_write_y_net,
    data_in0 => slice_y_net,
    data_in1 => slice1_y_net,
    data_in2 => slice2_y_net,
    data_in3 => slice3_y_net,
    data_in4 => slice4_y_net,
    data_in5 => slice5_y_net,
    data_in6 => slice6_y_net,
    data_in7 => slice7_y_net,
    reset => reset_net,
    addr_rd => address_reorder_out_x0_net,
    global_rd_en => logical_y_net_x0,
    clk_1 => clk_net,
    ce_1 => ce_net,
    data_out0 => mux_y_net_x1,
    data_out1 => mux1_y_net_x0,
    data_out2 => mux2_y_net_x0,
    data_out3 => mux3_y_net_x0,
    data_out4 => mux4_y_net_x0,
    data_out5 => mux5_y_net_x0,
    data_out6 => mux6_y_net_x0,
    data_out7 => mux7_y_net_x0
  );
  mem_dt : entity xil_defaultlib.otfs_tx_mem_dt 
  port map (
    bank_wr_sel => slice3_y_net_x0,
    bank_rd_sel => slice2_y_net_x0,
    addra => bitbasher_out_x0_net,
    global_wr_en => valid_not_zp_y_net,
    data_in0 => concat_ifft_out_y_net,
    data_in1 => concat_ifft_out1_y_net,
    data_in2 => concat_ifft_out2_y_net,
    data_in3 => concat_ifft_out3_y_net,
    data_in4 => concat_ifft_out4_y_net,
    data_in5 => concat_ifft_out5_y_net,
    data_in6 => concat_ifft_out6_y_net,
    data_in7 => concat_ifft_out7_y_net,
    reset => reset_net,
    global_rd_en => logical_y_net,
    addr_rd => addr_read_bram3_op_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    data_out0 => mux_y_net_x0,
    data_out1 => mux1_y_net,
    data_out2 => mux2_y_net,
    data_out3 => mux3_y_net,
    data_out4 => mux4_y_net,
    data_out5 => mux5_y_net,
    data_out6 => mux6_y_net,
    data_out7 => mux7_y_net
  );
  pilot_data_ctrl : entity xil_defaultlib.otfs_tx_pilot_data_ctrl 
  port map (
    reset => reset_net,
    data_valid => data_tvalid_net,
    pilot_end => pilot2_op_net,
    m_ready => data_and_ready_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    data_wr => cast_to_bool_y_net
  );
  pilot_insertion : entity xil_defaultlib.otfs_tx_pilot_insertion 
  port map (
    data_valid => data_tvalid_net,
    s_data => s_tdata_net,
    reset => reset_net,
    data_wr => cast_to_bool_y_net,
    m_ready => rel_can_write_op_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    m_valid => valid_or_y_net,
    m_data => mux_y_net,
    pilot_end => pilot2_op_net,
    s_ready => data_and_ready_y_net
  );
  zp_ctrl : entity xil_defaultlib.otfs_tx_zp_ctrl 
  port map (
    reset => reset_net,
    rd_en => logical_y_net,
    clk_1 => clk_net,
    ce_1 => ce_net,
    is_zp => reg_1_q_net
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx_default_clock_driver is
  port (
    otfs_tx_sysclk : in std_logic;
    otfs_tx_sysce : in std_logic;
    otfs_tx_sysclr : in std_logic;
    otfs_tx_clk1 : out std_logic;
    otfs_tx_ce1 : out std_logic
  );
end otfs_tx_default_clock_driver;
architecture structural of otfs_tx_default_clock_driver is 
begin
  clockdriver : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 1,
    log_2_period => 1
  )
  port map (
    sysclk => otfs_tx_sysclk,
    sysce => otfs_tx_sysce,
    sysclr => otfs_tx_sysclr,
    clk => otfs_tx_clk1,
    ce => otfs_tx_ce1
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity otfs_tx is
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
end otfs_tx;
architecture structural of otfs_tx is 
  attribute core_generation_info : string;
  attribute core_generation_info of structural : architecture is "otfs_tx,sysgen_core_2025_1,{,compilation=IP Catalog,block_icon_display=Default,family=zynquplusRFSOC,part=xczu48dr,speed=-2-e,package=fsvg1517,synthesis_language=vhdl,hdl_library=xil_defaultlib,synthesis_strategy=Vivado Synthesis Defaults,implementation_strategy=Vivado Implementation Defaults,testbench=0,interface_doc=0,ce_clr=0,clock_period=3.90625,system_simulink_period=3.90625e-09,waveform_viewer=0,axilite_interface=0,ip_catalog_plugin=0,hwcosim_burst_mode=0,simulation_time=0.00058541,addsub=4,axi_fifo=8,bitbasher=2,concat=18,constant=24,convert=4,counter=15,delay=10,dpram=32,fifo=1,logical=53,mult=16,mux=42,register=4,reinterpret=94,relational=14,shift=16,slice=76,sprom=8,xfft_v9_1=8,}";
  signal ce_1_net : std_logic;
  signal clk_1_net : std_logic;
begin
  otfs_tx_default_clock_driver : entity xil_defaultlib.otfs_tx_default_clock_driver 
  port map (
    otfs_tx_sysclk => clk,
    otfs_tx_sysce => '1',
    otfs_tx_sysclr => '0',
    otfs_tx_clk1 => clk_1_net,
    otfs_tx_ce1 => ce_1_net
  );
  otfs_tx_struct : entity xil_defaultlib.otfs_tx_struct 
  port map (
    data_tvalid => data_tvalid,
    digital_gain => digital_gain,
    m_tready => m_tready,
    reset => reset,
    s_tdata => s_tdata,
    clk_1 => clk_1_net,
    ce_1 => ce_1_net,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid,
    s_tready => s_tready,
    dac_im_out0 => dac_im_out0,
    dac_re_out0 => dac_re_out0,
    dac_re_out7 => dac_re_out7
  );
end structural;
