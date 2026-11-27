% =========================================================================
% LEO SCENE DOPPLER STUDY (defense backup, 18/11, not in the dissertation)
% =========================================================================
% Same grid, pilot (x16), estimator and LMMSE receiver as
% Teo_Studies/differential_doppler_study.m, but with the common Doppler of
% the satellite PRE-COMPENSATED (as in NR NTN), so that only the residual
% Doppler of each path is left. Scene of slide 3 of the presentation:
% terminal on the ground, line of sight to the satellite, a reflection on a
% building (static), a car approaching (both angles acute, Doppler up) and an
% aircraft moving away from the satellite and from the terminal (both angles
% obtuse, Doppler down). Bistatic Doppler of a moving scatterer:
%   f = (v/lambda) * (cos(phi_sat) + cos(phi_ue)), at most 2v/lambda.
% Delays and gains are those of the TR 38.811 profile used in the thesis
% (aircraft echo placed at the last tap: optimistic in delay and in power,
% pessimistic for the receiver, since it is the strongest Doppler shift).
%
%   A: static scene, common Doppler pre-compensated (reference)
%   B: slide 3 scene: car 100 km/h (+), aircraft 900 km/h (-), angles of the video
%   C: B with the largest shifts, 2v/lambda on both scatterers
%   D: B + residual common Doppler of 0.1 bin (imperfect pre-compensation)
%   E: Doppler spread: every reflected tap is 16 rays from random angles
%      (Jakes), the line of sight one ray at 60 degrees; terminal in a car at 120 km/h
%   F: as E, terminal at 500 km/h (high-speed train)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

snr_dB     = 18;
num_frames = str2double(getenv('LEO_FRAMES')); if isnan(num_frames), num_frames = 200; end
pcg_tol    = 1e-3;
pcg_maxit  = 100;

M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);
c = physconst('LightSpeed'); lambda = c/fc;
T = (M+padLen)/(M*df); dnu = 1/(N*T);

delays_ns = [0, 75.9, 151.8, 227.7];
base.pathDelays = round(delays_ns*1e-9 / (1/B));
base.pathGains  = [1, 0.264, 0.16, 0.097];

f_car = (100/3.6)/lambda; f_air = (900/3.6)/lambda;
scene_B = [0, 0, f_car*(cosd(60)+cosd(30)), f_air*(cosd(145)+cosd(105))];
scene_C = [0, 0, 2*f_car, -2*f_air];
cases = struct( ...
  'name',   {'A: static, pre-compensated', 'B: slide 3 scene', 'C: largest shifts (2v/lambda)', ...
             'D: B + residual 0.1 bin', 'E: Doppler spread, 120 km/h', 'F: Doppler spread, 500 km/h'}, ...
  'diff_Hz',{[0 0 0 0], scene_B, scene_C, scene_B + 0.1*dnu, [0 0 0 0], [0 0 0 0]}, ...
  'v_spread',{0, 0, 0, 0, 120/3.6, 500/3.6});
nRays = 16;

Es = mean(abs(pskmod(0:3,4,pi/4).^2));
n0 = Es / 10^(snr_dB/10);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);

fprintf('Doppler bin %.3f kHz | car 100 km/h v/lambda %.0f Hz | aircraft 900 km/h v/lambda %.0f Hz\n', dnu/1e3, f_car, f_air);
for ci = 1:numel(cases)
    total_err = 0; total_bits = 0; evm_frames = zeros(num_frames, 1);
    for f = 1:num_frames
        % channel of this frame (pilot frame and data frame see the same channel)
        ch = base;
        if cases(ci).v_spread > 0
            fmax = cases(ci).v_spread/lambda;
            ch.rayDoppler = fmax * cos(2*pi*rand(numel(ch.pathDelays), nRays));
            ch.rayPhase   = 2*pi*rand(numel(ch.pathDelays), nRays);
            % line of sight (tap 1): one ray, terminal at 60 degrees from it (as in NTN-TDL-C)
            ch.rayDoppler(1, :) = fmax * cosd(60);
            ch.rayPhase(1, :)   = 0;
        else
            ch.rayDoppler = cases(ci).diff_Hz(:);
            ch.rayPhase   = zeros(numel(ch.pathDelays), 1);
        end
        b = mod(f-1, num_blocks) + 1;
        Xgrid = blocks_3d(:, :, b);
        txData = helperOTFSmod(Xgrid, padLen, padType);
        cleanP = rayChannel(txPilot, fsamp, ch, 0);
        cleanD = rayChannel(txData, fsamp, ch, 0);   % as in the thesis: each frame starts at the same channel phase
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
    if cases(ci).v_spread > 0
        dtxt = sprintf('spread +-%.2f kHz (%.3f bin)', cases(ci).v_spread/lambda/1e3, cases(ci).v_spread/lambda/dnu);
    else
        dtxt = sprintf('per path [kHz] %s = %s bin', mat2str(round(cases(ci).diff_Hz/1e3, 2)), ...
                       mat2str(round(cases(ci).diff_Hz/dnu, 3)));
    end
    fprintf('%-32s %s | EVM %.2f%% | %s\n', cases(ci).name, dtxt, mean(evm_frames), ber_txt);
end

function y = rayChannel(x, fs, ch, n0)
    % each path is a sum of rays, each with its own Doppler (Hz) and phase; amplitude normalised per path
    numPaths = length(ch.pathDelays);
    maxPathDelay = max(ch.pathDelays);
    L = length(x);
    t = ((0:L-1).' + n0) / fs;
    y = zeros(L + maxPathDelay, 1);
    nR = size(ch.rayDoppler, 2);
    for k = 1:numPaths
        w = zeros(L, 1);
        for r = 1:nR
            w = w + exp(1i*(2*pi*ch.rayDoppler(k, r)*t + ch.rayPhase(k, r)));
        end
        if all(ch.rayDoppler(k, :) == ch.rayDoppler(k, 1)) && all(ch.rayPhase(k, :) == ch.rayPhase(k, 1))
            w = w / nR;          % identical rays: one specular ray of unit amplitude
        else
            w = w / sqrt(nR);    % random rays: unit mean power (Rayleigh)
        end
        y(1 + ch.pathDelays(k) : ch.pathDelays(k) + L) = y(1 + ch.pathDelays(k) : ch.pathDelays(k) + L) + ...
            ch.pathGains(k) * (x .* w);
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
