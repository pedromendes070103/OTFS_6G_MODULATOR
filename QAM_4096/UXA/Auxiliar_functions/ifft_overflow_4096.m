function S = ifft_overflow_4096(fileName, pilotGain, twoSided)
%IFFT_OVERFLOW_4096 Symbols of the 4096-QAM capture corrupted by an internal overflow of the 32-point IFFT.
%   In the 4096-QAM captures the EVM depends strongly on the block (not on its sampling delay), because a few
%   symbols per block carry an error of constant magnitude, equal to the full scale of the datapath. They come
%   in groups of 4, in the same delay row and in Doppler columns 8 apart, i.e. the 4 inputs combined by one node
%   of the first radix-2^2 stage of the IFFT along the Doppler axis.
%
%   This script (1) predicts those groups from the reference grid alone: for every delay row and residue c
%   (mod 8) it forms the 4-point DFT of the inputs x(c), x(c+8), x(c+16), x(c+24), multiplies node m by the
%   twiddle exp(j*2*pi*c*m/32), and flags the group when a real or imaginary part reaches 4 (two bits of
%   growth); (2) demodulates the capture with the receiver of pratic_demod.m and compares the symbols with a
%   very large error with the prediction; (3) gives the EVM and BER with and without the predicted symbols.
%
%   S = ifft_overflow_4096()                                   iq_4096_pilot.mat, pilot x16, two-sided model
%   S = ifft_overflow_4096('iq_4096_10ms.mat', 1, [])          earlier capture (unit pilot, 4 taps)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if nargin < 1 || isempty(fileName), fileName = 'iq_4096_pilot.mat'; end
qam4096_set_norm(fileName);   % normalization of the build that produced the capture (see qam4096_set_norm)
if nargin < 2 || isempty(pilotGain), pilotGain = otfs_pilot_gain(); end
if nargin < 3, twoSided = [20 39]; end
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6; fc_carrier = 3.5e9; limiar_pico = 0.25; K_taps = 4;
Meff = M + padLen; MN = Meff*N;
[blocks_3d, ~, num_blocks, fator_escala, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1; P = pilotGain * exp(1i*pi/4); frame_len = size(txOut_matrix, 1);
Es = mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2);
step = 2*fator_escala;                              % distance between adjacent constellation points

%% (1) Prediction from the reference grid
w4 = exp(1i*2*pi*(0:3).'*(0:3)/4);
pred = false(M, N, num_blocks); nodeMax = zeros(M, 8, num_blocks);
for b = 1:num_blocks
    X = blocks_3d(:,:,b);
    for c = 0:7
        cols = c + 1 + 8*(0:3);
        T = (X(:, cols) * w4) .* exp(1i*2*pi*c*(0:3)/N);
        nodeMax(:, c+1, b) = max(max(abs(real(T)), abs(imag(T))), [], 2);
        pred(nodeMax(:, c+1, b) >= 4, cols, b) = true;
    end
end
fprintf('Prediction: %d groups of 4 symbols over the %d reference blocks (%d symbols, %.3f%% of the grid)\n', ...
    nnz(nodeMax >= 4), num_blocks, nnz(pred), 100*nnz(pred)/numel(pred));
fprintf('Largest node component: %.4f ; a node overflows from 4 and the largest value below it is %.4f\n', ...
    max(nodeMax(:)), max(nodeMax(nodeMax < 4)));
fprintf('Scale of the constellation that would avoid every overflow: %.3f (%.2f dB)\n', 4/max(nodeMax(:)) * (1 - 2^-15), 20*log10(4/max(nodeMax(:))));

%% (2) Demodulation of the capture
d = load(otfs_datapath(fileName)); rx = double(d.Y(:)); rxn = rx / rms(rx);
ha = zeros(num_blocks,1); hp = zeros(num_blocks,1);
for i = 1:num_blocks, [ha(i), hp(i)] = corrMag(rxn, txOut_matrix(:,i)); end
rx = rx - mean(rx); t = (0:numel(rx)-1).'/Fs;
valid = find(hp > limiar_pico & ha + 1 - frame_len >= 1 & ha + frame_len <= numel(rx));
b0 = valid(1); sp0 = ha(b0) + 1 - frame_len; tj = (0:frame_len-1).'/Fs;
cf = -3500:1:-1000; m = zeros(size(cf));
for k = 1:numel(cf), Yt = helperOTFSdemod(rx(sp0:sp0+frame_len-1).*exp(-1i*2*pi*cf(k)*tj), M, padLen, 0, padType); m(k) = max(abs(Yt(:))); end
[~, im] = max(m); cfo = cf(im);
guard = zeros(1, N*padLen); for c = 0:N-1, guard(c*padLen+1:(c+1)*padLen) = c*Meff + M + (1:padLen); end
for pass = 1:2                                      % pass 2 uses the CFO refined from the pilot phase (fine_cfo_4096.m)
    rxc = rx .* exp(-1i*2*pi*cfo*t);
    ps = ha(valid) + 1 - frame_len;
    [~, ~, fd] = estimateFracDelayModel(rxc, ps, frame_len, M, N, padLen, padType, cfo_to_ppm(cfo, fc_carrier));
    [pS, o] = sort(fd.pos); tS = fd.tauBlock(o); tauOf = @(p) interp1(pS, tS, p, 'nearest', 'extrap');
    ph = zeros(numel(valid), 1); Xall = cell(numel(valid), 1);
    for vi = 1:numel(valid)
        b = valid(vi); sd = ha(b) + 1; sp = sd - frame_len;
        pil = fracDelayFrame(rxc, sp, frame_len, tauOf(sp)); rxw = fracDelayFrame(rxc, sd, frame_len, tauOf(sp));
        g0 = mean(abs(rxw(guard)).^2); n0 = g0 / (mean(abs(rxw).^2) - g0);
        Hdd = helperOTFSdemod(pil, M, padLen, 0, padType) * conj(P) / (abs(P)^2 + n0);
        [~, ix] = max(abs(Hdd(:))); [lp, vp] = ind2sub(size(Hdd), ix); ph(vi) = angle(Hdd(lp, vp));
        if pass == 1, continue; end
        if isempty(twoSided)
            dl = 0:K_taps-1; gains = Hdd(mod(lp-1+dl, M) + 1, vp).';
        else
            dl = -twoSided(1):twoSided(2); acc = zeros(1, numel(dl)); mp = 0;
            for c = 2:N-1, i0 = (c-1)*Meff + lp; acc = acc + pil(i0+dl).' * conj(pil(i0)); mp = mp + abs(pil(i0))^2; end
            gains = (acc/mp) * Hdd(lp, vp);
        end
        delays = (lp-1) + dl; vk = vp - pilotBin; G = sparse(MN, MN);
        for p = 1:numel(dl)
            l = delays(p);
            if l >= 0, rows = (1+l):MN; cols = 1:(MN-l); else, rows = 1:(MN+l); cols = (1-l):MN; end
            G = G + sparse(rows, cols, gains(p) * exp(1i*2*pi/MN * vk * (cols-1)), MN, MN);
        end
        y = ((G'*G) + n0*sum(abs(gains).^2)*speye(MN)) \ (G'*rxw);
        Xall{vi} = helperOTFSdemod(y, M, padLen, 0, padType);
    end
    if pass == 1
        [tp, o] = sort(ps/Fs); c1 = polyfit(tp, unwrap(ph(o)), 1); cfo = cfo + c1(1)/(2*pi);
    end
end
fprintf('\nCapture %s: %d blocks, CFO %.1f Hz\n', fileName, numel(valid), cfo);

%% (3) Comparison with the prediction, and EVM/BER with and without the predicted symbols
nBig = 0; nBigPred = 0; nPredCap = 0; nPredBig = 0;
cleanE = []; cleanA = []; allE2 = []; allA = [];
evmAll = zeros(numel(valid),1); evmClean = evmAll; errBits = evmAll; errBitsClean = evmAll; nClean = evmAll; errMagPred = [];
for vi = 1:numel(valid)
    b = valid(vi); X = Xall{vi}; ref = blocks_3d(:,:,b); pb = pred(:,:,b);
    hd = qammod(qamdemod(X/fator_escala, 4096, 'UnitAveragePower', false), 4096, 'UnitAveragePower', false) * fator_escala;
    rg = sum(conj(hd(:)).*X(:)) / sum(abs(hd(:)).^2);          % receiver correction (hard decisions)
    Xn = X / rg; E = Xn - ref;
    big = abs(E) > 8*step;
    nBig = nBig + nnz(big); nBigPred = nBigPred + nnz(big & pb); nPredCap = nPredCap + nnz(pb); nPredBig = nPredBig + nnz(pb & big);
    errMagPred = [errMagPred; abs(E(pb))]; %#ok<AGROW>
    rgk = sum(conj(ref(:)).*X(:)) / sum(abs(ref(:)).^2); Ek = X/rgk - ref;      % against the known symbols, for the error shape
    u = ref ./ abs(ref); er = Ek .* conj(u);
    cleanE = [cleanE; er(~pb)]; cleanA = [cleanA; abs(ref(~pb))]; allE2 = [allE2; er(:)]; allA = [allA; abs(ref(:))]; %#ok<AGROW>
    evmAll(vi) = 100*sqrt(mean(abs(E(:)).^2)/Es); evmClean(vi) = 100*sqrt(mean(abs(E(~pb)).^2)/Es);
    dRx = qamdemod(Xn/fator_escala, 4096, 'UnitAveragePower', false); dTx = qamdemod(ref/fator_escala, 4096, 'UnitAveragePower', false);
    nb = reshape(sum(dec2bin(bitxor(dRx(:), dTx(:)), 12) == '1', 2), M, N);
    errBits(vi) = sum(nb(:)); errBitsClean(vi) = sum(nb(~pb)); nClean(vi) = nnz(~pb);
end
fprintf('Symbols with an error above 8 grid steps: %d ; predicted: %d of them\n', nBig, nBigPred);
fprintf('Predicted symbols in the captured blocks: %d ; with an error above 8 grid steps: %d\n', nPredCap, nPredBig);
fprintf('Error of the predicted symbols: median %.3f, i.e. %.2f times the full scale (2.0); in grid steps %.1f\n', ...
    median(errMagPred), median(errMagPred)/2, median(errMagPred)/step);
fprintf('\nAll symbols            : EVM mean %.2f%% (%.2f to %.2f), BER %.3e\n', mean(evmAll), min(evmAll), max(evmAll), sum(errBits)/(numel(valid)*M*N*12));
fprintf('Without the predicted  : EVM mean %.2f%% (%.2f to %.2f), BER %.3e\n', mean(evmClean), min(evmClean), max(evmClean), sum(errBitsClean)/(sum(nClean)*12));
sEff = -20*log10(mean(evmClean)/100);
fprintf('AWGN BER at the effective SNR of the clean EVM (%.2f dB): %.3e\n', sEff, berawgn(sEff - 10*log10(12), 'qam', 4096));
rmsRef = sqrt(mean(allA.^2)); q = quantile(allA, [0.1 0.9]);
fprintf('Tangential/radial error ratio: all symbols %.2f ; without the predicted %.2f\n', rms(imag(allE2))/rms(real(allE2)), rms(imag(cleanE))/rms(real(cleanE)));
fprintf('Radial error (%% of the rms symbol amplitude), inner 10%% / outer 10%% of the grid: all %.2f / %.2f ; without the predicted %.2f / %.2f\n', ...
    100*rms(real(allE2(allA <= q(1))))/rmsRef, 100*rms(real(allE2(allA >= q(2))))/rmsRef, 100*rms(real(cleanE(cleanA <= q(1))))/rmsRef, 100*rms(real(cleanE(cleanA >= q(2))))/rmsRef);
fprintf('Tangential error, inner / outer: without the predicted %.2f / %.2f\n', 100*rms(imag(cleanE(cleanA <= q(1))))/rmsRef, 100*rms(imag(cleanE(cleanA >= q(2))))/rmsRef);
sAll = -20*log10(mean(evmAll)/100);
fprintf('AWGN BER at the effective SNR of the full EVM (%.2f dB): %.3e\n', sAll, berawgn(sAll - 10*log10(12), 'qam', 4096));
nBlkAff = 0; for vi = 1:numel(valid), nBlkAff = nBlkAff + any(any(pred(:,:,valid(vi)))); end
fprintf('Blocks with at least one predicted group: %d of %d\n', nBlkAff, numel(valid));
S = struct('file', fileName, 'cfo', cfo, 'blocks', valid, 'evmAll', evmAll, 'evmClean', evmClean, 'berAll', sum(errBits)/(numel(valid)*M*N*12), ...
    'berClean', sum(errBitsClean)/(sum(nClean)*12), 'nBig', nBig, 'nBigPred', nBigPred, 'nPred', nPredCap, 'nPredBig', nPredBig, ...
    'groupsPerBlock', squeeze(sum(sum(nodeMax >= 4, 1), 2)), 'nodeMax', max(nodeMax(:)));
end

function [a, m] = corrMag(rx, blk)
    L = length(blk); r = abs(rx); r = r - mean(r);
    cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0; e = sqrt(e); e(e==0) = 1;
    t = abs(blk); t = t - mean(t); c = filter(flipud(t), 1, r); c = c(L:end);
    [m, idx] = max(abs(c) ./ (e * norm(t))); a = idx - 1;
end
