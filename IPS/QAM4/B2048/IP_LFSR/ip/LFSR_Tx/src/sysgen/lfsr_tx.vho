  sysgen_dut : entity xil_defaultlib.lfsr_tx 
  port map (
    load => load,
    m_ready => m_ready,
    reset => reset,
    seed => seed,
    clk => clk,
    m_tdata => m_tdata,
    m_tvalid => m_tvalid
  );
