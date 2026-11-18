% =========================================================================
% OTFS vs OFDM: BER and EVM against SNR for selected scenarios
% =========================================================================
% Same channel, grid, OTFS receiver and OFDM receiver (denoised one-tap) as
% leo_otfs_vs_ofdm_scenarios.m. Scenarios: S0b (city, pre-compensated),
% S1 (train 500 km/h), S3 (aircraft terminal, 28 GHz) and S4 (train with
% Doppler spread). Output: leo_otfs_vs_ofdm_snr.mat/.log and the figure
% <repo>/figures/qam4/uxa_v3c/otfs_vs_ofdm_scenarios.pdf.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
here = otfs_here;
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(3);
diary(fullfile(here, 'leo_otfs_vs_ofdm_snr.log')); diary on

SNRs = [10 12 14 16 18 20 24];
num_frames = str2double(getenv('LEO_FRAMES')); if isnan(num_frames), num_frames = 40; end
M = 512; N = 32; B = 153.6e6; df = B/M; padLen = 40; padType = 'ZP';
fsamp = M*df; numSamps = (M+padLen)*N; pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N); Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);
[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);
c = physconst('LightSpeed'); T = (M+padLen)/(M*df); dnu = 1/(N*T);
base.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B); base.pathGains = [1, 0.264, 0.16, 0.097];
vl = @(kmh, fc) (kmh/3.6)/(c/fc);
S = {'S0b', 'city, pre-compensated', [0 0 0 0], 0;
     'S1',  'train, 500 km/h', vl(500,3.5e9)*cosd([60 0 90 180]), 0;
     'S3',  'aircraft terminal, 28 GHz', vl(900,28e9)*(cosd([60 120 180 90]) - cosd(60)), 0;
     'S4',  'train, Doppler spread', [0 0 0 0], vl(500,3.5e9)};
nRays = 16;
evmMeas = comm.EVM('Normalization', 'Average constellation power');
demap = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
txPilot = helperOTFSmod(Pdd_pilot, padLen, padType);
txOfdmP = ofdmmod(exp(1i*pi/4)*ones(M,N), M, padLen);
R = struct();
for si = 1:size(S,1)
    [id, name, dHz, vspread] = S{si,:};
    for k = 1:numel(SNRs)
        snr_dB = SNRs(k); n0 = 1/10^(snr_dB/10);
        eO = 0; eF = 0; vO = 0; vF = 0; nb = 0;
        for f = 1:num_frames
            ch = base;
            if vspread > 0
                ch.rayDoppler = vspread * cos(2*pi*rand(4, nRays)); ch.rayPhase = 2*pi*rand(4, nRays);
                ch.rayDoppler(1,:) = vspread * cosd(60); ch.rayPhase(1,:) = 0;
            else
                ch.rayDoppler = dHz(:); ch.rayPhase = zeros(4,1);
            end
            b = mod(f-1, num_blocks) + 1; X = blocks_3d(:,:,b);
            r0 = (b-1)*(M*N/8) + 1; txBits = output_matrix_16bit(r0:r0+(M*N/8)-1, :);
            cD = rayChannel(helperOTFSmod(X, padLen, padType), fsamp, ch); cP = rayChannel(txPilot, fsamp, ch);
            yP = otfs_add_noise(cP, snr_dB, cD); Ydd = helperOTFSdemod(yP(1:numSamps), M, padLen, 0, padType);
            Hdd = Ydd * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
            [lp, vp] = otfs_detect_taps(Hdd);
            est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); est.pathDelays = lp-1; est.pathDopplers = vp-pilotBin;
            yD = otfs_add_noise(cD, snr_dB, cD); G = sparse(getG(M, N, est, padLen));
            y = pcg((G'*G) + n0*speye(numSamps), G'*yD(1:numSamps), 1e-3, 100);
            Xh = helperOTFSdemod(y, M, padLen, 0, padType);
            vO = vO + evmMeas(X(:), Xh(:)); eO = eO + biterr(txBits, bits16(demap(Xh), M, N));
            oD = rayChannel(ofdmmod(X, M, padLen), fsamp, ch); oP = rayChannel(txOfdmP, fsamp, ch);
            Yp = ofdmdemod(otfs_add_noise(oP(1:numSamps), snr_dB, oD(1:numSamps)), M, padLen);
            H = Yp * exp(-1i*pi/4) / (1 + n0);
            Yd = ofdmdemod(otfs_add_noise(oD(1:numSamps), snr_dB, oD(1:numSamps)), M, padLen);
            h = ifft(ifftshift(H, 1), [], 1); h(padLen+2:end, :) = 0; Hd = fftshift(fft(h, [], 1), 1);
            Xd = conj(Hd) .* Yd ./ (abs(Hd).^2 + n0);
            vF = vF + evmMeas(X(:), Xd(:)); eF = eF + biterr(txBits, bits16(demap(Xd), M, N));
            nb = nb + numel(txBits);
        end
        R.(id).name = name; R.(id).otfs.ber(k) = eO/nb; R.(id).ofdm.ber(k) = eF/nb;
        R.(id).otfs.evm(k) = vO/num_frames; R.(id).ofdm.evm(k) = vF/num_frames; R.(id).bits(k) = nb;
        fprintf('RESULT %s | %-26s | SNR %2d dB | OTFS BER %.2e (%d err) EVM %.2f %% | OFDM BER %.2e (%d err) EVM %.2f %%\n', ...
            id, name, snr_dB, eO/nb, eO, vO/num_frames, eF/nb, eF, vF/num_frames);
    end
end
save(fullfile(here, 'leo_otfs_vs_ofdm_snr.mat'), 'R', 'SNRs', 'S', 'num_frames');

% figure: BER against SNR, OTFS solid, OFDM dashed (zero errors drawn at the floor 1/bits)
FS = 11; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial');
fg = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 9], 'Visible', 'off');
cl = [0 0.447 0.741; 0.85 0.325 0.098; 0.466 0.674 0.188; 0.494 0.184 0.556]; mk = {'o', '^', 's', 'd'};
ids = S(:,1); h = gobjects(0); lab = {};
for si = 1:numel(ids)
    r = R.(ids{si}); fl = 1 ./ r.bits;
    bo = max(r.otfs.ber, fl); bf = max(r.ofdm.ber, fl);
    h(end+1) = semilogy(SNRs, bo, ['-' mk{si}], 'Color', cl(si,:), 'LineWidth', 1.5, 'MarkerFaceColor', cl(si,:)); hold on; %#ok<SAGROW>
    lab{end+1} = ['OTFS, ' r.name]; %#ok<SAGROW>
    h(end+1) = semilogy(SNRs, bf, ['--' mk{si}], 'Color', cl(si,:), 'LineWidth', 1.2); %#ok<SAGROW>
    lab{end+1} = ['OFDM, ' r.name]; %#ok<SAGROW>
end
yline(1e-5, ':k', 'LineWidth', 1); grid on; xlabel('SNR [dB]'); ylabel('BER');
ylim([1e-6 0.1]); legend(h, lab, 'Location', 'southwest', 'FontSize', FS - 2, 'NumColumns', 2);
outd = fullfile(fileparts(fileparts(here)), 'figures', 'qam4', 'uxa_v3c');
exportgraphics(fg, fullfile(outd, 'otfs_vs_ofdm_scenarios.pdf'), 'ContentType', 'vector'); close(fg);
diary off

function rb = bits16(rxInt, M, N)
    rb = zeros(M*N/8, 16);
    for col = 1:8, rb(:, 2*col-1) = floor(rxInt(:, col) / 2); rb(:, 2*col) = mod(rxInt(:, col), 2); end
end
function y = rayChannel(x, fs, ch)
    L = length(x); t = (0:L-1).' / fs; y = zeros(L + max(ch.pathDelays), 1); nR = size(ch.rayDoppler, 2);
    for k = 1:numel(ch.pathDelays)
        w = zeros(L,1);
        for r = 1:nR, w = w + exp(1i*(2*pi*ch.rayDoppler(k,r)*t + ch.rayPhase(k,r))); end
        if all(ch.rayDoppler(k,:) == ch.rayDoppler(k,1)) && all(ch.rayPhase(k,:) == ch.rayPhase(k,1)), w = w/nR; else, w = w/sqrt(nR); end
        idx = 1 + ch.pathDelays(k) : ch.pathDelays(k) + L; y(idx) = y(idx) + ch.pathGains(k) * (x(:) .* w);
    end
end
function G = getG(M, N, chanParams, padLen)
    Meff = M + padLen; lmax = max(padLen, max(chanParams.pathDelays)); MN = Meff*N; g = zeros(lmax+1, MN);
    for p = 1:numel(chanParams.pathDelays)
        lp = round(chanParams.pathDelays(p));
        g(lp+1,:) = g(lp+1,:) + chanParams.pathGains(p) * exp(1i*2*pi/MN * chanParams.pathDopplers(p) * ((0:MN-1) - lp));
    end
    G = sparse(MN, MN); for l = unique(chanParams.pathDelays(:)).', G = G + spdiags(g(l+1,:).', -l, MN, MN); end
end
