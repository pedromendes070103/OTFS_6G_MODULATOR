% =========================================================================
% OTFS SNR SWEEP STUDY - UNCODED BER/EVM WATERFALL CURVE
% =========================================================================
% Sweeps SNR from 0 to 40 dB using a self-contained OTFS pilot-based
% channel estimator (pilot and reference data generated entirely in
% MATLAB via helperOTFSmod, no external/Simulink tx stream needed) to
% produce the canonical BER/EVM vs. SNR performance curve.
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

%% LFSR-based reference sequence generation (see generate_otfs_reference_signal.m)
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);

%% Calculate Doppler index from velocity
G_grav = 6.6743e-11;
M_e = 5.9722e24;
RE = 6371e3;
H = 700e3; % sat altitude
v_kmh_target = sqrt((G_grav * M_e) / (RE + H))*3.6;

c = physconst('LightSpeed');
v_ms_target = v_kmh_target / 3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c (that assumes the
% full orbital velocity is radial, which a satellite passing overhead never
% achieves - see leo_doppler_profile.m/doppler_profile_plots.m). Use the
% radial-velocity component at the edge of the visible arc (min. elevation
% alpha_deg) instead - the true worst case for an observer directly below
% the orbital plane.
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c;

% Convert frequency to the OTFS grid index
T = ((M+padLen)/(M*df));
doppler_res = 1 / (N * T);
k_d = fd_target_Hz / doppler_res;

disp(['For v = ', num2str(v_kmh_target), ' km/h, use pathDopplers index: ', num2str(k_d)]);

k_d_integer = round(k_d);
disp(['Rounded to nearest integer grid bin: ', num2str(k_d_integer)]);
% chanParams.pathDopplers = [k_d,k_d,k_d,k_d];
chanParams.pathDopplers = [k_d_integer,k_d_integer,k_d_integer,k_d_integer];

%% Calculate delay index
% 1. Define the physical delays in nanoseconds (3GPP Dense Urban LOS 10 deg)
delays_ns = [0, 75.9, 151.8, 227.7];

% 2. Convert delays to seconds
delays_sec = delays_ns * 1e-9;

% 3. Calculate the delay grid resolution (seconds per bin)
delay_res = 1 / B;

% 4. Convert physical time delays to fractional grid indices (vectorized)
l_d = delays_sec / delay_res;

% 5. Round to the nearest integer bin (Hardware grid constraint)
chanParams.pathDelays = round(l_d);

% --- Display the mapping in the console for validation ---
fprintf('\n=== Channel Delay Mapping (Bandwidth = %.1f MHz) ===\n', B / 1e6);
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Exact Index: %6.2f -> Bin: %2d\n', ...
            i, delays_ns(i), l_d(i), chanParams.pathDelays(i));
end

%% Gains
chanParams.pathGains    = [1,  0.264, 0.16, 0.097];

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;
T = ((M+padLen)/(M*df));
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

for k = 1:length(chanParams.pathDelays)
    fprintf('Scatterer %d\n',k);
    fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
    fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
        chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
end
custom_demapper = @(Grid) ...
    fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');

%% SNR sweep initialization
num_max_tramas_teste = 1000;
% SNR_vec = 0:2:20;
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
        dopplerOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);

        % --- Phase A: channel estimation, using the ideal software-generated
        %     pilot Pdd_pilot (no externally-simulated tx stream needed) ---
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        dopplerOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        chOut_pilot = otfs_add_noise(dopplerOut_pilot, SNRdB, dopplerOut_otfs_d);   % same noise power as the data frame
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

        % LMMSE equalization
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

%% Transmitted constellation
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig_export = figure('Color', 'w');
plot(real(Xgrid(:)), imag(Xgrid(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);

ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
grid on;
ax.GridColor = [0.8, 0.8, 0.8];
ax.GridAlpha = 0.5;

axis([-1.5 1.5 -1.5 1.5]);
axis square;

hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
hold off;

xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs_trans.pdf'), 'ContentType', 'vector');

%% Received constellation
fig_export = figure('Color', 'w');
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);

ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
grid on;
ax.GridColor = [0.8, 0.8, 0.8];
ax.GridAlpha = 0.5;

axis([-1.5 1.5 -1.5 1.5]);
axis square;

hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
hold off;

xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs.pdf'), 'ContentType', 'vector');


%% Received constellation with ideal transmitted points overlaid
fig_export = figure('Color', 'w');

% Received points (finer markers)
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);

hold on;

% Ideal transmitted points (unique values from Xgrid, rounded to avoid
% floating-point duplicates), highlighted in red
tx_points = unique(round(Xgrid(:), 6));
plot(real(tx_points), imag(tx_points), 'x', 'Color', [0.85, 0, 0], ...
    'MarkerSize', 7, 'LineWidth', 1.5);

ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
grid on;
ax.GridColor = [0.8, 0.8, 0.8];
ax.GridAlpha = 0.5;

axis([-1.5 1.5 -1.5 1.5]);
axis square;

xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
hold off;

xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');
legend({'Received symbols', 'Ideal transmitted points'}, 'Location', 'best');

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs.pdf'), 'ContentType', 'vector');

%% BER/EVM vs. SNR plot (dual Y-axis)
figure('Name', 'OTFS Performance Metrics', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 750, 400]);

% --- Left axis: BER ---
yyaxis left
semilogy(SNR_vec, berOTFS_vec, '-o', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal', 'Color', [0 0.4470 0.7410]);
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

% --- Right axis: EVM ---
yyaxis right
plot(SNR_vec, evmOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0.8500 0.3250 0.0980]);
ylabel('Error Vector Magnitude (EVM) [%]', 'FontWeight', 'normal', 'Color', [0.8500 0.3250 0.0980]);
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'normal');

lines = findobj(gcf, 'Type', 'Line');
legend(lines(2:-1:1), {'Uncoded BER', 'RMS EVM'}, 'Location', 'SouthWest');

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_BER_EVM_Performance.pdf'), 'ContentType', 'vector');
disp('Final vector plot saved successfully as "OTFS_BER_EVM_Performance.pdf"!');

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
