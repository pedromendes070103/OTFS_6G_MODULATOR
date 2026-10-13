  sysgen_dut : entity xil_defaultlib.otfs_tx 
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
