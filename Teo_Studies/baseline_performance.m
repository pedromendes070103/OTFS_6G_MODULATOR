% =========================================================================
% BASELINE PERFORMANCE ASSESSMENT - VALUES FOR THE THESIS SECTION
% =========================================================================
% Computes, in ONE run and with ONE consistent set of conditions, every number
% and figure used in the "Baseline Performance Assessment" subsection:
%
%   Conditions: SNR = snr_dB (default 18 dB), complex 3GPP 4-path LEO channel,
%   Doppler of the satellite at H = 700 km, worst case at the edge of the
%   visible arc (its fractional part epsilon is computed and printed), 4-QAM.
%
%   1. Mean/spread of the EVM and the BER (with its 95% upper bound if there
%      are no errors) over num_frames frames.
%   2. The actual channel SNR of the noisy signal (checks that snr_dB is what
%      it should be) and the SNR definition caveat (zero-padding).
%   3. The equalized constellation and the Tx/Rx PSD figures (exported to PDF).
%   4. Spectral containment of the transmitted waveform, in two ways:
%        a) "Type-A" in-band / out-of-band mean-PSD ratio (the 66.4 dB of the
%           old text), printed only so it can be compared; see the note below.
%        b) ACPR with the same definition as the Keysight UXA (power in the
%           adjacent 153.6 MHz channels over the power in the main channel), on
%           the waveform oversampled with two idealized DAC models.
%
% Same channel, pilot-based estimator and LMMSE receiver as
% doppler_frac_study.m / required_snr_study.m.
% clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

%% Settings
snr_dB     = 18;          % operating SNR (dB)
num_frames = 1000;        % frames simulated (32768 bits each); 10000 takes hours
pcg_tol    = 1e-3;        % same solver settings as the other studies
pcg_maxit  = 100;
blocks_subset = 1:31;       % [] = cycle through all reference blocks; e.g. 1:2 reproduces a script that only uses those blocks
L_acpr     = 8;           % oversampling used for the ACPR (adjacent channels reach 1.5*fs from the carrier)

%% General Parameters (same as doppler_frac_study.m)
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot x16 (see otfs_pilot_gain)

[blocks_3d, output_matrix_16bit, num_blocks, tx_stream_final, tx_stream_pdd] = generate_otfs_reference_signal(M, N, padLen);

% Doppler of the satellite at H = 700 km (worst case at the edge of the visible arc)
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
k_d = fd_target_Hz / (1/(N*T));                 % exact (fractional) Doppler index
k_d_int = round(k_d);
eps_pct = 100*(k_d - k_d_int);
fprintf('Doppler at %d km: %.1f Hz -> index %.3f (integer bin %d, fractional shift %+.2f%%)\n', ...
    H/1e3, fd_target_Hz, k_d, k_d_int, eps_pct);

% 3GPP Dense Urban LOS 4-path profile
delays_ns = [0, 75.9, 151.8, 227.7];
chanParams.pathDelays = round(delays_ns*1e-9 / (1/B));
chanParams.pathGains  = [1, 0.264, 0.16, 0.097];
chanParams.pathDopplers = k_d * ones(1, 4);
chanParams.pathDopplerFreqs = chanParams.pathDopplers / (N*T);

Es = mean(abs(pskmod(0:3,4,pi/4).^2));
n0 = Es / 10^(snr_dB/10);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');

%% 1-2. Frame loop
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);
total_err = 0; total_bits = 0; evm_frames = zeros(num_frames, 1); block_of_frame = zeros(num_frames, 1);
block_list = 1:num_blocks;
if ~isempty(blocks_subset), block_list = blocks_subset; end
sig_power = 0; noise_power = 0;
fprintf('\nSimulating %d frames at SNR = %d dB ...\n', num_frames, snr_dB);
for f = 1:num_frames
    b = block_list(mod(f-1, numel(block_list)) + 1);      % reference block used in this frame
    block_of_frame(f) = b;
    Xgrid = blocks_3d(:, :, b);

    % Data frame through the channel (its power sets the noise level of both frames)
    txData = helperOTFSmod(Xgrid, padLen, padType);
    cleanD = dopplerChannel(txData, fsamp, chanParams);

    % Channel estimation from the noisy pilot (same noise power as the data frame, see otfs_add_noise)
    cleanP = dopplerChannel(txPilot, fsamp, chanParams);
    chPilot = otfs_add_noise(cleanP, snr_dB, cleanD);
    Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd_pilot(1, pilotBin)) / (abs(Pdd_pilot(1, pilotBin))^2 + n0);
    [lp, vp] = otfs_detect_taps(Hdd);
    est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
    est.pathDelays = lp - 1;
    est.pathDopplers = vp - pilotBin;

    % Data frame, LMMSE equalization
    chData = otfs_add_noise(cleanD, snr_dB, cleanD);
    G = sparse(getG(M, N, est, padLen, padType));
    [y, ~] = pcg((G'*G) + n0*speye(numSamps), G' * chData(1:numSamps), pcg_tol, pcg_maxit);
    Xhat = helperOTFSdemod(y, M, padLen, 0, padType);

    evm_frames(f) = evmMeas(Xgrid(:), Xhat(:));
    rxInt = custom_demapper(Xhat);
    rxBits = zeros(M*N/8, 16);
    for col = 1:8
        rxBits(:, 2*col-1) = floor(rxInt(:, col) / 2);
        rxBits(:, 2*col)   = mod(rxInt(:, col), 2);
    end
    r0 = (b-1) * (M*N/8) + 1;
    txBits = output_matrix_16bit(r0 : r0 + (M*N/8) - 1, :);
    total_err = total_err + biterr(txBits, rxBits);
    total_bits = total_bits + numel(txBits);

    % actual SNR of the noisy signal (noise = noisy - noiseless)
    sig_power = sig_power + mean(abs(cleanD(1:numSamps)).^2);
    noise_power = noise_power + mean(abs(chData(1:numSamps) - cleanD(1:numSamps)).^2);

    if f == num_frames                          % keep the last frame for the figures
        Xhat_plot = Xhat; rx_pilot = chPilot(1:numSamps); rx_data = chData(1:numSamps);
    end
end

fprintf('\n=========== BASELINE RESULTS (SNR = %d dB, %d frames) ===========\n', snr_dB, num_frames);
fprintf('Fractional Doppler at %d km: %+.2f%% of the Doppler resolution\n', H/1e3, eps_pct);
fprintf('EVM (RMS): mean %.2f%% | std across frames %.2f%% | min %.2f%% | max %.2f%%\n', ...
    mean(evm_frames), std(evm_frames), min(evm_frames), max(evm_frames));
if total_err == 0
    fprintf('BER: no errors in %d bits -> BER < %.1e (95%% confidence)\n', total_bits, 3/total_bits);
else
    fprintf('BER: %.2e (%d errors in %d bits)\n', total_err/total_bits, total_err, total_bits);
end
fprintf('Actual SNR of the data frames: %.2f dB (nominal %d dB; awgn measures the power of the whole signal, zero-padding included)\n', ...
    10*log10(sig_power/noise_power), snr_dB);
fprintf('Noise-limited EVM at this SNR (1/sqrt(SNR)): %.2f%%\n', 100/sqrt(10^(snr_dB/10)));
fprintf('Blocks used: %s (pcg: tol %g, max %d iterations)\n', mat2str(unique(block_list)), pcg_tol, pcg_maxit);

% The EVM depends on the data of each block: average over the frames that used the same block
ub = unique(block_of_frame);
evm_block = arrayfun(@(bb) mean(evm_frames(block_of_frame == bb)), ub);
[evm_lo, i_lo] = min(evm_block); [evm_hi, i_hi] = max(evm_block);
fprintf('EVM by block (mean over the frames of each block): min %.2f%% (block %d) | max %.2f%% (block %d) | std across blocks %.2f%%\n', ...
    evm_lo, ub(i_lo), evm_hi, ub(i_hi), std(evm_block));
kk = 1:min(5, numel(ub));
fprintf('  mean over the first k blocks:'); fprintf('  k=%d: %.2f%%', [kk; arrayfun(@(k) mean(evm_block(1:k)), kk)]); fprintf('\n');

%% 3.1 Figures: constellation and Tx/Rx PSD
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);

fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
plot(real(Xhat_plot(:)), imag(Xhat_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 1.5);
hold on;
tx_points = unique(round(Xgrid(:), 6));
plot(real(tx_points), imag(tx_points), 'x', 'Color', [0.85, 0, 0], ...
    'MarkerSize', 7, 'LineWidth', 1.5);

ax = gca; ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
hold on; xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); hold off;
xlabel('In-Phase (I)', 'FontName', 'Arial','FontSize',16); ylabel('Quadrature (Q)', 'FontName', 'Arial','FontSize',16);
legend({'Received symbols', 'Ideal transmitted points'},'FontSize',14);
exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs.pdf'), 'ContentType', 'vector');

%% 3.2 Tx and Rx spectra (pilot frame followed by data frame), oversampled x2 for plotting
L2 = 2; fs2 = fsamp * L2;
tx_comb = [tx_stream_pdd(:); tx_stream_final(:)];
rx_comb = [rx_pilot(:); rx_data(:)];
[pxx_tx, f2] = pwelch(resample(tx_comb, L2, 1), hanning(2048), 1024, 4096, fs2, 'centered');
[pxx_rx, ~]  = pwelch(resample(rx_comb, L2, 1), hanning(2048), 1024, 4096, fs2, 'centered');
gain = max(pxx_tx) / max(pxx_rx(abs(f2) < 60e6));          % virtual AGC (propagation loss only)
tx_dB = 10*log10(pxx_tx / max(pxx_tx));
rx_dB = 10*log10(pxx_rx * gain / max(pxx_tx));

figure('Color', 'w', 'Position', [100, 100, 650, 400]); hold on;
plot(f2/1e6, tx_dB, 'Color', [0 0.2 0.5], 'LineWidth', 2, 'DisplayName', 'Transmitted (Tx_{BB})');
plot(f2/1e6, rx_dB, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'Received (Rx_{BB})');
grid on; set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fs2/2e6, fs2/2e6]); ylim([-120 5]);
xlabel('Frequency [MHz]'); ylabel('Normalized PSD [dB]'); legend('Location', 'south');
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_tx_rx_comparison.pdf'), 'ContentType', 'vector');

%% 4a. The old "Type-A" in-band / out-of-band ratio (for comparison only)
guardBW = 20e6;
inBand = abs(f2) <= fsamp/2;  outBand = abs(f2) > fsamp/2 + guardBW;
typeA_dB = 10*log10(mean(pxx_tx(inBand)) / mean(pxx_tx(outBand)));
fprintf('\nType-A in-band/out-of-band mean-PSD ratio of the Tx waveform (resample x%d): %.1f dB\n', L2, typeA_dB);
fprintf('  NOTE: the "out of band" region here only sees the stop-band floor of resample()''s anti-imaging filter,\n');
fprintf('  so this number characterizes that filter, not the waveform. Do not compare it with the UXA ACPR.\n');

%% 4b. ACPR with the UXA definition, on the oversampled waveform
% The digital baseband is sampled at fsamp, so on its own it has no content outside +-fsamp/2. What appears in the
% adjacent channels (fsamp/2 ... 3*fsamp/2 away from the carrier) depends on how the DAC reconstructs the signal.
% Two idealized models bracket it:
%   'resample' - FIR interpolation (finite stop-band): what a practical interpolation filter would leave.
%   'hold'     - zero-order hold with no image filter: the worst case (images only shaped by a sinc).
% The physical RF-DAC (interpolation filters + analog stage + nonlinearity) is in between or worse, so the
% measured ACPR is a property of the DAC chain rather than of the modulator.
fprintf('\nACPR (UXA definition: adjacent channels of %.1f MHz, centered at +-%.1f MHz), oversampling x%d:\n', B/1e6, B/1e6, L_acpr);
for method = {'resample', 'hold'}
    [acpr_lo, acpr_hi] = acprMeasure(tx_comb, fsamp, L_acpr, method{1});
    fprintf('  %-9s: lower %.1f dBc | upper %.1f dBc\n', method{1}, acpr_lo, acpr_hi);
end
fprintf('  (measured with the UXA on the RF-DAC output: -31.3 dBc lower, -24.0 dBc upper)\n');

% How much does the ACPR depend on the interpolation filter model? If it changes by several dB, an agreement with
% the measurement would be a coincidence of the chosen filter.
fprintf('\nSensitivity of the resample ACPR to the interpolation filter (n = length, beta = Kaiser window):\n');
fprintf('%6s %6s %12s %12s\n', 'n', 'beta', 'lower dBc', 'upper dBc');
for n_ = [5 10 20]
    for beta_ = [3 5 8]
        [lo_, hi_] = acprMeasure(tx_comb, fsamp, L_acpr, 'resample', n_, beta_);
        fprintf('%6d %6d %12.1f %12.1f\n', n_, beta_, lo_, hi_);
    end
end

%% Helper functions
function [acpr_lo, acpr_hi] = acprMeasure(x, fs, L, method, n, beta)
% ACPR (dBc) in the two adjacent channels, with the same bandwidth as the main channel (= fs).
% For 'resample', N and BETA are the length and Kaiser beta of the interpolation filter (resample defaults: 10 and 5).
    if nargin < 5, n = 10; end
    if nargin < 6, beta = 5; end
    x = x(:);
    switch method
        case 'resample'
            xo = resample(x, L, 1, n, beta);
        case 'hold'
            xo = repelem(x, L);
    end
    fso = fs * L;
    [pxx, f] = pwelch(xo, hanning(4096), 2048, 16384, fso, 'centered');
    df_ = f(2) - f(1);
    P = @(mask) sum(pxx(mask)) * df_;
    Pmain = P(abs(f) <= fs/2);
    Plo   = P(f >= -3*fs/2 & f < -fs/2);
    Phi   = P(f > fs/2 & f <= 3*fs/2);
    acpr_lo = 10*log10(Plo / Pmain);
    acpr_hi = 10*log10(Phi / Pmain);
end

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
