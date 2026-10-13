  sysgen_dut : entity xil_defaultlib.qam_mapper 
  port map (
    s_tdata => s_tdata,
    s_tvalid => s_tvalid,
    clk => clk,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
