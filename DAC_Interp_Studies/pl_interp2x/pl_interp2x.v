`timescale 1ps / 1ps
// pl_interp2x: 2x interpolator between OTFS_Tx (8 complex samples per clock at 19.2 MHz = 153.6 MSps) and the
// RF-DAC AXI4-Stream (8 complex samples per clock at 38.4 MHz = 307.2 MSps, RF-DAC interpolation 20x).
//
// Data format on both sides (as OTFS_Tx m_tdata today): 256-bit word = 8 lanes of 32 bits, lane 0 in the LSBs and
// first in time; each lane = {Q[15:0], I[15:0]}, Q1.15.
//
// Clocks: clk_otfs 19.2 MHz, clk_fir 307.2 MHz, clk_axis 38.4 MHz, all from the same MMCM (frequency locked).
//   clk_otfs --[fifo_in]--> clk_fir: serializer (1 sample every 2 clocks) -> FIR Compiler (2x, 2 paths I/Q)
//   -> rounding/saturation -> deserializer (8 samples -> 1 word) --[fifo_out]--> clk_axis
// The FIR Compiler IP must be generated with the component name fir_interp2x (see the guide).
//
// Status (sticky, for the ILA): fifo_out underflow after start, fifo_out overflow, output saturation seen.
module pl_interp2x #(
    parameter integer OUT_W     = 40,   // width of one path of the FIR output (FIR Compiler, padded to bytes)
    parameter integer COEF_FRAC = 16,   // fractional bits of the coefficients
    parameter integer START_LVL = 8     // words in fifo_out before the output starts
) (
    input  wire         clk_otfs,
    input  wire         clk_fir,
    input  wire         clk_axis,
    input  wire         rst,            // active high, asynchronous (synchronized inside)

    input  wire [255:0] s_axis_tdata,   // from OTFS_Tx (clk_otfs)
    input  wire         s_axis_tvalid,
    output wire         s_axis_tready,

    output wire [255:0] m_axis_tdata,   // to the RF-DAC s00_axis (clk_axis)
    output wire         m_axis_tvalid,
    input  wire         m_axis_tready,

    output reg          st_underflow,   // clk_axis
    output reg          st_overflow,    // clk_fir
    output reg          st_saturated    // clk_fir
);

    // ---------------- resets ----------------
    wire rst_otfs, rst_fir, rst_axis;
    xpm_cdc_async_rst #(.DEST_SYNC_FF(4), .RST_ACTIVE_HIGH(1)) u_rst_otfs (.src_arst(rst), .dest_clk(clk_otfs), .dest_arst(rst_otfs));
    xpm_cdc_async_rst #(.DEST_SYNC_FF(4), .RST_ACTIVE_HIGH(1)) u_rst_fir  (.src_arst(rst), .dest_clk(clk_fir),  .dest_arst(rst_fir));
    xpm_cdc_async_rst #(.DEST_SYNC_FF(4), .RST_ACTIVE_HIGH(1)) u_rst_axis (.src_arst(rst), .dest_clk(clk_axis), .dest_arst(rst_axis));

    // ---------------- fifo_in: clk_otfs -> clk_fir ----------------
    wire [255:0] fin_tdata;
    wire         fin_tvalid;
    wire         fin_tready;

    xpm_fifo_axis #(
        .CLOCKING_MODE("independent_clock"), .FIFO_DEPTH(16), .FIFO_MEMORY_TYPE("auto"), .PACKET_FIFO("false"),
        .TDATA_WIDTH(256), .TDEST_WIDTH(1), .TID_WIDTH(1), .TUSER_WIDTH(1), .CDC_SYNC_STAGES(3),
        .USE_ADV_FEATURES("0000"), .RD_DATA_COUNT_WIDTH(5), .WR_DATA_COUNT_WIDTH(5), .ECC_MODE("no_ecc"),
        .RELATED_CLOCKS(0), .SIM_ASSERT_CHK(0)
    ) u_fifo_in (
        .s_aclk(clk_otfs), .m_aclk(clk_fir), .s_aresetn(~rst_otfs),
        .s_axis_tvalid(s_axis_tvalid), .s_axis_tready(s_axis_tready), .s_axis_tdata(s_axis_tdata),
        .s_axis_tdest(1'b0), .s_axis_tid(1'b0), .s_axis_tkeep({32{1'b1}}), .s_axis_tlast(1'b0),
        .s_axis_tstrb({32{1'b1}}), .s_axis_tuser(1'b0),
        .m_axis_tvalid(fin_tvalid), .m_axis_tready(fin_tready), .m_axis_tdata(fin_tdata),
        .m_axis_tdest(), .m_axis_tid(), .m_axis_tkeep(), .m_axis_tlast(), .m_axis_tstrb(), .m_axis_tuser(),
        .almost_empty_axis(), .almost_full_axis(), .dbiterr_axis(), .prog_empty_axis(), .prog_full_axis(),
        .rd_data_count_axis(), .sbiterr_axis(), .wr_data_count_axis(),
        .injectdbiterr_axis(1'b0), .injectsbiterr_axis(1'b0)
    );

    // ---------------- serializer (clk_fir): one lane per FIR transfer, next word prefetched ----------------
    reg  [255:0] word;
    reg          have;
    reg  [2:0]   lane;
    wire         fir_s_tready;
    wire         fire = have & fir_s_tready;
    wire         last = fire & (lane == 3'd7);

    assign fin_tready = ~have | last;

    always @(posedge clk_fir) begin
        if (rst_fir) begin
            have <= 1'b0;
            lane <= 3'd0;
        end else if (fin_tvalid & fin_tready) begin
            word <= fin_tdata;
            have <= 1'b1;
            lane <= 3'd0;
        end else if (last) begin
            have <= 1'b0;
        end else if (fire) begin
            lane <= lane + 3'd1;
        end
    end

    // ---------------- FIR Compiler: interpolation 2x, 2 paths (path 0 = I, path 1 = Q) ----------------
    wire                 fir_m_tvalid;
    wire [2*OUT_W-1:0]   fir_m_tdata;

    fir_interp2x u_fir (
        .aclk(clk_fir),
        .aresetn(~rst_fir),
        .s_axis_data_tvalid(have),
        .s_axis_data_tready(fir_s_tready),
        .s_axis_data_tdata(word[32*lane +: 32]),
        .m_axis_data_tvalid(fir_m_tvalid),
        .m_axis_data_tdata(fir_m_tdata)
    );

    // ---------------- rounding (half up at bit COEF_FRAC) and saturation to 16 bits ----------------
    function [16:0] rnd_sat;            // {saturated flag, value}
        input signed [OUT_W-1:0] a;
        reg   signed [OUT_W:0]   r;
        reg   signed [OUT_W:0]   q;
        begin
            r = $signed({a[OUT_W-1], a}) + $signed({{(OUT_W-COEF_FRAC+1){1'b0}}, 1'b1, {(COEF_FRAC-1){1'b0}}});
            q = r >>> COEF_FRAC;
            if (q > 32767)       rnd_sat = {1'b1, 16'sh7FFF};
            else if (q < -32768) rnd_sat = {1'b1, 16'sh8000};
            else                 rnd_sat = {1'b0, q[15:0]};
        end
    endfunction

    wire [16:0] ri = rnd_sat(fir_m_tdata[OUT_W-1:0]);
    wire [16:0] rq = rnd_sat(fir_m_tdata[2*OUT_W-1:OUT_W]);

    reg  [31:0] smp;
    reg         smp_v;
    always @(posedge clk_fir) begin
        if (rst_fir) begin
            smp_v        <= 1'b0;
            st_saturated <= 1'b0;
        end else begin
            smp_v <= fir_m_tvalid;
            smp   <= {rq[15:0], ri[15:0]};
            if (fir_m_tvalid & (ri[16] | rq[16])) st_saturated <= 1'b1;
        end
    end

    // ---------------- deserializer (clk_fir): 8 samples -> 256-bit word ----------------
    reg  [223:0] acc_w;
    reg  [2:0]   cnt;
    reg  [255:0] ow;
    reg          ow_v;
    wire         fout_s_tready;

    always @(posedge clk_fir) begin
        if (rst_fir) begin
            cnt         <= 3'd0;
            ow_v        <= 1'b0;
            st_overflow <= 1'b0;
        end else begin
            ow_v <= 1'b0;
            if (smp_v) begin
                cnt <= cnt + 3'd1;
                if (cnt == 3'd7) begin
                    ow   <= {smp, acc_w};
                    ow_v <= 1'b1;
                end else begin
                    acc_w[32*cnt +: 32] <= smp;
                end
            end
            if (ow_v & ~fout_s_tready) st_overflow <= 1'b1;
        end
    end

    // ---------------- fifo_out: clk_fir -> clk_axis ----------------
    wire [255:0] fout_tdata;
    wire         fout_tvalid;
    wire [5:0]   fout_rd_count;
    reg          started;

    xpm_fifo_axis #(
        .CLOCKING_MODE("independent_clock"), .FIFO_DEPTH(32), .FIFO_MEMORY_TYPE("auto"), .PACKET_FIFO("false"),
        .TDATA_WIDTH(256), .TDEST_WIDTH(1), .TID_WIDTH(1), .TUSER_WIDTH(1), .CDC_SYNC_STAGES(3),
        .USE_ADV_FEATURES("0400"), .RD_DATA_COUNT_WIDTH(6), .WR_DATA_COUNT_WIDTH(6), .ECC_MODE("no_ecc"),
        .RELATED_CLOCKS(0), .SIM_ASSERT_CHK(0)
    ) u_fifo_out (
        .s_aclk(clk_fir), .m_aclk(clk_axis), .s_aresetn(~rst_fir),
        .s_axis_tvalid(ow_v), .s_axis_tready(fout_s_tready), .s_axis_tdata(ow),
        .s_axis_tdest(1'b0), .s_axis_tid(1'b0), .s_axis_tkeep({32{1'b1}}), .s_axis_tlast(1'b0),
        .s_axis_tstrb({32{1'b1}}), .s_axis_tuser(1'b0),
        .m_axis_tvalid(fout_tvalid), .m_axis_tready(started & m_axis_tready), .m_axis_tdata(fout_tdata),
        .m_axis_tdest(), .m_axis_tid(), .m_axis_tkeep(), .m_axis_tlast(), .m_axis_tstrb(), .m_axis_tuser(),
        .almost_empty_axis(), .almost_full_axis(), .dbiterr_axis(), .prog_empty_axis(), .prog_full_axis(),
        .rd_data_count_axis(fout_rd_count), .sbiterr_axis(), .wr_data_count_axis(),
        .injectdbiterr_axis(1'b0), .injectsbiterr_axis(1'b0)
    );

    // start reading only after START_LVL words, then one word per clock (the RF-DAC reads every cycle)
    always @(posedge clk_axis) begin
        if (rst_axis) begin
            started      <= 1'b0;
            st_underflow <= 1'b0;
        end else begin
            if (fout_rd_count >= START_LVL) started <= 1'b1;
            if (started & m_axis_tready & ~fout_tvalid) st_underflow <= 1'b1;
        end
    end

    assign m_axis_tvalid = started & fout_tvalid;
    assign m_axis_tdata  = m_axis_tvalid ? fout_tdata : 256'd0;

endmodule
