function explore_sco_correction(ppm, tau0, fileName, outDir)
%EXPLORE_SCO_CORRECTION  Practical fix for the sampling-clock drift: ONE linear delay model for the whole capture.
%   explore_sco_correction()                     estimates ppm and tau0 by itself, then corrects
%   explore_sco_correction(ppm, tau0)            uses given values (skips the estimation)
%   explore_sco_correction([], [], fileName, outDir)
%
%   Model: the fractional delay of a block starting at sample p is
%       tau(p) = ppm*1e-6 * p + tau0     (samples, wrapped to [-0.5, 0.5])
%   Every block is delayed by tau(p) before demodulation (FFT phase ramp,
%   locally equivalent to resampling the capture with the drift ppm).
%   This is what a receiver could do without any per-block search.
%
%   Without arguments, it first estimates ppm and tau0 on ~1/3 of the valid
%   blocks (per-block search of the best tau in steps of 0.1 sample, refined
%   by a parabola, then a line fit on the unwrapped tau vs. capture position),
%   then applies the model to ALL blocks.
%
%   Printed per block: EVM/BER at tau = 0 (baseline) and with the model, plus
%   the model tau. Summary compares ppm with CFO/fc. Saves
%   diag_sco_correction_evm.pdf in outDir.
%
%   Reading: if the EVM after the correction is flat (~7-9%) in all blocks and
%   BER is 0, a single (ppm, tau0) pair is enough. Blocks the model does not
%   fix point to something other than clock drift.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1, ppm = []; end
if nargin < 2, tau0 = []; end
if nargin < 3 || isempty(fileName), fileName = 'iq_pilot.mat'; end
if nargin < 4 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_diagnostics', 'x')); end
if ~exist(outDir, 'dir'), mkdir(outDir); end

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
fprintf('Capture: %s | valid blocks: %s\n', fileName, num2str(validBlocks.'));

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
margin = 64;

% Pilot start position of every valid block (capture position used by the model)
pos = hist_atraso(validBlocks) + 1 - frame_len;

%% Stage 1: estimate ppm and tau0 on anchor blocks
if isempty(ppm) || isempty(tau0)
    [~, ord] = sort(pos);
    anchors = ord(1:3:end);                         % every 3rd block in capture order
    tauGrid = -0.5:0.1:0.5;
    tauA = zeros(numel(anchors),1);
    fprintf('Stage 1: estimating the drift on %d anchor blocks (tau grid step 0.1)\n', numel(anchors));
    for ai = 1:numel(anchors)
        b = validBlocks(anchors(ai));
        evmT = zeros(size(tauGrid));
        for ti = 1:numel(tauGrid)
            evmT(ti) = evalBlock(b, tauGrid(ti), rxRaw_cfo, hist_atraso, frame_len, margin, blocks_3d, output_matrix_16bit, P);
        end
        [~, mi] = min(evmT);
        tauA(ai) = tauGrid(mi);
        if mi > 1 && mi < numel(tauGrid)                % parabolic refinement
            y = evmT(mi-1:mi+1);
            den = y(1) - 2*y(2) + y(3);
            if den > 0, tauA(ai) = tauGrid(mi) + 0.1*0.5*(y(1)-y(3))/den; end
        end
        fprintf('  block %2d: best tau = %+.3f (EVM %.2f%%)\n', b, tauA(ai), min(evmT));
    end
    tu = unwrap(2*pi*tauA)/(2*pi);
    cf = polyfit(pos(anchors), tu, 1);
    ppm = cf(1)*1e6; tau0 = cf(2);
    res = tu - polyval(cf, pos(anchors));
    fprintf('Fit: ppm = %+.3f, tau0 = %+.3f sample | residual rms = %.3f sample\n', ppm, tau0, rms(res));
    fprintf('CFO/fc = %+.3f ppm (for comparison)\n\n', true_cfo/3.5e9*1e6);
end

%% Stage 2: apply the model to all blocks
nb = numel(validBlocks);
evm0 = zeros(nb,1); ber0 = zeros(nb,1); evmC = zeros(nb,1); berC = zeros(nb,1); tauM = zeros(nb,1);
fprintf('Stage 2: model tau(p) = %+.3f ppm * p + %+.3f\n', ppm, tau0);

% Integer-sample ambiguity near +-0.5: a block whose fractional delay is close to +-0.5 can sit one
% sample away from its neighbours (tau and tau-1 look alike to the linear model). The pilot peak
% must fall on the same delay row for every aligned block; use that to pick tau, tau-1 or tau+1.
tauModelAll = ppm*1e-6*pos + tau0;
tauModelAll = tauModelAll - round(tauModelAll);
[tauFinal, fixedIdx, refRow] = fixIntegerAmbiguity(rxRaw_cfo, pos, frame_len, tauModelAll, M, padLen, padType);
if ~isempty(fixedIdx)
    fprintf('Integer-sample fix applied to block(s) %s (pilot peak restored to delay row %d).\n', ...
        num2str(validBlocks(fixedIdx).'), refRow);
else
    fprintf('Integer-sample fix: not needed (all pilot peaks already on delay row %d).\n', refRow);
end
fprintf('%5s %8s %9s %9s %9s %9s\n', 'Block', 'EVM0%', 'BER0', 'tauModel', 'EVMcorr%', 'BERcorr');
for bi = 1:nb
    b = validBlocks(bi);
    tauM(bi) = tauFinal(bi);
    [evm0(bi), ber0(bi)] = evalBlock(b, 0, rxRaw_cfo, hist_atraso, frame_len, margin, blocks_3d, output_matrix_16bit, P);
    [evmC(bi), berC(bi)] = evalBlock(b, tauM(bi), rxRaw_cfo, hist_atraso, frame_len, margin, blocks_3d, output_matrix_16bit, P);
    fprintf('%5d %8.2f %9.1e %9.3f %9.2f %9.1e\n', b, evm0(bi), ber0(bi), tauM(bi), evmC(bi), berC(bi));
end
fprintf('\nMean EVM: baseline %.2f%%  ->  with the model %.2f%%\n', mean(evm0), mean(evmC));
fprintf('Worst-block EVM: baseline %.2f%%  ->  with the model %.2f%%\n', max(evm0), max(evmC));
fprintf('Blocks with errors: baseline %d  ->  with the model %d (of %d)\n', nnz(ber0>0), nnz(berC>0), nb);
fprintf('Tip: to reuse this correction, call explore_sco_correction(%.4f, %.4f)\n', ppm, tau0);

%% Figure
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig1 = figure('Color','w','Units','centimeters','Position',[2 2 18 10]);
plot(validBlocks, evm0, '-o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(validBlocks, evmC, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
xlabel('Transmitted Block Index'); ylabel('EVM [%]'); grid on;
legend('No correction', 'Linear delay model', 'Location', 'northoutside', 'Orientation', 'horizontal');
exportgraphics(fig1, fullfile(outDir, 'diag_sco_correction_evm.pdf'), 'ContentType', 'vector');
fprintf('\nFigure written to: %s\n', outDir);
end

function [evm, ber] = evalBlock(b, tau, rxRaw_cfo, hist_atraso, frame_len, margin, blocks_3d, output_matrix_16bit, P)
% Delays the pilot+data of block b by tau samples and runs the LMMSE pipeline.
    M = P.M; N = P.N;
    d0 = hist_atraso(b) + 1;
    p0 = d0 - frame_len;
    seg = rxRaw_cfo(p0-margin : d0+frame_len-1+margin);
    s2 = fracDelay(seg, tau);
    pil = s2(margin+1 : margin+frame_len);
    dat = s2(margin+frame_len+1 : margin+2*frame_len);
    tx_bits = output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :);
    [evm, ber] = scoreFrames(pil, dat, reshape(blocks_3d(:,:,b), [], 1), tx_bits, P);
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

function [tauBlock, fixedIdx, refRow] = fixIntegerAmbiguity(x, pos, frame_len, tauModel, M, padLen, padType)
%FIXINTEGERAMBIGUITY Resolves the one-sample ambiguity of blocks whose delay is close to +-0.5.
%   Blocks far from the boundary (|tau|<0.35) define the delay row where the aligned pilot peak
%   falls (REFROW). For the others, tau, tau-1 and tau+1 are tried and the one that puts the pilot
%   peak back on REFROW is kept.
    nb = numel(pos);
    peakRow = zeros(nb, 1);
    for i = 1:nb
        peakRow(i) = pilotPeakRow(x, pos(i), frame_len, tauModel(i), M, padLen, padType);
    end
    safe = abs(tauModel) < 0.35;
    if any(safe), refRow = mode(peakRow(safe)); else, refRow = 0; end
    tauBlock = tauModel;
    fixedIdx = [];
    for i = 1:nb
        if safe(i) || peakRow(i) == refRow, continue; end
        cs = [-1 1]; [~, oo] = sort(abs(tauModel(i) + cs));   % try the candidate closest to zero first
        for c = cs(oo)
            if pilotPeakRow(x, pos(i), frame_len, tauModel(i) + c, M, padLen, padType) == refRow
                tauBlock(i) = tauModel(i) + c;
                fixedIdx(end+1) = i; %#ok<AGROW>
                break;
            end
        end
    end
end

function row = pilotPeakRow(x, startIdx, L, tau, M, padLen, padType)
% Delay row (0-based) of the strongest delay-Doppler bin of the pilot frame delayed by tau samples.
    m = 64;
    lo = max(1, startIdx - m);
    hi = min(numel(x), startIdx + L - 1 + m);
    sh = fracDelay(x(lo:hi), tau);
    off = startIdx - lo;
    pil = sh(off + 1 : off + L);
    Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
    [~, ix] = max(abs(Ydd(:)));
    row = mod(ix - 1, M);
end
