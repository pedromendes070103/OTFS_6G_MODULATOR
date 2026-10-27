% Can a receiver that uses ONLY the +-76.8 MHz band demodulate as well as the symbol-instant receiver?
% iq_gauss.mat (200 MS/s): ideal software brickwall at +-76.8 MHz, with and without dividing by the known
% response of the RF-DAC 40x chain (PG269), then sampling at the symbol instants (timing from gauss_test).
addpath(fileparts(mfilename('fullpath')));
S = load('C:\OTFS_Repo\data\uxa_captures\iq_gauss.mat'); Y = double(S.Y);
ppm = -0.943; tau0 = -0.333;                         % from gauss_test.log (standard path of iq_gauss)
R = load('tx_options_R.mat'); fr = R.R.f; H40 = R.R.dac.x40;
f8 = 800e6; Y8 = resample(Y, 4, 1); n8 = numel(Y8);
F = fft(Y8); f = (0:n8-1).'/n8*f8; f(f >= f8/2) = f(f >= f8/2) - f8;
inb = abs(f) < 76.8e6;
Hf = interp1(fr, H40, f, 'linear', 1);
L = round(numel(Y)*153.6/200) - 10; n = (0:L-1).';
t = (n - (ppm*1e-6*n + tau0)) / 153.6e6; idx = t*f8 + 1;
for mode = {'brickwall', 'brickwall + 1/H_DAC'}
    G = double(inb);
    if contains(mode{1}, '1/H'), G(inb) = 1 ./ Hf(inb); end
    y8 = ifft(F .* G);
    Yn = interp1((1:n8).', y8, idx, 'spline');
    r1 = run_pd(Yn, 4, [], false);
    r2 = run_pd(Yn, 7, [20 39], false);
    fprintf('%-22s K=4: %.2f%% (max %.2f) err %d | two-sided: %.2f%% (max %.2f) err %d\n', mode{1}, ...
        mean(r1.evm), max(r1.evm), r1.err, mean(r2.evm), max(r2.evm), r2.err);
end
