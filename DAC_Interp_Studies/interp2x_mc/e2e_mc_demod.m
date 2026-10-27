% Demodulation test of the Model Composer 2x interpolator with a simplified receiver.
% Hardware stream (pilot x16, data, ... 31 blocks, generate_otfs_reference_signal), 16-bit like the hardware ->
%   'now' : RF-DAC 40x
%   'new' : 2x interpolator (fixed-point model, bit-exact with interp2x_tb.slx) + RF-DAC 20x
% -> CFO -3.3 kHz, clock drift -0.943 ppm, noise 36 dB in band, receiver with a clean cut at +-76.8 MHz, sampling at
% 153.6 MS/s with an arbitrary phase -> receiver copy (pd_copy) with:
%   per-block timing (as the thesis receiver) or global resampling (recetor_temporizacao),
%   channel model bilateral (taps -20..39), 4 taps (0..3) or 1 tap.
here = fileparts(mfilename('fullpath')); top = fileparts(here);
addpath(here); addpath(top); addpath(fullfile(top, 'temporizacao'));
addpath('C:\OTFS_Repo'); setup_otfs('qam4');
diary(fullfile(here, 'e2e_mc_demod.log')); diary on
rng(3);
M = 512; N = 32; padLen = 40; fin = 153.6e6; fs4 = 4*fin;
V = load(fullfile(here, 'mc_test_vectors.mat')); h = V.h; CF = V.CF;
R = load(fullfile(top, 'tx_options_R.mat')); fr = R.R.f;
[~, ~, num_blocks, ~, pdd, ~, txOut] = generate_otfs_reference_signal(M, N, padLen);
stream = []; for b = 1:num_blocks, stream = [stream; pdd; txOut(:, b)]; end %#ok<AGROW>
stream = [stream(end-4999:end); stream; stream];
g = 0.7 / max(abs([real(stream); imag(stream)]));
xq = round(stream * g * 32767);                                   % 16-bit samples as OTFS_Tx outputs them
dataPow = mean(abs(txOut(:) * g).^2);
Lc = 1536001; ppm = -0.943; cfo = -3.3e3; snr = 36;
x = xq(1 : ceil(Lc*1.0001) + 400);
rq = @(a) max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
pr = @(tx, lbl, r) fprintf('%-4s | %-36s EVM %5.2f%% (worst block %5.2f%%) | bit errors %d of %d\n', tx, lbl, mean(r.evm), max(r.evm), r.err, r.bits);
for tx = {'now', 'new'}
    if strcmp(tx{1}, 'now')
        y = upsample(x / 32768, 4); Hd = R.R.dac.x40; G = 4;
    else
        a = upfirdn(x, h, 2); y2 = rq(real(a)) + 1i*rq(imag(a)); y2 = y2(1:2*numel(x));   % interpolator (bit-exact)
        y2 = [y2(126:end); zeros(125, 1)];                                                 % remove its 125-sample delay
        y = upsample(y2 / 32768, 2); Hd = R.R.dac.x20; G = 2;
    end
    n = numel(y); f = (0:n-1).'/n*fs4; f(f >= fs4/2) = f(f >= fs4/2) - fs4;
    Y = fft(y) .* interp1(fr, Hd, f, 'linear', 0) * G;
    Cut = double(abs(f) < 76.8e6);
    z = ifft(Y .* Cut);
    nz = (randn(n, 1) + 1i*randn(n, 1)) * sqrt(dataPow * 4 / 10^(snr/10) / 2);
    z = z + ifft(fft(nz) .* Cut);
    z = z .* exp(1i*2*pi*cfo*(0:n-1).'/fs4);
    z2 = resample(z, 2, 1); f8 = 2*fs4;
    tt = (0:Lc-1).' / (fin*(1 - ppm*1e-6)) + 0.37/fin;
    Yc = interp1((0:numel(z2)-1).'/f8, z2, tt, 'spline');
    % receiver as in the thesis (per-block timing correction)
    r0 = run_pd(Yc, 7, [20 39], true); pr(tx{1}, 'per-block timing | bilateral', r0);
    pr(tx{1}, 'per-block timing | 4 taps', run_pd(Yc, 4, [], true));
    % global resampling at the symbol instants (same ppm/tau0), then simplified channel models
    Yn = resample_at_symbols(Yc, fin, r0.ppm, r0.tau0, 'method', 'fft');
    pr(tx{1}, 'global resampling | bilateral', run_pd(Yn, 7, [20 39], false));
    pr(tx{1}, 'global resampling | 4 taps', run_pd(Yn, 4, [], false));
    pr(tx{1}, 'global resampling | 1 tap', run_pd(Yn, 1, [], false));
end
fprintf('(noise alone at %d dB: %.2f%%)\n', snr, 100*10^(-snr/20));
diary off
close all force
