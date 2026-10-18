function S = explore_channel_tail(fileName, cfgs)
%EXPLORE_CHANNEL_TAIL Response of the whole chain beyond the modelled taps.
%   The receiver models the channel with K = 4 delay taps (delays 0..3).
%   This diagnostic measures what is left outside them:
%
%   1. Two-sided impulse response of the chain (DAC, cable, analyzer), read
%      in the time domain around each pilot impulse and averaged over all
%      columns and blocks. The pilot sits on the first sample of each
%      column, so its pre-cursor falls in the zero-padding guard of the
%      previous column: the delay-Doppler estimate of pratic_demod.m never
%      sees it, but it is there (best seen on the boosted-pilot capture).
%   2. Power in the guard of the DATA frames against that of the PILOT
%      frames. The pilot frame is almost silent, so its guard holds the
%      additive noise only; the guard of a data frame also holds the tail of
%      the data. The in-situ SNR of pratic_demod.m is the latter.
%   3. Mean EVM with a channel model spanning delays -Kpre..Kpost, with the
%      taps read from the pilot frame (available to a receiver) and with the
%      taps fitted by least squares on the data frame (genie, a bound), with
%      the taps of the known interpolation chain of the RF-DAC (PG269
%      coefficients, sim_interp_filter_tail_pg269.m), and with a hybrid model
%      (taps from the pilot at delays -3..3, known taps of the chain outside).
%   4. Shape of the error cloud (circular or not) and search for the image
%      term that an I/Q imbalance would produce, for the first and for the
%      last model of the list.
%
%   See sim_interp_filter_tail_pg269.m for the response of the interpolation
%   chain of the RF-DAC, computed from its published coefficients.
%
%   S = explore_channel_tail()                    % data/uxa_captures/iq_pilot.mat (pilot x16)
%   S = explore_channel_tail('iq_start.mat')      % reference 4-QAM capture
%   S = explore_channel_tail('iq_pilot.mat', [0 3; 12 12])   % rows = [Kpre Kpost]
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1 || isempty(fileName), fileName = 'iq_pilot.mat'; end
if nargin < 2, cfgs = [0 3; 0 39; 6 6; 12 12; 12 39; 20 39]; end
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6; fc = 3.5e9; lim = 0.4;
[blocks_3d, ~, nb, ~, ~, ~, tx] = generate_otfs_reference_signal(M, N, padLen); L = size(tx,1); MN = L;
evmMeas = comm.EVM('Normalization', 'Average constellation power');
d = load(otfs_datapath(fileName)); rx = d.Y(:); rxn = rx/rms(rx);
at = zeros(nb,1); pk = zeros(nb,1);
for i = 1:nb, [at(i), pk(i)] = corrMag(rxn, tx(:,i)); end
vb = find(pk > lim); x = double(rx) - mean(double(rx)); t = (0:numel(x)-1)'/Fs;
sd0 = at(vb(1))+1; w0 = x(sd0:sd0+L-1); tj = (0:L-1)'/Fs; ct = -3500:-1000; met = zeros(size(ct));
for k = 1:numel(ct), Y = helperOTFSdemod(w0.*exp(-1i*2*pi*ct(k)*tj), M, padLen, 0, padType); Y = Y(:)/rms(Y(:)); met(k) = abs(mean(Y.^4)); end
[~, im] = max(met); x = x .* exp(-1i*2*pi*ct(im)*t);
ps = at(vb)+1-L; ok = ps >= 1 & (ps+2*L-1) <= numel(x); ps = ps(ok); vb = vb(ok);
[~, ~, fd] = estimateFracDelayModel(x, ps, L, M, N, padLen, padType, ct(im)/fc*1e6);
[pS, o] = sort(fd.pos); tS = fd.tauBlock(o); tauOf = @(p) interp1(pS, tS, p, 'nearest', 'extrap');
w = reshape(fracDelayFrame(x, ps(1)+L, L, tauOf(ps(1))), M+padLen, N);
gN = mean(mean(abs(w(M+1:end,:)).^2)); n0 = gN / (mean(abs(w(:)).^2) - gN);
Dmax = max(cfgs(:)); dl = -Dmax:Dmax;
evalc('Rf = sim_interp_filter_tail_pg269();'); hKnown = Rf.taps(Rf.main + dl).';   % known chain, main tap = 1
nSrc = 4; nB = numel(ps); ev = nan(nB, size(cfgs,1), nSrc);
hAcc = zeros(1, numel(dl)); gData = zeros(padLen,1); gPilot = gData; pData = 0;
Ec = {zeros(M*N, nB), zeros(M*N, nB)}; Rall = zeros(M*N, nB); nC = size(cfgs,1);
for k = 1:nB
    b = vb(k); p = ps(k); tau = tauOf(p);
    pil = fracDelayFrame(x, p, L, tau); dat = fracDelayFrame(x, p+L, L, tau);
    % pilot taps in the time domain, two-sided, averaged over the columns
    acc = zeros(numel(dl),1); cnt = 0; main = 0;
    for c = 2:N-1
        i0 = (c-1)*(M+padLen) + 1; acc = acc + pil(i0+dl) * conj(pil(i0)); main = main + abs(pil(i0))^2; cnt = cnt + 1;
    end
    hpil = (acc / main).';                                   % relative to the main tap
    hAcc = hAcc + hpil;
    D = reshape(dat, M+padLen, N); P = reshape(pil, M+padLen, N);
    gData = gData + mean(abs(D(M+1:end,:)).^2, 2); gPilot = gPilot + mean(abs(P(M+1:end,:)).^2, 2); pData = pData + mean(abs(dat).^2);
    xc = tx(:, b); Sx = zeros(MN, numel(dl));
    for q = 1:numel(dl)
        s = dl(q);
        if s >= 0, Sx(:,q) = [zeros(s,1); xc(1:end-s)]; else, Sx(:,q) = [xc(1-s:end); zeros(-s,1)]; end
    end
    ref = reshape(blocks_3d(:,:,b), [], 1);
    for ci = 1:size(cfgs,1)
        sel = dl >= -cfgs(ci,1) & dl <= cfgs(ci,2); ds = dl(sel);
        hfit = (Sx(:,sel) \ dat).'; hfit = hfit / hfit(ds == 0);
        hHyb = hKnown; hHyb(abs(dl) <= 3) = hpil(abs(dl) <= 3);
        for src = 1:nSrc
            switch src
                case 1, g = hpil(sel);
                case 2, g = hfit;
                case 3, g = hKnown(sel);
                case 4, g = hHyb(sel);
            end
            G = sparse(MN, MN);
            for q = 1:numel(ds)
                s = ds(q);
                if s >= 0, G = G + sparse(1+s:MN, 1:MN-s, g(q)*ones(1,MN-s), MN, MN);
                else, G = G + sparse(1:MN+s, 1-s:MN, g(q)*ones(1,MN+s), MN, MN); end
            end
            y = ((G'*G) + n0*sum(abs(g).^2)*speye(MN)) \ (G'*dat);
            X = helperOTFSdemod(y, M, padLen, 0, padType); X = X(:);
            hd = (sign(real(X)) + 1i*sign(imag(X))) * sqrt(2)/2;
            % a common phase/scale (the pilot symbol phase is not removed here) is taken out with the known symbols
            X = X / (sum(conj(ref).*X)/sum(abs(ref).^2)); %#ok<NASGU>
            hd = (sign(real(X)) + 1i*sign(imag(X))) * sqrt(2)/2; X = X / (sum(conj(hd).*X)/sum(abs(hd).^2));
            ev(k, ci, src) = evmMeas(ref, X);
            if ci == 1 && src == 1, Ec{1}(:,k) = X - ref; Rall(:,k) = ref; end
            if ci == nC && src == 2, Ec{2}(:,k) = X - ref; end
        end
    end
end
h = hAcc / nB; gData = gData / nB; gPilot = gPilot / nB; pData = pData / nB; sig = pData - mean(gData);
fprintf('\n=========== Chain response beyond the modelled taps: %s (%d blocks, CFO %d Hz) ===========\n', fileName, nB, ct(im));
show = [-20 -16 -12:12 16 20 30 39]; show = show(abs(show) <= Dmax);
fprintf('Two-sided impulse response around the pilot (dB rel. peak, sign of the real part):\n delay :'); fprintf('%6d', show);
fprintf('\n level :'); fprintf('%6.1f', 20*log10(abs(h(ismember(dl, show)))));
fprintf('\n sign  :'); fprintf('%6s', arrayfun(@(z) char(43 + 2*(real(z) < 0)), h(ismember(dl, show)))); fprintf('\n');
fprintf('Energy rel. peak: before the peak %.3f%%, delays 1..3 %.3f%%, delays 4.. %.3f%%\n', ...
    100*sum(abs(h(dl < 0)).^2), 100*sum(abs(h(dl >= 1 & dl <= 3)).^2), 100*sum(abs(h(dl > 3)).^2));
fprintf('Guard power rel. data power: data frames %.1f dB (first sample %.1f dB, middle %.1f dB) | pilot frames, quiet part %.1f dB\n', ...
    10*log10(mean(gData)/sig), 10*log10(gData(1)/sig), 10*log10(mean(gData(11:30))/sig), 10*log10(mean(gPilot(3:12))/sig));
fprintf('Mean EVM over the %d blocks:\n   delays    taps from the pilot  fitted on the data  known chain (PG269)  pilot -3..3 + known\n', nB);
for ci = 1:nC, fprintf('  %3d..%-3d   %10.2f%%  %16.2f%%  %18.2f%%  %18.2f%%\n', -cfgs(ci,1), cfgs(ci,2), squeeze(mean(ev(:,ci,:), 1))); end
names = {sprintf('delays %d..%d, taps from the pilot', -cfgs(1,1), cfgs(1,2)), sprintf('delays %d..%d, taps fitted on the data', -cfgs(nC,1), cfgs(nC,2))};
for c = 1:2
    e = Ec{c}(:); r = Rall(:); rho = mean(e.^2) / mean(abs(e).^2); pw = mean(abs(e).^2);
    Eg = reshape(Ec{c}, M, N, nB); Cg = conj(reshape(Rall, M, N, nB)); bmax = 0;
    for m = 0:3
        C = Cg; if bitand(m,1), C = C(:, mod(-(0:N-1), N)+1, :); end
        if bitand(m,2), C = C(mod(-(0:M-1), M)+1, :, :); end
        bmax = max(bmax, abs(sum(Eg(:).*conj(C(:))) / sum(abs(C(:)).^2)));
    end
    S.cloud(c) = struct('major_pct', 100*sqrt(pw*(1+abs(rho))/2)/rms(r), 'minor_pct', 100*sqrt(pw*(1-abs(rho))/2)/rms(r), 'axis_deg', angle(rho)*90/pi, 'image_dB', 20*log10(bmax));
    fprintf('Error cloud, %s: rms %.2f%% along the major axis (at %.0f deg) and %.2f%% along the minor one; largest image term %.1f dB\n', ...
        names{c}, S.cloud(c).major_pct, S.cloud(c).axis_deg, S.cloud(c).minor_pct, S.cloud(c).image_dB);
end
S.cfgs = cfgs; S.evm_pilot = mean(ev(:,:,1), 1); S.evm_data = mean(ev(:,:,2), 1); S.evm_known = mean(ev(:,:,3), 1); S.evm_hybrid = mean(ev(:,:,4), 1); S.delays = dl; S.h = h;
S.guard_data_dB = 10*log10(mean(gData)/sig); S.guard_pilot_dB = 10*log10(mean(gPilot(3:12))/sig);
end

function [a, m] = corrMag(rx, blk)
    L = length(blk); r = abs(rx); r = r - mean(r);
    c = cumsum([0; r.^2]); e = c(L+1:end) - c(1:end-L); e(e<0) = 0; e = sqrt(e); e(e==0) = 1;
    t = abs(blk); t = t - mean(t); q = filter(flipud(t), 1, r); q = q(L:end);
    [m, i] = max(abs(q) ./ (e * norm(t))); a = i - 1;
end
