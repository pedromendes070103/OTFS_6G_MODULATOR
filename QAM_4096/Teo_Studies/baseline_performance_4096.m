% =========================================================================
% BASELINE PERFORMANCE ASSESSMENT - 4096-QAM (VALUES FOR THE THESIS SECTION)
% =========================================================================
% 4096-QAM version of Teo_Studies/baseline_performance.m. One run, one
% consistent set of conditions:
%   SNR = snr_dB, channel_profile ('simplified' 3-path or 'complex' 3GPP 4-path),
%   Doppler of the satellite at H = 700 km (its fractional part is printed).
%
% Prints: EVM (mean/std over frames, correctly normalized), the same EVM in dB
% (to compare with the -38 dB / 1.2% limit of IEEE 802.11be, which is a
% TRANSMITTER limit), BER (or its 95% upper bound), the actual SNR of the noisy
% signal, and the EVM/BER that AWGN alone would give at this SNR. Exports the
% constellation (one frame per reference block, to show the whole alphabet) and
% the Tx/Rx PSD.
%
% See required_snr_study_4096.m for the notes on the EVM normalization
% (comm.EVM AveragePower), the real Es and the solver settings.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
rng(1);

%% Settings
snr_dB          = 48;             % operating SNR (dB); set it from the result of required_snr_study_4096
doppler_mode    = 'integer';      % 'integer' = Doppler aligned with a grid bin (epsilon = 0); 'physical' = the fractional Doppler of the 700 km orbit
channel_profile = 'simplified';   % 'simplified' | 'complex'
num_frames      = 100;            % 196608 bits each; every frame costs one 800-iteration pcg
pcg_tol         = 1e-8;
pcg_maxit       = 800;

Mq = 4096;
Qf = @(x) 0.5 * erfc(x / sqrt(2));
berTheory = @(snr_lin) (4/log2(Mq)) * (1 - 1/sqrt(Mq)) * Qf(sqrt(3*snr_lin/(Mq-1)));

%% General Parameters
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot amplified by 16 (see common/otfs_pilot_gain.m)

[blocks_3d, output_matrix_16bit, num_blocks, fator_escala, tx_stream_final, tx_stream_pdd] = generate_otfs_reference_signal(M, N, padLen);
Es = mean(abs(blocks_3d(:)).^2);
fprintf('4096-QAM average constellation power: %.4f\n', Es);

G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H = 700e3;
v_ms_target = sqrt((G_grav * M_e) / (RE + H));
c = physconst('LightSpeed');
alpha_deg = 5;
T_orbit = (2*pi*(RE+H)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c;
T = (M+padLen)/(M*df);
k_d = fd_target_Hz / (1/(N*T));
eps_pct = 100*(k_d - round(k_d));
fprintf('Doppler at %d km: %.1f Hz -> index %.3f (fractional shift %+.2f%%)\n', H/1e3, fd_target_Hz, k_d, eps_pct);

switch channel_profile
    case 'simplified', delays_ns = [0, 5, 10];              gains = [1, 0.5, 0.25];
    case 'complex',    delays_ns = [0, 75.9, 151.8, 227.7]; gains = [1, 0.264, 0.16, 0.097];
    otherwise, error('Unknown channel_profile "%s".', channel_profile);
end
chanParams.pathDelays = round(delays_ns*1e-9 / (1/B));
chanParams.pathGains = gains;
if strcmp(doppler_mode, 'integer'), k_d_used = round(k_d); eps_pct = 0; else, k_d_used = k_d; end
chanParams.pathDopplers = k_d_used * ones(1, numel(gains));
fprintf('Doppler mode: %s (fractional shift used: %+.2f%%)', doppler_mode, eps_pct);
chanParams.pathDopplerFreqs = chanParams.pathDopplers / (N*T);

n0 = Es / 10^(snr_dB/10);
if snr_dB > 45, reg = 1e-10; else, reg = n0; end
evmMeas = comm.EVM('Normalization', 'Average constellation power', 'AverageConstellationPower', Es);
demap = @(Grid) fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, Mq, 'UnitAveragePower', false));
p2 = 2.^(11:-1:0);

%% Frame loop
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);
total_err = 0; total_bits = 0; evm_frames = zeros(num_frames, 1);
sig_power = 0; noise_power = 0;
Xhat_multi = zeros(M, N, num_blocks, 'like', blocks_3d);
fprintf('\nSimulating %d frames at SNR = %d dB (%s channel) ...\n', num_frames, snr_dB, channel_profile);
for f = 1:num_frames
    b = mod(f-1, num_blocks) + 1;
    Xgrid = blocks_3d(:, :, b);

    % Common noise level in both frames, set by the power of the data frame (see common/otfs_add_noise.m)
    txData = helperOTFSmod(Xgrid, padLen, padType);
    cleanD = dopplerChannel(txData, fsamp, chanParams);
    cleanP = dopplerChannel(txPilot, fsamp, chanParams);
    chPilot = otfs_add_noise(cleanP, snr_dB, cleanD);
    Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd_pilot(1, pilotBin)) / (abs(Pdd_pilot(1, pilotBin))^2 + n0);
    [lp, vp] = otfs_detect_taps(Hdd);
    est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
    est.pathDelays = lp - 1;
    est.pathDopplers = vp - pilotBin;

    chData = otfs_add_noise(cleanD, snr_dB, cleanD);
    G = sparse(getG(M, N, est, padLen, padType));
    [y, ~] = pcg((G'*G) + reg*speye(numSamps), G' * chData(1:numSamps), pcg_tol, pcg_maxit);
    Xhat = helperOTFSdemod(y, M, padLen, 0, padType);

    evm_frames(f) = evmMeas(Xgrid(:), Xhat(:));
    if f <= num_blocks, Xhat_multi(:, :, b) = Xhat; end
    rxInt = demap(Xhat);
    rxBits = zeros(M*N/8, 96);
    for col = 1:8
        sym = rxInt(:, col);
        for k = 1:12
            rxBits(:, 12*(col-1) + k) = bitand(floor(sym / p2(k)), 1);
        end
    end
    r0 = (b-1) * (M*N/8) + 1;
    txBits = output_matrix_16bit(r0 : r0 + (M*N/8) - 1, :);
    total_err = total_err + biterr(txBits, rxBits);
    total_bits = total_bits + numel(txBits);

    sig_power = sig_power + mean(abs(cleanD(1:numSamps)).^2);
    noise_power = noise_power + mean(abs(chData(1:numSamps) - cleanD(1:numSamps)).^2);
    if f == num_frames, rx_pilot = chPilot(1:numSamps); rx_data = chData(1:numSamps); end
end

evm_mean = mean(evm_frames);
fprintf('\n=========== BASELINE RESULTS, 4096-QAM (SNR = %d dB, %s channel, %d frames) ===========\n', snr_dB, channel_profile, num_frames);
fprintf('Fractional Doppler at %d km: %+.2f%% of the Doppler resolution\n', H/1e3, eps_pct);
fprintf('EVM (RMS, normalized by the real average power): mean %.3f%% | std across frames %.3f%% | min %.3f%% | max %.3f%%\n', ...
    evm_mean, std(evm_frames), min(evm_frames), max(evm_frames));
fprintf('EVM in dB: %.1f dB (IEEE 802.11be transmitter limit for 4096-QAM: -38 dB = 1.26%%)\n', 20*log10(evm_mean/100));
if total_err == 0
    fprintf('BER: no errors in %d bits -> BER < %.1e (95%% confidence)\n', total_bits, 3/total_bits);
else
    fprintf('BER: %.2e (%d errors in %d bits)\n', total_err/total_bits, total_err, total_bits);
end
fprintf('Actual SNR of the data frames: %.2f dB (nominal %d dB)\n', 10*log10(sig_power/noise_power), snr_dB);
fprintf('AWGN alone at this SNR would give: EVM %.3f%% and BER %.2e (4096-QAM theory)\n', 100/sqrt(10^(snr_dB/10)), berTheory(10^(snr_dB/10)));
fprintf('Effective SNR from the EVM: %.2f dB (loss of %.2f dB)\n', -20*log10(evm_mean/100), snr_dB + 20*log10(evm_mean/100));

%% Figures: constellation (one frame per block) and Tx/Rx PSD
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
Xall = Xhat_multi(:);
plot(real(Xall), imag(Xall), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);
ax = gca; ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-0.8 0.8 -0.8 0.8]); axis square;   % modulus normalization: corner points at +-0.7071
xlabel('In-Phase (I)', 'FontName', 'Arial'); ylabel('Quadrature (Q)', 'FontName', 'Arial');
exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);

L2 = 2; fs2 = fsamp * L2;
tx_comb = [tx_stream_pdd(:); tx_stream_final(:)];
rx_comb = [rx_pilot(:); rx_data(:)];
[pxx_tx, f2] = pwelch(resample(tx_comb, L2, 1), hanning(2048), 1024, 4096, fs2, 'centered');
[pxx_rx, ~]  = pwelch(resample(rx_comb, L2, 1), hanning(2048), 1024, 4096, fs2, 'centered');
gain = max(pxx_tx) / max(pxx_rx(abs(f2) < 60e6));
figure('Color', 'w', 'Position', [100, 100, 650, 400]); hold on;
plot(f2/1e6, 10*log10(pxx_tx / max(pxx_tx)), 'Color', [0 0.2 0.5], 'LineWidth', 2, 'DisplayName', 'Transmitted (Tx_{BB})');
plot(f2/1e6, 10*log10(pxx_rx * gain / max(pxx_tx)), 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'Received (Rx_{BB})');
grid on; set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fs2/2e6, fs2/2e6]); ylim([-140 5]);
xlabel('Frequency [MHz]'); ylabel('Normalized PSD [dB]'); legend('Location', 'south');
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_tx_rx_comparison_4096.pdf'), 'ContentType', 'vector');

%% Helper functions
function y = dopplerChannel(x, fs, chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize + maxPathDelay, 1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize + maxPathDelay, 1);
        pathShift = frequencyOffset(x, fs, chanParams.pathDopplerFreqs(k));
        pathOut(1 + chanParams.pathDelays(k) : chanParams.pathDelays(k) + txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M, N, chanParams, padLen, padType)
    if strcmp(padType, 'ZP') || strcmp(padType, 'CP')
        Meff = M + padLen;
        lmax = max(padLen, max(chanParams.pathDelays));
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff * N;
    P = length(chanParams.pathDelays);
    g = zeros(lmax + 1, MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p);
        g(lp+1, :) = g(lp+1, :) + gp * exp(1i*2*pi/MN * vp * ((0:MN-1) - lp));
    end
    G = sparse(MN, MN);
    for l = unique(chanParams.pathDelays(:)).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
