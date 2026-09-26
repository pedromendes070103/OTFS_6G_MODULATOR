function gen_thesis_figs(outDir)
%GEN_THESIS_FIGS  Thesis figures for the UXA 4-QAM loopback capture.
%   gen_thesis_figs()            saves the PDFs to <repo>/figures/<mode>/uxa_thesis
%   gen_thesis_figs(outDir)      saves the PDFs to outDir
%
%   Loads UXA/Data/iq_start.mat, detects every transmitted block by
%   correlation, estimates the CFO and in-situ SNR, equalizes each valid
%   block (pilot-based LMMSE) and writes:
%     fig_pilot_data_detection.pdf   raw |Y| with pilot/data start markers
%     fig_evm_ber_per_block.pdf      EVM (%) and BER per block, without and with the fractional-delay correction
%     fig_frac_delay_tau.pdf         fractional delay estimated per block (pilot only) and fitted model
%     fig_constellation_frac_delay.pdf  constellation of the block most affected by the drift, without/with correction
%     fig_constellation_best.pdf     constellation of the lowest-EVM block
%   Per-block EVM/BER and the best/worst block are printed in the console.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_thesis', 'x')); end
if ~exist(outDir, 'dir'), mkdir(outDir); end

M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
K_taps = 4;   % delay taps kept in the pilot-based channel estimate (lowest mean EVM after the fractional-delay correction)
[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
Meff = padLen + M;
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

d = load(otfs_datapath('iq_start.mat'));
Y = d.Y;
rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);

hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
validBlocks = find(hist_pico > 0.42);
fprintf('Valid blocks: %s\n', num2str(validBlocks.'));

% ---------- Figure 1: raw signal detection (pilot/data start) ----------
refBlock = validBlocks(1);
init_data = hist_atraso(refBlock) + 1;
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig1 = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
plot(abs(rxRaw), 'Color', [0 0.2 0.5]); hold on;
xline(init_data, 'r', 'LineWidth', 1.5, 'Label', 'Data Start');
xline(init_data - frame_len, '--', 'Color', [0.1 0.6 0.1], 'LineWidth', 1.5, 'Label', 'Pilot Start');
xlim([init_data-frame_len-3000, init_data+frame_len+3000]);
xlabel('Sample Index'); ylabel('|Y|'); grid on;
exportgraphics(fig1, fullfile(outDir,'fig_pilot_data_detection.pdf'), 'ContentType','vector');

% ---------- Sweep all valid blocks: EVM / BER, keep best ----------
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;
rxWindow_raw0 = rxRaw_dc(init_data:init_data+frame_len-1);
t_janela = (0:length(rxWindow_raw0)-1)'/Fs;
cfo_test = -35000:20:35000;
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

% Fractional sampling-delay (clock drift) correction, blind and pilot-only (see UXA/pratic_demod.m)
fc_carrier = 3.5e9;
fd_pilotStarts = hist_atraso(validBlocks) + 1 - frame_len;
fd_pilotStarts = fd_pilotStarts(fd_pilotStarts >= 1 & fd_pilotStarts + 2*frame_len - 1 <= length(rxRaw_cfo));
[frac_ppm, frac_tau0, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
    M, N, padLen, padType, true_cfo/fc_carrier*1e6);
fprintf('Fractional delay: %+.3f ppm (CFO/fc prior %+.3f), tau0 = %+.3f sample, residual rms %.3f sample\n', ...
    frac_ppm, fd_info.ppm_prior, frac_tau0, fd_info.rmsRes);
if fd_info.ok
    [fd_posSorted, fd_ord] = sort(fd_info.pos);
    fd_tauSorted = fd_info.tauBlock(fd_ord);
    tauOf = @(p) interp1(fd_posSorted, fd_tauSorted, p, 'nearest', 'extrap');
else
    warning('Fractional-delay fit is not reliable: correction disabled.');
    tauOf = @(p) 0;
end

guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
rxWin_c = fracDelayFrame(rxRaw_cfo, init_data, frame_len, tauOf(init_data - frame_len));   % corrected block window
noise_power_est = mean(abs(rxWin_c(guard_idx)).^2);
signal_power_est = mean(abs(rxWin_c).^2) - noise_power_est;
n0_real = 1/10^(10*log10(signal_power_est/noise_power_est)/10);
fprintf('CFO = %d Hz, in-situ SNR = %.2f dB\n', true_cfo, 10*log10(signal_power_est/noise_power_est));

nV = numel(validBlocks);
evm_raw = zeros(nV,1); ber_raw = zeros(nV,1);       % CFO-corrected only (tau = 0 in every block)
evm_list = zeros(nV,1); ber_list = zeros(nV,1);     % CFO + fractional-delay corrected
Xhat_raw = cell(nV,1); Xhat_all = cell(nV,1);
nBitsBlock = M*N*2;
for pass = 1:2                                       % 1: without delay correction, 2: with it
    for bi = 1:nV
        b = validBlocks(bi);
        idx_start_data_b = hist_atraso(b)+1;
        idx_start_pilot_b = idx_start_data_b - frame_len;
        if idx_start_pilot_b < 1 || idx_start_data_b+frame_len-1 > length(rxRaw_cfo)
            error('Block %d does not fit in the capture.', b);
        end
        if pass == 1, tb = 0; else, tb = tauOf(idx_start_pilot_b); end
        [evm_b, ber_b, Xhat] = demodOneBlock(rxRaw_cfo, idx_start_pilot_b, idx_start_data_b, tb, K_taps, ...
            n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, frame_len, blocks_3d(:,:,b), ...
            output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :), evmMeas, custom_demapper);
        if pass == 1
            evm_raw(bi) = evm_b; ber_raw(bi) = ber_b; Xhat_raw{bi} = Xhat;
        else
            evm_list(bi) = evm_b; ber_list(bi) = ber_b; Xhat_all{bi} = Xhat;
            fprintf('Block %2d: EVM=%.2f%% (without delay correction %.2f%%)  BER=%.3e (%.3e)\n', ...
                b, evm_b, evm_raw(bi), ber_b, ber_raw(bi));
        end
    end
end
fprintf('\nWithout delay correction: EVM mean %.2f%%, worst %.2f%%, best %.2f%%; BER mean %.3e (%d blocks with errors)\n', ...
    mean(evm_raw), max(evm_raw), min(evm_raw), mean(ber_raw), nnz(ber_raw>0));
fprintf('With delay correction   : EVM mean %.2f%%, worst %.2f%%, best %.2f%%, std %.2f%%; %d bit errors in %d bits\n', ...
    mean(evm_list), max(evm_list), min(evm_list), std(evm_list), round(sum(ber_list)*nBitsBlock), nV*nBitsBlock);

% Per-block table: block, EVM/BER without correction, delay applied (samples), EVM/BER with correction
fprintf('\nblock  EVM_raw(%%)  BER_raw  tau(samples)  EVM_corr(%%)  BER_corr\n');
for bi = 1:nV
    fprintf('%5d  %10.2f  %.3e  %+.3f  %10.2f  %.3e\n', validBlocks(bi), evm_raw(bi), ber_raw(bi), ...
        tauOf(hist_atraso(validBlocks(bi)) + 1 - frame_len), evm_list(bi), ber_list(bi));
end

% ---------- Pilot vs data window power (raw capture) ----------
pw_pilot = zeros(nV,1); pw_data = zeros(nV,1);
for bi = 1:nV
    id = hist_atraso(validBlocks(bi)) + 1;
    pw_data(bi) = mean(abs(rxRaw_cfo(id:id+frame_len-1)).^2);
    pw_pilot(bi) = mean(abs(rxRaw_cfo(id-frame_len:id-1)).^2);
end
fprintf('Pilot window power relative to data window: %.1f dB (mean over blocks)\n', 10*log10(mean(pw_pilot)/mean(pw_data)));

% ---------- Number of channel taps K (corrected blocks, all valid blocks) ----------
Ks = [1 2 3 4 5 6 8 10 12 16];
evm_K = zeros(numel(Ks),1);
for ki = 1:numel(Ks)
    e = zeros(nV,1);
    for bi = 1:nV
        b = validBlocks(bi);
        ids = hist_atraso(b)+1;
        e(bi) = demodOneBlock(rxRaw_cfo, ids-frame_len, ids, tauOf(ids-frame_len), Ks(ki), ...
            n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, frame_len, blocks_3d(:,:,b), ...
            output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :), evmMeas, custom_demapper);
    end
    evm_K(ki) = mean(e);
    fprintf('K = %2d taps: mean EVM = %.2f%%\n', Ks(ki), evm_K(ki));
end

% ---------- Figure 2: EVM (%) and BER per block, without and with the delay correction ----------
fig2 = figure('Color','w','Units','centimeters','Position',[2 2 18 14]);
tl = tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(validBlocks, evm_raw, '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(validBlocks, evm_list, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('EVM (%)'); ylim([0 max(evm_raw)*1.1]); grid on; xlim([validBlocks(1) validBlocks(end)]);
set(gca, 'XTickLabel', []);
legend('Without delay correction', 'With delay correction', 'Location', 'northoutside', 'Orientation', 'horizontal');
nexttile;
floorBer = 0.5/nBitsBlock;                          % display floor for zero-error blocks (half a bit error)
semilogy(validBlocks, max(ber_raw, floorBer), '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
semilogy(validBlocks, max(ber_list, floorBer), '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('BER'); xlabel('Transmitted Block Index'); grid on; xlim([validBlocks(1) validBlocks(end)]);
ylim([floorBer/2 1]);
exportgraphics(fig2, fullfile(outDir,'fig_evm_ber_per_block.pdf'), 'ContentType','vector');

% ---------- Figure 3: estimated fractional delay per block and fitted model, versus capture time ----------
fig3 = figure('Color','w','Units','centimeters','Position',[2 2 16 9]);
posB = fd_info.pos;
tms = @(p) p / Fs * 1e3;                           % sample index -> ms
plot(tms(posB), fd_info.tauB, 'o', 'MarkerSize', 6, 'Color', [0.75 0.2 0.1], 'LineWidth', 1.2); hold on;
pg = linspace(min(posB), max(posB), 4000).';
tm = frac_ppm*1e-6*pg + frac_tau0;
tauW = tm - round(tm);
tauW([false; abs(diff(tauW)) > 0.5]) = NaN;        % do not draw the wrap-around jumps
plot(tms(pg), tauW, '-', 'LineWidth', 1.8, 'Color', [0 0.2 0.5]);
yline(0.5, ':', 'Color', [0.5 0.5 0.5]); yline(-0.5, ':', 'Color', [0.5 0.5 0.5]);
xlabel('Capture time (ms)'); ylabel('Fractional delay (samples)'); grid on;
ylim([-0.6 0.6]); xlim([tms(min(posB)) tms(max(posB))]);
legend('Estimated per block (pilot only)', 'Fitted model', 'Location', 'northoutside', 'Orientation', 'horizontal');
exportgraphics(fig3, fullfile(outDir,'fig_frac_delay_tau.pdf'), 'ContentType','vector');

% ---------- Figure 4: constellation of the block most affected by the drift, without and with correction ----------
[~, wIdx] = max(evm_raw);
fig4 = figure('Color','w','Units','centimeters','Position',[2 2 18 9]);
tl4 = tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
for k = 1:2
    nexttile;
    if k == 1, Xp = Xhat_raw{wIdx}; else, Xp = Xhat_all{wIdx}; end
    plot(real(Xp(:)), imag(Xp(:)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 5); hold on;
    grid on; axis([-1.5 1.5 -1.5 1.5]); axis square;
    xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
    xlabel('In-Phase (I)'); if k == 1, ylabel('Quadrature (Q)'); end
end
exportgraphics(fig4, fullfile(outDir,'fig_constellation_frac_delay.pdf'), 'ContentType','vector');
fprintf('Constellation block %d: EVM %.2f%% -> %.2f%%, BER %.3e -> %.3e\n', validBlocks(wIdx), evm_raw(wIdx), evm_list(wIdx), ber_raw(wIdx), ber_list(wIdx));

% ---------- Figure 5: constellation of the lowest-EVM corrected block (kept for reference) ----------
[~, bestIdx] = min(evm_list);
bestBlock = validBlocks(bestIdx);
Xhat_best = Xhat_all{bestIdx};
fig5 = figure('Color','w','Units','centimeters','Position',[2 2 12 12]);
plot(real(Xhat_best(:)), imag(Xhat_best(:)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 6); hold on;
ax = gca; ax.Color = 'w'; grid on; ax.GridColor = [0.8 0.8 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(fig5, fullfile(outDir,'fig_constellation_best.pdf'), 'ContentType','vector');

fprintf('\nBest block: %d (EVM=%.2f%%, BER=%.3e)\n', bestBlock, evm_list(bestIdx), ber_list(bestIdx));
[worstEvm, worstIdx] = max(evm_list);
fprintf('Worst block: %d (EVM=%.2f%%, BER=%.3e)\n', validBlocks(worstIdx), worstEvm, ber_list(worstIdx));
fprintf('\nFigures written to: %s\n', outDir);
end

function [evm, ber, Xhat] = demodOneBlock(x, pilotStart, dataStart, tau, K, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, frame_len, Xtx, txBits, evmMeas, demapper)
%DEMODONEBLOCK Pilot-based channel estimate (K taps), LMMSE equalization and EVM/BER of one block.
    rxIn_pilot = fracDelayFrame(x, pilotStart, frame_len, tau);
    Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst = estimateMultipathTaps(Hdd, pilotBin, M, K);
    G = getG(M, N, chanEst, padLen, padType);
    rxWindow_data = fracDelayFrame(x, dataStart, frame_len, tau);
    y_otfs = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow_data);
    Xhat = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
    hardDec = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
    rg = sum(conj(hardDec(:)).*Xhat(:)) / sum(abs(hardDec(:)).^2);
    Xhat = Xhat / rg;
    evm = evmMeas(reshape(Xtx,[],1), Xhat(:));
    rx_integers = demapper(Xhat);
    rx_bits = zeros(M*N/8, 16);
    for c = 1:8
        rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
        rx_bits(:,2*c) = mod(rx_integers(:,c),2);
    end
    [~, ber] = biterr(txBits, rx_bits);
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
