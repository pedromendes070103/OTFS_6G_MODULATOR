-- Generated from Simulink block interp2x_ip_v3c/Interp2x/fir_I
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_fir_i is
  port (
    tvi : in std_logic_vector( 1-1 downto 0 );
    tdi_1 : in std_logic_vector( 16-1 downto 0 );
    aresetn : in std_logic_vector( 1-1 downto 0 );
    tdi_2 : in std_logic_vector( 16-1 downto 0 );
    tdi_3 : in std_logic_vector( 16-1 downto 0 );
    tdi_4 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    tvo : out std_logic;
    tdo_1 : out std_logic_vector( 18-1 downto 0 );
    tdo_2 : out std_logic_vector( 18-1 downto 0 );
    tdo_3 : out std_logic_vector( 18-1 downto 0 );
    tdo_4 : out std_logic_vector( 18-1 downto 0 );
    tdo_5 : out std_logic_vector( 18-1 downto 0 );
    tdo_6 : out std_logic_vector( 18-1 downto 0 );
    tdo_7 : out std_logic_vector( 18-1 downto 0 );
    tdo_8 : out std_logic_vector( 18-1 downto 0 )
  );
end interp2x_fir_i;
architecture structural of interp2x_fir_i is 
  signal src_ce_net : std_logic;
  signal fir_compiler_7_2_m_axis_data_tdata_vect5_net : std_logic_vector( 18-1 downto 0 );
  signal mux0_y_net : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tvalid_net : std_logic;
  signal cv_aresetn_dout_net : std_logic_vector( 1-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect4_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect3_net : std_logic_vector( 18-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect7_net : std_logic_vector( 18-1 downto 0 );
  signal vld_i_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net : std_logic;
  signal fir_compiler_7_2_m_axis_data_tdata_vect2_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect0_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect1_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect6_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_s_axis_data_tready_net : std_logic;
begin
  tvo <= fir_compiler_7_2_m_axis_data_tvalid_net;
  tdo_1 <= fir_compiler_7_2_m_axis_data_tdata_vect0_net;
  tdo_2 <= fir_compiler_7_2_m_axis_data_tdata_vect1_net;
  tdo_3 <= fir_compiler_7_2_m_axis_data_tdata_vect2_net;
  tdo_4 <= fir_compiler_7_2_m_axis_data_tdata_vect3_net;
  tdo_5 <= fir_compiler_7_2_m_axis_data_tdata_vect4_net;
  tdo_6 <= fir_compiler_7_2_m_axis_data_tdata_vect5_net;
  tdo_7 <= fir_compiler_7_2_m_axis_data_tdata_vect6_net;
  tdo_8 <= fir_compiler_7_2_m_axis_data_tdata_vect7_net;
  vld_i_op_net <= tvi;
  mux0_y_net <= tdi_1;
  cv_aresetn_dout_net <= aresetn;
  mux1_y_net <= tdi_2;
  mux2_y_net <= tdi_3;
  mux3_y_net <= tdi_4;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  fir_compiler_7_2 : entity xil_defaultlib.xlfir_compiler_fb39123d06675248c6b12662eea28e74 
  port map (
    s_axis_data_tvalid => vld_i_op_net(0),
    s_axis_data_tdata_vect3 => mux3_y_net,
    s_axis_data_tdata_vect2 => mux2_y_net,
    s_axis_data_tdata_vect1 => mux1_y_net,
    s_axis_data_tdata_vect0 => mux0_y_net,
    rst => cv_aresetn_dout_net(0),
    src_clk => src_clk_net,
    src_ce => src_ce_net,
    clk => src_clk_net,
    ce => src_ce_net,
    s_axis_data_tready => fir_compiler_7_2_s_axis_data_tready_net,
    m_axis_data_tvalid => fir_compiler_7_2_m_axis_data_tvalid_net,
    m_axis_data_tdata_vect7 => fir_compiler_7_2_m_axis_data_tdata_vect7_net,
    m_axis_data_tdata_vect6 => fir_compiler_7_2_m_axis_data_tdata_vect6_net,
    m_axis_data_tdata_vect5 => fir_compiler_7_2_m_axis_data_tdata_vect5_net,
    m_axis_data_tdata_vect4 => fir_compiler_7_2_m_axis_data_tdata_vect4_net,
    m_axis_data_tdata_vect3 => fir_compiler_7_2_m_axis_data_tdata_vect3_net,
    m_axis_data_tdata_vect2 => fir_compiler_7_2_m_axis_data_tdata_vect2_net,
    m_axis_data_tdata_vect1 => fir_compiler_7_2_m_axis_data_tdata_vect1_net,
    m_axis_data_tdata_vect0 => fir_compiler_7_2_m_axis_data_tdata_vect0_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x/fir_Q
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_fir_q is
  port (
    tvi : in std_logic_vector( 1-1 downto 0 );
    tdi_1 : in std_logic_vector( 16-1 downto 0 );
    aresetn : in std_logic_vector( 1-1 downto 0 );
    tdi_2 : in std_logic_vector( 16-1 downto 0 );
    tdi_3 : in std_logic_vector( 16-1 downto 0 );
    tdi_4 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    tdo_1 : out std_logic_vector( 18-1 downto 0 );
    tdo_2 : out std_logic_vector( 18-1 downto 0 );
    tdo_3 : out std_logic_vector( 18-1 downto 0 );
    tdo_4 : out std_logic_vector( 18-1 downto 0 );
    tdo_5 : out std_logic_vector( 18-1 downto 0 );
    tdo_6 : out std_logic_vector( 18-1 downto 0 );
    tdo_7 : out std_logic_vector( 18-1 downto 0 );
    tdo_8 : out std_logic_vector( 18-1 downto 0 )
  );
end interp2x_fir_q;
architecture structural of interp2x_fir_q is 
  signal fir_compiler_7_2_m_axis_data_tvalid_net : std_logic;
  signal fir_compiler_7_2_s_axis_data_tready_net : std_logic;
  signal fir_compiler_7_2_m_axis_data_tdata_vect3_net : std_logic_vector( 18-1 downto 0 );
  signal vld_q_op_net : std_logic_vector( 1-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect0_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect1_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect2_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect5_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect7_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect4_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect6_net : std_logic_vector( 18-1 downto 0 );
  signal mux0_y_net : std_logic_vector( 16-1 downto 0 );
  signal cv_aresetn_dout_net : std_logic_vector( 1-1 downto 0 );
  signal src_ce_net : std_logic;
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net : std_logic;
begin
  tdo_1 <= fir_compiler_7_2_m_axis_data_tdata_vect0_net;
  tdo_2 <= fir_compiler_7_2_m_axis_data_tdata_vect1_net;
  tdo_3 <= fir_compiler_7_2_m_axis_data_tdata_vect2_net;
  tdo_4 <= fir_compiler_7_2_m_axis_data_tdata_vect3_net;
  tdo_5 <= fir_compiler_7_2_m_axis_data_tdata_vect4_net;
  tdo_6 <= fir_compiler_7_2_m_axis_data_tdata_vect5_net;
  tdo_7 <= fir_compiler_7_2_m_axis_data_tdata_vect6_net;
  tdo_8 <= fir_compiler_7_2_m_axis_data_tdata_vect7_net;
  vld_q_op_net <= tvi;
  mux0_y_net <= tdi_1;
  cv_aresetn_dout_net <= aresetn;
  mux1_y_net <= tdi_2;
  mux2_y_net <= tdi_3;
  mux3_y_net <= tdi_4;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  fir_compiler_7_2 : entity xil_defaultlib.xlfir_compiler_fb39123d06675248c6b12662eea28e74 
  port map (
    s_axis_data_tvalid => vld_q_op_net(0),
    s_axis_data_tdata_vect3 => mux3_y_net,
    s_axis_data_tdata_vect2 => mux2_y_net,
    s_axis_data_tdata_vect1 => mux1_y_net,
    s_axis_data_tdata_vect0 => mux0_y_net,
    rst => cv_aresetn_dout_net(0),
    src_clk => src_clk_net,
    src_ce => src_ce_net,
    clk => src_clk_net,
    ce => src_ce_net,
    s_axis_data_tready => fir_compiler_7_2_s_axis_data_tready_net,
    m_axis_data_tvalid => fir_compiler_7_2_m_axis_data_tvalid_net,
    m_axis_data_tdata_vect7 => fir_compiler_7_2_m_axis_data_tdata_vect7_net,
    m_axis_data_tdata_vect6 => fir_compiler_7_2_m_axis_data_tdata_vect6_net,
    m_axis_data_tdata_vect5 => fir_compiler_7_2_m_axis_data_tdata_vect5_net,
    m_axis_data_tdata_vect4 => fir_compiler_7_2_m_axis_data_tdata_vect4_net,
    m_axis_data_tdata_vect3 => fir_compiler_7_2_m_axis_data_tdata_vect3_net,
    m_axis_data_tdata_vect2 => fir_compiler_7_2_m_axis_data_tdata_vect2_net,
    m_axis_data_tdata_vect1 => fir_compiler_7_2_m_axis_data_tdata_vect1_net,
    m_axis_data_tdata_vect0 => fir_compiler_7_2_m_axis_data_tdata_vect0_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x/mux_I
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_mux_i is
  port (
    sel : in std_logic_vector( 1-1 downto 0 );
    i0_1 : in std_logic_vector( 16-1 downto 0 );
    i1_1 : in std_logic_vector( 16-1 downto 0 );
    i0_2 : in std_logic_vector( 16-1 downto 0 );
    i0_3 : in std_logic_vector( 16-1 downto 0 );
    i0_4 : in std_logic_vector( 16-1 downto 0 );
    i1_2 : in std_logic_vector( 16-1 downto 0 );
    i1_3 : in std_logic_vector( 16-1 downto 0 );
    i1_4 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    o_1 : out std_logic_vector( 16-1 downto 0 );
    o_2 : out std_logic_vector( 16-1 downto 0 );
    o_3 : out std_logic_vector( 16-1 downto 0 );
    o_4 : out std_logic_vector( 16-1 downto 0 )
  );
end interp2x_mux_i;
architecture structural of interp2x_mux_i is 
  signal upsample4_q_net : std_logic_vector( 16-1 downto 0 );
  signal sel_inv_op_net : std_logic_vector( 1-1 downto 0 );
  signal upsample2_q_net : std_logic_vector( 16-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 16-1 downto 0 );
  signal upsample0_q_net : std_logic_vector( 16-1 downto 0 );
  signal mux0_y_net : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net : std_logic_vector( 16-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 16-1 downto 0 );
  signal src_ce_net : std_logic;
  signal upsample5_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample6_q_net : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net : std_logic;
begin
  o_1 <= mux0_y_net;
  o_2 <= mux1_y_net;
  o_3 <= mux2_y_net;
  o_4 <= mux3_y_net;
  sel_inv_op_net <= sel;
  upsample0_q_net <= i0_1;
  upsample4_q_net <= i1_1;
  upsample1_q_net <= i0_2;
  upsample2_q_net <= i0_3;
  upsample3_q_net <= i0_4;
  upsample5_q_net <= i1_2;
  upsample6_q_net <= i1_3;
  upsample7_q_net <= i1_4;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  mux0 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample0_q_net,
    d1 => upsample4_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux0_y_net
  );
  mux1 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample1_q_net,
    d1 => upsample5_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux1_y_net
  );
  mux2 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample2_q_net,
    d1 => upsample6_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux2_y_net
  );
  mux3 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample3_q_net,
    d1 => upsample7_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux3_y_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x/mux_Q
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_mux_q is
  port (
    sel : in std_logic_vector( 1-1 downto 0 );
    i0_1 : in std_logic_vector( 16-1 downto 0 );
    i1_1 : in std_logic_vector( 16-1 downto 0 );
    i0_2 : in std_logic_vector( 16-1 downto 0 );
    i0_3 : in std_logic_vector( 16-1 downto 0 );
    i0_4 : in std_logic_vector( 16-1 downto 0 );
    i1_2 : in std_logic_vector( 16-1 downto 0 );
    i1_3 : in std_logic_vector( 16-1 downto 0 );
    i1_4 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    o_1 : out std_logic_vector( 16-1 downto 0 );
    o_2 : out std_logic_vector( 16-1 downto 0 );
    o_3 : out std_logic_vector( 16-1 downto 0 );
    o_4 : out std_logic_vector( 16-1 downto 0 )
  );
end interp2x_mux_q;
architecture structural of interp2x_mux_q is 
  signal src_clk_net : std_logic;
  signal upsample2_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample5_q_net : std_logic_vector( 16-1 downto 0 );
  signal src_ce_net : std_logic;
  signal upsample6_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample4_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net : std_logic_vector( 16-1 downto 0 );
  signal mux0_y_net : std_logic_vector( 16-1 downto 0 );
  signal sel_inv_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 16-1 downto 0 );
  signal upsample0_q_net : std_logic_vector( 16-1 downto 0 );
begin
  o_1 <= mux0_y_net;
  o_2 <= mux1_y_net;
  o_3 <= mux2_y_net;
  o_4 <= mux3_y_net;
  sel_inv_op_net <= sel;
  upsample0_q_net <= i0_1;
  upsample4_q_net <= i1_1;
  upsample1_q_net <= i0_2;
  upsample2_q_net <= i0_3;
  upsample3_q_net <= i0_4;
  upsample5_q_net <= i1_2;
  upsample6_q_net <= i1_3;
  upsample7_q_net <= i1_4;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  mux0 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample0_q_net,
    d1 => upsample4_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux0_y_net
  );
  mux1 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample1_q_net,
    d1 => upsample5_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux1_y_net
  );
  mux2 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample2_q_net,
    d1 => upsample6_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux2_y_net
  );
  mux3 : entity xil_defaultlib.sysgen_mux_f82a063caf 
  port map (
    clr => '0',
    sel => sel_inv_op_net,
    d0 => upsample3_q_net,
    d1 => upsample7_q_net,
    clk => src_clk_net,
    ce => src_ce_net,
    y => mux3_y_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x/up_I
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_up_i is
  port (
    in_1 : in std_logic_vector( 16-1 downto 0 );
    in_2 : in std_logic_vector( 16-1 downto 0 );
    in_3 : in std_logic_vector( 16-1 downto 0 );
    in_4 : in std_logic_vector( 16-1 downto 0 );
    in_5 : in std_logic_vector( 16-1 downto 0 );
    in_6 : in std_logic_vector( 16-1 downto 0 );
    in_7 : in std_logic_vector( 16-1 downto 0 );
    in_8 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    out_1 : out std_logic_vector( 16-1 downto 0 );
    out_2 : out std_logic_vector( 16-1 downto 0 );
    out_3 : out std_logic_vector( 16-1 downto 0 );
    out_4 : out std_logic_vector( 16-1 downto 0 );
    out_5 : out std_logic_vector( 16-1 downto 0 );
    out_6 : out std_logic_vector( 16-1 downto 0 );
    out_7 : out std_logic_vector( 16-1 downto 0 );
    out_8 : out std_logic_vector( 16-1 downto 0 )
  );
end interp2x_up_i;
architecture structural of interp2x_up_i is 
  signal ri_i1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal src_ce_net_x0 : std_logic;
  signal ri_i6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net : std_logic;
  signal src_clk_net_x0 : std_logic;
  signal ri_i5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal src_ce_net : std_logic;
  signal upsample4_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample0_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample5_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample2_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample6_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net : std_logic_vector( 16-1 downto 0 );
begin
  out_1 <= upsample0_q_net;
  out_2 <= upsample1_q_net;
  out_3 <= upsample2_q_net;
  out_4 <= upsample3_q_net;
  out_5 <= upsample4_q_net;
  out_6 <= upsample5_q_net;
  out_7 <= upsample6_q_net;
  out_8 <= upsample7_q_net;
  ri_i0_output_port_net <= in_1;
  ri_i1_output_port_net <= in_2;
  ri_i2_output_port_net <= in_3;
  ri_i3_output_port_net <= in_4;
  ri_i4_output_port_net <= in_5;
  ri_i5_output_port_net <= in_6;
  ri_i6_output_port_net <= in_7;
  ri_i7_output_port_net <= in_8;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  src_clk_net_x0 <= clk_2;
  src_ce_net_x0 <= ce_2;
  upsample0 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i0_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample0_q_net
  );
  upsample1 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i1_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample1_q_net
  );
  upsample2 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i2_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample2_q_net
  );
  upsample3 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i3_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample3_q_net
  );
  upsample4 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i4_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample4_q_net
  );
  upsample5 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i5_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample5_q_net
  );
  upsample6 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i6_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample6_q_net
  );
  upsample7 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_i7_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample7_q_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x/up_Q
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_up_q is
  port (
    in_1 : in std_logic_vector( 16-1 downto 0 );
    in_2 : in std_logic_vector( 16-1 downto 0 );
    in_3 : in std_logic_vector( 16-1 downto 0 );
    in_4 : in std_logic_vector( 16-1 downto 0 );
    in_5 : in std_logic_vector( 16-1 downto 0 );
    in_6 : in std_logic_vector( 16-1 downto 0 );
    in_7 : in std_logic_vector( 16-1 downto 0 );
    in_8 : in std_logic_vector( 16-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    out_1 : out std_logic_vector( 16-1 downto 0 );
    out_2 : out std_logic_vector( 16-1 downto 0 );
    out_3 : out std_logic_vector( 16-1 downto 0 );
    out_4 : out std_logic_vector( 16-1 downto 0 );
    out_5 : out std_logic_vector( 16-1 downto 0 );
    out_6 : out std_logic_vector( 16-1 downto 0 );
    out_7 : out std_logic_vector( 16-1 downto 0 );
    out_8 : out std_logic_vector( 16-1 downto 0 )
  );
end interp2x_up_q;
architecture structural of interp2x_up_q is 
  signal upsample0_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample4_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample2_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample5_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample6_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net : std_logic_vector( 16-1 downto 0 );
  signal src_ce_net_x0 : std_logic;
  signal src_clk_net_x0 : std_logic;
  signal ri_q1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net : std_logic;
  signal src_ce_net : std_logic;
  signal ri_q6_output_port_net : std_logic_vector( 16-1 downto 0 );
begin
  out_1 <= upsample0_q_net;
  out_2 <= upsample1_q_net;
  out_3 <= upsample2_q_net;
  out_4 <= upsample3_q_net;
  out_5 <= upsample4_q_net;
  out_6 <= upsample5_q_net;
  out_7 <= upsample6_q_net;
  out_8 <= upsample7_q_net;
  ri_q0_output_port_net <= in_1;
  ri_q1_output_port_net <= in_2;
  ri_q2_output_port_net <= in_3;
  ri_q3_output_port_net <= in_4;
  ri_q4_output_port_net <= in_5;
  ri_q5_output_port_net <= in_6;
  ri_q6_output_port_net <= in_7;
  ri_q7_output_port_net <= in_8;
  src_clk_net <= clk_1;
  src_ce_net <= ce_1;
  src_clk_net_x0 <= clk_2;
  src_ce_net_x0 <= ce_2;
  upsample0 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q0_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample0_q_net
  );
  upsample1 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q1_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample1_q_net
  );
  upsample2 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q2_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample2_q_net
  );
  upsample3 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q3_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample3_q_net
  );
  upsample4 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q4_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample4_q_net
  );
  upsample5 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q5_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample5_q_net
  );
  upsample6 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q6_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample6_q_net
  );
  upsample7 : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 1,
    d_arith => xlSigned,
    d_bin_pt => 15,
    d_width => 16,
    latency => 0,
    q_arith => xlSigned,
    q_bin_pt => 15,
    q_width => 16
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => ri_q7_output_port_net,
    src_clk => src_clk_net_x0,
    src_ce => src_ce_net_x0,
    dest_clk => src_clk_net,
    dest_ce => src_ce_net,
    q => upsample7_q_net
  );
end structural;
-- Generated from Simulink block interp2x_ip_v3c/Interp2x_struct
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_struct is
  port (
    gw_data : in std_logic_vector( 256-1 downto 0 );
    gw_aresetn : in std_logic_vector( 1-1 downto 0 );
    clk_1 : in std_logic;
    ce_1 : in std_logic;
    clk_2 : in std_logic;
    ce_2 : in std_logic;
    gw_m_tdata : out std_logic_vector( 256-1 downto 0 );
    gw_m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end interp2x_struct;
architecture structural of interp2x_struct is 
  signal sl_i6_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q0_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i1_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i4_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i3_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i0_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i5_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q1_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i7_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_i2_y_net : std_logic_vector( 16-1 downto 0 );
  signal reg_in_q_net : std_logic_vector( 256-1 downto 0 );
  signal gw_data_net : std_logic_vector( 256-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect5_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal cv_aresetn_dout_net : std_logic_vector( 1-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect1_net : std_logic_vector( 18-1 downto 0 );
  signal mux2_y_net : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect2_net : std_logic_vector( 18-1 downto 0 );
  signal cat_y_net : std_logic_vector( 256-1 downto 0 );
  signal src_ce_net_x0 : std_logic;
  signal fir_compiler_7_2_m_axis_data_tdata_vect2_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect3_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal mux0_y_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect6_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect7_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect1_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal vld_i_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux1_y_net : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect6_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal vld_q_op_net : std_logic_vector( 1-1 downto 0 );
  signal mux0_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal mux1_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tvalid_net_x0 : std_logic_vector( 1-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect4_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect7_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect3_net : std_logic_vector( 18-1 downto 0 );
  signal src_ce_net : std_logic;
  signal fir_compiler_7_2_m_axis_data_tdata_vect0_net_x0 : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect0_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect4_net : std_logic_vector( 18-1 downto 0 );
  signal fir_compiler_7_2_m_axis_data_tdata_vect5_net : std_logic_vector( 18-1 downto 0 );
  signal mux2_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal src_clk_net_x0 : std_logic;
  signal gw_aresetn_net : std_logic_vector( 1-1 downto 0 );
  signal src_clk_net : std_logic;
  signal ri_i0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample4_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal ri_q1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal upsample7_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal upsample0_q_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample6_q_net : std_logic_vector( 16-1 downto 0 );
  signal ro_q7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample3_q_net : std_logic_vector( 16-1 downto 0 );
  signal sel_inv_op_net : std_logic_vector( 1-1 downto 0 );
  signal ro_q6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_q5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample5_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal ro_q4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_q3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i4_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_q3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i6_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal mux3_y_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal upsample2_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal ro_i5_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample4_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net : std_logic_vector( 16-1 downto 0 );
  signal upsample5_q_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i7_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample6_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal upsample2_q_net : std_logic_vector( 16-1 downto 0 );
  signal ri_i3_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal upsample0_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal upsample1_q_net_x0 : std_logic_vector( 16-1 downto 0 );
  signal ro_q1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i7_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i4_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i0_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i1_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i5_dout_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i1_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i6_dout_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i2_dout_net : std_logic_vector( 16-1 downto 0 );
  signal ro_i2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal ro_q0_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal cv_i3_dout_net : std_logic_vector( 16-1 downto 0 );
  signal ro_q2_output_port_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q4_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q7_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q5_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q6_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q2_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q0_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q1_dout_net : std_logic_vector( 16-1 downto 0 );
  signal cv_q3_dout_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q4_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q3_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q6_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q5_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q2_y_net : std_logic_vector( 16-1 downto 0 );
  signal sl_q7_y_net : std_logic_vector( 16-1 downto 0 );
  signal sel_up_q_net : std_logic_vector( 1-1 downto 0 );
  signal sel_one_op_net : std_logic_vector( 1-1 downto 0 );
begin
  gw_data_net <= gw_data;
  gw_m_tdata <= cat_y_net;
  gw_m_tvalid <= fir_compiler_7_2_m_axis_data_tvalid_net_x0;
  gw_aresetn_net <= gw_aresetn;
  src_clk_net_x0 <= clk_1;
  src_ce_net_x0 <= ce_1;
  src_clk_net <= clk_2;
  src_ce_net <= ce_2;
  fir_i : entity xil_defaultlib.interp2x_fir_i 
  port map (
    tvi => vld_i_op_net,
    tdi_1 => mux0_y_net,
    aresetn => cv_aresetn_dout_net,
    tdi_2 => mux1_y_net,
    tdi_3 => mux2_y_net,
    tdi_4 => mux3_y_net,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    tvo => fir_compiler_7_2_m_axis_data_tvalid_net_x0(0),
    tdo_1 => fir_compiler_7_2_m_axis_data_tdata_vect0_net_x0,
    tdo_2 => fir_compiler_7_2_m_axis_data_tdata_vect1_net_x0,
    tdo_3 => fir_compiler_7_2_m_axis_data_tdata_vect2_net_x0,
    tdo_4 => fir_compiler_7_2_m_axis_data_tdata_vect3_net_x0,
    tdo_5 => fir_compiler_7_2_m_axis_data_tdata_vect4_net_x0,
    tdo_6 => fir_compiler_7_2_m_axis_data_tdata_vect5_net_x0,
    tdo_7 => fir_compiler_7_2_m_axis_data_tdata_vect6_net_x0,
    tdo_8 => fir_compiler_7_2_m_axis_data_tdata_vect7_net_x0
  );
  fir_q : entity xil_defaultlib.interp2x_fir_q 
  port map (
    tvi => vld_q_op_net,
    tdi_1 => mux0_y_net_x0,
    aresetn => cv_aresetn_dout_net,
    tdi_2 => mux1_y_net_x0,
    tdi_3 => mux2_y_net_x0,
    tdi_4 => mux3_y_net_x0,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    tdo_1 => fir_compiler_7_2_m_axis_data_tdata_vect0_net,
    tdo_2 => fir_compiler_7_2_m_axis_data_tdata_vect1_net,
    tdo_3 => fir_compiler_7_2_m_axis_data_tdata_vect2_net,
    tdo_4 => fir_compiler_7_2_m_axis_data_tdata_vect3_net,
    tdo_5 => fir_compiler_7_2_m_axis_data_tdata_vect4_net,
    tdo_6 => fir_compiler_7_2_m_axis_data_tdata_vect5_net,
    tdo_7 => fir_compiler_7_2_m_axis_data_tdata_vect6_net,
    tdo_8 => fir_compiler_7_2_m_axis_data_tdata_vect7_net
  );
  mux_i : entity xil_defaultlib.interp2x_mux_i 
  port map (
    sel => sel_inv_op_net,
    i0_1 => upsample0_q_net_x0,
    i1_1 => upsample4_q_net_x0,
    i0_2 => upsample1_q_net_x0,
    i0_3 => upsample2_q_net_x0,
    i0_4 => upsample3_q_net,
    i1_2 => upsample5_q_net_x0,
    i1_3 => upsample6_q_net_x0,
    i1_4 => upsample7_q_net_x0,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    o_1 => mux0_y_net,
    o_2 => mux1_y_net,
    o_3 => mux2_y_net,
    o_4 => mux3_y_net
  );
  mux_q : entity xil_defaultlib.interp2x_mux_q 
  port map (
    sel => sel_inv_op_net,
    i0_1 => upsample0_q_net,
    i1_1 => upsample4_q_net,
    i0_2 => upsample1_q_net,
    i0_3 => upsample2_q_net,
    i0_4 => upsample3_q_net_x0,
    i1_2 => upsample5_q_net,
    i1_3 => upsample6_q_net,
    i1_4 => upsample7_q_net,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    o_1 => mux0_y_net_x0,
    o_2 => mux1_y_net_x0,
    o_3 => mux2_y_net_x0,
    o_4 => mux3_y_net_x0
  );
  up_i : entity xil_defaultlib.interp2x_up_i 
  port map (
    in_1 => ri_i0_output_port_net,
    in_2 => ri_i1_output_port_net,
    in_3 => ri_i2_output_port_net,
    in_4 => ri_i3_output_port_net,
    in_5 => ri_i4_output_port_net,
    in_6 => ri_i5_output_port_net,
    in_7 => ri_i6_output_port_net,
    in_8 => ri_i7_output_port_net,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    clk_2 => src_clk_net,
    ce_2 => src_ce_net,
    out_1 => upsample0_q_net_x0,
    out_2 => upsample1_q_net_x0,
    out_3 => upsample2_q_net_x0,
    out_4 => upsample3_q_net,
    out_5 => upsample4_q_net_x0,
    out_6 => upsample5_q_net_x0,
    out_7 => upsample6_q_net_x0,
    out_8 => upsample7_q_net_x0
  );
  up_q : entity xil_defaultlib.interp2x_up_q 
  port map (
    in_1 => ri_q0_output_port_net,
    in_2 => ri_q1_output_port_net,
    in_3 => ri_q2_output_port_net,
    in_4 => ri_q3_output_port_net,
    in_5 => ri_q4_output_port_net,
    in_6 => ri_q5_output_port_net,
    in_7 => ri_q6_output_port_net,
    in_8 => ri_q7_output_port_net,
    clk_1 => src_clk_net_x0,
    ce_1 => src_ce_net_x0,
    clk_2 => src_clk_net,
    ce_2 => src_ce_net,
    out_1 => upsample0_q_net,
    out_2 => upsample1_q_net,
    out_3 => upsample2_q_net,
    out_4 => upsample3_q_net_x0,
    out_5 => upsample4_q_net,
    out_6 => upsample5_q_net,
    out_7 => upsample6_q_net,
    out_8 => upsample7_q_net
  );
  cat : entity xil_defaultlib.sysgen_concat_08bca6df5f 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    in0 => ro_q7_output_port_net,
    in1 => ro_i7_output_port_net,
    in2 => ro_q6_output_port_net,
    in3 => ro_i6_output_port_net,
    in4 => ro_q5_output_port_net,
    in5 => ro_i5_output_port_net,
    in6 => ro_q4_output_port_net,
    in7 => ro_i4_output_port_net,
    in8 => ro_q3_output_port_net,
    in9 => ro_i3_output_port_net,
    in10 => ro_q2_output_port_net,
    in11 => ro_i2_output_port_net,
    in12 => ro_q1_output_port_net,
    in13 => ro_i1_output_port_net,
    in14 => ro_q0_output_port_net,
    in15 => ro_i0_output_port_net,
    y => cat_y_net
  );
  cv_i0 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect0_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i0_dout_net
  );
  cv_i1 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect1_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i1_dout_net
  );
  cv_i2 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect2_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i2_dout_net
  );
  cv_i3 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect3_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i3_dout_net
  );
  cv_i4 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect4_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i4_dout_net
  );
  cv_i5 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect5_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i5_dout_net
  );
  cv_i6 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect6_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i6_dout_net
  );
  cv_i7 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect7_net_x0,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_i7_dout_net
  );
  cv_q0 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect0_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q0_dout_net
  );
  cv_q1 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect1_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q1_dout_net
  );
  cv_q2 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect2_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q2_dout_net
  );
  cv_q3 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect3_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q3_dout_net
  );
  cv_q4 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect4_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q4_dout_net
  );
  cv_q5 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect5_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q5_dout_net
  );
  cv_q6 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect6_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q6_dout_net
  );
  cv_q7 : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 0,
    din_arith => 2,
    din_bin_pt => 15,
    din_width => 18,
    dout_arith => 2,
    dout_bin_pt => 15,
    dout_width => 16,
    latency => 1,
    overflow => xlSaturate,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => fir_compiler_7_2_m_axis_data_tdata_vect7_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_q7_dout_net
  );
  reg_in : entity xil_defaultlib.interp2x_xldelay 
  generic map (
    latency => 1,
    reg_retiming => 0,
    reset => 0,
    width => 256
  )
  port map (
    en => '1',
    rst => '0',
    d => gw_data_net,
    clk => src_clk_net,
    ce => src_ce_net,
    q => reg_in_q_net
  );
  ri_i0 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i0_y_net,
    output_port => ri_i0_output_port_net
  );
  ri_i1 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i1_y_net,
    output_port => ri_i1_output_port_net
  );
  ri_i2 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i2_y_net,
    output_port => ri_i2_output_port_net
  );
  ri_i3 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i3_y_net,
    output_port => ri_i3_output_port_net
  );
  ri_i4 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i4_y_net,
    output_port => ri_i4_output_port_net
  );
  ri_i5 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i5_y_net,
    output_port => ri_i5_output_port_net
  );
  ri_i6 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i6_y_net,
    output_port => ri_i6_output_port_net
  );
  ri_i7 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_i7_y_net,
    output_port => ri_i7_output_port_net
  );
  ri_q0 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q0_y_net,
    output_port => ri_q0_output_port_net
  );
  ri_q1 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q1_y_net,
    output_port => ri_q1_output_port_net
  );
  ri_q2 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q2_y_net,
    output_port => ri_q2_output_port_net
  );
  ri_q3 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q3_y_net,
    output_port => ri_q3_output_port_net
  );
  ri_q4 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q4_y_net,
    output_port => ri_q4_output_port_net
  );
  ri_q5 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q5_y_net,
    output_port => ri_q5_output_port_net
  );
  ri_q6 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q6_y_net,
    output_port => ri_q6_output_port_net
  );
  ri_q7 : entity xil_defaultlib.sysgen_reinterpret_7b6df3b8cc 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => sl_q7_y_net,
    output_port => ri_q7_output_port_net
  );
  ro_i0 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i0_dout_net,
    output_port => ro_i0_output_port_net
  );
  ro_i1 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i1_dout_net,
    output_port => ro_i1_output_port_net
  );
  ro_i2 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i2_dout_net,
    output_port => ro_i2_output_port_net
  );
  ro_i3 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i3_dout_net,
    output_port => ro_i3_output_port_net
  );
  ro_i4 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i4_dout_net,
    output_port => ro_i4_output_port_net
  );
  ro_i5 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i5_dout_net,
    output_port => ro_i5_output_port_net
  );
  ro_i6 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i6_dout_net,
    output_port => ro_i6_output_port_net
  );
  ro_i7 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_i7_dout_net,
    output_port => ro_i7_output_port_net
  );
  ro_q0 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q0_dout_net,
    output_port => ro_q0_output_port_net
  );
  ro_q1 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q1_dout_net,
    output_port => ro_q1_output_port_net
  );
  ro_q2 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q2_dout_net,
    output_port => ro_q2_output_port_net
  );
  ro_q3 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q3_dout_net,
    output_port => ro_q3_output_port_net
  );
  ro_q4 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q4_dout_net,
    output_port => ro_q4_output_port_net
  );
  ro_q5 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q5_dout_net,
    output_port => ro_q5_output_port_net
  );
  ro_q6 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q6_dout_net,
    output_port => ro_q6_output_port_net
  );
  ro_q7 : entity xil_defaultlib.sysgen_reinterpret_dfeb7611e4 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    input_port => cv_q7_dout_net,
    output_port => ro_q7_output_port_net
  );
  sel_inv : entity xil_defaultlib.sysgen_inverter_f7bac782f0 
  port map (
    clr => '0',
    ip => sel_up_q_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    op => sel_inv_op_net
  );
  sel_one : entity xil_defaultlib.sysgen_constant_1cdd2ca2d5 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => sel_one_op_net
  );
  sel_up : entity xil_defaultlib.interp2x_xlusamp 
  generic map (
    copy_samples => 0,
    d_arith => xlUnsigned,
    d_bin_pt => 0,
    d_width => 1,
    latency => 0,
    q_arith => xlUnsigned,
    q_bin_pt => 0,
    q_width => 1
  )
  port map (
    src_clr => '0',
    dest_clr => '0',
    en => "1",
    d => sel_one_op_net,
    src_clk => src_clk_net,
    src_ce => src_ce_net,
    dest_clk => src_clk_net_x0,
    dest_ce => src_ce_net_x0,
    q => sel_up_q_net
  );
  sl_i0 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 0,
    new_msb => 15,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i0_y_net
  );
  sl_i1 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 32,
    new_msb => 47,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i1_y_net
  );
  sl_i2 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 64,
    new_msb => 79,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i2_y_net
  );
  sl_i3 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 96,
    new_msb => 111,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i3_y_net
  );
  sl_i4 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 128,
    new_msb => 143,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i4_y_net
  );
  sl_i5 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 160,
    new_msb => 175,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i5_y_net
  );
  sl_i6 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 192,
    new_msb => 207,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i6_y_net
  );
  sl_i7 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 224,
    new_msb => 239,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_i7_y_net
  );
  sl_q0 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 16,
    new_msb => 31,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q0_y_net
  );
  sl_q1 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 48,
    new_msb => 63,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q1_y_net
  );
  sl_q2 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 80,
    new_msb => 95,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q2_y_net
  );
  sl_q3 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 112,
    new_msb => 127,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q3_y_net
  );
  sl_q4 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 144,
    new_msb => 159,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q4_y_net
  );
  sl_q5 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 176,
    new_msb => 191,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q5_y_net
  );
  sl_q6 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 208,
    new_msb => 223,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q6_y_net
  );
  sl_q7 : entity xil_defaultlib.interp2x_xlslice 
  generic map (
    new_lsb => 240,
    new_msb => 255,
    x_width => 256,
    y_width => 16
  )
  port map (
    x => reg_in_q_net,
    y => sl_q7_y_net
  );
  vld_i : entity xil_defaultlib.sysgen_constant_1cdd2ca2d5 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => vld_i_op_net
  );
  vld_q : entity xil_defaultlib.sysgen_constant_1cdd2ca2d5 
  port map (
    clk => '0',
    ce => '0',
    clr => '0',
    op => vld_q_op_net
  );
  cv_aresetn : entity xil_defaultlib.interp2x_xlconvert 
  generic map (
    bool_conversion => 1,
    din_arith => 1,
    din_bin_pt => 0,
    din_width => 1,
    dout_arith => 1,
    dout_bin_pt => 0,
    dout_width => 1,
    latency => 1,
    overflow => xlWrap,
    quantization => xlTruncate
  )
  port map (
    clr => '0',
    en => "1",
    din => gw_aresetn_net,
    clk => src_clk_net_x0,
    ce => src_ce_net_x0,
    dout => cv_aresetn_dout_net
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x_default_clock_driver is
  port (
    interp2x_sysclk : in std_logic;
    interp2x_sysce : in std_logic;
    interp2x_sysclr : in std_logic;
    interp2x_clk1 : out std_logic;
    interp2x_ce1 : out std_logic;
    interp2x_clk2 : out std_logic;
    interp2x_ce2 : out std_logic
  );
end interp2x_default_clock_driver;
architecture structural of interp2x_default_clock_driver is 
begin
  clockdriver_x0 : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 1,
    log_2_period => 1
  )
  port map (
    sysclk => interp2x_sysclk,
    sysce => interp2x_sysce,
    sysclr => interp2x_sysclr,
    clk => interp2x_clk1,
    ce => interp2x_ce1
  );
  clockdriver : entity xil_defaultlib.xlclockdriver 
  generic map (
    period => 2,
    log_2_period => 2
  )
  port map (
    sysclk => interp2x_sysclk,
    sysce => interp2x_sysce,
    sysclr => interp2x_sysclr,
    clk => interp2x_clk2,
    ce => interp2x_ce2
  );
end structural;
-- Generated from Simulink block 
library IEEE;
use IEEE.std_logic_1164.all;
library xil_defaultlib;
use xil_defaultlib.conv_pkg.all;
entity interp2x is
  port (
    gw_data : in std_logic_vector( 256-1 downto 0 );
    gw_aresetn : in std_logic_vector( 1-1 downto 0 );
    clk : in std_logic;
    gw_m_tdata : out std_logic_vector( 256-1 downto 0 );
    gw_m_tvalid : out std_logic_vector( 1-1 downto 0 )
  );
end interp2x;
architecture structural of interp2x is 
  attribute core_generation_info : string;
  attribute core_generation_info of structural : architecture is "interp2x,sysgen_core_2025_1,{,compilation=IP Catalog,block_icon_display=Default,family=zynquplusRFSOC,part=xczu48dr,speed=-2-e,package=fsvg1517,synthesis_language=vhdl,hdl_library=xil_defaultlib,synthesis_strategy=Vivado Synthesis Defaults,implementation_strategy=Vivado Implementation Defaults,testbench=0,interface_doc=0,ce_clr=0,clock_period=26.0417,system_simulink_period=2.60417e-08,waveform_viewer=0,axilite_interface=0,ip_catalog_plugin=0,hwcosim_burst_mode=0,simulation_time=0,concat=1,constant=3,convert=17,delay=1,fir_compiler_v7_2=2,inv=1,mux=8,reinterpret=32,slice=16,usamp=17,}";
  signal clk_1_net : std_logic;
  signal ce_1_net : std_logic;
  signal clk_2_net : std_logic;
  signal ce_2_net : std_logic;
begin
  interp2x_default_clock_driver : entity xil_defaultlib.interp2x_default_clock_driver 
  port map (
    interp2x_sysclk => clk,
    interp2x_sysce => '1',
    interp2x_sysclr => '0',
    interp2x_clk1 => clk_1_net,
    interp2x_ce1 => ce_1_net,
    interp2x_clk2 => clk_2_net,
    interp2x_ce2 => ce_2_net
  );
  interp2x_struct : entity xil_defaultlib.interp2x_struct 
  port map (
    gw_data => gw_data,
    gw_aresetn => gw_aresetn,
    clk_1 => clk_1_net,
    ce_1 => ce_1_net,
    clk_2 => clk_2_net,
    ce_2 => ce_2_net,
    gw_m_tdata => gw_m_tdata,
    gw_m_tvalid => gw_m_tvalid
  );
end structural;
