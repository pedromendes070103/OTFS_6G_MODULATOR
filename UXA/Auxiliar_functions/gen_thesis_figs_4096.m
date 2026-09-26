function gen_thesis_figs_4096(outDir)
%GEN_THESIS_FIGS_4096  Thesis figures for the UXA 4096-QAM loopback capture.
%   gen_thesis_figs_4096()          saves the PDFs to <repo>/figures/<mode>/uxa_thesis
%   gen_thesis_figs_4096(outDir)    saves the PDFs to outDir
%
%   Runs QAM_4096/UXA/pratic_demod.m twice on QAM_4096/UXA/iq_4096_10ms.mat
%   (detection, CFO, fractional-delay correction, LMMSE and the automated
%   per-block EVM/BER loop): first without the fractional-delay correction,
%   then with it. Writes:
%     fig_pilot_data_detection_4096.pdf     raw |Y| with pilot/data start markers
%     fig_evm_ber_per_block_4096.pdf        EVM (%) and BER per block, without/with the correction
%     fig_frac_delay_tau_4096.pdf           fractional delay estimated per block and fitted model
%     fig_constellation_frac_delay_4096.pdf constellation of the most affected block, without/with the correction
%     fig_constellation_best_4096.pdf       constellation of the lowest-EVM corrected block
%   Per-block results, best/worst block and the AWGN BER expected at the
%   effective SNR (1/EVM^2) are printed in the console.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if nargin < 1 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_thesis', 'x')); end
if ~exist(outDir, 'dir'), mkdir(outDir); end

otfs_S = load(otfs_datapath('iq_4096_10ms.mat'), 'Y'); Y = otfs_S.Y; clear otfs_S

% ---------- Pass 1: without the fractional-delay correction ----------
apply_frac_delay_correction = false;
pratic_demod;
raw.bloco = hist_bloco(1:blocos_processados); raw.evm = hist_evm(1:blocos_processados);
raw.ber = hist_ber(1:blocos_processados); raw.err = hist_erros(1:blocos_processados);
raw.overall = overall_ber;

% ---------- Pass 2: with the correction ----------
apply_frac_delay_correction = true;
pratic_demod;
nP = blocos_processados;
blk = hist_bloco(1:nP); evmC = hist_evm(1:nP); berC = hist_ber(1:nP);
[~, ia, ib] = intersect(blk, raw.bloco);         % same blocks in both passes
assert(numel(ia) == nP, 'The two passes did not process the same blocks.');
evmR = raw.evm(ib); berR = raw.ber(ib);

fprintf('\n=== 4096-QAM summary (%d blocks) ===\n', nP);
fprintf('Without correction: EVM mean %.2f%%, worst %.2f%%, best %.2f%%; BER overall %.3e\n', mean(evmR), max(evmR), min(evmR), raw.overall);
fprintf('With correction   : EVM mean %.2f%%, worst %.2f%%, best %.2f%%, std %.2f%%; BER overall %.3e\n', mean(evmC), max(evmC), min(evmC), std(evmC), overall_ber);
sEff = -20*log10(mean(evmC)/100);
fprintf('Effective SNR from the mean EVM: %.2f dB -> AWGN BER %.3e (measured %.3e); in-situ SNR %.2f dB -> AWGN BER %.3e\n', ...
    sEff, berawgn(sEff - 10*log10(12), 'qam', 4096), overall_ber, 10*log10(fd_signal/fd_noise), berawgn(10*log10(fd_signal/fd_noise) - 10*log10(12), 'qam', 4096));
fprintf('\nblock  EVM_raw(%%)  BER_raw  tau(samples)  EVM_corr(%%)  BER_corr\n');
for i = 1:nP
    fprintf('%5d  %10.2f  %.3e  %+.3f  %10.2f  %.3e\n', blk(i), evmR(i), berR(i), ...
        tauOf(hist_delay(i) + 1 - frame_len), evmC(i), berC(i));
end

% ---------- Figure 1: pilot/data detection ----------
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig1 = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
plot(abs(rxRaw), 'Color', [0 0.2 0.5]); hold on;
xline(init_data, 'r', 'LineWidth', 1.5, 'Label', 'Data Start');
xline(init_data - frame_len, '--', 'Color', [0.1 0.6 0.1], 'LineWidth', 1.5, 'Label', 'Pilot Start');
xlim([init_data-frame_len-3000, init_data+frame_len+3000]);
xlabel('Sample Index'); ylabel('|Y|'); grid on;
exportgraphics(fig1, fullfile(outDir,'fig_pilot_data_detection_4096.pdf'), 'ContentType','vector');

% ---------- Figure 2: EVM and BER per block, without and with the correction ----------
fig2 = figure('Color','w','Units','centimeters','Position',[2 2 18 14]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(blk, evmR, '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(blk, evmC, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('EVM (%)'); grid on; xlim([min(blk) max(blk)]); ylim([0 max([evmR; evmC])*1.1]);
set(gca, 'XTickLabel', []);
legend('Without delay correction', 'With delay correction', 'Location', 'northoutside', 'Orientation', 'horizontal');
nexttile;
plot(blk, berR, '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(blk, berC, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('BER'); xlabel('Transmitted Block Index'); grid on; xlim([min(blk) max(blk)]);
ylim([0 max([berR; berC])*1.1]);
exportgraphics(fig2, fullfile(outDir,'fig_evm_ber_per_block_4096.pdf'), 'ContentType','vector');

% ---------- Figure 3: fractional delay per block and fitted model, versus capture time ----------
fig3 = figure('Color','w','Units','centimeters','Position',[2 2 16 9]);
posB = fd_info.pos;
tms = @(p) p / Fs * 1e3;
plot(tms(posB), fd_info.tauB, 'o', 'MarkerSize', 6, 'Color', [0.75 0.2 0.1], 'LineWidth', 1.2); hold on;
pg = linspace(min(posB), max(posB), 4000).';
tm = frac_ppm*1e-6*pg + frac_tau0;
tauW = tm - round(tm);
tauW([false; abs(diff(tauW)) > 0.5]) = NaN;
plot(tms(pg), tauW, '-', 'LineWidth', 1.8, 'Color', [0 0.2 0.5]);
yline(0.5, ':', 'Color', [0.5 0.5 0.5]); yline(-0.5, ':', 'Color', [0.5 0.5 0.5]);
xlabel('Capture time (ms)'); ylabel('Fractional delay (samples)'); grid on;
ylim([-0.6 0.6]); xlim([tms(min(posB)) tms(max(posB))]);
legend('Estimated per block (pilot only)', 'Fitted model', 'Location', 'northoutside', 'Orientation', 'horizontal');
exportgraphics(fig3, fullfile(outDir,'fig_frac_delay_tau_4096.pdf'), 'ContentType','vector');

% ---------- Constellations: re-demodulate single blocks ----------
[~, wIdx] = max(evmR);                 % block most affected by the drift
[~, bIdx] = min(evmC);                 % lowest-EVM corrected block
Xw_raw = demodBlock(rxRaw_cfo, blk(wIdx), hist_atraso, frame_len, 0, K_taps, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala);
Xw_cor = demodBlock(rxRaw_cfo, blk(wIdx), hist_atraso, frame_len, tauOf(hist_atraso(blk(wIdx)) + 1 - frame_len), K_taps, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala);
Xbest = demodBlock(rxRaw_cfo, blk(bIdx), hist_atraso, frame_len, tauOf(hist_atraso(blk(bIdx)) + 1 - frame_len), K_taps, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala);

fig4 = figure('Color','w','Units','centimeters','Position',[2 2 18 9]);
tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
for k = 1:2
    nexttile;
    if k == 1, Xp = Xw_raw; else, Xp = Xw_cor; end
    plot(real(Xp(:)), imag(Xp(:)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
    grid on; axis([-1.5 1.5 -1.5 1.5]); axis square;
    xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
    xlabel('In-Phase (I)'); if k == 1, ylabel('Quadrature (Q)'); end
end
exportgraphics(fig4, fullfile(outDir,'fig_constellation_frac_delay_4096.pdf'), 'ContentType','vector');
fprintf('Constellation block %d: EVM %.2f%% -> %.2f%%, BER %.3e -> %.3e\n', blk(wIdx), evmR(wIdx), evmC(wIdx), berR(wIdx), berC(wIdx));

fig5 = figure('Color','w','Units','centimeters','Position',[2 2 12 12]);
plot(real(Xbest(:)), imag(Xbest(:)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
ax = gca; ax.Color = 'w'; grid on; ax.GridColor = [0.8 0.8 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(fig5, fullfile(outDir,'fig_constellation_best_4096.pdf'), 'ContentType','vector');

fprintf('Best block: %d (EVM=%.2f%%, BER=%.3e)\n', blk(bIdx), evmC(bIdx), berC(bIdx));
[worstEvm, worstIdx] = max(evmC);
fprintf('Worst block: %d (EVM=%.2f%%, BER=%.3e)\n', blk(worstIdx), worstEvm, berC(worstIdx));
fprintf('\nFigures written to: %s\n', outDir);
end

function Xhat = demodBlock(x, b, hist_atraso, frame_len, tau, K, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala)
%DEMODBLOCK LMMSE demodulation of one block (K taps) with the given fractional delay, decision-directed gain correction.
    idx_start_data = hist_atraso(b) + 1;
    idx_start_pilot = idx_start_data - frame_len;
    Ydd = helperOTFSdemod(fracDelayFrame(x, idx_start_pilot, frame_len, tau), M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst = estimateMultipathTaps(Hdd, pilotBin, M, K);
    G = getG(M, N, chanEst, padLen, padType);
    rxWindow = fracDelayFrame(x, idx_start_data, frame_len, tau);
    y = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow);
    Xhat = helperOTFSdemod(y, M, padLen, 0, padType);
    dec = qamdemod(Xhat / fator_escala, 4096, 'UnitAveragePower', false);
    hd = qammod(dec, 4096, 'UnitAveragePower', false) * fator_escala;
    Xhat = Xhat / (sum(conj(hd(:)) .* Xhat(:)) / sum(abs(hd(:)).^2));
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

function y = fracDelayFrame(x, startIdx, L, tau)
%FRACDELAYFRAME L samples of X starting at STARTIDX, delayed by TAU samples (TAU may be fractional).
    if tau == 0
        y = x(startIdx : startIdx + L - 1);
        return;
    end
    m = 64;   % margin so the circular FFT shift does not wrap inside the frame
    lo = max(1, startIdx - m);
    hi = min(numel(x), startIdx + L - 1 + m);
    s = fracDelay(x(lo:hi), tau);
    off = startIdx - lo;
    y = s(off + 1 : off + L);
end
function y = fracDelay(x, tau)
%FRACDELAY Delays X by TAU samples (tau>0 delays) with an FFT phase ramp (Fourier shift theorem).
    n = numel(x);
    f = [0:ceil(n/2)-1, -floor(n/2):-1].' / n;      % cycles/sample
    y = ifft(fft(x(:)) .* exp(-1i*2*pi*f*tau));
end
