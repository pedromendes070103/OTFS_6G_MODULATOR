% =========================================================================
% OTFS vs OFDM IN SCENARIOS WITH A DIFFERENT DOPPLER SHIFT PER PATH
% =========================================================================
% Same grid for both (M = 512, N = 32, guard 40 per symbol/column, 153.6 MHz,
% so the OFDM subcarrier spacing is 300 kHz). OTFS: pilot frame x16, DD
% estimator and LMMSE of the thesis. OFDM: as in the MathWorks example and in
% Teo_Studies/BER_SNR_OTFS_OFDM.m, a full pilot frame of unit symbols and a
% one-tap equaliser per resource element; also with the usual denoising of the
% estimate (first 41 taps kept in the delay domain). Pilot and data frames see the same
% channel (each frame starts at the same channel phase), as in the thesis:
% this favours the OFDM estimate, which then knows the channel of every
% resource element. 18 dB, 4-QAM, BER first, EVM second.
%
% Scenarios (Doppler per path in Hz, paths: line of sight / 3 reflections,
% delays and gains of the TR 38.811 profile of the thesis):
%  S0a city, terminal still, satellite Doppler NOT compensated (78.68 kHz)
%  S0b city, terminal still, satellite Doppler pre-compensated
%  S1  high-speed train at 500 km/h, 3.5 GHz, static reflectors
%  S2  terminal still, car 100 km/h and aircraft 900 km/h as reflectors
%  S3  aircraft terminal at 900 km/h in Ka band (28 GHz), its own LoS Doppler
%      tracked: reflections at 120, 180 and 90 degrees from the motion
%  S3i the integer-bin case of the thesis (0, +1, -2, +3 bins)
%  S4  Doppler spread (16 rays per reflected path), 500 km/h, 3.5 GHz
%  S5  Doppler spread, 900 km/h, Ka band (28 GHz)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(2);

snr_dB = 18;
num_frames = str2double(getenv('LEO_FRAMES')); if isnan(num_frames), num_frames = 100; end
M = 512; N = 32; B = 153.6e6; df = B/M; padLen = 40; padType = 'ZP';
fsamp = M*df; numSamps = (M+padLen)*N;
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N); Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);
c = physconst('LightSpeed');
T = (M+padLen)/(M*df); dnu = 1/(N*T);
base.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B);
base.pathGains  = [1, 0.264, 0.16, 0.097];

vl = @(kmh, fc) (kmh/3.6)/(c/fc);
fd_sat = 78.67e3;
S = {};
S(end+1,:) = {'S0a city, satellite Doppler not compensated', fd_sat*[1 1 1 1], 0, 0};
S(end+1,:) = {'S0b city, pre-compensated', [0 0 0 0], 0, 0};
S(end+1,:) = {'S1  train 500 km/h, 3.5 GHz', vl(500,3.5e9)*cosd([60 0 90 180]), 0, 0};
S(end+1,:) = {'S2  car + aircraft reflectors', [0 0 vl(100,3.5e9)*(cosd(60)+cosd(30)) vl(900,3.5e9)*(cosd(145)+cosd(105))], 0, 0};
S(end+1,:) = {'S3  aircraft terminal 900 km/h, 28 GHz', vl(900,28e9)*(cosd([60 120 180 90]) - cosd(60)), 0, 0};
S(end+1,:) = {'S3i integer bins 0/+1/-2/+3 (thesis)', dnu*[0 1 -2 3], 0, 0};
S(end+1,:) = {'S4  Doppler spread 500 km/h, 3.5 GHz', [0 0 0 0], vl(500,3.5e9), 0};
S(end+1,:) = {'S5  Doppler spread 900 km/h, 28 GHz', [0 0 0 0], vl(900,28e9), 0};
nRays = 16;

Es = 1; n0 = Es / 10^(snr_dB/10);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
demap = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);
txOfdmP = ofdmmod(exp(1i*pi/4)*ones(M,N), M, padLen);

fprintf('Doppler bin %.3f kHz, OFDM subcarrier spacing %.0f kHz, %d frames per case at %d dB\n', dnu/1e3, df/1e3, num_frames, snr_dB);
for si = 1:size(S,1)
    [name, dHz, vspread] = S{si,1:3};
    e = struct('otfs', 0, 'ofdm', 0, 'ofdmd', 0); ev = struct('otfs', zeros(num_frames,1), 'ofdm', zeros(num_frames,1), 'ofdmd', zeros(num_frames,1)); nb = 0;
    for f = 1:num_frames
        ch = base;
        if vspread > 0
            ch.rayDoppler = vspread * cos(2*pi*rand(4, nRays));
            ch.rayPhase = 2*pi*rand(4, nRays);
            ch.rayDoppler(1,:) = vspread * cosd(60); ch.rayPhase(1,:) = 0;
        else
            ch.rayDoppler = dHz(:); ch.rayPhase = zeros(4,1);
        end
        b = mod(f-1, num_blocks) + 1; X = blocks_3d(:,:,b);
        r0 = (b-1)*(M*N/8) + 1; txBits = output_matrix_16bit(r0:r0+(M*N/8)-1, :);
        % ---- OTFS
        cD = rayChannel(helperOTFSmod(X, padLen, padType), fsamp, ch);
        cP = rayChannel(txPilot, fsamp, ch);
        yP = otfs_add_noise(cP, snr_dB, cD); Ydd = helperOTFSdemod(yP(1:numSamps), M, padLen, 0, padType);
        Ydd = Ydd(1:M,1:N);
        Hdd = Ydd * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); est.pathDelays = lp-1; est.pathDopplers = vp-pilotBin;
        yD = otfs_add_noise(cD, snr_dB, cD);
        G = sparse(getG(M, N, est, padLen));
        y = pcg((G'*G) + n0*speye(numSamps), G'*yD(1:numSamps), 1e-3, 100);
        Xh = helperOTFSdemod(y, M, padLen, 0, padType);
        ev.otfs(f) = evmMeas(X(:), Xh(:)); e.otfs = e.otfs + biterr(txBits, bits16(demap(Xh), M, N));
        % ---- OFDM (same grid, same channel)
        oD = rayChannel(ofdmmod(X, M, padLen), fsamp, ch);
        oP = rayChannel(txOfdmP, fsamp, ch);
        Yp = ofdmdemod(otfs_add_noise(oP(1:numSamps), snr_dB, oD(1:numSamps)), M, padLen);
        H = Yp * exp(-1i*pi/4) / (1 + n0);
        Yd = ofdmdemod(otfs_add_noise(oD(1:numSamps), snr_dB, oD(1:numSamps)), M, padLen);
        Xo = conj(H) .* Yd ./ (abs(H).^2 + n0);
        ev.ofdm(f) = evmMeas(X(:), Xo(:)); e.ofdm = e.ofdm + biterr(txBits, bits16(demap(Xo), M, N));
        % OFDM with the usual denoising of the estimate: keep the first padLen+1 taps in the delay domain
        h = ifft(ifftshift(H, 1), [], 1); h(padLen+2:end, :) = 0; Hd = fftshift(fft(h, [], 1), 1);
        Xd = conj(Hd) .* Yd ./ (abs(Hd).^2 + n0);
        ev.ofdmd(f) = evmMeas(X(:), Xd(:)); e.ofdmd = e.ofdmd + biterr(txBits, bits16(demap(Xd), M, N));
        nb = nb + numel(txBits);
    end
    if vspread > 0
        dtxt = sprintf('spread +-%.1f kHz (%.2f bin, %.1f %% of SCS)', vspread/1e3, vspread/dnu, 100*vspread/df);
    else
        dtxt = sprintf('[%s] kHz = [%s] bin', strjoin(compose('%.2f', dHz/1e3), ' '), strjoin(compose('%.2f', dHz/dnu), ' '));
    end
    fprintf('%-46s %s\n    OTFS: BER %s, EVM %.2f %% | OFDM (MathWorks): BER %s, EVM %.2f %% | OFDM (denoised): BER %s, EVM %.2f %%\n', ...
        name, dtxt, bertxt(e.otfs, nb), mean(ev.otfs), bertxt(e.ofdm, nb), mean(ev.ofdm), bertxt(e.ofdmd, nb), mean(ev.ofdmd));
end

function s = bertxt(e, n)
    if e == 0, s = sprintf('0 errors (< %.1e)', 3/n); else, s = sprintf('%.1e', e/n); end
end

function rb = bits16(rxInt, M, N)
    rb = zeros(M*N/8, 16);
    for col = 1:8
        rb(:, 2*col-1) = floor(rxInt(:, col) / 2);
        rb(:, 2*col)   = mod(rxInt(:, col), 2);
    end
end

function y = rayChannel(x, fs, ch)
    L = length(x); t = (0:L-1).' / fs;
    y = zeros(L + max(ch.pathDelays), 1); nR = size(ch.rayDoppler, 2);
    for k = 1:numel(ch.pathDelays)
        w = zeros(L,1);
        for r = 1:nR, w = w + exp(1i*(2*pi*ch.rayDoppler(k,r)*t + ch.rayPhase(k,r))); end
        if all(ch.rayDoppler(k,:) == ch.rayDoppler(k,1)) && all(ch.rayPhase(k,:) == ch.rayPhase(k,1)), w = w/nR; else, w = w/sqrt(nR); end
        idx = 1 + ch.pathDelays(k) : ch.pathDelays(k) + L;
        y(idx) = y(idx) + ch.pathGains(k) * (x(:) .* w);
    end
end

function G = getG(M, N, chanParams, padLen)
    Meff = M + padLen; lmax = max(padLen, max(chanParams.pathDelays)); MN = Meff*N;
    g = zeros(lmax+1, MN);
    for p = 1:numel(chanParams.pathDelays)
        lp = round(chanParams.pathDelays(p));
        g(lp+1,:) = g(lp+1,:) + chanParams.pathGains(p) * exp(1i*2*pi/MN * chanParams.pathDopplers(p) * ((0:MN-1) - lp));
    end
    G = sparse(MN, MN);
    for l = unique(chanParams.pathDelays(:)).', G = G + spdiags(g(l+1,:).', -l, MN, MN); end
end
