% =========================================================================
% SIMULADOR OTFS vs OFDM - ALTA PERFORMANCE (PCG & SPARSE) - 4096-QAM
% =========================================================================
% Same OTFS-vs-OFDM comparison as the 4-QAM version, with fresh random
% data every frame (not the deterministic LFSR sequence the other scripts
% use). Adapted for 4096-QAM: random 12-bit symbols instead of QPSK bits,
% the simplified 3-path channel (see snr_sweep_study.m for why), a much
% higher operating SNR (4096-QAM's minimum distance is ~64x smaller than
% QPSK's), and the tightened PCG settings the other 4096-QAM scripts use.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
%% General Parameters
M = 512;                % Subcarriers
N = 32;                 % Subsymbols/frame
B = 153.6e6;            % Bandwidth (153.6 MHz)
df = B/M;               % Frequency bin spacing
fc = 3.5e9;             % Carrier frequency
padLen = 16;            % ZP length
padType = 'ZP';
SNR_vec = [35];

% Pilot matrix definition
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = exp(1i*pi/4);

%% Ideal 4096-QAM constellation, peak-normalized to fit Q1.15 (see generate_otfs_reference_signal.m)
constelacao_ideal = qammod(0:4095, 4096, 'UnitAveragePower', false);
max_val = max(abs(real(constelacao_ideal)));
fator_escala = qam4096_scale();   % same normalization as the mapper (see qam4096_scale.m)

%% Calculate Doppler index from velocity
% Orbital parameters, matching the other Teo_Studies scripts (LEO at 700 km)
G_grav = 6.6743e-11;
M_e = 5.9722e24;
RE = 6371e3;
H = 700e3; % sat altitude
v_kmh_target = sqrt((G_grav * M_e) / (RE + H))*3.6;

c = physconst('LightSpeed');          % Speed of light (m/s)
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

%% Channel Properties - simplified 3-path (see snr_sweep_study.m for why,
% vs. the 4-path profile the 4-QAM version of this script uses)
delays_ns = [0, 5, 10];
delay_res = 1 / B;
chanParams.pathDelays   = round(delays_ns * 1e-9 / delay_res);
chanParams.pathGains    = [1, 0.5, 0.25];
chanParams.pathDopplers = [k_d, k_d, k_d];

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

% Init variables
berOFDM_vec = zeros(length(SNR_vec), 1);
berOTFS_vec = zeros(length(SNR_vec), 1);

%% Main cycle
max_frames = 5000;    % Time safe limit
target_errors = 2000; % Statistical stop
fprintf('Starting simulation (M=%d, N=%d) for %d values of SNR...\n\n', M, N, length(SNR_vec));

for idx = 1:length(SNR_vec)
    t_iter = tic;

    SNRdB = SNR_vec(idx);
    fprintf('Processing SNR = %2d dB... ', SNRdB);

    total_errors_ofdm = 0;
    total_errors_otfs = 0;
    total_bits_sent = 0;
    num_frames = 0;

    n0 = Es/(10^(SNRdB/10));

    while (total_errors_otfs < target_errors) && (num_frames < max_frames)
        num_frames = num_frames + 1;

        Xdata_int = randi([0, 4095], M, N);
        Xgrid = qammod(Xdata_int, 4096, 'UnitAveragePower', false) * fator_escala;
        Xdata_bits = int2bit(Xdata_int(:), 12);

        % OTFS Channel Estimation
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        dopplerOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        chOut_pilot = awgn(dopplerOut_pilot, SNRdB, 'measured');

        rxIn_pilot = chOut_pilot(1:numSamps);
        Ydd_pilot = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);

        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        adaptive_threshold = max(0.001 * max(abs(Hdd(:))), 3 * sqrt(n0));
        [lp,vp] = find(abs(Hdd) >= adaptive_threshold);
        chanEst.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        % OFDM Demod
        txOut_ofdm_p = ofdmmod(exp(1i*pi/4)*ones(M,N), M, padLen);
        dopplerOut_ofdm_p = dopplerChannel(txOut_ofdm_p, fsamp, chanParams);
        chOut_ofdm_p = awgn(dopplerOut_ofdm_p, SNRdB, 'measured');
        Yofdm_p = ofdmdemod(chOut_ofdm_p(1:(M+padLen)*N), M, padLen);
        Hofdm = Yofdm_p * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);

        txOut_ofdm_d = ofdmmod(Xgrid, M, padLen);
        dopplerOut_ofdm_d = dopplerChannel(txOut_ofdm_d, fsamp, chanParams);
        chOut_ofdm_d = awgn(dopplerOut_ofdm_d, SNRdB, 'measured');
        rxWindow_ofdm = chOut_ofdm_d(1:(M+padLen)*N);

        Yofdm_d = ofdmdemod(rxWindow_ofdm, M, padLen);
        Xhat_ofdm = conj(Hofdm) .* Yofdm_d ./ (abs(Hofdm).^2+n0);
        rx_int_ofdm = qamdemod(Xhat_ofdm / fator_escala, 4096, 'UnitAveragePower', false);
        XhatDataOFDM = int2bit(rx_int_ofdm(:), 12);

        [numErrOFDM, ~] = biterr(Xdata_bits, XhatDataOFDM);
        total_errors_ofdm = total_errors_ofdm + numErrOFDM;

        % OTFS Demod - tightened PCG tolerance/iteration budget (see
        % snr_sweep_study.m), 4096-QAM needs it
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        dopplerOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);
        chOut_otfs_d = awgn(dopplerOut_otfs_d, SNRdB, 'measured');
        rxWindow_otfs = chOut_otfs_d(1:numSamps);

        G = getG(M, N, chanEst, padLen, padType);

        % Use speye to save RAM
        if SNRdB > 45
            regularizacao = 1e-10 * speye(Meff*N);
        else
            regularizacao = n0 * speye(Meff*N);
        end
        A = (G'*G) + regularizacao;
        b = G' * rxWindow_otfs;

        % Use preconditioned Conjugate Gradient instead of inverse (\)
        [y_otfs, ~] = pcg(A, b, 1e-8, 800);

        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
        rx_int_otfs = qamdemod(Xhat_otfs / fator_escala, 4096, 'UnitAveragePower', false);
        XhatDataOTFS = int2bit(rx_int_otfs(:), 12);

        [numErrOTFS, ~] = biterr(Xdata_bits, XhatDataOTFS);
        total_errors_otfs = total_errors_otfs + numErrOTFS;
        total_bits_sent = total_bits_sent + numel(Xdata_bits);

    end

    constDiagOTFS = comm.ConstellationDiagram( ...
        'ReferenceConstellation', qammod(0:4095, 4096, 'UnitAveragePower', false) * fator_escala, ...
        'XLimits',[-1.2 1.2], ...
        'YLimits',[-1.2 1.2], ...
        'Title','OTFS with Time-Domain LMMSE Equalization (4096-QAM)');
    constDiagOTFS(Xhat_otfs(:));

    berOFDM_vec(idx) = total_errors_ofdm / total_bits_sent;
    berOTFS_vec(idx) = total_errors_otfs / total_bits_sent;

    iter_time = toc(t_iter);
    fprintf('Done! [%d frames] (BER OFDM: %.2e | OTFS: %.2e) [%.1f secs]\n', ...
        num_frames, berOFDM_vec(idx), berOTFS_vec(idx), iter_time);

end

% Results
Results = table(SNR_vec', berOFDM_vec, berOTFS_vec, 'VariableNames', {'SNR_dB', 'BER_OFDM', 'BER_OTFS'});
disp('=== FINAL PERFORMANCE SUMMARY ===');
disp(Results);

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'OFDM vs OTFS Comparison (4096-QAM)', 'Position', [100, 100, 700, 500]);
semilogy(SNR_vec, berOFDM_vec, '-o', 'LineWidth', 2, 'MarkerSize', 8, 'DisplayName', 'OFDM');
hold on; grid on;
semilogy(SNR_vec, berOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 8, 'DisplayName', 'OTFS (LMMSE)');
xlabel('SNR [dB]', 'FontWeight', 'normal');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal');
legend('Location', 'southwest');
set(gca, 'YScale', 'log'); ylim([1e-5 1]); hold off;

% EVM Measurement with normalized symbols
evmMeas = comm.EVM('Normalization', 'Average constellation power');
rmsEVM_percent = evmMeas(Xgrid(:), Xhat_otfs(:));
disp(['OTFS RMS EVM Corrected: ', num2str(rmsEVM_percent), ' %']);

%% Aux Functions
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
for l = unique(chanParams.pathDelays).'
    vec = g(l+1, :);
    G = G + spdiags(vec(:), -l, MN, MN);
end
end
