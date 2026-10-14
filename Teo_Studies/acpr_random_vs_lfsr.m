% =========================================================================
% ACPR OF THE TEST SEQUENCE VS INDEPENDENT RANDOM DATA
% =========================================================================
% The eight words of each clock cycle come from the same LFSR, shifted by
% one bit, so the test symbols are strongly correlated and the spectrum of
% the reference waveform is not flat (comb-like envelope, see
% UXA/Auxiliar_functions/explore_spectrum_shape.m). This script computes the
% ACPR with the method of baseline_performance.m (oversampling x8, FIR
% interpolation filters of several lengths and Kaiser windows, adjacent
% channels of 153.6 MHz as in the UXA) for:
%   - the reference waveform (LFSR test sequence), and
%   - the same waveform with the data symbols replaced by independent random
%     4-QAM symbols of the same amplitude (same ZP and same pilot frames),
% both as 31 pilot/data frame pairs, as transmitted by the hardware.
%
% Result: with random data the two adjacent channels are equal (within
% 0.1 dB), whereas the test sequence makes the lower channel 2 to 8 dB
% better than the upper one. With the filter that best reproduces the
% measurement (n = 10, beta = 5), the LFSR gives -31.0/-23.2 dBc (measured:
% -31.12/-23.94 dBc) and random data -23.6/-23.7 dBc. The asymmetry of the
% measured ACPR is therefore a property of the test sequence.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(7);

M = 512; N = 32; padLen = 40; padType = 'ZP'; B = 153.6e6; fsamp = B; L = 8;
[blocks_3d, ~, num_blocks, tx_stream_final, tx_stream_pdd] = generate_otfs_reference_signal(M, N, padLen);

% Scale between helperOTFSmod and the reference stream (from block 1)
t1 = helperOTFSmod(blocks_3d(:,:,1), padLen, padType);
ref1 = tx_stream_final(1:numel(t1)); g = (t1(:)' * ref1(:)) / (t1(:)' * t1(:));

% 31 pilot/data pairs: test sequence and random data of the same amplitude
a = max(abs(real(blocks_3d(:))));
pil = tx_stream_pdd(:); tx_lfsr = []; tx_rand = [];
for b = 1:num_blocks
    X = blocks_3d(:,:,b);
    tx_lfsr = [tx_lfsr; pil; g * helperOTFSmod(X, padLen, padType)]; %#ok<AGROW>
    mask = abs(X) > 0;
    R = a * (sign(randn(M, N)) + 1i*sign(randn(M, N)));
    Xr = X; Xr(mask) = R(mask);
    tx_rand = [tx_rand; pil; g * helperOTFSmod(Xr, padLen, padType)]; %#ok<AGROW>
end
fprintf('Power ratio random/LFSR: %.3f dB\n', 10*log10(mean(abs(tx_rand).^2) / mean(abs(tx_lfsr).^2)));

fprintf('\nACPR (dBc), adjacent channels of %.1f MHz (measured with the UXA: -31.12 lower, -23.94 upper)\n', B/1e6);
fprintf('%6s %6s | %10s %10s | %10s %10s\n', 'n', 'beta', 'LFSR lo', 'LFSR hi', 'rand lo', 'rand hi');
for n_ = [5 10 20]
    for beta_ = [3 5 8]
        [l1, h1] = acprMeasure(tx_lfsr, fsamp, L, n_, beta_);
        [l2, h2] = acprMeasure(tx_rand, fsamp, L, n_, beta_);
        fprintf('%6d %6d | %10.1f %10.1f | %10.1f %10.1f\n', n_, beta_, l1, h1, l2, h2);
    end
end

% Share of the power near each edge of the band (|f| > 0.4 fs), at the baseband rate
for k = 1:2
    if k == 1, x = tx_lfsr; nm = 'LFSR  '; else, x = tx_rand; nm = 'random'; end
    [p, f] = pwelch(x, hanning(4096), 2048, 16384, fsamp, 'centered');
    fprintf('%s: power above 0.4 fs: lower edge %.2f%%, upper edge %.2f%%\n', nm, ...
        100*sum(p(f < -0.4*fsamp))/sum(p), 100*sum(p(f > 0.4*fsamp))/sum(p));
end

function [acpr_lo, acpr_hi] = acprMeasure(x, fs, L, n, beta)
% ACPR (dBc) in the two adjacent channels, with the same bandwidth as the main channel (= fs),
% after FIR interpolation by L (resample with filter length n and Kaiser beta).
    xo = resample(x(:), L, 1, n, beta);
    [pxx, f] = pwelch(xo, hanning(4096), 2048, 16384, fs*L, 'centered');
    df_ = f(2) - f(1);
    P = @(mask) sum(pxx(mask)) * df_;
    Pmain = P(abs(f) <= fs/2);
    acpr_lo = 10*log10(P(f >= -3*fs/2 & f < -fs/2) / Pmain);
    acpr_hi = 10*log10(P(f > fs/2 & f <= 3*fs/2) / Pmain);
end
