% =========================================================================
% OTFS FRACTIONAL DOPPLER STUDY - INTER-DOPPLER INTERFERENCE (IDI)
% =========================================================================
% Sweeps the Doppler index across a fractional offset (0% to 20% of one
% Doppler bin) around the nominal LEO Doppler shift, and measures the
% resulting uncoded BER/EVM degradation caused by inter-Doppler leakage.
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

%% Sweep and metrics initialization
doppler_idx = k_d_integer : 0.02 : k_d_integer + 0.2;  % 0% to 20% fractional Doppler offset
SNR_vec = [16, 18];

berOTFS_matrix = zeros(length(SNR_vec), length(doppler_idx));
evmOTFS_matrix = zeros(length(SNR_vec), length(doppler_idx));
evmMeas = comm.EVM('Normalization', 'Average constellation power');

frac_shift_pct = (doppler_idx - doppler_idx(1)) * 100;
num_max_tramas_teste = 1000;

%% Main Doppler sweep loop
for s_idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(s_idx);
    n0 = Es / (10^(SNRdB/10));

    fprintf('Starting run for SNR = %d dB\n', SNRdB);

    for idx = 1:length(doppler_idx)
        current_doppler = doppler_idx(idx);

        % Inject the current fractional Doppler value into every path
        chanParams.pathDopplers = [current_doppler, current_doppler, current_doppler, current_doppler];
        chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);

        total_erros = 0;
        total_evm = 0;
        total_bits = 0;

        % --- Frame loop (cycles through the pre-recorded reference frames) ---
        for num_tramas = 1:num_max_tramas_teste
            idx_trama_matriz = mod(num_tramas - 1, num_blocks) + 1;
            Xgrid = blocks_3d(:, :, idx_trama_matriz);

            % Data frame through the channel (its power sets the noise level of both frames)
            txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
            cleanData = dopplerChannel(txOut_otfs_d, fsamp, chanParams);

            % --- Phase A: channel estimation (theoretical pilot, same noise power as the data frame) ---
            txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
            chOut_pilot = otfs_add_noise(dopplerChannel(txOut_pilot, fsamp, chanParams), SNRdB, cleanData);
            Ydd_pilot = helperOTFSdemod(chOut_pilot(1:numSamps), M, padLen, 0, padType);

            Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
            [lp, vp] = otfs_detect_taps(Hdd);

            % Linear indexing via sub2ind, robust even if lp/vp lengths differ (diag() would not be)
            indices_lineares = sub2ind(size(Hdd), lp, vp);
            chanEst.pathGains = Hdd(indices_lineares);
            chanEst.pathDelays = lp - 1;
            chanEst.pathDopplers = vp - pilotBin;

            % --- Phase B: data transmission ---
            chOut_otfs_d = otfs_add_noise(cleanData, SNRdB, cleanData);
            rxWindow = chOut_otfs_d(1:numSamps);

            % LMMSE equalization
            G = sparse(getG(M, N, chanEst, padLen, padType));
            [y_otfs, ~] = pcg((G'*G) + n0*speye(Meff*N), G'*rxWindow, 1e-3, 50);
            Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

            % --- Metrics ---
            % comm.EVM normalizes internally, no manual RMS scaling needed here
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
                break;
            end
        end

        berOTFS_matrix(s_idx, idx) = total_erros / total_bits;
        evmOTFS_matrix(s_idx, idx) = total_evm / num_tramas; % Uses the exact number of frames actually simulated

        fprintf('Shift: %3.1f%% | BER: %.2e | EVM: %.2f%%\n', ...
            frac_shift_pct(idx), berOTFS_matrix(s_idx, idx), evmOTFS_matrix(s_idx, idx));
    end
end

%% Constellation diagrams (optional)
fig_export = scatterplot(Xhat_otfs(:));

axis([-1.5 1.5 -1.5 1.5]);
grid on;

exportgraphics(fig_export, otfs_figpath('reference_model', 'constelacao_otfs.pdf'), 'ContentType', 'vector');

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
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

%% BER/EVM vs. fractional Doppler plot (dual Y-axis, multi-SNR)
figure('Name', 'OTFS Inter-Doppler Interference (IDI)', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 750, 400]);

% One color per SNR curve (supports up to two series: blues for BER, oranges for EVM)
cores_ber = [0 0.4470 0.7410; 0.3010 0.7450 0.9330];
cores_evm = [0.8500 0.3250 0.0980; 0.9290 0.6940 0.1250];

% --- Left axis: uncoded BER ---
yyaxis left
for s_idx = 1:length(SNR_vec)
    ber_plot = berOTFS_matrix(s_idx, :);
    ber_plot(ber_plot == 0) = NaN; % Avoid plotting an absolute zero on the log scale

    semilogy(frac_shift_pct, ber_plot, '-o', 'LineWidth', 2, 'MarkerSize', 4, ...
        'Color', cores_ber(s_idx,:), 'MarkerFaceColor', cores_ber(s_idx,:), ...
        'DisplayName', ['Uncoded BER (' num2str(SNR_vec(s_idx)) ' dB)']);
    hold on;
end
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal');
set(gca, 'YColor', cores_ber(1,:));
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

% --- Right axis: EVM ---
yyaxis right
for s_idx = 1:length(SNR_vec)
    plot(frac_shift_pct, evmOTFS_matrix(s_idx, :), '-s', 'LineWidth', 2, 'MarkerSize', 4, ...
        'Color', cores_evm(s_idx,:), 'MarkerFaceColor', cores_evm(s_idx,:), ...
        'DisplayName', ['EVM (' num2str(SNR_vec(s_idx)) ' dB)']);
    hold on;
end
yline(17.5, '--', '3GPP Limit (17.5%)', 'Color', [0.5 0.5 0.5], ...
    'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left', 'LabelVerticalAlignment', ...
    'top', 'FontSize', 12, 'FontWeight', 'normal','HandleVisibility', 'off');
ylabel('Error Vector Magnitude (EVM) [%]', 'FontWeight', 'normal');
set(gca, 'YColor', cores_evm(1,:));
ylim([10 26]); % Adjusted to fit the lower EVM values seen at 18 dB

xlabel('Fractional Doppler Shift (% of \Delta\nu)', 'FontWeight', 'normal');
xlim([-1 21]);

legend('Location', 'NorthWest');

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_Fractional_Doppler_Leakage_MultiSNR.pdf'), 'ContentType', 'vector');
disp('Plot saved successfully!');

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
