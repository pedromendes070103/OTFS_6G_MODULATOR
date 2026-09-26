% =========================================================================
% OTFS UNDER DYNAMIC (ASTRODYNAMIC) DOPPLER - SNR SWEEP (4096-QAM)
% =========================================================================
% Same pilot-based LMMSE pipeline as snr_sweep_study.m, but the channel's
% Doppler is no longer a single static value shared by the whole frame:
% it is the actual continuously time-varying LEO Doppler drift (see
% apply_dynamic_doppler.m), applied directly to the transmitted waveform.
% The simplified 3-path delay/gain multipath is kept (see snr_sweep_study.m
% for why it's used here instead of the 4-path 3GPP profile) but its
% per-path Doppler is zeroed, since the dynamic phase now carries the
% link's entire Doppler.
%
% This stress-tests OTFS's usual quasi-static-channel-per-frame assumption
% against a Doppler that keeps drifting *within* the observation frame,
% instead of being constant like in every other Teo_Studies script.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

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

%% Reference signal (see generate_otfs_reference_signal.m)
[blocks_3d, output_matrix_16bit, num_blocks, fator_escala] = generate_otfs_reference_signal(M, N, padLen);

%% Dynamic Doppler parameters (LEO pass)
H_sat = 700e3;   % Satellite altitude (m), matching the other Teo_Studies scripts
t_offset = 0;    % 0 = frame centered on the zenith crossing (worst-case Doppler rate)

%% Static multipath: delay and gain only, no per-path Doppler (that now comes from the dynamic model)
% Simplified 3-path channel (see snr_sweep_study.m for why, vs. the
% 4-path 3GPP profile the 4-QAM scripts use)
delays_ns = [0, 5, 10];
delays_sec = delays_ns * 1e-9;
delay_res = 1 / B;
l_d = delays_sec / delay_res;
chanParams.pathDelays = round(l_d);
chanParams.pathGains  = [1, 0.5, 0.25];
chanParams.pathDopplers = [0, 0, 0];
chanParams.pathDopplerFreqs = [0, 0, 0];

fprintf('\n=== Static Multipath (delay/gain only - Doppler applied dynamically) ===\n');
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Bin: %2d, Gain: %.3f\n', ...
        i, delays_ns(i), chanParams.pathDelays(i), chanParams.pathGains(i));
end

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;

% Kept as the QPSK reference energy (Es=1), matching the originally
% validated otfs_ofdm_pilot_4096.m - awgn(...,'measured') sets the real
% noise from the ACTUAL signal power regardless of this value, so Es only
% tunes the assumed LMMSE regularization strength (n0 below), not the
% true SNR.
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

% Hard-decision demapper: undo fator_escala, demodulate, then undo the
% column flip applied by generate_otfs_reference_signal.m
custom_demapper = @(Grid) ...
    fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));

%% SNR sweep initialization
num_max_tramas_teste = 1000;
SNR_vec = 0:5:40;

berOTFS_vec = zeros(length(SNR_vec), 1);
evmOTFS_vec = zeros(length(SNR_vec), 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * ((1 - 2^-15)/63)).^2));
% ^ real average power (~0.686) of the peak-scaled 4096-QAM reference; the default (1) would understate the EVM by ~17%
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

        % --- Phase A: channel estimation (theoretical pilot) ---
        % Static multipath (delay/gain) first, then the dynamic Doppler drift
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        multipathOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        dopplerOut_pilot = apply_dynamic_doppler(multipathOut_pilot, fsamp, fc, H_sat, t_offset);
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
        multipathOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);
        dopplerOut_otfs_d = apply_dynamic_doppler(multipathOut_otfs_d, fsamp, fc, H_sat, t_offset);
        chOut_otfs_d = awgn(dopplerOut_otfs_d, SNRdB, 'measured');
        rxWindow = chOut_otfs_d(1:numSamps);

        % LMMSE equalization - tightened tolerance/iteration budget vs. the
        % 4-QAM version (see snr_sweep_study.m), 4096-QAM needs it. Still
        % assumes a static per-frame DD response.
        G = sparse(getG(M, N, chanEst, padLen, padType));
        if SNRdB > 45
            regularizacao = 1e-10 * speye(Meff*N);
        else
            regularizacao = n0 * speye(Meff*N);
        end
        [y_otfs, ~] = pcg((G'*G) + regularizacao, G'*rxWindow, 1e-8, 800);
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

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
            break; % Statistical stop: enough errors accumulated for this SNR point
        end
    end

    berOTFS_vec(idx) = total_erros / total_bits;
    evmOTFS_vec(idx) = total_evm / num_tramas;
    fprintf('SNR %2d dB | BER: %.2e | EVM: %.2f%%\n', SNRdB, berOTFS_vec(idx), evmOTFS_vec(idx));
end

%% BER/EVM vs. SNR plot (dual Y-axis)
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'OTFS Performance Under Dynamic Doppler (4096-QAM)', 'Color', [1 1 1]);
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

lines = findobj(gcf, 'Type', 'Line');
legend(lines(2:-1:1), {'Uncoded BER', 'RMS EVM'}, 'Location', 'SouthWest');

exportgraphics(gcf, otfs_figpath('reference_model', 'OTFS_Dynamic_Doppler_Performance_4096.pdf'), 'ContentType', 'vector');
disp('Plot saved successfully as "OTFS_Dynamic_Doppler_Performance_4096.pdf"!');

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
