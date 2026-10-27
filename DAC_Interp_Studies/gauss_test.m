% Real-data test: does a receiver that keeps the excess band of the RF-DAC chain (and samples at the symbol
% instants, without an anti-alias filter at +-76.8 MHz) remove the two-sided tail?
% Captures at 200 MSps (iq_gauss: analyzer Gaussian filter 200 MHz; iq_gaussv2: 153.6 MHz).
addpath(fileparts(mfilename('fullpath')));
d = 'C:\OTFS_Repo\data\uxa_captures\';
log = {};
say = @(varargin) fprintf([varargin{1} '\n'], varargin{2:end});

S = load([d 'iq_pilot.mat']); Y = double(S.Y);
r = run_pd(Y, 7, [20 39], true); say('iq_pilot 153.6, two-sided: EVM %.2f%% (max %.2f), errors %d', mean(r.evm), max(r.evm), r.err);
r = run_pd(Y, 4, [], true);      say('iq_pilot 153.6, K=4:       EVM %.2f%% (max %.2f), errors %d', mean(r.evm), max(r.evm), r.err);

for fn = {'iq_gauss.mat', 'iq_gaussv2.mat'}
    S = load([d fn{1}]); Y = double(S.Y); fs = 200e6;
    % spectrum of the capture
    [P, fw] = pwelch(Y, hann(8192), 4096, 8192, fs, 'centered');
    ref = mean(P(abs(fw) < 50e6));
    lv = @(x) 10*log10(mean(P(abs(abs(fw) - x) < 0.5e6)) / ref);
    say('\n%s spectrum (dB re +-50 MHz): 70:%.1f 74:%.1f 76.8:%.1f 80:%.1f 85:%.1f 90:%.1f 95:%.1f 99:%.1f', fn{1}, ...
        lv(70e6), lv(74e6), lv(76.8e6), lv(80e6), lv(85e6), lv(90e6), lv(95e6), lv(99e6));

    % (a) standard: anti-alias resampling to 153.6 MS/s
    Ya = resample(Y, 96, 125);
    ra = run_pd(Ya, 7, [20 39], true);
    say('%s standard resample, two-sided: EVM %.2f%% (max %.2f), err %d, ppm %+.3f tau0 %+.3f', fn{1}, mean(ra.evm), max(ra.evm), ra.err, ra.ppm, ra.tau0);
    rb = run_pd(Ya, 4, [], true);
    say('%s standard resample, K=4:       EVM %.2f%% (max %.2f), err %d', fn{1}, mean(rb.evm), max(rb.evm), rb.err);

    % (b) symbol-instant sampling, no anti-alias filter: interpolate the 200 MSps signal (x4 band-limited, then spline)
    Y8 = resample(Y, 4, 1); f8 = 4*fs;
    L = numel(Ya); n = (0:L-1).';
    for dt = [0 -0.15 0.15]
        tau = ra.ppm*1e-6*n + ra.tau0 + dt;              % same model as pratic_demod: delay of tau samples
        t = (n - tau) / 153.6e6;                          % sampling instants (s), start of the capture = 0
        idx = t*f8 + 1; ok = idx >= 1 & idx <= numel(Y8);
        Yn = zeros(L, 1); Yn(ok) = interp1((1:numel(Y8)).', Y8, idx(ok), 'spline');
        rn = run_pd(Yn, 4, [], false);
        say('%s symbol-instant sampling (dt %+.2f), K=4:       EVM %.2f%% (max %.2f), err %d', fn{1}, dt, mean(rn.evm), max(rn.evm), rn.err);
        if dt == 0
            rn2 = run_pd(Yn, 7, [20 39], false);
            say('%s symbol-instant sampling (dt %+.2f), two-sided: EVM %.2f%% (max %.2f), err %d', fn{1}, dt, mean(rn2.evm), max(rn2.evm), rn2.err);
            rn3 = run_pd(Ya, 4, [], false);
            say('%s standard resample, K=4, no frac correction (same conditions): EVM %.2f%%', fn{1}, mean(rn3.evm));
        end
    end
end
