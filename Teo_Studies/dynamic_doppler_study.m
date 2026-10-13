% =========================================================================
% OTFS UNDER DYNAMIC (ASTRODYNAMIC) DOPPLER - SNR SWEEP
% =========================================================================
% Same pilot-based LMMSE pipeline as snr_sweep_study.m, but the channel's
% Doppler is no longer a single static value shared by the whole frame:
% it is the actual continuously time-varying LEO Doppler drift (see
% apply_dynamic_doppler.m), applied directly to the transmitted waveform.
% The 4-path delay/gain multipath structure is kept (for realistic delay
% spread) but its per-path Doppler is zeroed, since the dynamic phase now
% carries the link's entire Doppler.
%
% This stress-tests OTFS's usual quasi-static-channel-per-frame assumption
% against a Doppler that keeps drifting *within* the observation frame,
% instead of being constant like in every other Teo_Studies script.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

%% General Parameters
M = 512;                % Subcarriers
N = 32;                 % Subsymbols/frame
B = 153.6e6;            % Bandwidth (Hz)
df = B/M;               % Frequency bin spacing
fc = 3.5e9;             % Carrier frequency
padLen = 40;            % ZP length
padType = 'ZP';

% Pilot matrix definition
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot x16 (see otfs_pilot_gain)

%% Reference signal (see generate_otfs_reference_signal.m)
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);

%% Dynamic Doppler parameters (LEO pass)
H_sat = 700e3;   % Satellite altitude (m), matching the other Teo_Studies scripts

% Two distinct worst cases, at different points of the pass (see
% leo_doppler_profile.m and doppler_profile_plots.m Plot B):
%   'max_rate'  - t=0, zenith crossing. Doppler *shift* is zero here, but its
%                 *rate* (drift within a frame) is maximum - stresses the
%                 quasi-static-per-frame assumption.
%   'max_shift' - t=-t_horizon_to_zenith, satellite rising at the minimum
%                 elevation angle. Doppler *shift* magnitude is maximum here
%                 (rate is much smaller) - stresses the channel estimator's
%                 Doppler-bin search range/pilot placement instead.
doppler_scenario = 'max_rate';   % 'max_rate' or 'max_shift'

alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc, matching doppler_profile_plots.m
RE = 6371e3;
[~, T_orbit] = leo_doppler_profile(fc, H_sat, 0);
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE + H_sat)) - deg2rad(alpha_deg);
t_horizon_to_zenith = T_orbit * (theta_max / (2*pi));

switch doppler_scenario
    case 'max_rate'
        t_offset = 0;
    case 'max_shift'
        t_offset = -t_horizon_to_zenith;
    otherwise
        error('Unknown doppler_scenario: %s', doppler_scenario);
end
fd_peak = leo_doppler_profile(fc, H_sat, t_offset);
fprintf('Dynamic Doppler scenario: %s (t_offset = %.2f s, Doppler shift there = %.1f Hz)\n', ...
    doppler_scenario, t_offset, fd_peak);

% doppler_mode picks how that same fd_peak is applied to the waveform, so a
% 'dynamic' vs. 'static' run differs ONLY in whether the shift drifts over
% time or stays constant - not in peak magnitude too (which is what would
% happen comparing against the other Teo_Studies scripts' fd_target_Hz:
% that idealized fc*v_sat/c bound is ~11% ABOVE what leo_doppler_profile
% can ever produce for this ground-station-under-the-orbit geometry, since
% the radial velocity component never reaches the full orbital speed - so
% it is not used here to keep this an apples-to-apples comparison).
doppler_mode = 'dynamic';   % 'dynamic' or 'static'
fprintf('Doppler mode: %s (peak magnitude %.1f Hz in both modes)\n', doppler_mode, fd_peak);

%% Static multipath: delay and gain only, no per-path Doppler (that now comes from the dynamic model)
delays_ns = [0, 75.9, 151.8, 227.7];
delays_sec = delays_ns * 1e-9;
delay_res = 1 / B;
l_d = delays_sec / delay_res;
chanParams.pathDelays = round(l_d);
chanParams.pathGains  = [1, 0.264, 0.16, 0.097];
chanParams.pathDopplers = [0, 0, 0, 0];
chanParams.pathDopplerFreqs = [0, 0, 0, 0];

fprintf('\n=== Static Multipath (delay/gain only - Doppler applied dynamically) ===\n');
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Bin: %2d, Gain: %.3f\n', ...
        i, delays_ns(i), chanParams.pathDelays(i), chanParams.pathGains(i));
end

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

custom_demapper = @(Grid) ...
    fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');

%% Diagnostic: visualize the instantaneous Doppler drift within one frame
% Calls apply_dynamic_doppler directly with a dummy signal of the exact
% length that apply_doppler_for_mode operates on (multipathOut_*, i.e.
% numSamps + maxPathDelay), so fd_instantaneo/t below are exactly the
% drift applied when doppler_mode = 'dynamic' - not a separate computation.
maxPathDelay = max(chanParams.pathDelays);
sigLen = numSamps + maxPathDelay;
[~, fd_instantaneo, t_diag] = apply_dynamic_doppler(zeros(sigLen,1), fsamp, fc, H_sat, t_offset);

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'Doppler Drift Within Frame', 'Color', [1 1 1]);
plot((t_diag - t_offset)*1e3, fd_instantaneo/1e3, 'LineWidth', 2, 'Color', [0 0.4470 0.7410]);
hold on;
yline(fd_peak/1e3, '--', 'LineWidth', 1.5, 'Color', [0.8500 0.3250 0.0980]);
hold off;
xlabel('Time within frame [ms]');
ylabel('Instantaneous Doppler shift [kHz]');
legend({'Dynamic (actual drift)', 'Static (constant f_d)'}, 'Location', 'best');
grid on;

%% SNR sweep initialization
num_max_tramas_teste = 1000;
%SNR_vec = 0:2:20;
SNR_vec = 18;

berOTFS_vec = zeros(length(SNR_vec), 1);
evmOTFS_vec = zeros(length(SNR_vec), 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
num_tramas = 0;

%% Main SNR sweep loop
for idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(idx);
    n0 = Es / (10^(SNRdB/10));

    total_erros = 0;
    total_evm = 0;
    total_bits = 0;

    % --- Frame loop (cycles through the pre-recorded reference frames) ---
    for num_tramas = 1:num_max_tramas_teste
        idx_trama_matriz = mod(num_tramas - 1, num_blocks) + 1;
        Xgrid = blocks_3d(:, :, idx_trama_matriz);

        % Data frame through the channel (its power sets the noise level of both frames)
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        multipathOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);
        dopplerOut_otfs_d = apply_doppler_for_mode(multipathOut_otfs_d, fsamp, fc, H_sat, t_offset, doppler_mode);

        % --- Phase A: channel estimation (theoretical pilot, same noise power as the data frame) ---
        % Static multipath (delay/gain) first, then the dynamic Doppler drift
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        multipathOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        dopplerOut_pilot = apply_doppler_for_mode(multipathOut_pilot, fsamp, fc, H_sat, t_offset, doppler_mode);
        chOut_pilot = otfs_add_noise(dopplerOut_pilot, SNRdB, dopplerOut_otfs_d);
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:numSamps), M, padLen, 0, padType);

        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);

        % Linear indexing via sub2ind, robust even if lp/vp lengths differ (diag() would not be)
        indices_lineares = sub2ind(size(Hdd), lp, vp);
        chanEst.pathGains = Hdd(indices_lineares);
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        % --- Phase B: data transmission ---
        chOut_otfs_d = otfs_add_noise(dopplerOut_otfs_d, SNRdB, dopplerOut_otfs_d);
        rxWindow = chOut_otfs_d(1:numSamps);

        % LMMSE equalization - unchanged, still assumes a static per-frame DD response
        G = sparse(getG(M, N, chanEst, padLen, padType));
        [y_otfs, ~] = pcg((G'*G) + n0*speye(Meff*N), G'*rxWindow, 1e-3, 100);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));

        % BER (Hard decision)
        rx_integers = custom_demapper(Xhat_otfs);
        rx_bits_local = zeros(M*N/8, 16);
        for col = 1:8
            rx_bits_local(:, 2*col - 1) = floor(rx_integers(:, col) / 2);
            rx_bits_local(:, 2*col)     = mod(rx_integers(:, col), 2);
        end

        % Dynamic LFSR sync: advances with each simulated frame
        start_row = (num_tramas - 1) * (M * N / 8) + 1;
        idx_row_lfsr = mod(start_row - 1, size(output_matrix_16bit, 1)) + 1;
        tx_bits_reais = output_matrix_16bit(idx_row_lfsr : idx_row_lfsr + (M*N/8) - 1, :);
        total_erros = total_erros + biterr(tx_bits_reais, rx_bits_local);
        total_bits = total_bits + numel(tx_bits_reais);

        if total_erros > 100
            break; % Statistical stop: enough errors accumulated for this SNR point
        end
    end

    berOTFS_vec(idx) = total_erros / total_bits;
    evmOTFS_vec(idx) = total_evm / num_tramas;
    fprintf('SNR %2d dB | BER: %.2e | EVM: %.2f%%\n', SNRdB, berOTFS_vec(idx), evmOTFS_vec(idx));
end

%% BER/EVM vs. SNR plot (dual Y-axis)
figure('Name', 'OTFS Performance Under Dynamic Doppler', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 750, 400]);

yyaxis left
semilogy(SNR_vec, berOTFS_vec, '-o', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal', 'Color', [0 0.4470 0.7410]);
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

yyaxis right
plot(SNR_vec, evmOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0.8500 0.3250 0.0980]);
ylabel('Error Vector Magnitude (EVM) [%]', 'FontWeight', 'normal', 'Color', [0.8500 0.3250 0.0980]);
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'normal');
scenario_label = strrep(doppler_scenario, '_', ' ');
mode_label = [upper(doppler_mode(1)), doppler_mode(2:end)]; % 'dynamic' -> 'Dynamic'

lines = findobj(gcf, 'Type', 'Line');
legend(lines(2:-1:1), {'Uncoded BER', 'RMS EVM'}, 'Location', 'SouthWest');

out_name = sprintf('OTFS_Doppler_Performance_%s_%s.pdf', doppler_mode, doppler_scenario);
exportgraphics(gcf, otfs_figpath('reference_model', out_name), 'ContentType', 'vector');
fprintf('Plot saved successfully as "%s"!\n', out_name);

%% Helper Functions
function y = apply_doppler_for_mode(x, fsamp, fc, H, t_offset, doppler_mode)
%APPLY_DOPPLER_FOR_MODE Apply fd_peak = leo_doppler_profile(fc,H,t_offset)
%   either as the actual time-varying drift ('dynamic', via
%   apply_dynamic_doppler) or as a constant shift of that same magnitude
%   ('static', via comm's frequencyOffset) - so switching modes changes
%   only whether the Doppler drifts within the frame, not its peak size.
    switch doppler_mode
        case 'dynamic'
            y = apply_dynamic_doppler(x, fsamp, fc, H, t_offset);
        case 'static'
            fd_const = leo_doppler_profile(fc, H, t_offset);
            y = frequencyOffset(x, fsamp, fd_const);
        otherwise
            error('Unknown doppler_mode: %s', doppler_mode);
    end
end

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
        % Safety margin: ensures a delay larger than padLen doesn't overflow the matrix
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
    % Use spdiags instead of diag to avoid building dense sub-matrices
    for l = unique(chanParams.pathDelays).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
