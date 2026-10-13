% =========================================================================
% UXA CAPTURE THROUGH A SIMULATED DYNAMIC LEO DOPPLER CHANNEL - BER, EVM, CONSTELLATION (4096-QAM)
% =========================================================================
% Does NOT clear the workspace: run this right after UXA/pratic_demod.m
% (same MATLAB session). Same idea as channel_leo_static.m, but the Doppler
% is the continuously time-varying LEO drift (Teo_Studies/apply_dynamic_doppler.m,
% same approach as Teo_Studies/dynamic_doppler_study.m) instead of a single
% static value - the simplified 3-path static delay/gain multipath is kept
% (see Teo_Studies/snr_sweep_study.m for why, vs. the 4-QAM version's
% 4-path profile), with its own Doppler zeroed since the dynamic phase now
% carries it.

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
uxa_require_workspace();   % runs pratic_demod first if its workspace is not available


detected_idx = find(hist_pico > limiar_pico);
detected_idx = detected_idx(hist_atraso(detected_idx) + 1 - frame_len >= 1 & hist_atraso(detected_idx) + frame_len <= numel(rxRaw_cfo));   % drop blocks whose pilot/data windows fall outside the capture
if isempty(detected_idx)
    error('No reference blocks were detected above the correlation threshold - check pratic_demod.m''s result.');
end
fprintf('Cycling through %d captured block(s) that were reliably detected.\n', numel(detected_idx));

%% Dynamic Doppler parameters (LEO pass, see Teo_Studies/leo_doppler_profile.m)
fc = 3.5e9;
H_sat = 700e3;
t_offset = 0;   % 0 = frame centered on the zenith crossing (worst-case Doppler rate)

%% Static multipath: delay and gain only, no per-path Doppler (that comes from the dynamic model)
% Simplified 3-path profile (see Teo_Studies/snr_sweep_study.m for why)
B = 153.6e6;
delays_ns = [0, 5, 10];
delay_res = 1/B;
chanParams.pathDelays   = round(delays_ns*1e-9/delay_res);
chanParams.pathGains    = [1, 0.5, 0.25];
chanParams.pathDopplers = [0, 0, 0];
chanParams.pathDopplerFreqs = [0, 0, 0];

fsamp = B;

% Kept as the QPSK reference energy (Es=1), matching the originally
% validated otfs_ofdm_pilot_4096.m - awgn(...,'measured') sets the real
% noise from the ACTUAL signal power regardless of this value, so Es only
% tunes the assumed LMMSE regularization strength (n0 below), not the
% true SNR.
Es = mean(abs(pskmod(0:3,4,pi/4).^2));

%% SNR sweep
SNR_vec = 0:5:40;
snr_for_constellation = 40;
if ~exist('num_max_tramas_teste', 'var'), num_max_tramas_teste = 100; end   % Monte Carlo trials per SNR point (set a smaller value before running for a quick test)

berUXA_vec = zeros(length(SNR_vec), 1);
evmUXA_vec = zeros(length(SNR_vec), 1);

for idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(idx);
    n0 = Es/(10^(SNRdB/10));

    total_erros = 0; total_bits = 0; total_evm = 0;

    for trial = 1:num_max_tramas_teste
        k = detected_idx(mod(trial-1, numel(detected_idx)) + 1);

        idx_start_data = hist_atraso(k) + 1;
        idx_start_pilot = idx_start_data - frame_len;
        hw_pilot = rxRaw_cfo(idx_start_pilot : idx_start_pilot + frame_len - 1);
        hw_data  = rxRaw_cfo(idx_start_data  : idx_start_data  + frame_len - 1);

        Xgrid = blocks_3d(:, :, k);
        start_row = (k-1) * (M*N/8) + 1;
        tx_bits_reais = output_matrix_16bit(start_row : start_row + (M*N/8) - 1, :);

        % --- Static multipath (delay/gain) first, then the dynamic Doppler drift ---
        % The noise has the same level in both frames, set by the power of the data frame (common/otfs_add_noise.m)
        multipathOut_data = dopplerChannel(hw_data, fsamp, chanParams);
        dopplerOut_data = apply_dynamic_doppler(multipathOut_data, fsamp, fc, H_sat, t_offset);
        multipathOut_pilot = dopplerChannel(hw_pilot, fsamp, chanParams);
        dopplerOut_pilot = apply_dynamic_doppler(multipathOut_pilot, fsamp, fc, H_sat, t_offset);
        chOut_pilot = otfs_add_noise(dopplerOut_pilot, SNRdB, dopplerOut_data);
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:Meff*N), M, padLen, 0, padType);
        Hdd = Ydd_pilot * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);   % bins above the noise-aware threshold (common/otfs_detect_taps.m)
        chanEst.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        chOut_data = otfs_add_noise(dopplerOut_data, SNRdB, dopplerOut_data);
        rxWindow = chOut_data(1:Meff*N);
        G = sparse(getG(M, N, chanEst, padLen, padType));
        if SNRdB > 45
            regularizacao = 1e-10 * speye(Meff*N);
        else
            regularizacao = n0 * sum(abs(chanEst.pathGains).^2) * speye(Meff*N);
        end
        [y_otfs, ~] = pcg((G'*G) + regularizacao, G'*rxWindow, 1e-8, 800);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));
        rx_integers = custom_demapper(Xhat_otfs);
        rx_bits = zeros(M*N/8, 96);
        p2 = 2.^(11:-1:0);
        for col = 1:8
            sym_col = rx_integers(:, col);
            for b = 1:12
                rx_bits(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
            end
        end
        total_erros = total_erros + biterr(tx_bits_reais, rx_bits);
        total_bits = total_bits + numel(tx_bits_reais);
    end

    berUXA_vec(idx) = total_erros / total_bits;
    evmUXA_vec(idx) = total_evm / num_max_tramas_teste;
    fprintf('SNR %2d dB | BER: %.2e | EVM: %.2f%%\n', SNRdB, berUXA_vec(idx), evmUXA_vec(idx));

    if SNRdB == snr_for_constellation
        Xhat_otfs_plot = Xhat_otfs;
    end
end

%% BER/EVM vs. SNR plot (dual Y-axis)
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'UXA Capture Through Dynamic Doppler Channel (4096-QAM)', 'Color', 'w', 'Position', [100, 100, 750, 400]);
yyaxis left
semilogy(SNR_vec, berUXA_vec, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal');
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on; set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

yyaxis right
plot(SNR_vec, evmUXA_vec, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980]);
ylabel('EVM [%]', 'FontWeight', 'normal');
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

xlabel('SNR [dB]', 'FontWeight', 'normal');
exportgraphics(gcf, otfs_figpath('uxa', 'UXA_dynamic_doppler_BER_EVM_4096.pdf'), 'ContentType', 'vector');

%% Post-channel constellation
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_plot(:)), imag(Xhat_otfs_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 4);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('uxa', 'UXA_dynamic_doppler_constellation_4096.pdf'), 'ContentType', 'vector');

%% Helper Functions
function y = dopplerChannel(x,fs,chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize+maxPathDelay,1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize+maxPathDelay,1);
        pathShift = frequencyOffset(x,fs,chanParams.pathDopplerFreqs(k));
        pathOut(1+chanParams.pathDelays(k):chanParams.pathDelays(k)+txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen;
        lmax = max(padLen, max(chanParams.pathDelays));
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N;
    P = length(chanParams.pathDelays);

    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end

    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays(:)).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
