`timescale 1ps / 1ps
// Interp2x fed with the real OTFS_Tx output of the 4096-QAM build (ILA capture, ila4096_words.hex): each word is held
// for 2 cycles of the 38.4 MHz clock, starting on an even (PH = 0) or odd (PH = 1) cycle. With HAS_RST defined, the
// IP's aresetn is low until cycle RST_CYC. Output words (with valid = 1) are written to out_<TAG>.txt.
module tb_ila;
  parameter PH = 0;
  parameter RST_CYC = 40;
  parameter NW = 12030;
  parameter START = 100;
  reg clk = 0;
  always #13021 clk = ~clk;
  reg  [255:0] mem [0:NW-1];
  reg  [255:0] din = 0;
  reg          rstn = 0;
  wire [255:0] dout;
  wire [0:0]   vout;
`ifdef HAS_RST
  dut_ip dut (.clk(clk), .gw_data(din), .gw_aresetn(rstn), .gw_m_tdata(dout), .gw_m_tvalid(vout));
`else
  dut_ip dut (.clk(clk), .gw_data(din), .gw_m_tdata(dout), .gw_m_tvalid(vout));
`endif
  integer cyc = 0, w = 0, f;
  initial begin $readmemh("ila4096_words.hex", mem); f = $fopen("out_tb_ila.txt", "w"); end
  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (cyc == RST_CYC) rstn <= 1'b1;
    if (cyc >= START && (cyc % 2) == PH) begin
      din <= (w < NW) ? mem[w] : 256'd0; w = w + 1;
    end
    if (vout == 1'b1) $fwrite(f, "%h\n", dout);
    if (cyc == START + 2*NW + 400) begin $fclose(f); $finish; end
  end
endmodule
