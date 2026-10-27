  sysgen_dut : entity xil_defaultlib.interp2x 
  port map (
    gw_data => gw_data,
    gw_aresetn => gw_aresetn,
    clk => clk,
    gw_m_tdata => gw_m_tdata,
    gw_m_tvalid => gw_m_tvalid
  );
