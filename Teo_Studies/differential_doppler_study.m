% =========================================================================
% DIFFERENTIAL DOPPLER STUDY - PATHS WITH DIFFERENT DOPPLER SHIFTS
% =========================================================================
% The channel of the other studies gives the same Doppler shift to the four
% paths (the common component due to the motion of the satellite). This
% script adds a differential component per path, due to the motion of the
% terminal and of the scatterers, and compares the EVM and the BER with the
% common-Doppler case, at the operating SNR, with the same pilot-based
% estimator and LMMSE receiver as baseline_performance.m.
%
%   Case A: common Doppler only (78.67 kHz on every path), as in the thesis.
%   Case B: A + terminal at 500 km/h, paths arriving at 60, 0, 90 and 180
%           degrees from its velocity (+0.81, +1.62, 0, -1.62 kHz).
%   Case C: A + an aircraft at 900 km/h as the scatterer of path 2, with the
%           largest bistatic Doppler 2v/lambda (+5.84 kHz on path 2).
%
% At 3.5 GHz these differential shifts are below one Doppler bin (8.7 kHz),
% so they act as fractional Doppler on the paths, not as separate bins.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

%% Settings
snr_dB     = 18;          % operating SNR (dB)
num_frames = 300;         % frames per case (32768 bits each)
pcg_tol    = 1e-3;
pcg_maxit  = 100;

%% Parameters (same as baseline_performance.m)
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);

% Common Doppler: satellite at 700 km, edge of the visible arc (5 degrees)
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H = 700e3; c = physconst('LightSpeed');
v_sat = sqrt((G_grav * M_e) / (RE + H)); alpha_deg = 5;
T_orbit = (2*pi*(RE+H)) / v_sat;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_common = (v_radial_max * fc) / c;
T = (M+padLen)/(M*df); dnu = 1/(N*T);

% Differential components (Hz)
lambda = c/fc;
fd_ue  = (500/3.6) / lambda;                    % terminal at 500 km/h
fd_air = 2*(900/3.6) / lambda;                  % aircraft at 900 km/h, largest bistatic Doppler
cases = struct('name', {'A: common Doppler only', 'B: + terminal at 500 km/h', 'C: + aircraft at 900 km/h (path 2)'}, ...
               'diff_Hz', {[0 0 0 0], fd_ue*cosd([60 0 90 180]), [0 fd_air 0 0]});

delays_ns = [0, 75.9, 151.8, 227.7];
base.pathDelays = round(delays_ns*1e-9 / (1/B));
base.pathGains  = [1, 0.264, 0.16, 0.097];

Es = mean(abs(pskmod(0:3,4,pi/4).^2));
n0 = Es / 10^(snr_dB/10);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);

fprintf('Common Doppler %.2f kHz (%.3f bins); Doppler bin %.3f kHz\n', fd_common/1e3, fd_common/dnu, dnu/1e3);
fprintf('Terminal at 500 km/h: %.2f kHz (%.2f bin); aircraft at 900 km/h: up to %.2f kHz (%.2f bin)\n', ...
    fd_ue/1e3, fd_ue/dnu, fd_air/1e3, fd_air/dnu);

for ci = 1:numel(cases)
    chanParams = base;
    chanParams.pathDopplerFreqs = fd_common + cases(ci).diff_Hz;
    chanParams.pathDopplers = chanParams.pathDopplerFreqs / dnu;
    total_err = 0; total_bits = 0; evm_frames = zeros(num_frames, 1);
    for f = 1:num_frames
        b = mod(f-1, num_blocks) + 1;
        Xgrid = blocks_3d(:, :, b);
        txData = helperOTFSmod(Xgrid, padLen, padType);
        cleanD = dopplerChannel(txData, fsamp, chanParams);
        cleanP = dopplerChannel(txPilot, fsamp, chanParams);
        chPilot = otfs_add_noise(cleanP, snr_dB, cleanD);
        Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
        Hdd = Ydd * conj(Pdd_pilot(1, pilotBin)) / (abs(Pdd_pilot(1, pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        est.pathDelays = lp - 1;
        est.pathDopplers = vp - pilotBin;
        chData = otfs_add_noise(cleanD, snr_dB, cleanD);
        G = sparse(getG(M, N, est, padLen, padType));
        [y, ~] = pcg((G'*G) + n0*speye(numSamps), G' * chData(1:numSamps), pcg_tol, pcg_maxit);
        Xhat = helperOTFSdemod(y, M, padLen, 0, padType);
        evm_frames(f) = evmMeas(Xgrid(:), Xhat(:));
        rxInt = custom_demapper(Xhat);
        rxBits = zeros(M*N/8, 16);
        for col = 1:8
            rxBits(:, 2*col-1) = floor(rxInt(:, col) / 2);
            rxBits(:, 2*col)   = mod(rxInt(:, col), 2);
        end
        r0 = (b-1) * (M*N/8) + 1;
        txBits = output_matrix_16bit(r0 : r0 + (M*N/8) - 1, :);
        total_err = total_err + biterr(txBits, rxBits);
        total_bits = total_bits + numel(txBits);
    end
    if total_err == 0
        ber_txt = sprintf('no errors in %d bits (BER < %.1e)', total_bits, 3/total_bits);
    else
        ber_txt = sprintf('BER %.2e (%d errors in %d bits)', total_err/total_bits, total_err, total_bits);
    end
    fprintf('%-38s Doppler per path [kHz]: %s | EVM %.2f%% | %s\n', cases(ci).name, ...
        mat2str(round(chanParams.pathDopplerFreqs/1e3, 2)), mean(evm_frames), ber_txt);
end

function y = dopplerChannel(x, fs, chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize + maxPathDelay, 1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize + maxPathDelay, 1);
        pathShift = frequencyOffset(x, fs, chanParams.pathDopplerFreqs(k));
        pathOut(1 + chanParams.pathDelays(k) : chanParams.pathDelays(k) + txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M, N, chanParams, padLen, padType)
    if strcmp(padType, 'ZP') || strcmp(padType, 'CP')
        Meff = M + padLen;
        lmax = max(padLen, max(chanParams.pathDelays));
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff * N;
    P = length(chanParams.pathDelays);
    g = zeros(lmax + 1, MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p);
        g(lp+1, :) = g(lp+1, :) + gp * exp(1i*2*pi/MN * vp * ((0:MN-1) - lp));
    end
    G = sparse(MN, MN);
    for l = unique(chanParams.pathDelays(:)).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
