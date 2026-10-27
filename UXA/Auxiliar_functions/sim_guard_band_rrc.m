function R = sim_guard_band_rrc(alpha, spans, snrdB, nFrames)
%SIM_GUARD_BAND_RRC Guard band in frequency: lower symbol rate of the modulator, shaped by an RRC filter.
%   The OTFS waveform is critically sampled: at 153.6 MSps it fills the whole input band of the RF-DAC, whose
%   interpolation chain (PG269, sim_interp_filter_tail_pg269.m) is flat only up to 80% of it. This script compares,
%   for 4-QAM with the grid of this work (M = 512, N = 32, ZP of 40):
%     A. the current transmitter: modulator at 153.6 MSps straight into the RF-DAC; receiver band-limited to the
%        capture band, equalized with one tap, with four taps (0..3) and with the two-sided window (-20..39), the
%        taps being those of the known chain (best case for each model);
%     B. modulator at 76.8 MSps, interpolation by 2 with a root-raised cosine of roll-off ALPHA (occupied band
%        76.8*(1+ALPHA) MHz, 122.88 MHz for ALPHA = 0.6, i.e. 80% of 153.6), then the same RF-DAC; receiver with the
%        matched RRC and decimation by 2, no equalizer beyond the common complex gain. One run per RRC span (in
%        symbols) in SPANS, with 16-bit coefficients.
%     C. modulator at 122.88 MSps, root-raised cosine of roll-off 0.25 and resampling by 5/4 to 153.6 MSps (occupied
%        band 153.6 MHz, the option discussed in the future work of the thesis), same RF-DAC and matched receiver.
%   Same transmitted power and same noise density (SNRDB over the 153.6 MHz capture band) in all, so B and C also get
%   the gain of the matched filter. Prints mean EVM, PAPR, the level of the transmitted spectrum at the edges and the
%   multipliers of the interpolator (8 output samples per clock, as the AXI stream of the RF-DAC).
%
%   R = sim_guard_band_rrc()                         % alpha 0.6, spans [6 8 12 16], 36 dB, 8 frames
%   R = sim_guard_band_rrc(0.5, 8, Inf)              % noiseless, to see the ISI alone
%   R = sim_guard_band_rrc([], 24, Inf)               % noiseless; case C gives 0.33 % (the value of the thesis), 0.30 % for longer spans
if nargin < 1 || isempty(alpha), alpha = 0.6; end
if nargin < 2 || isempty(spans), spans = [6 8 12 16]; end
if nargin < 3 || isempty(snrdB), snrdB = 36; end
if nargin < 4 || isempty(nFrames), nFrames = 8; end
M = 512; N = 32; padLen = 40; L = (M+padLen)*N; fs = 153.6e6; rng(1);

evalc('Rf = sim_interp_filter_tail_pg269();'); W = 300;
hDac = Rf.taps(Rf.main + (-W:W)).';                     % RF-DAC chain at 153.6 MSps, zero phase
dac = @(x) conv(x, hDac, 'same');

% Frames with random 4-QAM symbols (first and last frames only guard the filters)
X = cell(nFrames+2, 1); x = [];
for k = 1:nFrames+2
    X{k} = (sign(randn(M,N)) + 1i*sign(randn(M,N))) / sqrt(2);
    x = [x; helperOTFSmod(X{k}, padLen, 'ZP')]; %#ok<AGROW>
end
inner = 2:nFrames+1;
noise = @(y, p) y + sqrt(p/2) * (randn(size(y)) + 1i*randn(size(y)));
evm = @(Xh, Xr) 100 * sqrt(mean(abs(Xh(:) - Xr(:)).^2) / mean(abs(Xr(:)).^2));
fixgain = @(Xh, Xr) Xh * (Xr(:)'*Xh(:) / (Xh(:)'*Xh(:)))';     % common complex gain, from the known symbols

%% A. Current transmitter
ya = dac(x); Pa = mean(abs(ya).^2); n0 = Pa / 10^(snrdB/10);
ra = noise(ya, n0);
cfg = {0, 0:3, -20:39}; names = {'one tap', 'four taps 0..3', 'two-sided -20..39'};
fprintf('\n=== A. Modulator at 153.6 MSps into the RF-DAC (signal fills its input band), SNR %g dB ===\n', snrdB);
for ci = 1:numel(cfg)
    ds = cfg{ci}; g = hDac(W+1+ds); e = zeros(numel(inner), 1);
    for q = 1:numel(inner)
        k = inner(q); r = ra((k-1)*L + (1:L));
        G = sparse(L, L);
        for t = 1:numel(ds)
            s = ds(t);
            if s >= 0, G = G + sparse(1+s:L, 1:L-s, g(t)*ones(1,L-s), L, L);
            else, G = G + sparse(1:L+s, 1-s:L, g(t)*ones(1,L+s), L, L); end
        end
        y = (G'*G + (n0/Pa)*speye(L)) \ (G'*r);
        Xh = helperOTFSdemod(y, M, padLen, 0, 'ZP'); e(q) = evm(fixgain(Xh, X{k}), X{k});
    end
    R.A(ci) = mean(e); fprintf('  %-20s EVM %.2f%%\n', names{ci}, R.A(ci));
end
R.papr_A = papr(ya);

%% B. Modulator at 76.8 MSps, RRC interpolation by 2
fprintf('\n=== B. Modulator at 76.8 MSps, RRC x2 with roll-off %.2f (occupied %.2f MHz = %.0f%% of 153.6), same power and noise ===\n', ...
    alpha, 76.8*(1+alpha), 100*(1+alpha)/2);
fprintf('  %6s %8s %8s %10s %18s\n', 'span', 'taps', 'EVM', 'PAPR', 'DSPs (8 out/clk)');
for si = 1:numel(spans)
    h = rcosdesign(alpha, spans(si), 2, 'sqrt'); h = round(h / max(h) * 32767) / 32767; h = h / sqrt(sum(h.^2));
    D = (numel(h) - 1) / 2;                           % group delay of one filter, in output samples
    u = upfirdn(x, h * sqrt(2), 2); u = u(D+1 : D+2*numel(x));
    yb = dac(u); yb = yb * sqrt(Pa / mean(abs(yb).^2));
    rb = noise(yb, n0);
    v = upfirdn(rb, h, 1); v = v(D+1 : D+numel(rb)); v = v(1:2:end);
    e = zeros(numel(inner), 1);
    for q = 1:numel(inner)
        k = inner(q); Xh = helperOTFSdemod(v((k-1)*L + (1:L)), M, padLen, 0, 'ZP'); e(q) = evm(fixgain(Xh, X{k}), X{k});
    end
    dsp = 8 * ceil(numel(h)/2 / 2);                    % per output sample: half of the taps (polyphase), halved again by symmetry
    R.B(si) = mean(e); R.papr_B(si) = papr(yb);
    fprintf('  %6d %8d %7.2f%% %8.2f dB %12d\n', spans(si), numel(h), R.B(si), R.papr_B(si), dsp);
    if si == numel(spans), yLast = yb; end
end

%% C. Modulator at 122.88 MSps, RRC with roll-off 0.25 and resampling by 5/4 to 153.6 MSps
% Occupied band 122.88*(1+0.25) = 153.6 MHz. The transmitter interpolates by 5 with the RRC (614.4 MSps, 5 samples per
% symbol) and keeps one sample in 4; the receiver inserts zeros (x4), applies the matched RRC and keeps one sample
% in 5, at the symbol instants. The RF-DAC chain is the same as in A and B.
alphaC = 0.25;
fprintf('\n=== C. Modulator at 122.88 MSps, RRC roll-off %.2f, resampling 5/4 (occupied %.2f MHz), same power and noise ===\n', ...
    alphaC, 122.88*(1+alphaC));
fprintf('  %6s %8s %8s %10s\n', 'span', 'taps', 'EVM', 'PAPR');
for si = 1:numel(spans)
    h = rcosdesign(alphaC, spans(si), 5, 'sqrt'); h = round(h / max(h) * 32767) / 32767; h = h / sqrt(sum(h.^2));
    D = (numel(h) - 1) / 2;
    u = upfirdn(x, h * sqrt(5), 5); u = u(D+1 : D+5*numel(x));         % 614.4 MSps, aligned with the symbols
    yc = dac(u(1:4:end)); yc = yc * sqrt(Pa / mean(abs(yc).^2));       % 153.6 MSps into the RF-DAC
    rc = noise(yc, n0);
    up4 = zeros(4*numel(rc), 1); up4(1:4:end) = rc;
    v = conv(up4, h); v = v(D+1 : D+numel(up4)); v = v(1:5:end); v = v(1:numel(x));
    e = zeros(numel(inner), 1);
    for q = 1:numel(inner)
        k = inner(q); Xh = helperOTFSdemod(v((k-1)*L + (1:L)), M, padLen, 0, 'ZP'); e(q) = evm(fixgain(Xh, X{k}), X{k});
    end
    R.C(si) = mean(e); R.papr_C(si) = papr(yc);
    fprintf('  %6d %8d %7.2f%% %8.2f dB\n', spans(si), numel(h), R.C(si), R.papr_C(si));
end

%% Spectra at the RF-DAC output (referred to the 153.6 MHz band)
[pa, f] = pwelch(ya, hann(4096), 2048, 4096, fs, 'centered'); pb = pwelch(yLast, hann(4096), 2048, 4096, fs, 'centered');
lv = @(p, f0) 10*log10(mean(p(abs(f - f0) <= 1e6)) / mean(p(abs(f) < 30e6)));
fprintf('\nTransmitted spectrum, dB re in-band mean (+-1 MHz):\n  %10s %8s %8s %8s %8s %8s\n', 'MHz', '55', '61.44', '66', '70', '74');
fprintf('  %10s %+8.1f %+8.1f %+8.1f %+8.1f %+8.1f\n', 'A', lv(pa,55e6), lv(pa,61.44e6), lv(pa,66e6), lv(pa,70e6), lv(pa,74e6));
fprintf('  %10s %+8.1f %+8.1f %+8.1f %+8.1f %+8.1f\n', 'B', lv(pb,55e6), lv(pb,61.44e6), lv(pb,66e6), lv(pb,70e6), lv(pb,74e6));
R.f = f; R.pa = pa; R.pb = pb;
fprintf('Raw bit rate: A %.1f Mbit/s, B %.1f Mbit/s, C %.1f Mbit/s (4-QAM, data frames only, without the pilot frames)\n', ...
    2*153.6*M/(M+padLen), 2*76.8*M/(M+padLen), 2*122.88*M/(M+padLen));
end

function p = papr(y)
a = abs(y).^2; s = sort(a); p = 10*log10(s(ceil(0.9999*numel(s))) / mean(a));   % 99.99% point of the CCDF
end
