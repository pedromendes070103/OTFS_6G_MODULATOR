% =========================================================================
% SIMULADOR OTFS vs OFDM - ALTA PERFORMANCE (PCG & SPARSE)
% =========================================================================
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
%% General Parameters
M = 512;                % Subcarriers
N = 32;                 % Subsymbols/frame
B = 153.6e6;            % Bandwidth (153.6 MHz)
df = B/M;               % Frequency bin spacing
fc = 3.5e9;             % Carrier frequency
padLen = 40;            % ZP length
padType = 'ZP';
SNR_vec = 2:2:20;

% Pilot matrix definition
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % OTFS pilot x16 (see otfs_pilot_gain)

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

%% Calculate delay index from expected max delay spread
delay_res = 1 / B;
tau_target_ns = 228;
tau_target_sec = tau_target_ns * 1e-9;
l_d = tau_target_sec / delay_res;  % Mathematically equals: tau_target_sec * B
l_d_integer = round(l_d);          % See this value and insert below

%% Channel Properties
chanParams.pathDelays   = [0,   round(l_d_integer/3), round(l_d_integer*(2/3)),   l_d_integer];
chanParams.pathGains    = [1,  0.3, 0.15, 0.05];
chanParams.pathDopplers = [k_d,   k_d,  k_d  , k_d];

fsamp = M*df;
Meff = M + padLen;
numSamps = Meff * N;
T = ((M+padLen)/(M*df));
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T);
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

% Init variables
berOFDM_vec = zeros(length(SNR_vec), 1);
berOTFS_vec = zeros(length(SNR_vec), 1);

%% Main cycle
max_frames = 5000;    % Time safe limit
target_errors = 100; % Statistical stop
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

        Xgrid = zeros(M,N);
        Xdata = randi([0,1],2*M,N);
        Xgrid(1:M,:) = pskmod(Xdata, 4, pi/4, InputType="bit");

        % OTFS data frame through the channel (its power sets the noise level of the OTFS pilot frame too)
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        dopplerOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);

        % OTFS Channel Estimation (same noise power as the data frame, see otfs_add_noise)
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        dopplerOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        chOut_pilot = otfs_add_noise(dopplerOut_pilot, SNRdB, dopplerOut_otfs_d);

        rxIn_pilot = chOut_pilot(1:numSamps);
        Ydd_pilot = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);

        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        chanEst.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        chanEst.pathDelays = lp - 1;
        chanEst.pathDopplers = vp - pilotBin;

        % OFDM Demod
        txOut_ofdm_p = ofdmmod(exp(1i*pi/4)*ones(M,N), M, padLen);
        dopplerOut_ofdm_p = dopplerChannel(txOut_ofdm_p, fsamp, chanParams);
        chOut_ofdm_p = awgn(dopplerOut_ofdm_p, SNRdB, 'measured');
        Yofdm_p = ofdmdemod(chOut_ofdm_p(1:(M+padLen)*N), M, padLen);
        Hofdm = Yofdm_p * exp(-1i*pi/4) / (1 + n0);   % OFDM pilot: full grid of unit symbols (its frame has the power of a data frame)

        txOut_ofdm_d = ofdmmod(Xgrid, M, padLen);
        dopplerOut_ofdm_d = dopplerChannel(txOut_ofdm_d, fsamp, chanParams);
        chOut_ofdm_d = awgn(dopplerOut_ofdm_d, SNRdB, 'measured');
        rxWindow_ofdm = chOut_ofdm_d(1:(M+padLen)*N);

        Yofdm_d = ofdmdemod(rxWindow_ofdm, M, padLen);
        Xhat_ofdm = conj(Hofdm) .* Yofdm_d ./ (abs(Hofdm).^2+n0);
        XhatDataOFDM = pskdemod(Xhat_ofdm, 4, pi/4, OutputType="bit", OutputDataType="logical");

        [numErrOFDM, ~] = biterr(Xdata, XhatDataOFDM);
        total_errors_ofdm = total_errors_ofdm + numErrOFDM;

        % OTFS Demod
        chOut_otfs_d = otfs_add_noise(dopplerOut_otfs_d, SNRdB, dopplerOut_otfs_d);
        rxWindow_otfs = chOut_otfs_d(1:numSamps);

        G = getG(M, N, chanEst, padLen, padType);

        % Use speye to save RAM
        A = (G'*G) + n0 * speye(Meff*N);
        b = G' * rxWindow_otfs;

        % Use preconditioned Conjugate Gradient instead of inverse (\)
        [y_otfs, ~] = pcg(A, b, 1e-9, 1000);

        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
        XhatDataOTFS = pskdemod(Xhat_otfs, 4, pi/4, OutputType="bit", OutputDataType="logical");

        [numErrOTFS, ~] = biterr(Xdata, XhatDataOTFS);
        total_errors_otfs = total_errors_otfs + numErrOTFS;
        total_bits_sent = total_bits_sent + numel(Xdata);

    end

    constDiagOTFS = comm.ConstellationDiagram( ...
        'ReferenceConstellation',pskmod(0:3,4,pi/4), ...
        'XLimits',[-2 2], ...
        'YLimits',[-2 2], ...
        'Title','OTFS with Time-Domain LMMSE Equalization');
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
figure('Name', 'OFDM vs OTFS Comparison', 'Position', [100, 100, 700, 500]);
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
