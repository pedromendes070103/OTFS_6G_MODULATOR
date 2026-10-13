function R = channel_leo_static_fast(outDir, best_block_only, num_max_tramas_teste, capture_file, pilot_boost, two_sided)
%CHANNEL_LEO_STATIC_FAST  UXA capture through a simulated static LEO channel.
%   channel_leo_static_fast()
%   channel_leo_static_fast(outDir)
%   channel_leo_static_fast(outDir, best_block_only, num_max_tramas_teste)
%
%   Takes the real, CFO-corrected RF capture (via precursor_for_leo), pushes
%   the pilot/data of ONE block through a simulated static 4-path LEO
%   channel (delay + nominal Doppler + AWGN, same model as
%   Teo_Studies/snr_sweep_study.m), equalizes with LMMSE (PCG) and reports
%   BER and EVM for SNR = 0..40 dB (18 dB included) (printed per SNR point).
%   Saves UXA_static_LEO_BER_EVM.pdf and UXA_static_LEO_constellation_18dB.pdf.
%
%   outDir                default <repo>/figures/<mode>/uxa_thesis
%   best_block_only       block index used for every trial (default 25, a block close to the mean EVM;
%                         the fractional-delay correction is applied)
%   num_max_tramas_teste  Monte Carlo trials per SNR point (default 20)
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_thesis', 'x')); end
if nargin < 2 || isempty(best_block_only), best_block_only = 25; end
if nargin < 3 || isempty(num_max_tramas_teste), num_max_tramas_teste = 20; end
if ~exist(outDir, 'dir'), mkdir(outDir); end

if nargin < 4, capture_file = []; end   % optional: another capture and its pilot amplitude, e.g. ('iq_start.mat', 1) for the unit-pilot build
if nargin < 5, pilot_boost = []; end
if nargin < 6, two_sided = []; end      % optional [taps before, taps after] the strongest path: taps read in the time domain around
                                        % the pilot impulse (chain response and paths together), kept when above the noise.
                                        % Valid here because all the injected paths share one Doppler shift. [] = threshold on the DD grid.
S = precursor_for_leo(capture_file, pilot_boost);
rxRaw_cfo = S.rxRaw_cfo; hist_atraso = S.hist_atraso; frame_len = S.frame_len;
blocks_3d = S.blocks_3d; output_matrix_16bit = S.output_matrix_16bit;
Pdd = S.Pdd; pilotBin = S.pilotBin; custom_demapper = S.custom_demapper;
evmMeas = S.evmMeas; Meff = S.Meff; M = S.M; N = S.N; padLen = S.padLen; padType = S.padType;

detected_idx = best_block_only;
fprintf('Using only block %d for every trial.\n', best_block_only);

%% Static LEO channel model (same profile as Teo_Studies/snr_sweep_study.m)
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

delays_ns = [0, 75.9, 151.8, 227.7];
delay_res = 1/B;
chanParams.pathDelays   = round(delays_ns*1e-9/delay_res);
chanParams.pathGains    = [1, 0.264, 0.16, 0.097];
chanParams.pathDopplers = [k_d_integer, k_d_integer, k_d_integer, k_d_integer];

fsamp = M*df;
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T_sym);
Es = mean(abs(pskmod(0:3,4,pi/4).^2));

%% SNR sweep
SNR_vec = [0 5 10 13 15 18 20 25 30 35 40];
snr_for_constellation = 18;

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
        tau_b = S.tauOf(idx_start_pilot);   % fractional-delay correction (clock drift), same value for pilot and data
        hw_pilot = fracDelayFrame(rxRaw_cfo, idx_start_pilot, frame_len, tau_b);
        hw_data  = fracDelayFrame(rxRaw_cfo, idx_start_data, frame_len, tau_b);

        Xgrid = blocks_3d(:, :, k);
        start_row = (k-1) * (M*N/8) + 1;
        tx_bits_reais = output_matrix_16bit(start_row : start_row + (M*N/8) - 1, :);

        % --- Push the real captured pilot/data through the simulated LEO channel ---
        % The noise has the same level in both frames, set by the power of the data frame (common/otfs_add_noise.m)
        cleanData = dopplerChannel(hw_data, fsamp, chanParams);
        chOut_pilot = otfs_add_noise(dopplerChannel(hw_pilot, fsamp, chanParams), SNRdB, cleanData);
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:Meff*N), M, padLen, 0, padType);
        Hdd = Ydd_pilot * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        chanEst.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;
        if ~isempty(two_sided), chanEst = twoSidedTapsAboveNoise(chOut_pilot(1:Meff*N), Hdd, pilotBin, M, N, padLen, two_sided); end

        chOut_data = otfs_add_noise(cleanData, SNRdB, cleanData);
        rxWindow = chOut_data(1:Meff*N);
        if isempty(two_sided), G = sparse(getG(M, N, chanEst, padLen, padType)); else, G = getGtwoSided(M, N, chanEst, padLen); end
        [y_otfs, ~] = pcg((G'*G) + n0*sum(abs(chanEst.pathGains).^2)*speye(Meff*N), G'*rxWindow, 1e-3, 100);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));
        rx_integers = custom_demapper(Xhat_otfs);
        rx_bits = zeros(M*N/8, 16);
        for col = 1:8
            rx_bits(:, 2*col - 1) = floor(rx_integers(:, col) / 2);
            rx_bits(:, 2*col)     = mod(rx_integers(:, col), 2);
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
figure('Name', 'UXA Capture Through Static LEO Channel', 'Color', 'w', 'Position', [100, 100, 750, 400]);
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
exportgraphics(gcf, fullfile(outDir, 'UXA_static_LEO_BER_EVM.pdf'), 'ContentType', 'vector');

%% Post-channel constellation
idealPts = exp(1i*(pi/4 + (0:3)*pi/2));   % the 4 ideal QPSK points (+-sqrt(2)/2 +-sqrt(2)/2i, unit energy)
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_plot(:)), imag(Xhat_otfs_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 3); hold on;
plot(real(idealPts), imag(idealPts), 'x', 'Color', [0.85 0 0], 'MarkerSize', 8, 'LineWidth', 1.5);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
set(gca, 'FontSize', 14);
xlabel('In-Phase (I)', 'FontSize', 16); ylabel('Quadrature (Q)', 'FontSize', 16);
exportgraphics(gcf, fullfile(outDir, 'UXA_static_LEO_constellation_18dB.pdf'), 'ContentType', 'vector');

fprintf('\nFigures written to: %s\n', outDir);
R = struct('SNR', SNR_vec(:), 'BER', berUXA_vec, 'EVM', evmUXA_vec);
end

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

function chanEst = twoSidedTapsAboveNoise(pil, Hdd, pilotBin, M, N, padLen, K2)
%TWOSIDEDTAPSABOVENOISE Taps from K2(1) samples before to K2(2) after the strongest path, read around each pilot
%   impulse in the received pilot frame and averaged over the columns (as estimateTwoSidedTaps of pratic_demod.m).
%   Only the taps above four standard deviations of their own estimation noise are kept, so that at low SNR the
%   model reduces to the paths that can actually be seen.
    [~, ix] = max(abs(Hdd(:))); [lp, vp] = ind2sub(size(Hdd), ix);
    Meff = M + padLen; dl = -K2(1):K2(2);
    acc = zeros(1, numel(dl)); mainPow = 0;
    for c = 2:N-1
        i0 = (c-1)*Meff + lp;
        acc = acc + pil(i0 + dl).' * conj(pil(i0));
        mainPow = mainPow + abs(pil(i0))^2;
    end
    r = acc / mainPow;                                           % taps relative to the strongest one
    quiet = (lp + 200 : lp + 450).' + (1:N-2)*Meff;              % samples of the pilot frame far from every impulse
    sigma = sqrt(mean(abs(pil(quiet(:))).^2) / mainPow);
    keep = abs(r) >= 4*sigma; keep(dl == 0) = true;
    chanEst.pathGains = r(keep) * Hdd(lp, vp);
    chanEst.pathDelays = (lp - 1) + dl(keep);
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, nnz(keep));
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
