% =========================================================================
% FRACTIONAL DELAY STUDY - PATH DELAYS OFF THE SAMPLING GRID
% =========================================================================
% The channel of the other studies rounds the path delays of the TDL
% profile (0, 75.9, 151.8 and 227.7 ns, i.e. multiples of the 75.9 ns delay
% spread) to whole delay bins of 1/B = 6.51 ns: 0, 12, 23 and 35 bins. The
% exact values are 0, 11.66, 23.31 and 34.97 bins. A delay off the grid
% spreads the energy of its path over the neighbouring delay bins (a sinc),
% and the receiver, which keeps as taps only the bins of the pilot response
% above its threshold, leaves the rest of that energy unmodelled.
%
% This script compares, at 15 and 18 dB, the EVM and the BER of the
% reference receiver of baseline_performance.m (same pilot, estimator and
% LMMSE equalizer) with:
%   Case A: delays rounded to whole bins (as in the rest of the thesis);
%   Case B: exact delays (11.66, 23.31 and 34.97 bins), applied as a
%           band-limited fractional delay; the LoS path stays on the grid,
%           as after timing synchronization to it.
% The common Doppler (78.67 kHz) is applied to every path in both cases.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

%% Settings
snr_list   = [15 18];     % SNR (dB)
num_frames = 300;         % frames per case and SNR (32768 bits each)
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

delays_ns = [0, 75.9, 151.8, 227.7];
exact_bins = delays_ns*1e-9 * B;
cases = struct('name', {'A: delays rounded to whole bins', 'B: exact (fractional) delays'}, ...
               'delays', {round(exact_bins), exact_bins});
pathGains = [1, 0.264, 0.16, 0.097];

Es = mean(abs(pskmod(0:3,4,pi/4).^2));
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);

fprintf('Delays: exact %s bins, rounded %s bins (bin = %.2f ns)\n', mat2str(round(exact_bins, 2)), ...
    mat2str(round(exact_bins)), 1e9/B);

for si = 1:numel(snr_list)
    snr_dB = snr_list(si); n0 = Es / 10^(snr_dB/10);
    for ci = 1:numel(cases)
        chanParams.pathDelays = cases(ci).delays;
        chanParams.pathGains = pathGains;
        chanParams.pathDopplerFreqs = fd_common * ones(1, 4);
        total_err = 0; total_bits = 0; evm_frames = zeros(num_frames, 1); ntaps = zeros(num_frames, 1);
        for f = 1:num_frames
            b = mod(f-1, num_blocks) + 1;
            Xgrid = blocks_3d(:, :, b);
            txData = helperOTFSmod(Xgrid, padLen, padType);
            cleanD = fracDelayChannel(txData, fsamp, chanParams);
            cleanP = fracDelayChannel(txPilot, fsamp, chanParams);
            chPilot = otfs_add_noise(cleanP, snr_dB, cleanD);
            Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
            Hdd = Ydd * conj(Pdd_pilot(1, pilotBin)) / (abs(Pdd_pilot(1, pilotBin))^2 + n0);
            [lp, vp] = otfs_detect_taps(Hdd);
            keep = lp - 1 <= padLen;                  % taps beyond the guard would be leakage wrapped from negative delays
            lp = lp(keep); vp = vp(keep); ntaps(f) = numel(lp);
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
        fprintf('%2d dB | %-32s | taps %.1f | EVM %.2f%% | %s\n', snr_dB, cases(ci).name, mean(ntaps), mean(evm_frames), ber_txt);
    end
end

function y = fracDelayChannel(x, fs, chanParams)
% Each path: Doppler shift, then a band-limited delay (any real number of samples) applied in the
% frequency domain on a zero-padded copy, so that the sinc tails do not wrap onto the frame.
    guard = 2048;
    L = length(x) + ceil(max(chanParams.pathDelays)) + guard;
    k = [0:ceil(L/2)-1, -floor(L/2):-1].';
    y = zeros(L, 1);
    for p = 1:length(chanParams.pathDelays)
        xp = zeros(L, 1);
        xp(1:length(x)) = frequencyOffset(x, fs, chanParams.pathDopplerFreqs(p));
        y = y + chanParams.pathGains(p) * ifft(fft(xp) .* exp(-1i*2*pi*k*chanParams.pathDelays(p)/L));
    end
    y = y(1:length(x) + ceil(max(chanParams.pathDelays)));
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
