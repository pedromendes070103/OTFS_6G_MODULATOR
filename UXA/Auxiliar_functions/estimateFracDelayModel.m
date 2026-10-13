function [ppm, tau0, info] = estimateFracDelayModel(x, pilotStarts, frame_len, M, N, padLen, padType, ppm_prior)
%ESTIMATEFRACDELAYMODEL Blind (pilot-only) fit of tau(p) = ppm*1e-6*p + tau0.
%   For every block, finds the fractional delay tau in [-0.5,0.5) that
%   maximizes the peak of the pilot's delay-Doppler response (a single impulse
%   when the sampling instants are aligned; a sinc-shaped spread otherwise),
%   refined with a parabola. The values are then fitted with a line whose
%   slope is PPM_PRIOR (predicted from CFO/fc) plus a small correction.
    tauGrid = -0.5:0.01:0.49;            % periodic in 1 sample: 100 points, circular neighbours
    nG = numel(tauGrid);
    dtau = tauGrid(2) - tauGrid(1);        % grid step, used below to scale the parabolic refinement
    pos = pilotStarts(:);
    nb = numel(pos);
    tauB = zeros(nb, 1);
    for i = 1:nb
        metric = zeros(1, nG);
        for k = 1:nG
            pil = fracDelayFrame(x, pos(i), frame_len, tauGrid(k));
            Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
            metric(k) = max(abs(Ydd(:)))^2;
        end
        [~, k0] = max(metric);
        km = mod(k0-2, nG) + 1;  kp = mod(k0, nG) + 1;
        den = metric(km) - 2*metric(k0) + metric(kp);
        t = tauGrid(k0);
        if den < 0
            t = t + dtau * 0.5 * (metric(km) - metric(kp)) / den;
        end
        tauB(i) = t;
    end

    % Line fit on the residual w.r.t. the CFO/fc prediction (avoids the 1-sample wrapping ambiguity)
    pred = ppm_prior*1e-6*pos;
    c0 = angle(mean(exp(1i*2*pi*(tauB - pred)))) / (2*pi);
    r = tauB - pred - c0;
    r = r - round(r);
    keep = true(nb, 1);
    cf = [0 0];
    for it = 1:3
        if nnz(keep) < 2, break; end
        cf = polyfit(pos(keep) - pos(1), r(keep), 1);
        res = r - polyval(cf, pos - pos(1));
        keep = abs(res - median(res(keep))) < 0.15;
    end
    res = r - polyval(cf, pos - pos(1));
    ppm  = ppm_prior + cf(1)*1e6;
    tau0 = c0 + cf(2) - cf(1)*pos(1);
    % Integer-sample ambiguity near +-0.5. The block start comes from a whole-sample detection, so a block whose
    % fractional delay is close to +-0.5 can sit one sample away from the neighbouring blocks (tau and tau-1 look
    % alike to the fit). When aligned, the pilot peak falls on the same delay row for every block: use the blocks
    % far from the boundary to learn that row, and for the others pick among tau, tau-1 and tau+1 the value that
    % puts the pilot peak back on it.
    tauModel = ppm*1e-6*pos + tau0;
    tauModel = tauModel - round(tauModel);
    peakRow = zeros(nb, 1); peakMag = zeros(nb, 1);
    for i = 1:nb
        pil = fracDelayFrame(x, pos(i), frame_len, tauModel(i));
        Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
        [peakMag(i), ix] = max(abs(Ydd(:)));
        peakRow(i) = mod(ix - 1, M);
    end
    safe = abs(tauModel) < 0.35;
    if any(safe), refRow = mode(peakRow(safe)); else, refRow = 0; end
    % A block that is one sample late pushes the pilot (first sample of each column) into the previous
    % column's guard, where it is discarded: what is left can still peak on refRow, only much weaker. So
    % the peak must also have the magnitude seen in the aligned blocks, not just the right row.
    if any(safe), minMag = 0.5*median(peakMag(safe)); else, minMag = 0; end
    tauBlock = tauModel;
    fixedBlocks = [];
    for i = 1:nb
        if safe(i) || (peakRow(i) == refRow && peakMag(i) >= minMag), continue; end
        cs = [-1 1]; [~, oo] = sort(abs(tauModel(i) + cs));   % try the candidate closest to zero first
        for c = cs(oo)
            tc = tauModel(i) + c;
            pil = fracDelayFrame(x, pos(i), frame_len, tc);
            Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
            [mg, ix] = max(abs(Ydd(:)));
            if mod(ix - 1, M) == refRow && mg >= minMag
                tauBlock(i) = tc;
                fixedBlocks(end+1) = i; %#ok<AGROW>
                break;
            end
        end
    end
    info.tauBlock = tauBlock;
    info.refRow = refRow;
    info.fixedBlocks = fixedBlocks;
    info.ppm_prior = ppm_prior;
    info.tauB = tauB;
    info.pos = pos;
    info.keep = keep;
    info.rmsRes = sqrt(mean(res(keep).^2));
    info.ok = nnz(keep) >= 4 && info.rmsRes < 0.1;
end
