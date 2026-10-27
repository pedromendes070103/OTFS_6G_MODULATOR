% Timing-correction variants on the synthetic captures of e2e_test.m (receiver cut at +-76.8 MHz).
% End-to-end check of the PL 2x interpolator with the thesis receiver (copy of pratic_demod, unchanged processing).
% Synthetic captures: hardware stream (pilot x16, data, pilot x16, data, ... 31 blocks, from
% generate_otfs_reference_signal) -> transmit chain -> CFO, clock drift, noise -> receiver filter -> sampling at
% 153.6 MS/s x (1 + ppm) -> pd_copy. Transmit chains:
%   'now'  : RF-DAC 40x (PG269 coefficients)
%   'pl2x' : PL 2x filter with the 18-bit coefficients of pl_interp2x_251.coe + RF-DAC 20x
% Receiver filters: 'cut' = ideal cut at +-76.8 MHz; 'rc' = raised cosine 72 -> 82 MHz (lets part of the band edge
% alias). Responses applied by FFT at 614.4 MSps (covers the band edges and the first images).
here = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'pl_interp2x');
addpath(fullfile(here, '..')); addpath(fileparts(mfilename('fullpath')));                         % run_pd.m, pd_copy.m, tx_options_R.mat
addpath('C:\OTFS_Repo'); setup_otfs('qam4');
rng(3);
M = 512; N = 32; padLen = 40; fin = 153.6e6; fs4 = 4*fin;

% hardware stream
[~, ~, num_blocks, ~, pdd, ~, txOut] = generate_otfs_reference_signal(M, N, padLen);
stream = [];
for b = 1:num_blocks, stream = [stream; pdd; txOut(:, b)]; end %#ok<AGROW>
stream = [stream(end-4999:end); stream; stream];       % the capture starts 5000 samples before the pilot of block 1
dataPow = mean(abs(txOut(:)).^2);

% transmit chains, magnitude responses referred to the signal (from tx_options.m)
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f;
t = strtrim(readlines(fullfile(here, 'pl_interp2x_251.coe'))); t = t(~startsWith(t, ';') & t ~= "");
hi = str2double(erase(t(3:end), [",", ";"])); hi = hi(~isnan(hi)); h = hi(:) / 2^16;
Lc = 1536001; start = 1;                               % capture length (10 ms) and start inside the stream
ppm = -0.943; cfo = -3.3e3; snr = 36;

for tx = {'now', 'pl2x'}
    % --- transmitter, up to 614.4 MSps
    x = stream(start : start + ceil(Lc*1.0001) + 400);
    if strcmp(tx{1}, 'now')
        y = upsample(x, 4); Hd = R.R.dac.x40;
    else
        y2 = filter(h, 1, upsample(x, 2)); y2 = y2((numel(h)-1)/2 + 1 : end);   % PL filter, zero-phase aligned
        y = upsample(y2, 2); Hd = R.R.dac.x20;
    end
    n = numel(y); f = (0:n-1).'/n*fs4; f(f >= fs4/2) = f(f >= fs4/2) - fs4;
    Y = fft(y) .* interp1(fr, Hd, f, 'linear', 0) * (strcmp(tx{1}, 'now')*4 + strcmp(tx{1}, 'pl2x')*2);
    for rx = {'cut'}
        a = abs(f);
        if strcmp(rx{1}, 'cut'), G = double(a < 76.8e6);
        else, G = double(a <= 72e6); k = a > 72e6 & a < 82e6; G(k) = 0.5*(1 + cos(pi*(a(k) - 72e6)/10e6)); end
        z = ifft(Y .* G);
        % noise: SNR in band relative to the data frames, filtered by the receiver
        nz = (randn(n, 1) + 1i*randn(n, 1)) * sqrt(dataPow * 4 / 10^(snr/10) / 2);
        z = z + ifft(fft(nz) .* G);
        z = z .* exp(1i*2*pi*cfo*(0:n-1).'/fs4);
        % sampling at 153.6 MS/s x (1 + ppm), arbitrary initial phase, via 2x band-limited upsampling + spline
        z2 = resample(z, 2, 1); f8 = 2*fs4;
        tt = (0:Lc-1).' / (fin*(1 - ppm*1e-6)) + 0.37/fin;   % drift sign as seen by pratic_demod (prior from CFO/fc)
        Yc = interp1((0:numel(z2)-1).'/f8, z2, tt, 'spline');
        pr = @(lbl, r) fprintf('%-5s | %-44s %6.2f%% (max %6.2f) err %d\n', tx{1}, lbl, mean(r.evm), max(r.evm), r.err);
        r0 = run_pd(Yc, 7, [20 39], true); pr('as is | two-sided', r0); pr('as is | 4 taps', run_pd(Yc, 4, [], true));
        Yn = resample_at_symbols(Yc, fin, r0.ppm, r0.tau0, 'method', 'fft');
        pr('global fft | per-block OFF | two-sided', run_pd(Yn, 7, [20 39], false));
        pr('global fft | per-block OFF | 4 taps', run_pd(Yn, 4, [], false));
        pr('global fft | per-block ON  | two-sided', run_pd(Yn, 7, [20 39], true));
        pr('global fft | per-block ON  | 4 taps', run_pd(Yn, 4, [], true));
    end
end
