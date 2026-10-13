function K_sweep_4096(Ks)
%K_SWEEP_4096  Sweep of the number of pilot-based channel taps (K) for the
%   4096-QAM UXA loopback capture, analogous to the K-sweep already printed
%   inline by UXA/Auxiliar_functions/gen_thesis_figs.m for 4-QAM (see its
%   "K = %2d taps: mean EVM" lines). gen_thesis_figs_4096.m does NOT do
%   this sweep (it only demodulates with the fixed K_taps set inside
%   QAM_4096/UXA/pratic_demod.m) - this script fills that gap, as its own
%   clearly identifiable file, re-running the pilot-based channel estimate
%   and LMMSE equalization of every detected block for each K in turn.
%
%   K_sweep_4096()      sweeps K = [1 2 3 4 5 6 8 10 12 16] (default)
%   K_sweep_4096(Ks)     sweeps the given vector of K values instead
%
%   Prints, for every K, the mean EVM (%) over every block that
%   QAM_4096/UXA/pratic_demod.m was able to process (same correction
%   pipeline: blind CFO search, then the pilot-only fractional-delay fit -
%   see that script's own header for both). This is the number reported in
%   chapter5.tex as "Sweeping the number of channel taps K from 1 to 8...".
if nargin < 1 || isempty(Ks), Ks = [1 2 3 4 5 6 8 10 12 16]; end

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

% Single pass (correction applied) gives rxRaw_cfo, tauOf, hist_bloco,
% hist_delay, blocos_processados, blocks_3d, Pdd, pilotBin, n0_real, Meff,
% fator_escala, M, N, padLen, padType, evmMeas, frame_len - everything this
% sweep needs, already corrected for CFO and fractional delay.
capture_file = 'iq_4096_pilot.mat';   % capture of the design with the pilot amplified by 16 (pratic_demod.m loads it)
apply_frac_delay_correction = true;
two_sided_taps = [];                    % this sweep is over the taps of the one-sided model
pratic_demod;

blk = hist_bloco(1:blocos_processados);
dly = hist_delay(1:blocos_processados);

fprintf('\n==================== K SWEEP (4096-QAM) ====================\n');
fprintf('%-6s %-12s\n', 'K', 'Mean EVM (%)');
meanEvmK = zeros(numel(Ks), 1);
for ki = 1:numel(Ks)
    K = Ks(ki);
    evmK = zeros(numel(blk), 1);
    for i = 1:numel(blk)
        tau = tauOf(dly(i) + 1 - frame_len);
        Xhat = demodBlockK(rxRaw_cfo, dly(i), frame_len, tau, K, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala);
        evmK(i) = evmMeas(reshape(blocks_3d(:,:,blk(i)), [], 1), Xhat(:));
    end
    meanEvmK(ki) = mean(evmK);
    fprintf('%-6d %-12.2f\n', K, meanEvmK(ki));
end
fprintf('==============================================================\n');
[bestEvm, bestIdx] = min(meanEvmK);
fprintf('Lowest mean EVM: K = %d (%.2f%%)\n', Ks(bestIdx), bestEvm);
end

function Xhat = demodBlockK(x, atraso_pico, frame_len, tau, K, n0_real, Pdd, pilotBin, M, N, padLen, padType, Meff, fator_escala)
%DEMODBLOCKK  Same math as QAM_4096/UXA/pratic_demod.m's automated per-block
%   loop (pilot-based K-tap channel estimate, LMMSE equalization,
%   decision-directed residual gain/phase correction), with K as a
%   parameter instead of the script's fixed K_taps.
    idx_start_data = atraso_pico + 1;
    idx_start_pilot = idx_start_data - frame_len;
    rxIn_pilot = fracDelayFrame(x, idx_start_pilot, frame_len, tau);
    Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst = estimateMultipathTapsK(Hdd, pilotBin, M, K);
    G = getGK(M, N, chanEst, padLen, padType);
    rxWindow = fracDelayFrame(x, idx_start_data, frame_len, tau);
    y = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow);
    Xhat = helperOTFSdemod(y, M, padLen, 0, padType);
    dec = qamdemod(Xhat / fator_escala, 4096, 'UnitAveragePower', false);
    hd = qammod(dec, 4096, 'UnitAveragePower', false) * fator_escala;
    Xhat = Xhat / (sum(conj(hd(:)) .* Xhat(:)) / sum(abs(hd(:)).^2));
end

function chanEst = estimateMultipathTapsK(Hdd, pilotBin, M, numTaps)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
end

function G = getGK(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen; lmax = padLen;
    else
        Meff = M; lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N; P = length(chanParams.pathDelays);
    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p); lp = chanParams.pathDelays(p); vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        v = g(l+1, l+1:end);
        G = G + sparse((1+l):MN, 1:(MN-l), v, MN, MN);
    end
end

function y = fracDelayFrame(x, startIdx, L, tau)
%FRACDELAYFRAME L samples of X starting at STARTIDX, delayed by TAU samples (TAU may be fractional).
    if tau == 0
        y = x(startIdx : startIdx + L - 1);
        return;
    end
    m = 64;   % margin so the circular FFT shift does not wrap inside the frame
    lo = max(1, startIdx - m);
    hi = min(numel(x), startIdx + L - 1 + m);
    s = fracDelayK(x(lo:hi), tau);
    off = startIdx - lo;
    y = s(off + 1 : off + L);
end

function y = fracDelayK(x, tau)
%FRACDELAYK Delays X by TAU samples (tau>0 delays) with an FFT phase ramp (Fourier shift theorem).
%   Exact copy of gen_thesis_figs_4096.m's own fracDelay, renamed to avoid
%   a name clash if both files are on the path at once.
    n = numel(x);
    f = [0:ceil(n/2)-1, -floor(n/2):-1].' / n;      % cycles/sample
    y = ifft(fft(x(:)) .* exp(-1i*2*pi*f*tau));
end
