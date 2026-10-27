% Separates the effects in the iq_pilot.mat result (4.22% -> 2.83%): timing correction method vs extra filtering of
% the band edge by resample(). Real captures, receiver = pd_copy (copy of pratic_demod, unchanged processing).
here = fileparts(mfilename('fullpath')); addpath(here); addpath(fileparts(here));
d = 'C:\OTFS_Repo\data\uxa_captures\';
pr = @(lbl, r) fprintf('%-58s %6.2f%% (max %6.2f) err %d\n', lbl, mean(r.evm), max(r.evm), r.err);

S = load([d 'iq_pilot.mat']); Y = double(S.Y); fs = 153.6e6;
r0 = run_pd(Y, 7, [20 39], true); pr('iq_pilot | as is | two-sided', r0);
ppm = r0.ppm; tau0 = r0.tau0; fprintf('   ppm %+.4f tau0 %+.4f\n', ppm, tau0);
pr('iq_pilot | as is | 4 taps', run_pd(Y, 4, [], true));

Ye = resample_at_symbols(Y, fs, 0, 0, 'method', 'edgefilter');
pr('iq_pilot | edge filter of resample() only | two-sided', run_pd(Ye, 7, [20 39], true));
pr('iq_pilot | edge filter of resample() only | 4 taps', run_pd(Ye, 4, [], true));

for m = {'resample', 'fft'}
    Yn = resample_at_symbols(Y, fs, ppm, tau0, 'method', m{1});
    pr(sprintf('iq_pilot | global %s | per-block corr OFF | two-sided', m{1}), run_pd(Yn, 7, [20 39], false));
    pr(sprintf('iq_pilot | global %s | per-block corr OFF | 4 taps', m{1}), run_pd(Yn, 4, [], false));
    pr(sprintf('iq_pilot | global %s | per-block corr ON  | two-sided', m{1}), run_pd(Yn, 7, [20 39], true));
    pr(sprintf('iq_pilot | global %s | per-block corr ON  | 4 taps', m{1}), run_pd(Yn, 4, [], true));
end

% 200 MS/s capture: same receiver variants
S = load([d 'iq_gauss.mat']); Y = double(S.Y); fs = 200e6;
Ya = resample(Y, 96, 125); ra = run_pd(Ya, 7, [20 39], true); pr('iq_gauss | resample to 153.6, as is | two-sided', ra);
for c = [false true]
    Yn = resample_at_symbols(Y, fs, ra.ppm, ra.tau0, 'method', 'fft', 'cut', c);
    pr(sprintf('iq_gauss | global fft, cut=%d | per-block corr OFF | two-sided', c), run_pd(Yn, 7, [20 39], false));
    pr(sprintf('iq_gauss | global fft, cut=%d | per-block corr ON  | two-sided', c), run_pd(Yn, 7, [20 39], true));
    pr(sprintf('iq_gauss | global fft, cut=%d | per-block corr ON  | 4 taps', c), run_pd(Yn, 4, [], true));
end
