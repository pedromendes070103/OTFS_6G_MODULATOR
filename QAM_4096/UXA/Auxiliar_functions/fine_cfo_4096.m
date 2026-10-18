function S = fine_cfo_4096(fileName, figBlock, pilotGain, K_taps, twoSided, applyFracDelay)
%FINE_CFO_4096 Fine CFO from the pilot phase across blocks, for 4096-QAM.
%   The CFO of QAM_4096/UXA/pratic_demod.m is taken from the pilot's peak
%   sharpness, which is almost flat within +-100 Hz of the true offset
%   (0.02% drop). The leftover offset rotates the data by a few degrees
%   relative to its pilot (one frame earlier). For 4-QAM the hard-decision
%   residual gain/phase correction removes this rotation exactly, since all
%   decisions are correct; for 4096-QAM it does not, since a rotation of a
%   few degrees moves the outer points by more than one grid step.
%
%   Receiver-realizable fix tested here: fit a straight line to the phase of
%   the dominant pilot tap versus the pilot start time over all blocks, take
%   its slope as the residual CFO, and rerun the same pipeline (pass 2).
%   Prints mean EVM with the hard-decision (hd) and known-symbol (ks)
%   residual corrections, and the rotation hd leaves behind, before and after.
%
%   With figBlock given, also saves fig_constellation_fine_cfo_4096.pdf
%   (that block with the coarse and with the fine CFO) to uxa_thesis.
%
%   S = fine_cfo_4096()                      % data/uxa_captures/iq_4096_10ms.mat
%   S = fine_cfo_4096('iq_gain4096_16.mat')  % or a gain-sweep capture
%   S = fine_cfo_4096('iq_4096_10ms.mat', 14) % thesis figure (block most affected by the drift)
%   S = fine_cfo_4096(fileName, figBlock, pilotGain, K_taps, twoSided)
%       pilotGain  pilot amplitude of the capture (default 1; 16 for the captures with the amplified pilot)
%       K_taps     consecutive delay taps of the delay-Doppler estimate (default 4)
%       twoSided   [taps before, taps after] the pilot, read in the time domain (default []: one-sided model)
%       applyFracDelay  false to skip the fractional sampling-delay correction (default true)
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if nargin < 1 || isempty(fileName), fileName = 'iq_4096_10ms.mat'; end
if nargin < 2, figBlock = []; end
if nargin < 3 || isempty(pilotGain), pilotGain = 1; end
if nargin < 4 || isempty(K_taps), K_taps = 4; end
if nargin < 5, twoSided = []; end
if nargin < 6 || isempty(applyFracDelay), applyFracDelay = true; end
Xfig = cell(1,2); evmFig = nan(1,2); rotFig = nan(1,2);
fn = otfs_datapath(fileName);
qam4096_set_norm(fileName);   % normalization of the build that produced the capture (see qam4096_set_norm)
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
fc_carrier = 3.5e9; limiar_pico = 0.25;

[blocks_3d, ~, num_blocks, fator_escala, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilotGain * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
MN = (padLen + M)*N;
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2));

d = load(fn); rxRaw = d.Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [hist_atraso(i), hist_pico(i)] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
end
validBlocks = find(hist_pico > limiar_pico);
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;

b0 = validBlocks(1);
idx_start_data = hist_atraso(b0) + 1; idx_start_pilot = idx_start_data - frame_len;
rxWindow_data_raw = rxRaw_dc(idx_start_data:idx_start_data+frame_len-1);
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    s0 = col*(M+padLen) + M + 1; guard_idx(col*padLen+1:(col+1)*padLen) = s0:s0+padLen-1;
end
np = mean(abs(rxWindow_data_raw(guard_idx)).^2);
n0_real = np / (mean(abs(rxWindow_data_raw).^2) - np);

rxp = rxRaw_dc(idx_start_pilot:idx_start_pilot+frame_len-1); tj = (0:frame_len-1)'/Fs;
cfo_test = -3500:1:-1000; metrica = zeros(size(cfo_test));
for k = 1:numel(cfo_test)
    Yt = helperOTFSdemod(rxp .* exp(-1i*2*pi*cfo_test(k)*tj), M, padLen, 0, padType);
    metrica(k) = max(abs(Yt(:)));
end
[~, im] = max(metrica); coarse_cfo = cfo_test(im);
fprintf('Coarse CFO (pilot peak) = %d Hz; metric drop at +-100 Hz: %.5f / %.5f of peak\n', coarse_cfo, ...
    metrica(max(im-100,1))/metrica(im), metrica(min(im+100,end))/metrica(im));

for pass = 1:2
    if pass == 1, cfo = coarse_cfo; else, cfo = coarse_cfo + fine_df; end
    rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*cfo*t_full);
    ps = hist_atraso(validBlocks) + 1 - frame_len;
    ok = ps >= 1 & (ps + 2*frame_len - 1) <= length(rxRaw_cfo); ps = ps(ok);
    [fd_ppm, fd_tau0, fd] = estimateFracDelayModel(rxRaw_cfo, ps, frame_len, M, N, padLen, padType, cfo_to_ppm(cfo, fc_carrier));
    S.frac_ppm = fd_ppm; S.frac_tau0 = fd_tau0;
    [pS, o] = sort(fd.pos); tS = fd.tauBlock(o);
    tauOf = @(p) interp1(pS, tS, p, 'nearest', 'extrap');
    S.tau_model = @(p) interp1(pS, tS, p, 'nearest', 'extrap'); S.drift_ppm = fd.ppm_prior; S.fd = fd;
    if ~applyFracDelay, tauOf = @(p) 0; end

    evm_hd = nan(num_blocks,1); evm_ks = nan(num_blocks,1); ang = nan(num_blocks,1);
    snrGuard = nan(num_blocks,1); snrAdd = nan(num_blocks,1); pilotToData = nan(num_blocks,1);
    pilotPos = nan(num_blocks,1); pilotPh = nan(num_blocks,1);
    bitErr = nan(num_blocks,1); tanRad = nan(num_blocks,1);
    allRef = []; allE = [];
    for b = 1:num_blocks
        if hist_pico(b) <= limiar_pico, continue; end
        sd = hist_atraso(b) + 1; sp = sd - frame_len;
        if sp < 1 || sd + frame_len - 1 > length(rxRaw_cfo), continue; end
        pil = fracDelayFrame(rxRaw_cfo, sp, frame_len, tauOf(sp));
        rxw = fracDelayFrame(rxRaw_cfo, sd, frame_len, tauOf(sp));
        gq = mean(abs(rxw(guard_idx)).^2); n0_real = gq / (mean(abs(rxw).^2) - gq);   % noise-plus-leakage of this block
        Hdd = helperOTFSdemod(pil, M, padLen, 0, padType) * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
        ce = estimateMultipathTaps(Hdd, pilotBin, M, K_taps);
        pilotPos(b) = sp; pilotPh(b) = angle(ce.pathGains(1));
        if isempty(twoSided)
            G = getG(M, N, ce, padLen, padType);
        else                                        % taps on both sides of the pilot (see UXA/pratic_demod.m)
            ce = estimateTwoSidedTaps(pil, Hdd, pilotBin, M, N, padLen, twoSided);
            G = getGtwoSided(M, N, ce, padLen);
        end
        y = ((G'*G) + n0_real*sum(abs(ce.pathGains).^2)*speye(MN)) \ (G'*rxw);
        X = helperOTFSdemod(y, M, padLen, 0, padType); X = X(:);
        ref = reshape(blocks_3d(:,:,b),[],1);
        hd = qammod(qamdemod(X/fator_escala, 4096, 'UnitAveragePower', false), 4096, 'UnitAveragePower', false) * fator_escala;
        rg_hd = sum(conj(hd).*X)/sum(abs(hd).^2); rg_ks = sum(conj(ref).*X)/sum(abs(ref).^2);
        ang(b) = angle(rg_ks/rg_hd)*180/pi;
        evm_hd(b) = evmMeas(ref, X/rg_hd); evm_ks(b) = evmMeas(ref, X/rg_ks);
        % bit errors of the receiver path (hd), Gray-mapped symbol indices
        dRx = qamdemod((X/rg_hd)/fator_escala, 4096, 'UnitAveragePower', false);
        dTx = qamdemod(ref/fator_escala, 4096, 'UnitAveragePower', false);
        bitErr(b) = sum(sum(dec2bin(bitxor(dRx, dTx), 12) == '1'));
        % radial/tangential split of the error, against the known symbols
        u = ref ./ abs(ref); e = (X/rg_ks - ref) .* conj(u);
        tanRad(b) = rms(imag(e)) / rms(real(e));
        if pass == 2, allRef = [allRef; ref]; allE = [allE; e]; end %#ok<AGROW>
        if b == figBlock, Xfig{pass} = X/rg_hd; evmFig(pass) = evm_hd(b); rotFig(pass) = ang(b); end
        if pass == 2, S.X{b} = X/rg_hd; end
        silent = (101:400).' + (0:N-1)*(M+padLen);
        snrGuard(b) = 10*log10((mean(abs(rxw).^2) - gq)/gq); %#ok<AGROW>
        snrAdd(b) = 10*log10((mean(abs(rxw).^2) - gq)/mean(abs(pil(silent(:))).^2)); %#ok<AGROW>
        pilotToData(b) = 10*log10(mean(abs(pil).^2)/mean(abs(rxw).^2)); %#ok<AGROW>
    end
    v = ~isnan(evm_hd);
    fprintf('\nPass %d (CFO = %.1f Hz): mean EVM hd = %.2f%%, ks = %.2f%%, residual rotation = %.2f deg (std %.2f)\n', ...
        pass, cfo, mean(evm_hd(v)), mean(evm_ks(v)), mean(ang(v)), std(ang(v)));
    fprintf('   BER (hd) = %.3e over %d bits; tangential/radial error ratio = %.2f (%.2f to %.2f)\n', ...
        sum(bitErr(v))/(sum(v)*M*N*12), sum(v)*M*N*12, mean(tanRad(v)), min(tanRad(v)), max(tanRad(v)));
    S.ber(pass) = sum(bitErr(v))/(sum(v)*M*N*12); S.tanRad(pass) = mean(tanRad(v));
    S.cfo(pass) = cfo; S.evm_hd(pass) = mean(evm_hd(v)); S.evm_ks(pass) = mean(evm_ks(v));
    S.rot_deg(pass) = mean(ang(v)); S.nBlocks = sum(v);
    S.snr_guard_dB = mean(snrGuard(v)); S.snr_additive_dB = mean(snrAdd(v)); S.pilot_to_data_dB = mean(pilotToData(v));
    S.snr_guard_range = [min(snrGuard(v)) max(snrGuard(v))]; S.snr_guard_first = snrGuard(find(v,1)); S.peaks = hist_pico(v);
    S.tau_blocks = arrayfun(S.tau_model, hist_atraso(v) + 1 - frame_len); S.evm_blocks{pass} = evm_hd(v); S.ber_blocks{pass} = bitErr(v)/(M*N*12); S.blocks = find(v); S.evm_ks_blocks{pass} = evm_ks(v);
    if pass == 1
        % fine CFO: slope of the dominant pilot tap phase versus pilot start time
        [tp, o] = sort(pilotPos(v)/Fs); ph = pilotPh(v); ph = unwrap(ph(o));
        c = polyfit(tp, ph, 1); fine_df = c(1)/(2*pi); S.fine_df = fine_df;
        fprintf('Fine CFO from pilot phase vs time: %+.1f Hz (fit residual %.2f deg rms over %.2f ms)\n', ...
            fine_df, rms(ph - polyval(c, tp))*180/pi, (tp(end)-tp(1))*1e3);
        fprintf('Predicted pilot->data rotation for this residual: %.2f deg\n', 360*fine_df*frame_len/Fs);
    end
end

% Error versus symbol amplitude (pass 2, known-symbol correction): a mean
% radial error that turns negative for the outer points would indicate
% compression; a growing tangential spread would indicate phase noise.
a = abs(allRef); rmsRef = sqrt(mean(a.^2));
edges = quantile(a, 0:0.1:1);
S.ampBins = nan(10, 5);
fprintf('\n|ref|/rms     meanRadial%%  rmsRadial%%  rmsTangential%%   (%% of rms|ref|)\n');
for k = 1:10
    s = a >= edges(k) & a <= edges(k+1);
    S.ampBins(k,:) = [edges(k) edges(k+1) [mean(real(allE(s))) rms(real(allE(s))) rms(imag(allE(s)))]*100/rmsRef];
    S.ampBins(k,1:2) = S.ampBins(k,1:2) / rmsRef;
    fprintf('%5.2f-%4.2f   %+8.3f     %8.3f     %8.3f\n', S.ampBins(k,:));
end

if ~isempty(figBlock) && ~isempty(Xfig{2})
    outDir = fileparts(otfs_figpath('uxa_thesis', 'x'));
    if ~exist(outDir, 'dir'), mkdir(outDir); end
    set(groot, 'DefaultAxesFontSize', 14, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', 14);
    fig = figure('Color','w','Units','centimeters','Position',[2 2 18 9]);
    tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
    for k = 1:2
        nexttile;
        plot(real(Xfig{k}), imag(Xfig{k}), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
        grid on; axis([-1.5 1.5 -1.5 1.5]); axis square;
        xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
        xlabel('In-Phase (I)'); if k == 1, ylabel('Quadrature (Q)'); end
    end
    exportgraphics(fig, fullfile(outDir, 'fig_constellation_fine_cfo_4096.pdf'), 'ContentType', 'vector');
    fprintf('Figure block %d: coarse EVM %.2f%%, rotation %.2f deg | fine EVM %.2f%%, rotation %.2f deg\n', ...
        figBlock, evmFig(1), rotFig(1), evmFig(2), rotFig(2));
    S.fig = struct('block', figBlock, 'evm', evmFig, 'rot_deg', rotFig);
end
end

function chanEst = estimateTwoSidedTaps(pil, Hdd, pilotBin, M, N, padLen, K2)
%ESTIMATETWOSIDEDTAPS Taps from K2(1) samples before to K2(2) after the pilot impulse, read in the received pilot frame.
    [~, ix] = max(abs(Hdd(:))); [lp, vp] = ind2sub(size(Hdd), ix);
    Meff = M + padLen; dl = -K2(1):K2(2);
    acc = zeros(1, numel(dl)); mainPow = 0;
    for c = 2:N-1
        i0 = (c-1)*Meff + lp;
        acc = acc + pil(i0 + dl).' * conj(pil(i0));
        mainPow = mainPow + abs(pil(i0))^2;
    end
    chanEst.pathGains = (acc / mainPow) * Hdd(lp, vp);
    chanEst.pathDelays = (lp - 1) + dl;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numel(dl));
end

function G = getGtwoSided(M, N, chanParams, padLen)
%GETGTWOSIDED Time-domain channel matrix for delays of either sign (ZP frame).
    MN = (M + padLen) * N;
    G = sparse(MN, MN);
    for p = 1:numel(chanParams.pathDelays)
        l = chanParams.pathDelays(p); gp = chanParams.pathGains(p); vp = chanParams.pathDopplers(p);
        if l >= 0, rows = (1+l):MN; cols = 1:(MN-l); else, rows = 1:(MN+l); cols = (1-l):MN; end
        G = G + sparse(rows, cols, gp * exp(1i*2*pi/MN * vp * (cols-1)), MN, MN);
    end
end

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, i] = max(abs(Hdd(:))); [lp, vp] = ind2sub(size(Hdd), i);
    dl = mod((lp-1) + (0:numTaps-1), M);
    chanEst.pathGains = Hdd(dl + 1, vp).'; chanEst.pathDelays = dl;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
end

function [atraso_pico, max_pico] = correlate_block_magnitude(rx_signal, block_waveform)
    L = length(block_waveform);
    r = abs(rx_signal); r = r - mean(r);
    cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0;
    e = sqrt(e); e(e==0) = 1;
    t = abs(block_waveform); t = t - mean(t);
    a = filter(flipud(t), 1, r); a = a(L:end);
    [max_pico, idx] = max(abs(a) ./ (e * norm(t))); atraso_pico = idx - 1;
end

function G = getG(M,N,chanParams,padLen,~)
    Meff = M + padLen; lmax = padLen; MN = Meff*N;
    g = zeros(lmax+1,MN);
    for p = 1:numel(chanParams.pathDelays)
        lp = chanParams.pathDelays(p); vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + chanParams.pathGains(p)*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        G = G + sparse((1+l):MN, 1:(MN-l), g(l+1, l+1:end), MN, MN);
    end
end
