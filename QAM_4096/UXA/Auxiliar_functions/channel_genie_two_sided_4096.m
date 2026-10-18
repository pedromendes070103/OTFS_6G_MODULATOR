function channel_genie_two_sided_4096(fileName, pilotGain, twoSided)
%CHANNEL_GENIE_TWO_SIDED_4096 Genie-aided channel test of the 4096-QAM capture, without the overflow symbols.
%   Demodulates the capture with the receiver of pratic_demod.m (taps read from the pilot) and again with the
%   gains of the same taps fitted by least squares on the data frame itself (genie, a bound that a receiver does
%   not have). The EVM is computed against the known symbols, with and without the symbols of the groups in
%   which the first stage of the IFFT overflows (predicted from the reference grid, see ifft_overflow_4096.m).
%   The difference between the two, in quadrature, is the error of the pilot-based estimate.
%
%   channel_genie_two_sided_4096()                           iq_4096_pilot.mat, pilot x16, taps -20..39
%   channel_genie_two_sided_4096('iq_4096_pilot.mat', 16, [])  four consecutive taps (one-sided model)
%   channel_genie_two_sided_4096('iq_4096_10ms.mat', 1, [])    earlier capture, pilot of unit amplitude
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
        % ---- genie: the same taps, with the gains fitted by least squares on the data frame itself
        x = txOut_matrix(:, b); Sg = zeros(MN, numel(dl));
        for p = 1:numel(dl)
            l = delays(p);
            if l >= 0, rows = (1+l):MN; cols = 1:(MN-l); else, rows = 1:(MN+l); cols = (1-l):MN; end
            Sg(rows, p) = x(cols) .* exp(1i*2*pi/MN * vk * (cols-1)).';
        end
        gg = (Sg \ rxw).'; Gg = sparse(MN, MN);
        for p = 1:numel(dl)
            l = delays(p);
            if l >= 0, rows = (1+l):MN; cols = 1:(MN-l); else, rows = 1:(MN+l); cols = (1-l):MN; end
            Gg = Gg + sparse(rows, cols, gg(p) * exp(1i*2*pi/MN * vk * (cols-1)), MN, MN);
        end
        yg = ((Gg'*Gg) + n0*sum(abs(gg).^2)*speye(MN)) \ (Gg'*rxw);
        Xgen{vi} = helperOTFSdemod(yg, M, padLen, 0, padType);
    end
    if pass == 1
        [tp, o] = sort(ps/Fs); c1 = polyfit(tp, unwrap(ph(o)), 1); cfo = cfo + c1(1)/(2*pi);
    end
end
fprintf('\nCapture %s: %d blocks, CFO %.1f Hz\n', fileName, numel(valid), cfo);

%% EVM against the known symbols, with and without the symbols of the predicted overflow groups
eP = zeros(numel(valid),1); eG = eP; ePc = eP; eGc = eP;
for vi = 1:numel(valid)
    b = valid(vi); ref = blocks_3d(:,:,b); pb = pred(:,:,b);
    X = Xall{vi}; r = sum(conj(ref(:)).*X(:))/sum(abs(ref(:)).^2); E = X/r - ref;
    eP(vi) = 100*sqrt(mean(abs(E(:)).^2)/Es); ePc(vi) = 100*sqrt(mean(abs(E(~pb)).^2)/Es);
    X = Xgen{vi}; r = sum(conj(ref(~pb)).*X(~pb))/sum(abs(ref(~pb)).^2); E = X/r - ref;
    eG(vi) = 100*sqrt(mean(abs(E(:)).^2)/Es); eGc(vi) = 100*sqrt(mean(abs(E(~pb)).^2)/Es);
end
fprintf('\n%s, pilot gain %g, taps %s\n', fileName, pilotGain, mat2str(twoSided));
fprintf('Pilot-based taps : EVM %.2f%% all symbols, %.2f%% without the overflow symbols\n', mean(eP), mean(ePc));
fprintf('Genie taps       : EVM %.2f%% all symbols, %.2f%% without the overflow symbols (%.2f to %.2f)\n', mean(eG), mean(eGc), min(eGc), max(eGc));
fprintf('Estimate error (quadrature, clean symbols): %.2f%%\n', sqrt(max(mean(ePc)^2 - mean(eGc)^2, 0)));
end

function [a, m] = corrMag(rx, blk)
    L = length(blk); r = abs(rx); r = r - mean(r);
    cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0; e = sqrt(e); e(e==0) = 1;
    t = abs(blk); t = t - mean(t); c = filter(flipud(t), 1, r); c = c(L:end);
    [m, idx] = max(abs(c) ./ (e * norm(t))); a = idx - 1;
end
