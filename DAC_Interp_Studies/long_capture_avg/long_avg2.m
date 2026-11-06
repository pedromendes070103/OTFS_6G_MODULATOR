function long_avg2()
%LONG_AVG2 Diagnoses the first repetition and repeats the coherent average with repetitions 2 to 7 only.
rep = 'C:\OTFS_Repo\DAC_Interp_Studies'; tem = fullfile(rep, 'temporizacao');
diary(fullfile(pwd, 'long_avg2.log')); diary on
P = 1095168; B = 35328;
for md = {'4qam', '4096'}
    m = md{1}; L = load(['avg_' m '.mat'], 'C', 'th'); C = L.C; th = L.th; nc = size(C, 2);
    Mo = mean(C(:, 2:nc), 2);
    ib = 0:B:P-B; e = zeros(numel(ib), nc);
    for k = 1:nc
        o = setdiff(2:nc, k); R = mean(C(:, o), 2);
        for j = 1:numel(ib)
            w = ib(j) + (1:B); e(j, k) = sum(abs(C(w, k) - R(w)).^2) / sum(abs(R(w)).^2);
        end
    end
    fprintf('\n===== %s: error of each repetition against the mean of the others, per block (dB)\n', m);
    fprintf('  rep %d: worst block %d at %.1f dB, median %.1f dB\n', [(1:nc); (arrayfun(@(k) find(e(:,k) == max(e(:,k)), 1), 1:nc)); 10*log10(max(e)); 10*log10(median(e))]);
    w1 = abs(C(:, 1) - Mo).^2; x = movmean(w1, 2000); f = find(x > 20 * median(x));
    if isempty(f), fprintf('  no bad stretch in repetition 1\n');
    else, fprintf('  bad stretch of repetition 1: samples %d to %d of %d (%d samples)\n', f(1), f(end), P, f(end) - f(1) + 1); end
    C = C(:, 2:nc); nc = nc - 1;                     % repetitions 2 to 7
    for it = 1:2
        A = mean(C, 2);
        for k = 1:nc
            ph = zeros(numel(ib), 1);
            for j = 1:numel(ib)
                w = ib(j) + (1:B); ph(j) = angle(sum(C(w, k) .* conj(A(w))));
            end
            C(:, k) = C(:, k) .* exp(-1i * interp1(ib(:) + B/2, unwrap(ph), (1:P)', 'linear', 'extrap'));
        end
    end
    A = mean(C, 2);
    S0 = movmean(abs(A).^2, 17664); Sd = median(S0(S0 > prctile(S0, 75)));
    N = sum(abs(C - A).^2, 'all') / (P * (nc - 1)); Nmed = median(abs(reshape(C - A, [], 1)).^2) / log(2) * nc / (nc - 1);
    fprintf('RESULT %s non-repeating part of one repetition: SNR %.1f dB (%.2f%% of the data frames)\n', m, 10*log10(Sd/N), 100*sqrt(N/Sd));
    for k = 1:nc
        rho = abs(sum(C(:, k) .* conj(A))) / sqrt(sum(abs(C(:, k)).^2) * sum(abs(A).^2));
        fprintf('  repetition %d: correlation with the mean %.6f\n', k + 1, rho);
    end
    save(['avg2_' m '.mat'], 'A', 'th', '-v7.3');
    Q = {1, 'two-sided', 7, [20 39]; 1, '4 taps', 4, []; 2, 'two-sided', 7, [20 39]; 4, 'two-sided', 7, [20 39]; ...
         nc, 'two-sided', 7, [20 39]; nc, '4 taps', 4, []; nc, '1 tap', 1, []};
    for q = 1:size(Q, 1)
        n = Q{q, 1}; Z = mean(C(:, 1:n), 2); Z = [Z; Z * exp(1i * th)];
        addpath(rep, tem);
        if strcmp(m, '4096'), o = run4096(Z, Q{q, 3}, Q{q, 4}); else, o = run4(Z, Q{q, 3}, Q{q, 4}); end
        fprintf('RESULT %s n=%d %-9s | EVM %.3f%% (min %.3f, max %.3f) | BER %.2e (%d of %d) | blocks %d | in-situ SNR %.1f dB\n', ...
            m, n, Q{q, 2}, mean(o.evm), min(o.evm), max(o.evm), o.err/o.bits, o.err, o.bits, numel(o.evm), o.snr);
    end
    clear C A Z L
end
diary off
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
