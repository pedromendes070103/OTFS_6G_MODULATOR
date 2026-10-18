function T = explore_gain_sweep_4096(variant)
%EXPLORE_GAIN_SWEEP_4096 EVM/BER/in-situ SNR vs. DIGITAL_GAIN, for 4096-QAM.
%   4096-QAM counterpart of UXA/Auxiliar_functions/explore_gain_sweep.m,
%   motivated by the same open question in chapter5.tex: the residual EVM
%   left unexplained above the in-situ-SNR floor. For 4096-QAM that gap is
%   larger than for 4-QAM (12.7% measured vs. 3.8% from SNR alone, against
%   7.12% vs. 3.7% for 4-QAM), and chapter5.tex flags, as an untested
%   hypothesis, that this could be a waveform-dependent effect such as
%   converter or analyzer compression at the higher peaks of the denser
%   constellation (since an impairment independent of the signal would give
%   the same EVM for both modulation orders). If that hypothesis is right,
%   mean EVM should fall faster than quantization-noise scaling predicts as
%   the gain is reduced from the operating point - the same signature
%   already seen for 4-QAM at low gain. If the residual instead comes from
%   the channel estimate or phase noise, it should stay flat with gain.
%
%   Runs the same corrected pipeline as QAM_4096/UXA/pratic_demod.m
%   (magnitude block detection, CFO from the pilot's peak sharpness - the
%   4-QAM 4th-power trick does not apply to 4096-QAM, pilot-only
%   fractional-delay correction, K=4-tap pilot-based LMMSE, qammod/qamdemod
%   hard decision) on the gain-sweep captures below, and returns/prints/
%   plots the summary per gain.
%
%   The gain-sweep captures (iq_gain4096_*.mat) are documented in
%   data/README.md and expected in data/uxa_captures/.
%
%   T = explore_gain_sweep_4096()
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
outDir = fileparts(otfs_figpath('uxa_diagnostics', 'x'));
if ~exist(outDir, 'dir'), mkdir(outDir); end

% Gain value <-> capture file (same DIGITAL_GAIN hex mapping as the 4-QAM sweep)
% variant 'pilot' (default): captures of the design with the pilot amplified by 16 (iq_4096_pilot_gain*.mat), 7 taps
% variant 'unit'            : captures of the earlier build with a pilot of unit amplitude (iq_gain4096_*.mat), 4 taps
% The symbols corrupted by the internal overflow of the IFFT are the same at every gain: see ifft_overflow_4096.m,
% which gives the EVM with and without them (and uses the two-sided channel model).
if nargin < 1 || isempty(variant), variant = 'pilot'; end
gainList = [0.2 0.5 0.7 1.0 1.2 1.6 1.8 2.0]; tagList = {'02', '05', '07', '10', '12', '16', '18', '20'};
switch variant
    case 'pilot', prefix = 'iq_4096_pilot_gain'; pilotGain = otfs_pilot_gain(); K_taps = 7;
    case 'unit',  prefix = 'iq_gain4096_';       pilotGain = 1;                 K_taps = 4;
    otherwise, error('Unknown variant "%s".', variant);
end
files = cell(numel(gainList), 2);
for g = 1:numel(gainList), files{g,1} = [prefix tagList{g} '.mat']; files{g,2} = gainList(g); end
qam4096_set_norm(files{1,1});   % normalization of the build that produced the capture (see qam4096_set_norm)

M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
fc_carrier = 3.5e9;
limiar_pico = 0.25;      % same threshold as QAM_4096/UXA/pratic_demod.m

[blocks_3d, output_matrix_16bit, num_blocks, fator_escala, ~, ~, ~, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilotGain * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2));
Meff = padLen + M;
custom_demapper = @(Grid) fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));
p2 = 2.^(11:-1:0);

nF = size(files,1);
res_gain = zeros(nF,1); res_meanEVM = nan(nF,1); res_worstEVM = nan(nF,1);
res_bestEVM = nan(nF,1); res_ber = nan(nF,1); res_snr_insitu = nan(nF,1);
res_nblocks = zeros(nF,1); res_cfo = nan(nF,1); res_ppm = nan(nF,1);
res_cfo_fine = nan(nF,1); res_meanEVM_fine = nan(nF,1); res_ber_fine = nan(nF,1);
res_file = files(:,1);

for fi = 1:nF
    fn = otfs_datapath(files{fi,1});
    gainVal = files{fi,2};
    res_gain(fi) = gainVal;
    fprintf('\n=========== gain = %.2f  (%s) ===========\n', gainVal, files{fi,1});

    if ~exist(fn, 'file')
        warning('File not found: %s (skipping)', fn);
        continue;
    end
    d = load(fn); Y = d.Y;
    rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);

    hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
    for i = 1:num_blocks
        [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
        hist_atraso(i) = ap; hist_pico(i) = mp;
    end
    validBlocks = find(hist_pico > limiar_pico);
    if numel(validBlocks) < 4
        warning('gain %.2f: only %d valid blocks, skipping.', gainVal, numel(validBlocks));
        continue;
    end

    rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
    t_full = (0:length(rxRaw_dc)-1)' / Fs;

    b0 = validBlocks(1);
    idx_start_data = hist_atraso(b0) + 1;
    idx_start_pilot = idx_start_data - frame_len;
    rxWindow_data_raw = rxRaw_dc(idx_start_data:idx_start_data+frame_len-1);

    % --- in-situ SNR from the ZP guard samples (before any correction, same as pratic_demod.m) ---
    guard_idx = zeros(1, N*padLen);
    for col = 0:N-1
        seg_start = col*(M+padLen) + M + 1;
        guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
    end
    noise_power_est = mean(abs(rxWindow_data_raw(guard_idx)).^2);
    signal_power_est = mean(abs(rxWindow_data_raw).^2) - noise_power_est;
    snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
    n0_real = 1/10^(snr_insitu_dB/10);

    % --- CFO from the pilot's peak sharpness (4096-QAM: the QPSK 4th-power trick does not apply) ---
    rxWindow_pilot_raw = rxRaw_dc(idx_start_pilot:idx_start_pilot+frame_len-1);
    t_janela = (0:length(rxWindow_pilot_raw)-1)'/Fs;
    cfo_test = -3500:1:-1000;
    metrica = zeros(size(cfo_test));
    for k = 1:length(cfo_test)
        rx_corr = rxWindow_pilot_raw .* exp(-1i*2*pi*cfo_test(k)*t_janela);
        Ydd_test = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
        metrica(k) = max(abs(Ydd_test(:)));
    end
    [~, idx_max] = max(metrica);
    true_cfo = cfo_test(idx_max);
    res_cfo(fi) = true_cfo;
    rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);

    % --- fractional sampling-delay correction (pilot-only, essential: without
    %     it, EVM per block is dominated by clock drift, not by the gain) ---
    fd_pilotStarts = hist_atraso(validBlocks) + 1 - frame_len;
    fd_ok = fd_pilotStarts >= 1 & (fd_pilotStarts + 2*frame_len - 1) <= length(rxRaw_cfo);
    fd_pilotStarts = fd_pilotStarts(fd_ok);
    [frac_ppm, ~, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
        M, N, padLen, padType, cfo_to_ppm(true_cfo, fc_carrier));
    if fd_info.ok
        [fd_posSorted, fd_ord] = sort(fd_info.pos);
        fd_tauSorted = fd_info.tauBlock(fd_ord);
        tauOf = @(pilotStart) interp1(fd_posSorted, fd_tauSorted, pilotStart, 'nearest', 'extrap');
        res_ppm(fi) = frac_ppm;
    else
        warning('gain %.2f: fractional-delay fit unreliable, correction disabled for this capture.', gainVal);
        tauOf = @(pilotStart) 0;
    end

    % --- per-block equalization + EVM/BER (same as pratic_demod.m's automated loop) ---
    hist_evm = nan(num_blocks,1);
    total_erros = 0; total_bits = 0;
    for b = 1:num_blocks
        atraso_pico = hist_atraso(b); max_pico = hist_pico(b);
        if max_pico <= limiar_pico, continue; end
        idx_start_data_b = atraso_pico + 1;
        idx_start_pilot_b = idx_start_data_b - frame_len;
        if idx_start_pilot_b < 1 || (idx_start_data_b + frame_len - 1) > length(rxRaw_cfo)
            continue;
        end

        rxIn_pilot_b = fracDelayFrame(rxRaw_cfo, idx_start_pilot_b, frame_len, tauOf(idx_start_pilot_b));
        Ydd_b = helperOTFSdemod(rxIn_pilot_b, M, padLen, 0, padType);
        Hdd_b = Ydd_b * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
        chanEst_b = estimateMultipathTaps(Hdd_b, pilotBin, M, K_taps);

        G_b = getG(M, N, chanEst_b, padLen, padType);
        rxWindow_b = fracDelayFrame(rxRaw_cfo, idx_start_data_b, frame_len, tauOf(idx_start_pilot_b));
        y_otfs_b = ((G_b'*G_b) + n0_real*sum(abs(chanEst_b.pathGains).^2)*speye(Meff*N)) \ (G_b'*rxWindow_b);
        Xhat_b = helperOTFSdemod(y_otfs_b, M, padLen, 0, padType);

        % Decision-directed residual gain/phase correction, same as pratic_demod.m
        % (at this BER it cannot see a rotation of a few degrees, which is why
        % the fine CFO of fine_cfo_4096 matters; see channel_genie_4096).
        rx_int_hardDec_b = qamdemod(Xhat_b / fator_escala, 4096, 'UnitAveragePower', false);
        hardDec_b = qammod(rx_int_hardDec_b, 4096, 'UnitAveragePower', false) * fator_escala;
        residualGain_b = sum(conj(hardDec_b(:)) .* Xhat_b(:)) / sum(abs(hardDec_b(:)).^2);
        Xhat_b = Xhat_b / residualGain_b;

        rx_integers_b = custom_demapper(Xhat_b);
        rx_bits_b = zeros(M*N/8, 96);
        for col = 1:8
            sym_col = rx_integers_b(:, col);
            for bb = 1:12
                rx_bits_b(:, 12*(col-1) + bb) = bitand(floor(sym_col / p2(bb)), 1);
            end
        end
        start_row_b = (b-1)*(M*N/8) + 1;
        tx_bits_b = output_matrix_16bit(start_row_b:start_row_b+(M*N/8)-1, :);
        erros_b = biterr(tx_bits_b, rx_bits_b);
        hist_evm(b) = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat_b(:));

        total_erros = total_erros + erros_b;
        total_bits = total_bits + numel(rx_bits_b);
    end

    validEVM = hist_evm(~isnan(hist_evm));
    res_meanEVM(fi) = mean(validEVM);
    res_worstEVM(fi) = max(validEVM);
    res_bestEVM(fi) = min(validEVM);
    res_ber(fi) = total_erros / max(total_bits,1);
    res_snr_insitu(fi) = snr_insitu_dB;
    res_nblocks(fi) = numel(validEVM);

    fprintf('CFO=%d Hz | in-situ SNR=%.2f dB | drift=%.3f ppm | blocks=%d\n', true_cfo, snr_insitu_dB, res_ppm(fi), numel(validEVM));
    fprintf('EVM: mean %.2f%% | best %.2f%% | worst %.2f%%  |  BER=%.3e (%d/%d bits)\n', ...
        res_meanEVM(fi), res_bestEVM(fi), res_worstEVM(fi), res_ber(fi), total_erros, total_bits);

    % Same capture with the fine CFO from the pilot phase (fine_cfo_4096.m).
    % The coarse CFO error differs from capture to capture, and so does the
    % rotation it leaves, which otherwise adds a capture-dependent term to
    % the gain dependence this sweep is meant to show.
    Sf = fine_cfo_4096(files{fi,1}, [], pilotGain, K_taps);
    res_cfo_fine(fi) = Sf.cfo(2); res_meanEVM_fine(fi) = Sf.evm_hd(2); res_ber_fine(fi) = Sf.ber(2);
end

%% Summary table
T = table(res_gain, res_meanEVM, res_bestEVM, res_worstEVM, res_ber, res_snr_insitu, res_nblocks, res_cfo, res_ppm, ...
    res_cfo_fine, res_meanEVM_fine, res_ber_fine, res_file, ...
    'VariableNames', {'Gain','MeanEVM_pct','BestEVM_pct','WorstEVM_pct','BER','SNR_insitu_dB','NBlocks','CFO_Hz','FracPPM', ...
    'CFO_fine_Hz','MeanEVM_fineCFO_pct','BER_fineCFO','File'});
fprintf('\n==================== GAIN SWEEP SUMMARY (4096-QAM) ====================\n');
disp(T);

%% Plots
FS = 14;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);

fig = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
errorbar(res_gain, res_meanEVM, res_meanEVM-res_bestEVM, res_worstEVM-res_meanEVM, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
hold on; plot(res_gain, res_meanEVM_fine, 's--', 'LineWidth', 1.5, 'MarkerSize', 6);
legend('Coarse CFO (pilot peak)', 'Fine CFO (pilot phase)', 'Location', 'northeast');
xlabel('Digital gain (linear, ufix\_16\_15)'); ylabel('EVM [%]'); grid on;
title('EVM vs. digital gain, 4096-QAM (mean, best/worst per capture)');
exportgraphics(fig, fullfile(outDir, 'diag_gain_sweep_evm_4096.pdf'), 'ContentType', 'vector');

fig2 = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
semilogy(res_gain, max(res_ber, 1e-9), 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Digital gain (linear, ufix\_16\_15)'); ylabel('Uncoded BER'); grid on;
title('BER vs. digital gain, 4096-QAM');
exportgraphics(fig2, fullfile(outDir, 'diag_gain_sweep_ber_4096.pdf'), 'ContentType', 'vector');

fig3 = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
plot(res_gain, res_snr_insitu, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('Digital gain (linear, ufix\_16\_15)'); ylabel('In-situ SNR [dB]'); grid on;
title('In-situ noise-floor SNR vs. digital gain, 4096-QAM');
exportgraphics(fig3, fullfile(outDir, 'diag_gain_sweep_snr_4096.pdf'), 'ContentType', 'vector');
end

%% ---- Local copies of the helper functions QAM_4096/UXA/pratic_demod.m already uses ----
function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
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
