% =========================================================================
% OTFS SNR SWEEP STUDY (4096-QAM) - UNCODED BER/EVM WATERFALL CURVE
% =========================================================================
% Same self-contained pilot-based LMMSE pipeline as Teo_Studies/snr_sweep_study.m
% (4-QAM), adapted for a 4096-QAM data constellation (12 bits/symbol). The
% only real differences are: the reference-signal generator, the symbol
% energy Es, the hard-decision demapper (qamdemod instead of a sign test)
% and the bit-packing width (96 bits/frame-row instead of 16).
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

% Channel path-delay/gain profile for this script only:
%   'simplified' - this script's own milder 3-path profile (default, unchanged
%                  behavior). Kept because 4096-QAM's ~64x tighter minimum
%                  distance leaves a BER/EVM floor with the full profile below.
%   'complex'    - the same 3GPP Dense Urban LOS 4-path profile used by the
%                  4-QAM snr_sweep_study.m.
channel_profile = 'simplified';  % 'simplified' | 'complex'

% Pilot matrix definition (fixed unit-amplitude impulse, independent of QAM order)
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

%% Calculate delay index
% Path delays/gains, selected by channel_profile above.
%   'simplified': 4096-QAM's minimum distance is ~64x smaller than QPSK's,
%   and the 4-path profile's larger delay spread was found to leave a
%   BER/EVM floor (~2-3% / ~1.5%) that does not improve even at very high
%   SNR, because the pilot-based LMMSE/PCG equalizer here isn't precise
%   enough for it at this constellation density. This milder profile keeps
%   BER/EVM sane (e.g. ~0.5% BER at 40 dB).
%   'complex': the same 3GPP Dense Urban LOS 4-path profile the 4-QAM
%   scripts use - useful for direct comparison, but expect the BER/EVM
%   floor described above.
switch channel_profile
    case 'simplified'
        delays_ns = [0, 5, 10];
        chanParams.pathGains = [1, 0.5, 0.25];
    case 'complex'
        delays_ns = [0, 75.9, 151.8, 227.7];
        chanParams.pathGains = [1, 0.264, 0.16, 0.097];
    otherwise
        error('Unknown channel_profile "%s" - use ''simplified'' or ''complex''.', channel_profile);
end
chanParams.pathDopplers = repmat(k_d_integer, 1, numel(delays_ns));

% Convert delays to seconds, then to fractional/rounded grid bins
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

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;
T = ((M+padLen)/(M*df));
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);

% NOTE: kept as the QPSK reference energy (Es=1) to match the originally
% validated otfs_ofdm_pilot_4096.m - awgn(...,'measured') sets the real
% noise from the ACTUAL signal power regardless of this value, so Es only
% tunes the assumed LMMSE regularization strength (n0 below), not the
% true SNR.
Es = mean(abs(pskmod(0:3,4,pi/4).^2));

for k = 1:length(chanParams.pathDelays)
    fprintf('Scatterer %d\n',k);
    fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
    fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
        chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
end

% Hard-decision demapper: undo fator_escala, demodulate, then undo the
% column flip applied by generate_otfs_reference_signal.m (flipped_symbols
% = matrix_of_symbols(:, 8:-1:1)) - same fliplr the 4-QAM version applies.
custom_demapper = @(Grid) ...
    fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));

% custom_demapper = @(Grid) ...
%     reshape( ...
%         qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false), ...
%         [], 8 ...
%     );

%% SNR sweep initialization
num_max_tramas_teste = 1000;
%SNR_vec = 30:5:65;
SNR_vec = 45;

berOTFS_vec = zeros(length(SNR_vec), 1);
evmOTFS_vec = zeros(length(SNR_vec), 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * ((1 - 2^-15)/63)).^2));
% ^ real average power (~0.686) of the peak-scaled 4096-QAM reference; the default (1) would understate the EVM by ~17%
num_tramas = 0;

% Collect one equalized frame per reference block (at the highest SNR
% point) so the received-constellation plot below can show all num_blocks
% grids overlaid, not just the last frame - needed to check that the
% 4096-QAM alphabet is fully covered, not just a handful of nearby points.
Xhat_multi_blocks = zeros(M, N, num_blocks, 'like', blocks_3d);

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

        % --- Phase A: channel estimation, using the ideal software-generated
        %     pilot Pdd_pilot (no externally-simulated tx stream needed) ---
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        dopplerOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        chOut_pilot = awgn(dopplerOut_pilot, SNRdB, 'measured');
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:numSamps), M, padLen, 0, padType);

        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        limiar = 0.05 * max(abs(Hdd(:)));
        [lp,vp] = find(abs(Hdd) >= limiar);

        % Linear indexing via sub2ind, robust even if lp/vp lengths differ (diag() would not be)
        indices_lineares = sub2ind(size(Hdd), lp, vp);
        chanEst.pathGains = Hdd(indices_lineares);
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        % --- Phase B: data transmission ---
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        dopplerOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);
        chOut_otfs_d = awgn(dopplerOut_otfs_d, SNRdB, 'measured');
        rxWindow = chOut_otfs_d(1:numSamps);

        % LMMSE equalization - 4096-QAM's minimum distance is ~64x smaller
        % than QPSK's, so the loose PCG settings that are fine for 4-QAM
        % (tol 1e-3, 100 it) leave a residual error that dominates the BER
        % here. Tighten the tolerance/iteration budget, and near zero-forcing
        % (negligible regularization) above 45 dB where the LMMSE bias itself
        % becomes the bottleneck instead of the noise.
        G = sparse(getG(M, N, chanEst, padLen, padType));
        if SNRdB > 45
            regularizacao = 1e-10 * speye(Meff*N);
        else
            regularizacao = n0 * speye(Meff*N);
        end
        [y_otfs, ~] = pcg((G'*G) + regularizacao, G'*rxWindow, 1e-8, 800);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs(:));

        % At the highest SNR point, grab one equalized frame per distinct
        % reference block (idx_trama_matriz cycles 1..num_blocks, so the
        % first num_blocks frames cover each one exactly once)
        if idx == length(SNR_vec) && num_tramas <= num_blocks
            Xhat_multi_blocks(:, :, idx_trama_matriz) = Xhat_otfs;
        end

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
            break; % Statistical stop: enough errors accumulated for this SNR point
        end
    end

    berOTFS_vec(idx) = total_erros / total_bits;
    evmOTFS_vec(idx) = total_evm / num_tramas;
    fprintf('SNR %2d dB | BER: %.2e | EVM: %.2f%%\n', SNRdB, berOTFS_vec(idx), evmOTFS_vec(idx));
end

%% Transmitted constellation
% All num_blocks reference grids overlaid (not just the last one used),
% to check that the full 4096-point alphabet is actually covered.
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig_export = figure('Color', 'w');
plot(real(blocks_3d(:)), imag(blocks_3d(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);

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

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs_trans_4096.pdf'), 'ContentType', 'vector');

%% Received constellation
% One equalized frame per reference block (num_blocks of them, at the
% highest SNR point) overlaid, so full-alphabet coverage after the
% channel + LMMSE equalization can be checked too, not just around a
% single frame's symbols.
fig_export = figure('Color', 'w');
plot(real(Xhat_multi_blocks(:)), imag(Xhat_multi_blocks(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);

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

%% Constellation overlay: theoretical (Tx) vs simulated (Rx, post-channel + LMMSE)
% Both series in the same figure, so the channel/equalization-induced
% spread around each ideal point is directly visible.
fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
hold on;
plot(real(blocks_3d(:)), imag(blocks_3d(:)), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 6, 'DisplayName', 'Theoretical (Tx)');
plot(real(Xhat_multi_blocks(:)), imag(Xhat_multi_blocks(:)), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 2, 'DisplayName', 'Simulated (Rx, post-channel)');
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
hold off;

ax = gca;
ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.2 1.2 -1.2 1.2]); axis square;
legend('Location', 'southoutside', 'FontName', 'Arial');

xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

exportgraphics(fig_export, otfs_figpath('reference_model', 'const_otfs_overlay_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);
disp('Comparative constellation saved as "const_otfs_overlay_4096.pdf"');

%% BER/EVM vs. SNR plot (dual Y-axis)
figure('Name', 'OTFS Performance Metrics (4096-QAM)', 'Color', [1 1 1]);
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

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_BER_EVM_Performance_4096.pdf'), 'ContentType', 'vector');
disp('Final vector plot saved successfully as "OTFS_BER_EVM_Performance_4096.pdf"!');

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
