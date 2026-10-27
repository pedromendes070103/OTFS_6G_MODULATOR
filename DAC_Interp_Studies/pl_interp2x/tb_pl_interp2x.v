`timescale 1ps / 1ps
// Testbench of pl_interp2x: drives tb_in.hex at clk_otfs, writes the output words to tb_rtl_out.hex.
// Clocks with exact ratios 1 : 8 : 16 (clk_fir : clk_axis : clk_otfs), as from one MMCM.
module tb_pl_interp2x;
    parameter integer N_IN   = 1024;     // input words in tb_in.hex
    parameter integer N_TAIL = 64;       // zero words sent after the data, to flush the filter
    parameter integer N_OUT  = 2*N_IN + 2*N_TAIL - 16;

    reg clk_fir = 0, clk_axis = 0, clk_otfs = 0, rst = 1;
    always #1625  clk_fir  = ~clk_fir;   // 3.25 ns
    always #13000 clk_axis = ~clk_axis;  // 26 ns
    always #26000 clk_otfs = ~clk_otfs;  // 52 ns

    reg  [255:0] mem [0:N_IN-1];
    reg  [255:0] s_tdata;
    reg          s_tvalid;
    wire         s_tready;
    wire [255:0] m_tdata;
    wire         m_tvalid;
    wire         st_underflow, st_overflow, st_saturated;

    pl_interp2x dut (
        .clk_otfs(clk_otfs), .clk_fir(clk_fir), .clk_axis(clk_axis), .rst(rst),
        .s_axis_tdata(s_tdata), .s_axis_tvalid(s_tvalid), .s_axis_tready(s_tready),
        .m_axis_tdata(m_tdata), .m_axis_tvalid(m_tvalid), .m_axis_tready(1'b1),
        .st_underflow(st_underflow), .st_overflow(st_overflow), .st_saturated(st_saturated));

    integer k = 0, nout = 0, stalls = 0, fo;
    initial begin
        $readmemh("tb_in.hex", mem);
        fo = $fopen("tb_rtl_out.hex", "w");
        s_tvalid = 0; s_tdata = 0;
        #500000 rst = 0;
    end

    // source: one word per clk_otfs while tready (OTFS_Tx streams continuously)
    always @(posedge clk_otfs) begin
        if (!rst) begin
            if (s_tvalid && !s_tready) begin
                stalls = stalls + 1;
                if (stalls <= 3 || k > 40) $display("STALL at input word %0d, t=%0t ps", k, $time);
            end
            if (!s_tvalid || s_tready) begin
                s_tvalid <= (k < N_IN + N_TAIL);
                s_tdata  <= (k < N_IN) ? mem[k] : 256'd0;
                if (k < N_IN + N_TAIL) k = k + 1;
            end
        end
    end

    // sink
    always @(posedge clk_axis) begin
        if (m_tvalid) begin
            $fdisplay(fo, "%064h", m_tdata);
            nout = nout + 1;
            if (nout == N_OUT) begin
                $fclose(fo);
                $display("TB_DONE out_words=%0d input_stalls=%0d underflow=%0d overflow=%0d saturated=%0d",
                         nout, stalls, st_underflow, st_overflow, st_saturated);
                $finish;
            end
        end
    end

    initial begin
        #400000000;
        $display("TB_TIMEOUT out_words=%0d input_stalls=%0d", nout, stalls);
        $finish;
    end
endmodule
