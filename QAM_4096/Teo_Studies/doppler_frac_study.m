% =========================================================================
% OTFS FRACTIONAL DOPPLER STUDY - INTER-DOPPLER INTERFERENCE (IDI) (4096-QAM)
% =========================================================================
% Sweeps the Doppler index across a fractional offset (0% to 20% of one
% Doppler bin) around the nominal LEO Doppler shift, and measures the
% resulting uncoded BER/EVM degradation caused by inter-Doppler leakage.
% Same structure as the 4-QAM version; adapted for the 4096-QAM
% demapper/bit-packing/channel/equalizer (see snr_sweep_study.m and this
% folder's README.md for what changed and why).
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

% Force this script's own folder to the top of the MATLAB path. There is a
% same-named (but QPSK, different-signature) generate_otfs_reference_signal.m
% in the root Teo_Studies/ folder; without this, running from outside this
% folder can silently resolve to the wrong one depending on path order.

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
Pdd_pilot(1, pilotBin) = exp(1i*pi/4);

%% LFSR-based reference sequence generation (see generate_otfs_reference_signal.m)
[blocks_3d, output_matrix_16bit, num_blocks, fator_escala] = generate_otfs_reference_signal(M, N, padLen);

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
chanParams.pathDopplers = [k_d_integer,k_d_integer,k_d_integer];

%% Calculate delay index
% Simplified 3-path channel (see snr_sweep_study.m for why, vs. the
% 4-path 3GPP profile the 4-QAM scripts use)
delays_ns = [0, 5, 10];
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

%%
chanParams.pathGains = [1, 0.5, 0.25];

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;
T = ((M+padLen)/(M*df));
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);

% Kept as the QPSK reference energy (Es=1), matching the originally
% validated otfs_ofdm_pilot_4096.m - awgn(...,'measured') sets the real
% noise from the ACTUAL signal power regardless of this value, so Es only
% tunes the assumed LMMSE regularization strength (n0 below), not the
% true SNR.
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

for k = 1:length(chanParams.pathDelays)
    fprintf('Scatterer %d\n',k);
    fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
    fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
        chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
end

% Hard-decision demapper: undo fator_escala, demodulate, then undo the
% column flip applied by generate_otfs_reference_signal.m
custom_demapper = @(Grid) ...
    fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));

%% Sweep and metrics initialization
doppler_idx = k_d_integer : 0.02 : k_d_integer + 0.2;  % 0% to 20% fractional Doppler offset

% 4096-QAM's minimum distance is ~64x smaller than QPSK's, so the 16/18 dB
% operating points used by the 4-QAM version would saturate near 50% BER
% here. 35/40 dB keeps BER in a measurable, non-saturated range (see
% snr_sweep_study.m's SNR sweep: ~9% BER at 30 dB, ~0.5% at 40 dB).
SNR_vec = [35, 40];

berOTFS_matrix = zeros(length(SNR_vec), length(doppler_idx));
evmOTFS_matrix = zeros(length(SNR_vec), length(doppler_idx));
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * ((1 - 2^-15)/63)).^2));
% ^ real average power (~0.686) of the peak-scaled 4096-QAM reference; the default (1) would understate the EVM by ~17%

frac_shift_pct = (doppler_idx - doppler_idx(1)) * 100;
num_max_tramas_teste = 200;

%% Main Doppler sweep loop
for s_idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(s_idx);
    n0 = Es / (10^(SNRdB/10));

    fprintf('Starting run for SNR = %d dB\n', SNRdB);

    for idx = 1:length(doppler_idx)
        current_doppler = doppler_idx(idx);

        % Inject the current fractional Doppler value into every path
        chanParams.pathDopplers = [current_doppler, current_doppler, current_doppler];
        chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);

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

            % LMMSE equalization - tightened tolerance/iteration budget vs.
            % the 4-QAM version (see snr_sweep_study.m), 4096-QAM needs it
            G = sparse(getG(M, N, chanEst, padLen, padType));
            if SNRdB > 45
                regularizacao = 1e-10 * speye(Meff*N);
            else
                regularizacao = n0 * speye(Meff*N);
            end
            [y_otfs, ~] = pcg((G'*G) + regularizacao, G'*rxWindow, 1e-8, 800);
            Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

            % --- Metrics ---
            total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));

            % BER (Hard decision) - rx_integers is [M*N/8 x 8], each entry 0..4095
            rx_integers = custom_demapper(Xhat_otfs);
            rx_bits_local = zeros(M*N/8, 96);
            p2 = 2.^(11:-1:0);
            for col = 1:8
                sym_col = rx_integers(:, col);
                for b = 1:12
                    rx_bits_local(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
                end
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

%% Constellation diagram
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig_export = figure('Color', 'w');
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);

ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
grid on;
ax.GridColor = [0.8, 0.8, 0.8];
ax.GridAlpha = 0.5;

axis([-1.2 1.2 -1.2 1.2]);
axis square;

hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
hold off;

xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs_4096.pdf'), 'ContentType', 'vector');

%% BER/EVM vs. fractional Doppler plot (dual Y-axis, multi-SNR)
figure('Name', 'OTFS Inter-Doppler Interference (IDI) - 4096-QAM', 'Color', [1 1 1]);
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

xlabel('Fractional Doppler Shift (% of \Delta\nu)', 'FontWeight', 'normal');
xlim([-1 21]);

legend('Location', 'NorthWest');

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_Fractional_Doppler_Leakage_MultiSNR_4096.pdf'), 'ContentType', 'vector');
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
