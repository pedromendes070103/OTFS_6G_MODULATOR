% =========================================================================
% OTFS GRID-DIMENSION (N) STUDY
% =========================================================================
% Sweeps the number of Doppler subsymbols N and measures the resulting
% uncoded BER/EVM at a fixed SNR, to quantify how the grid dimension
% affects OTFS performance.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

%% Study parameters
N_values = [16, 32, 64, 128, 256];
SNRdB = 12;

Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));
n0 = Es / (10^(SNRdB/10));

berOTFS_vec = zeros(length(N_values), 1);
evmOTFS_vec = zeros(length(N_values), 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');

%% General Parameters
M = 512;                % Subcarriers
B = 153.6e6;            % Bandwidth (Hz)
df = B/M;               % Frequency bin spacing
fc = 3.5e9;             % Carrier frequency
padLen = 40;            % ZP length
padType = 'ZP';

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

% Convert frequency to the OTFS grid index (independent of N)
T = ((M+padLen)/(M*df));

%% Calculate delay index
delays_ns = [0, 75.9, 151.8, 227.7];
delays_sec = delays_ns * 1e-9;
delay_res = 1 / B;
l_d = delays_sec / delay_res;
chanParams.pathDelays = round(l_d);

% --- Display the mapping in the console for validation ---
fprintf('\n=== Channel Delay Mapping (Bandwidth = %.1f MHz) ===\n', B / 1e6);
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Exact Index: %6.2f -> Bin: %2d\n', ...
            i, delays_ns(i), l_d(i), chanParams.pathDelays(i));
end

chanParams.pathGains = [1,  0.264, 0.16, 0.097];

fsamp = M*df;
Meff = M + padLen;

%% Main N sweep
for idx = 1:length(N_values)
    N = N_values(idx);

    % Pilot matrix definition
    pilotBin = floor(N/2)+1;
    Pdd_pilot = zeros(M,N);
    Pdd_pilot(1, pilotBin) = exp(1i*pi/4);

    % Shared LFSR -> QPSK -> MxN reference grid generation (see generate_otfs_reference_signal.m)
    linhas_por_trama = (M * N) / 8;
    [blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);

    doppler_res = 1 / (N * T);
    k_d = fd_target_Hz / doppler_res;
    k_d_inteiro = round(k_d);

    disp(['For v = ', num2str(v_kmh_target), ' km/h, use pathDopplers index: ', num2str(k_d)]);
    chanParams.pathDopplers = [k_d_inteiro, k_d_inteiro, k_d_inteiro, k_d_inteiro];

    numSamps = Meff * N;
    chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);

    for k = 1:length(chanParams.pathDelays)
        fprintf('Scatterer %d\n',k);
        fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
        fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
            chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
    end

    % Frame budget: more frames where the sim is fast (small N), fewer where it's slow
    if N <= 32
        num_max_tramas_teste = 20000; % High statistics, cheap to run
    elseif N==64
        num_max_tramas_teste = 10000;  % Just enough to estimate where it gets slow
    elseif N>=128
        num_max_tramas_teste = 3000;  % Just enough to estimate where it gets slow
    end

    total_erros = 0;
    total_evm = 0;
    total_bits = 0;

    % --- Frame loop (cycles through the pre-recorded reference frames) ---
    for num_tramas = 1:num_max_tramas_teste
        idx_trama_matriz = mod(num_tramas - 1, num_blocks) + 1;
        Xgrid = blocks_3d(:, :, idx_trama_matriz);

        % --- Phase A: channel estimation (theoretical pilot) ---
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        chOut_pilot = awgn(dopplerChannel(txOut_pilot, fsamp, chanParams), SNRdB, 'measured');
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:numSamps), M, padLen, 0, padType);

        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        limiar = 0.05 * max(abs(Hdd(:)));
        [lp, vp] = find(abs(Hdd) >= limiar);

        % Linear indexing via sub2ind, robust even if lp/vp lengths differ (diag() would not be)
        indices_lineares = sub2ind(size(Hdd), lp, vp);
        chanEst.pathGains = Hdd(indices_lineares);
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        % --- Phase B: data transmission ---
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        chOut_otfs_d = awgn(dopplerChannel(txOut_otfs_d, fsamp, chanParams), SNRdB,'measured');
        rxWindow = chOut_otfs_d(1:numSamps);

        % LMMSE equalization
        G = sparse(getG(M, N, chanEst, padLen, padType));
        [y_otfs, ~] = pcg((G'*G) + n0*speye(Meff*N), G'*rxWindow, 1e-3, 50);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

        % --- Metrics ---
        % comm.EVM normalizes internally, no manual RMS scaling needed here
        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));

        % BER (Hard decision)
        custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
        rx_integers = custom_demapper(Xhat_otfs);
        rx_bits_local = zeros(M*N/8, 16);
        for col = 1:8
            rx_bits_local(:, 2*col - 1) = floor(rx_integers(:, col) / 2);
            rx_bits_local(:, 2*col)     = mod(rx_integers(:, col), 2);
        end

        % Dynamic LFSR sync: advances with each simulated frame
        start_row = (num_tramas - 1) * linhas_por_trama + 1;
        idx_row_lfsr = mod(start_row - 1, size(output_matrix_16bit, 1)) + 1;
        tx_bits_reais = output_matrix_16bit(idx_row_lfsr : idx_row_lfsr + linhas_por_trama - 1, :);
        total_erros = total_erros + biterr(tx_bits_reais, rx_bits_local);
        total_bits = total_bits + numel(tx_bits_reais);

        if total_erros > 100
            break; % Statistical stop: enough errors accumulated for this N
        end
    end

    berOTFS_vec(idx) = total_erros / total_bits;
    evmOTFS_vec(idx) = total_evm / num_tramas; % Uses the exact number of frames actually simulated

    fprintf('N: %3.1f | BER: %.2e | EVM: %.2f%%\n', ...
        N_values(idx), berOTFS_vec(idx), evmOTFS_vec(idx));
end

%% Plot A: log-scale BER, wide figure
berOTFS_clean = berOTFS_vec;
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'OTFS Influence of N', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 600, 500]);

% --- Left axis: uncoded BER (log scale) ---
yyaxis left
ylim([1.5e-5 1.5e-4]);
semilogy(N_values, berOTFS_clean, '-o', 'LineWidth', 2, 'MarkerSize', 7, ...
    'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal', 'Color', [0 0.4470 0.7410]);
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

% --- Right axis: EVM ---
yyaxis right
ylim([24 28]);
plot(N_values, evmOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 7, ...
    'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
ylabel('Error Vector Magnitude (EVM) [%]', 'FontWeight', 'normal', 'Color', [0.8500 0.3250 0.0980]);
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

xlabel('Number of OTFS subsymbols N', 'FontWeight', 'normal');
xlim([10 260]);

h1 = findobj(gca, 'Type', 'line');
legend([h1(2), h1(1)], {'Uncoded BER', 'EVM'}, 'Location', 'southeast');

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_N_Influence_logBER.pdf'), 'ContentType', 'vector');
disp('Plot saved successfully as "OTFS_N_Influence_logBER.pdf"!');

%% Plot B: linear-scale BER, compact figure
figure('Name', 'OTFS Influence of N', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 750, 300]);

% --- Left axis: uncoded BER (linear scale highlights the flat trend when BER is tiny) ---
yyaxis left
plot(N_values, berOTFS_clean, '-o', 'LineWidth', 2, 'MarkerSize', 7, ...
    'Color', [0 0.4470 0.7410], 'MarkerFaceColor', [0 0.4470 0.7410]);
ylabel('BER', 'FontWeight', 'normal', 'Color', [0 0.4470 0.7410]);
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

% --- Right axis: EVM ---
yyaxis right
plot(N_values, evmOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 7, ...
    'Color', [0.8500 0.3250 0.0980], 'MarkerFaceColor', [0.8500 0.3250 0.0980]);
ylabel('RMS EVM [%]', 'FontWeight', 'normal', 'Color', [0.8500 0.3250 0.0980]);
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

xlabel('Number of OTFS subsymbols N', 'FontWeight', 'normal');

h1 = findobj(gca, 'Type', 'line');
legend([h1(2), h1(1)], {'Uncoded BER', 'EVM'}, 'Location', 'NorthWest');

% --- Axis limits forced last, since yyaxis resets them on each new plot() call ---
yyaxis left
ylim([8e-6 2e-4]);
yyaxis right
ylim([24 28]);

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_N_Influence_linBER.pdf'), 'ContentType', 'vector');
disp('Plot saved successfully as "OTFS_N_Influence_linBER.pdf"!');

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
