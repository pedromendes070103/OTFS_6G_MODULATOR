% =========================================================================
% UXA CAPTURE THROUGH A SIMULATED STATIC LEO CHANNEL - BER, EVM, CONSTELLATION (4096-QAM)
% =========================================================================
% Does NOT clear the workspace: run this right after UXA/pratic_demod.m
% (same MATLAB session). Takes the real, CFO-corrected RF capture segments
% pratic_demod.m already located (rxRaw_cfo, at the delays in hist_atraso)
% and pushes them through a SIMULATED static LEO channel (delay + nominal
% Doppler + AWGN) - the simplified 3-path profile used in
% Teo_Studies/snr_sweep_study.m (see that file's README note for why,
% vs. the 4-path profile the 4-QAM version of this script uses) - then
% equalizes (LMMSE) and demodulates.
%
% This answers: "how would this real captured waveform behave if it also
% had to cross an actual LEO wireless link?" - on top of whatever RF-chain
% impairments the UXA capture itself already has.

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

%% Static LEO channel model (simplified 3-path profile, see snr_sweep_study.m)
B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3;
v_kmh_target = sqrt((G_grav*M_e)/(RE+H_sat))*3.6;
c_light = physconst('LightSpeed');
v_ms_target = v_kmh_target/3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c_light (that assumes
% the full orbital velocity is radial, which a satellite passing overhead
% never achieves - see Teo_Studies/leo_doppler_profile.m). Use the
% radial-velocity component at the edge of the visible arc (min. elevation
% alpha_deg) instead - the true worst case for an observer directly below
% the orbital plane.
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H_sat)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H_sat)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
v_radial_max = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c_light;

T_sym = (M+padLen)/(M*df);
doppler_res = 1/(N*T_sym);
k_d_integer = round(fd_target_Hz/doppler_res);

delays_ns = [0, 5, 10];
delay_res = 1/B;
chanParams.pathDelays   = round(delays_ns*1e-9/delay_res);
chanParams.pathGains    = [1, 0.5, 0.25];
chanParams.pathDopplers = [k_d_integer, k_d_integer, k_d_integer];

fsamp = M*df;
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T_sym);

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

        % --- Push the real captured pilot/data through the simulated LEO channel ---
        % The noise has the same level in both frames, set by the power of the data frame (common/otfs_add_noise.m)
        cleanData = dopplerChannel(hw_data, fsamp, chanParams);
        chOut_pilot = otfs_add_noise(dopplerChannel(hw_pilot, fsamp, chanParams), SNRdB, cleanData);
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:Meff*N), M, padLen, 0, padType);
        Hdd = Ydd_pilot * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);   % bins above the noise-aware threshold (common/otfs_detect_taps.m)
        chanEst.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        chOut_data = otfs_add_noise(cleanData, SNRdB, cleanData);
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
figure('Name', 'UXA Capture Through Static LEO Channel (4096-QAM)', 'Color', 'w', 'Position', [100, 100, 750, 400]);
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
exportgraphics(gcf, otfs_figpath('uxa', 'UXA_static_LEO_BER_EVM_4096.pdf'), 'ContentType', 'vector');

%% Post-channel constellation
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_plot(:)), imag(Xhat_otfs_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 4);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('uxa', 'UXA_static_LEO_constellation_4096.pdf'), 'ContentType', 'vector');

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
