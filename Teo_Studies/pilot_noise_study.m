% =========================================================================
% PILOT AMPLITUDE AND NOISE MODEL - WHY THE PILOT IS BOOSTED
% =========================================================================
% The reference OTFS example this work builds on adds the noise with
% awgn(...,'measured') separately on the pilot frame and on the data frame.
% 'measured' scales the noise by the power of the signal it is given, and a
% pilot frame (one delay-Doppler impulse) has M*N times less power than a
% data frame for a pilot of unit amplitude: 42 dB for the 512x32 grid. The
% pilot therefore sees 42 dB less noise than the data, which no link
% provides: a receiver has one noise floor.
%
% This script compares, in the baseline scenario (4-path LEO channel,
% Doppler of the 700 km orbit at the edge of the visible arc), three cases:
%   A. unit pilot, noise scaled per frame   (the reference example)
%   B. unit pilot, same noise level in both frames
%   C. pilot x16,  same noise level in both frames (the design adopted)
% In B the pilot has the SNR of a single data symbol; at the operating SNR
% only the strongest path stays above the noise. C restores the results of
% A with a noise model that is physically consistent.
%
% All three use the tap detector of otfs_detect_taps (5% of the strongest
% bin or 4 sigma of the noise, whichever is larger).
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

%% Settings
snr_list   = [10 13 15 18 20 25 30 40];   % SNR points (dB)
num_frames = 60;                           % frames per point (32768 bits each)
pcg_tol    = 1e-3; pcg_maxit = 100;        % same solver settings as the other studies
snr_dB     = 18;                           % only used by the parameter block below (Doppler/print-outs)
blocks_subset = 1:31;

%% General Parameters (same as doppler_frac_study.m)
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = exp(1i*pi/4);                    % unit pilot; the gain of each case is applied below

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
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');

%% Cases
cases = struct('name', {'A: unit pilot, noise per frame', 'B: unit pilot, common noise level', 'C: pilot x16, common noise level'}, ...
               'gain', {1, 1, otfs_pilot_gain()}, 'common', {false, true, true});
res_evm = nan(numel(cases), numel(snr_list)); res_ber = res_evm; res_taps = res_evm;
block_list = blocks_subset;
for c = 1:numel(cases)
    g = cases(c).gain;
    txPilot = helperOTFSmod(g * Pdd_pilot, padLen, padType);
    cleanP = dopplerChannel(txPilot, fsamp, chanParams);
    for si = 1:numel(snr_list)
        snr = snr_list(si); n0 = Es / 10^(snr/10);
        nErr = 0; nBits = 0; evmAcc = 0; tapAcc = 0;
        for f = 1:num_frames
            b = block_list(mod(f-1, numel(block_list)) + 1);
            Xgrid = blocks_3d(:, :, b);
            cleanD = dopplerChannel(helperOTFSmod(Xgrid, padLen, padType), fsamp, chanParams);
            chData = otfs_add_noise(cleanD, snr, cleanD);
            if cases(c).common, chPilot = otfs_add_noise(cleanP, snr, cleanD);   % same noise power as the data frame
            else,               chPilot = otfs_add_noise(cleanP, snr, cleanP);   % = awgn(cleanP, snr, 'measured')
            end
            Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
            Hdd = Ydd * conj(g * Pdd_pilot(1, pilotBin)) / (abs(g * Pdd_pilot(1, pilotBin))^2 + n0);
            [lp, vp] = otfs_detect_taps(Hdd);
            est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); est.pathDelays = lp - 1; est.pathDopplers = vp - pilotBin;
            G = sparse(getG(M, N, est, padLen, padType));
            [y, ~] = pcg((G'*G) + n0*speye(numSamps), G' * chData(1:numSamps), pcg_tol, pcg_maxit);
            Xhat = helperOTFSdemod(y, M, padLen, 0, padType);
            evmAcc = evmAcc + evmMeas(Xgrid(:), Xhat(:)); tapAcc = tapAcc + numel(lp);
            rxInt = custom_demapper(Xhat); rxBits = zeros(M*N/8, 16);
            for col = 1:8, rxBits(:, 2*col-1) = floor(rxInt(:, col)/2); rxBits(:, 2*col) = mod(rxInt(:, col), 2); end
            r0 = (b-1) * (M*N/8) + 1; txBits = output_matrix_16bit(r0 : r0 + (M*N/8) - 1, :);
            nErr = nErr + biterr(txBits, rxBits); nBits = nBits + numel(txBits);
        end
        res_evm(c, si) = evmAcc / num_frames; res_ber(c, si) = nErr / nBits; res_taps(c, si) = tapAcc / num_frames;
    end
end

%% Results
fprintf('\n=========== PILOT AMPLITUDE AND NOISE MODEL (%d frames per point, %d bits) ===========\n', num_frames, num_frames*M*N*2);
fprintf('Pilot frame power relative to a data frame, unit pilot: %.1f dB (10*log10(1/(M*N)) = %.1f dB); with the x%d pilot: %.1f dB\n', ...
    10*log10(mean(abs(helperOTFSmod(Pdd_pilot, padLen, padType)).^2) / mean(abs(helperOTFSmod(blocks_3d(:,:,1), padLen, padType)).^2)), ...
    -10*log10(M*N), otfs_pilot_gain(), -10*log10(M*N) + 20*log10(otfs_pilot_gain()));
for c = 1:numel(cases)
    fprintf('\n%s\n   SNR [dB]    EVM [%%]      BER        taps kept\n', cases(c).name);
    for si = 1:numel(snr_list)
        if res_ber(c, si) == 0, bs = sprintf('<%.1e', 3/(num_frames*M*N*2)); else, bs = sprintf('%.2e', res_ber(c, si)); end
        fprintf('   %5d     %7.2f    %9s     %5.1f\n', snr_list(si), res_evm(c, si), bs, res_taps(c, si));
    end
end

%% Figure: EVM versus SNR for the three cases
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Color', 'w', 'Position', [100, 100, 650, 400]); hold on;
st = {'-o', '--s', '-^'}; cl = {[0.5 0.5 0.5], [0.75 0.2 0.1], [0 0.2 0.5]};
for c = 1:numel(cases), plot(snr_list, res_evm(c, :), st{c}, 'Color', cl{c}, 'LineWidth', 1.8, 'MarkerSize', 6); end
plot(snr_list, 100 ./ sqrt(10.^(snr_list/10)), 'k:', 'LineWidth', 1.2);
grid on; set(gca, 'YScale', 'log'); xlabel('SNR [dB]'); ylabel('EVM [%]'); ylim([1 200]);
legend({'Unit pilot, noise scaled per frame', 'Unit pilot, common noise level', 'Pilot x16, common noise level', 'Noise-limited (1/\surd SNR)'}, 'Location', 'southwest');
exportgraphics(gcf, otfs_figpath('reference_model', 'pilot_noise_evm.pdf'), 'ContentType', 'vector');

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
