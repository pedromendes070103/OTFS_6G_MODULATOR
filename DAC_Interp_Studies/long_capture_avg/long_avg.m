function long_avg()
%LONG_AVG Coherent average of the repetitions of the 31-block sequence in the 50 ms captures (192 MS/s, IF 153.6 MHz).
%   Timing: estimated on the first 10 ms with the receiver of the thesis, then refined over the whole capture from the
%   delay between repetitions. The capture is resampled once at the symbol instants, cut into repetitions of 1 095 168
%   samples, aligned in phase (slowly, per block) and averaged. Each average goes through the receiver of the thesis.
%   The residual around the mean separates what repeats (transmitter, chain, receiver model) from what does not (noise).
rep = 'C:\OTFS_Repo\DAC_Interp_Studies'; tem = fullfile(rep, 'temporizacao');
diary(fullfile(pwd, 'long_avg.log')); diary on
base = 'C:\OTFS_Repo\captures_interp\V3C\SESSAO_2026-10-30\';
fs = 192e6; P = 1095168; B = 35328;
for m = {'4qam', '4_QAM'; '4096', '4096_QAM'}.'
    md = m{1}; addpath(rep, tem);
    S = load([base m{2} '\iq_192_long.mat']); Y = double(S.Y(:)); clear S
    fprintf('\n===== %s: %d samples, %.1f ms\n', md, numel(Y), numel(Y)/fs*1e3);
    t0 = tic;
    r = recetor_temporizacao(Y(1:round(10e-3*fs)), fs, 'model', 'bilateral', 'cut', true, 'mod', md);
    ppm = r.ppm; tau0 = r.tau0; addpath(rep, tem);
    fprintf('RESULT %s first 10 ms: two-sided EVM %.2f%%, %d errors of %d, drift %+.4f ppm (%.0f s)\n', md, mean(r.evm), r.err, r.bits, ppm, toc(t0));
    Yn = resample_at_symbols(Y, fs, ppm, tau0, 'method', 'fft', 'cut', true);
    [d, nc] = cycle_delays(Yn, P); s = polyfit((0:nc-1)' * P, d, 1);
    fprintf('RESULT %s delay between repetitions (samples): %s | slope %.4f ppm\n', md, mat2str(round(d', 3)), s(1)*1e6);
    bestppm = ppm; best = max(abs(d - mean(d)));
    for sg = [1 -1]
        Y2 = resample_at_symbols(Y, fs, ppm + sg*s(1)*1e6, tau0, 'method', 'fft', 'cut', true);
        d2 = cycle_delays(Y2, P);
        if max(abs(d2 - mean(d2))) < best, best = max(abs(d2 - mean(d2))); bestppm = ppm + sg*s(1)*1e6; Yn = Y2; end
    end
    clear Y Y2
    fprintf('RESULT %s final drift %+.4f ppm, residual delay spread %.4f samples\n', md, bestppm, best);

    C = reshape(Yn(1:nc*P), P, nc); clear Yn
    th = angle(sum(C(:, 2) .* conj(C(:, 1))));      % phase advance per repetition, for the join of the tiled average
    C = C .* exp(-1i * (0:nc-1) * th);
    for it = 1:3                                      % slow phase of each repetition, per block, against the mean
        A = mean(C, 2);
        for k = 1:nc
            ib = 0:B:P-B; ph = zeros(numel(ib), 1);
            for j = 1:numel(ib)
                w = ib(j) + (1:B);
                ph(j) = angle(sum(C(w, k) .* conj(A(w))));
            end
            ph = unwrap(ph); C(:, k) = C(:, k) .* exp(-1i * interp1(ib(:) + B/2, ph, (1:P)', 'linear', 'extrap'));
        end
    end
    A = mean(C, 2);
    S0 = movmean(abs(A).^2, 17664); Sd = median(S0(S0 > prctile(S0, 75)));
    N = sum(abs(C - A).^2, 'all') / (P * (nc - 1));
    fprintf('RESULT %s non-repeating part of one repetition: SNR %.1f dB (%.2f%% of the data frames)\n', md, 10*log10(Sd/N), 100*sqrt(N/Sd));
    for k = 1:nc
        rho = abs(sum(C(:, k) .* conj(A))) / sqrt(sum(abs(C(:, k)).^2) * sum(abs(A).^2));
        fprintf('  repetition %d: correlation with the mean %.6f\n', k, rho);
    end
    save(['avg_' md '.mat'], 'A', 'C', 'th', 'bestppm', '-v7.3');
    M = {'1 tap', 1, []; '4 taps', 4, []; 'two-sided', 7, [20 39]};
    for n = [1 2 4 nc]
        Z = mean(C(:, 1:n), 2); Z = [Z; Z * exp(1i * th)];   % two periods, continuous in phase
        for q = 1:size(M, 1)
            if n > 1 && n < nc && q == 1, continue, end
            o = rx(md, Z, M{q, 2}, M{q, 3}, rep, tem);
            fprintf('RESULT %s n=%d %-9s | EVM %.3f%% (min %.3f, max %.3f) | BER %.2e (%d of %d) | blocks %d | in-situ SNR %.1f dB\n', ...
                md, n, M{q, 1}, mean(o.evm), min(o.evm), max(o.evm), o.err/o.bits, o.err, o.bits, numel(o.evm), o.snr);
        end
    end
    clear C A Z
end
diary off
end

function [d, nc] = cycle_delays(Yn, P)
nc = floor(numel(Yn) / P); fs = 153.6e6;
f = (0:P-1)' / P * fs; f(f >= fs/2) = f(f >= fs/2) - fs; [f, o] = sort(f);
inb = abs(f) < 70e6; X1 = fft(Yn(1:P)); d = zeros(nc, 1);
for k = 1:nc
    X = fft(Yn((k-1)*P + (1:P))); C = X .* conj(X1); C = C(o); C = C(inb);
    d(k) = -angle(sum(C(2:end) .* conj(C(1:end-1)))) * P / (2*pi);
end
end

function o = rx(md, Y, K_taps, two_sided_taps, rep, tem)
addpath(rep, tem);
if strcmp(md, '4096'), o = run4096(Y, K_taps, two_sided_taps); else, o = run4(Y, K_taps, two_sided_taps); end
end

function out = run4(Y, K_taps, two_sided_taps) %#ok<INUSL,INUSD>
apply_frac_delay_correction = false; drift_prior_zero = false; pilot_gain = 16; %#ok<NASGU>
set(0, 'DefaultFigureVisible', 'off');
evalc('pd_copy');
out.evm = hist_evm(1:blocos_processados); out.err = total_erros; out.bits = total_bits; out.snr = -10*log10(n0_real);
close all force; drawnow;
end

function out = run4096(Y, K_taps, two_sided_taps) %#ok<INUSL,INUSD>
apply_frac_delay_correction = false; drift_prior_zero = false; pilot_gain = 16; %#ok<NASGU>
set(0, 'DefaultFigureVisible', 'off');
evalc('pd4096_copy');
out.evm = hist_evm(1:blocos_processados); out.err = total_erros; out.bits = total_bits; out.snr = -10*log10(n0_real);
close all force; drawnow;
end
