function explore_frac_delay(blocksList, taus, fileName, outDir)
%EXPLORE_FRAC_DELAY  Tests whether a per-block fractional sampling delay explains the EVM "U".
%   explore_frac_delay()
%   explore_frac_delay(blocksList, taus, fileName, outDir)
%
%   Hypothesis: a small sampling-clock offset (SCO) between TX and RX makes the
%   fractional part of the channel delay drift from block to block, so the
%   integer-tap channel estimate is good only when the fractional delay is
%   near 0 (min EVM) and poor near +-0.5 sample (max EVM).
%
%   For each block, the pilot+data segment is shifted by a fractional delay tau
%   (FFT phase ramp) before demodulation, the pilot-based LMMSE pipeline of
%   gen_thesis_figs is run, and EVM/BER are recorded for every tau.
%   Printed per block:
%     EVM0/BER0       result at tau = 0 (the baseline, as in gen_thesis_figs)
%     tauBest         tau (samples) that minimizes EVM
%     EVMbest/BERbest result at tauBest
%     Efwd%           share of the Hdd energy inside the 8 forward taps that
%                     estimateMultipathTaps keeps (baseline tau = 0)
%     Epre%           share of the Hdd energy in the 4 delay rows BEFORE the
%                     main path, which that estimator throws away
%   Then it fits tauBest vs capture position to estimate the drift rate
%   (ppm), to compare with CFO/fc, and saves two figures.
%
%   Interpretation: if EVMbest is low (~6%) for ALL blocks and tauBest varies
%   smoothly with the block, the fractional delay is the cause. If EVM does
%   not improve, this hypothesis is ruled out.
%
%   blocksList  block indices (default: all valid blocks)
%   taus        delays to test, in samples (default -0.5:0.125:0.5)
%   fileName    capture in data/uxa_captures (default 'iq_pilot.mat')
%   outDir      where to save figures (default <repo>/figures/<mode>/uxa_diagnostics)
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 2 || isempty(taus), taus = -0.5:0.125:0.5; end
if nargin < 3 || isempty(fileName), fileName = 'iq_pilot.mat'; end
if nargin < 4 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_diagnostics', 'x')); end
if ~exist(outDir, 'dir'), mkdir(outDir); end
taus = taus(:).';
if ~any(taus == 0), taus = sort([taus 0]); end
[~, tau0Idx] = min(abs(taus));

%% Setup (same pipeline as gen_thesis_figs)
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = otfs_capture_pilot_gain(fileName) * exp(1i*pi/4);   % pilot amplitude of the capture (16 for the design, 1 for the earlier build)
frame_len = size(txOut_matrix, 1);
Meff = padLen + M;
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

d = load(otfs_datapath(fileName));
rxRaw = d.Y(:); rxRaw_norm = rxRaw / rms(rxRaw);

hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
validBlocks = find(hist_pico > 0.42);
if nargin < 1 || isempty(blocksList), blocksList = validBlocks.'; end
fprintf('Capture: %s | valid blocks: %s\n', fileName, num2str(validBlocks.'));

% Global CFO and in-situ SNR from the first valid block (as in gen_thesis_figs)
refBlock = validBlocks(1);
init_data = hist_atraso(refBlock) + 1;
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;
rxWindow_raw0 = rxRaw_dc(init_data:init_data+frame_len-1);
t_janela = (0:length(rxWindow_raw0)-1)'/Fs;
cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_raw0 .* exp(-1i*2*pi*cfo_test(k)*t_janela);
    Yt = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    Yt = Yt(:)/rms(Yt(:));
    metrica(k) = abs(mean(Yt.^4));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);

guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw0(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw0).^2) - noise_power_est;
n0_real = 1/10^(10*log10(signal_power_est/noise_power_est)/10);
fprintf('CFO = %d Hz, in-situ SNR = %.2f dB\n\n', true_cfo, 10*log10(signal_power_est/noise_power_est));

P = struct('M',M,'N',N,'padLen',padLen,'padType',padType,'Meff',Meff,'Pdd',Pdd, ...
    'pilotBin',pilotBin,'n0',n0_real,'evmMeas',evmMeas,'custom_demapper',custom_demapper);

%% Sweep tau per block
nb = numel(blocksList);
evmAll = nan(nb, numel(taus)); berAll = nan(nb, numel(taus));
fwd0 = nan(nb,1); pre0 = nan(nb,1); pos = nan(nb,1);
margin = 64;   % extra samples on each side, so the FFT shift has no edge wrap inside the frames
fprintf('%5s %8s %8s %8s %9s %9s %8s %8s\n', 'Block', 'EVM0%', 'BER0', 'tauBest', 'EVMbest%', 'BERbest', 'Efwd%', 'Epre%');
for bi = 1:nb
    b = blocksList(bi);
    d0 = hist_atraso(b) + 1;
    p0 = d0 - frame_len;
    lo = p0 - margin; hi = d0 + frame_len - 1 + margin;
    if lo < 1 || hi > length(rxRaw_cfo)
        fprintf('%5d  skipped (segment outside the capture)\n', b); continue;
    end
    pos(bi) = p0;
    seg = rxRaw_cfo(lo:hi);
    tx_bits = output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :);
    Xref = reshape(blocks_3d(:,:,b), [], 1);
    for ti = 1:numel(taus)
        s2 = fracDelay(seg, taus(ti));
        pil = s2(margin+1 : margin+frame_len);
        dat = s2(margin+frame_len+1 : margin+2*frame_len);
        [evmAll(bi,ti), berAll(bi,ti), fw, pr] = scoreFrames(pil, dat, Xref, tx_bits, P);
        if ti == tau0Idx, fwd0(bi) = fw; pre0(bi) = pr; end
    end
    [evmBest, tiBest] = min(evmAll(bi,:));
    fprintf('%5d %8.2f %8.1e %8.3f %9.2f %9.1e %8.1f %8.1f\n', b, evmAll(bi,tau0Idx), berAll(bi,tau0Idx), ...
        taus(tiBest), evmBest, berAll(bi,tiBest), 100*fwd0(bi), 100*pre0(bi));
end

%% Summary
ok = ~isnan(pos);
[evmBestV, tiBestV] = min(evmAll, [], 2);
tauBest = taus(tiBestV).';
fprintf('\nMean EVM: tau=0 -> %.2f%%   best tau per block -> %.2f%%\n', mean(evmAll(ok,tau0Idx)), mean(evmBestV(ok)));
fprintf('Worst-block EVM: tau=0 -> %.2f%%   best tau -> %.2f%%\n', max(evmAll(ok,tau0Idx)), max(evmBestV(ok)));
cc = corrcoef(evmAll(ok,tau0Idx), 1 - fwd0(ok));
fprintf('Correlation between EVM(tau=0) and Hdd energy outside the kept taps (1-Efwd): %.2f\n', cc(1,2));

% Drift rate: unwrap tauBest (period 1 sample) along capture position
if nnz(ok) >= 4
    [posS, ord] = sort(pos(ok));
    tb = tauBest(ok); tb = tb(ord);
    ph = unwrap(2*pi*tb);
    cf = polyfit(posS, ph/(2*pi), 1);        % samples of delay per sample of capture
    ppm_est = cf(1)*1e6;
    ppm_cfo = true_cfo / 3.5e9 * 1e6;         % CFO/fc, fc = 3.5 GHz (as in Teo_Studies)
    fprintf('Delay drift from the fit: %+.3f ppm (slip of 1 sample every %.1f blocks)\n', ppm_est, 1/abs(cf(1))/(2*frame_len));
    fprintf('CFO/fc for comparison:    %+.3f ppm\n', ppm_cfo);
    fprintf('(the fit is only indicative: tauBest has a resolution of %.3f sample and wraps every 1 sample)\n', min(diff(taus)));
end

%% Figures
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
blk = blocksList(:);
fig1 = figure('Color','w','Units','centimeters','Position',[2 2 18 10]);
plot(blk(ok), evmAll(ok,tau0Idx), '-o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(blk(ok), evmBestV(ok), '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
xlabel('Transmitted Block Index'); ylabel('EVM [%]'); grid on;
legend('\tau = 0', 'best \tau per block', 'Location', 'northoutside', 'Orientation', 'horizontal');
exportgraphics(fig1, fullfile(outDir, 'diag_frac_delay_evm.pdf'), 'ContentType', 'vector');

fig2 = figure('Color','w','Units','centimeters','Position',[2 2 18 10]);
plot(blk(ok), tauBest(ok), '-o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
xlabel('Transmitted Block Index'); ylabel('Best fractional delay [samples]'); grid on;
ylim([min(taus) max(taus)]);
exportgraphics(fig2, fullfile(outDir, 'diag_frac_delay_tau.pdf'), 'ContentType', 'vector');
fprintf('\nFigures written to: %s\n', outDir);
end

function y = fracDelay(x, tau)
% Delays x by tau samples (tau > 0 delays, tau < 0 advances) with an FFT phase ramp.
    n = numel(x);
    f = [0:ceil(n/2)-1, -floor(n/2):-1].' / n;      % cycles/sample
    y = ifft(fft(x) .* exp(-1i*2*pi*f*tau));
end

function [evm, ber, fracFwd, fracPre] = scoreFrames(pil, dat, Xref, tx_bits, P)
% Same pilot-based LMMSE pipeline as gen_thesis_figs, on given pilot/data frames.
    M = P.M; N = P.N;
    Ydd = helperOTFSdemod(pil, M, P.padLen, 0, P.padType);
    Hdd = Ydd * conj(P.Pdd(1,P.pilotBin)) / (abs(P.Pdd(1,P.pilotBin))^2 + P.n0);

    % Where the energy of Hdd is: kept taps (8 forward from the peak) vs rows before the peak
    [~, iPk] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), iPk);
    Etot = sum(abs(Hdd(:)).^2);
    fracFwd = sum(abs(Hdd(mod((lp-1) + (0:7), M) + 1, vp)).^2) / Etot;
    fracPre = sum(abs(Hdd(mod((lp-1) - (1:4), M) + 1, vp)).^2) / Etot;

    chanEst = estimateMultipathTaps(Hdd, P.pilotBin, M, 8);
    G = getG(M, N, chanEst, P.padLen, P.padType);
    A = (G'*G) + P.n0*sum(abs(chanEst.pathGains).^2)*speye(P.Meff*N);
    [y_otfs, ~] = pcg(A, G'*dat, 1e-6, 300);
    Xhat = helperOTFSdemod(y_otfs, M, P.padLen, 0, P.padType);
    hardDec = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
    rg = sum(conj(hardDec(:)).*Xhat(:)) / sum(abs(hardDec(:)).^2);
    Xhat = Xhat / rg;
    evm = P.evmMeas(Xref, Xhat(:));
    rx_integers = P.custom_demapper(Xhat);
    rx_bits = zeros(M*N/8, 16);
    for c = 1:8
        rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
        rx_bits(:,2*c) = mod(rx_integers(:,c),2);
    end
    [~, ber] = biterr(tx_bits, rx_bits);
end

function [atraso_pico, max_pico] = correlate_block_magnitude(rx_signal, block_waveform)
    L_bloco = length(block_waveform);
    rx_mag = abs(rx_signal); rx_mag_zm = rx_mag - mean(rx_mag);
    cum = cumsum([0; rx_mag_zm.^2]);
    energia_local_sq = cum(L_bloco+1:end) - cum(1:end-L_bloco);
    energia_local_sq(energia_local_sq < 0) = 0;
    energia_local_rx = sqrt(energia_local_sq); energia_local_rx(energia_local_rx==0)=1;
    tx_mag = abs(block_waveform); tx_mag_zm = tx_mag - mean(tx_mag);
    norm_bloco = norm(tx_mag_zm);
    acor_full = filter(flipud(tx_mag_zm), 1, rx_mag_zm);
    acor_valido = acor_full(L_bloco:end);
    acor_norm = abs(acor_valido) ./ (energia_local_rx * norm_bloco);
    [max_pico, idx_pico] = max(acor_norm);
    atraso_pico = idx_pico - 1;
end

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
end

function G = getG(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen; lmax = padLen;
    else
        Meff = M; lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N; P = length(chanParams.pathDelays);
    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p); lp = chanParams.pathDelays(p); vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        v = g(l+1, l+1:end);
        G = G + sparse((1+l):MN, 1:(MN-l), v, MN, MN);
    end
end
