`timescale 1ps / 1ps
// Phase test of the Interp2x IP: the 256-bit input word changes every 2 cycles of the 38.4 MHz clock, starting on an
// even (PH = 0) or odd (PH = 1) cycle, as the OTFS_Tx word at 19.2 MHz does with either phase of the IP's internal
// clock enable. The output words are written to out_ph<PH>.txt (one hex word per cycle).
module tb_phase;
  parameter PH = 0;
  parameter NCYC = 4000;
  reg clk = 0;
  always #13021 clk = ~clk;                 // 38.4 MHz
  reg  [255:0] din = 0;
  wire [255:0] dout;
  wire [0:0]   vout;
  dut_ip dut (.clk(clk), .gw_data(din), .gw_m_tdata(dout), .gw_m_tvalid(vout));
  integer cyc = 0, f, k, w = 0;
  reg [31:0] seed = 32'h1234567;
  function [15:0] smp; input [31:0] s; begin smp = {{4{s[11]}}, s[11:0]}; end endfunction   // 12-bit samples: no saturation
  initial f = $fopen(PH ? "out_ph1.txt" : "out_ph0.txt", "w");
  always @(posedge clk) begin
    cyc <= cyc + 1;
    if ((cyc % 2) == PH) begin               // new word every 2 cycles, at the chosen phase
      for (k = 0; k < 16; k = k + 1) begin seed = seed * 1103515245 + 12345 + w; din[16*k +: 16] <= smp(seed >> 8); end
      w = w + 1;
    end
    $fwrite(f, "%h %h\n", vout, dout);
    if (cyc == NCYC) begin $fclose(f); $finish; end
  end
endmodule
