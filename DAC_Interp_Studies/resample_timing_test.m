% Does the timing correction method of the receiver limit the EVM?
% iq_pilot.mat (153.6 MS/s, flat-top, reference capture of the thesis):
%   A: pratic_demod as is (drift/tau estimated on the pilot, per-block FFT phase ramp)
%   B: the same estimate (ppm, tau0) used to resample the WHOLE capture at the symbol instants n - tau(n)
%      (band-limited x4 upsampling + spline), then pratic_demod with the fractional-delay correction off.
addpath(fileparts(mfilename('fullpath')));
S = load('C:\OTFS_Repo\data\uxa_captures\iq_pilot.mat'); Y = double(S.Y);
ra = run_pd(Y, 7, [20 39], true);
fprintf('A  pratic as is, two-sided: %.2f%% (max %.2f) err %d | ppm %+.3f tau0 %+.3f\n', mean(ra.evm), max(ra.evm), ra.err, ra.ppm, ra.tau0);
rb4 = run_pd(Y, 4, [], true);
fprintf('A  pratic as is, 4 taps:    %.2f%% (max %.2f) err %d\n', mean(rb4.evm), max(rb4.evm), rb4.err);
Y4 = resample(Y, 4, 1); L = numel(Y); n = (0:L-1).';
for dt = [0 -0.05 0.05]
    tau = ra.ppm*1e-6*n + ra.tau0 + dt;
    idx = (n - tau)*4 + 1; ok = idx >= 1 & idx <= numel(Y4);
    Yn = zeros(L, 1); Yn(ok) = interp1((1:numel(Y4)).', Y4, idx(ok), 'spline');
    r2 = run_pd(Yn, 7, [20 39], false); r4 = run_pd(Yn, 4, [], false);
    fprintf('B  resampled (dt %+.2f): two-sided %.2f%% (max %.2f) err %d | 4 taps %.2f%% (max %.2f) err %d\n', ...
        dt, mean(r2.evm), max(r2.evm), r2.err, mean(r4.evm), max(r4.evm), r4.err);
end
