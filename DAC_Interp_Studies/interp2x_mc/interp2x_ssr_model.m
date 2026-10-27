function R = interp2x_ssr_model()
%INTERP2X_SSR_MODEL Cycle-level MATLAB model of the 2x interpolator to be built in Model Composer.
%   Architecture (one clock domain at 38.4 MHz, the OTFS words arrive at 19.2 MHz):
%     19.2 MHz word c = 8 complex samples x[8c .. 8c+7]
%       -> 38.4 MHz cycle 2c   : lanes x[8c   .. 8c+3]   (first half of the word)
%       -> 38.4 MHz cycle 2c+1 : lanes x[8c+4 .. 8c+7]   (second half)
%     polyphase interpolator, SSR = 4 in, 8 out per 38.4 MHz cycle:
%       y[2m]   = sum_k h[2k]   x[m-k]      (even taps, 126)
%       y[2m+1] = sum_k h[2k+1] x[m-k]      (odd taps, 125)
%     38.4 MHz cycle t outputs y[8t .. 8t+7] (lane 0 first in time), as the RF-DAC expects at 20x.
%   Fixed point: x in Q1.15, coefficients 18-bit integers (16 fractional bits, pl_interp2x_251.coe), full-precision
%   accumulation, then rounding half up at bit 16 and saturation to 16 bits (same as pl_interp2x.v / tb_golden).
%   Checks: (1) bit-exact against upfirdn; (2) bit-exact against tb_golden.hex of the RTL study; (3) spectrum and EVM
%   of the cascade with the RF-DAC 20x chain on the hardware reference stream (pilot x16, data, ...).
%   Writes mc_test_vectors.mat (inputs per 19.2 MHz word and expected outputs per 38.4 MHz cycle) for the Model
%   Composer testbench.
here = fileparts(mfilename('fullpath'));
coe = fullfile(here, '..', 'pl_interp2x', 'pl_interp2x_251.coe');
t = strtrim(readlines(coe)); t = t(~startsWith(t, ';') & t ~= "");
h = str2double(erase(t(3:end), [",", ";"])); h = h(~isnan(h)); h = h(:).';
CF = 16; he = h(1:2:end); ho = h(2:2:end);
fprintf('coefficients: %d taps, even phase %d, odd phase %d, symmetric: %d / %d\n', numel(h), numel(he), numel(ho), ...
    isequal(he, fliplr(he)), isequal(ho, fliplr(ho)));

% ---------- (1)+(2): random vectors of the RTL study, cycle by cycle ----------
xin = read_words(fullfile(here, '..', 'pl_interp2x', 'tb_in.hex'));          % int16 complex, 8 per word
yg  = read_words(fullfile(here, '..', 'pl_interp2x', 'tb_golden.hex'));
y = run_cycles(xin, he, ho, CF);
n = min(numel(y), numel(yg));
fprintf('cycle model vs tb_golden (RTL study): %d samples, mismatches %d\n', n, nnz(y(1:n) ~= yg(1:n)));
acc = upfirdn(xin, h, 2); yu = rq(real(acc(1:numel(y))), CF) + 1i*rq(imag(acc(1:numel(y))), CF);
fprintf('cycle model vs upfirdn: mismatches %d\n', nnz(y ~= yu));

% ---------- (3): hardware reference stream ----------
addpath('C:\OTFS_Repo'); setup_otfs('qam4');
[~, ~, nb, ~, pdd, ~, txOut] = generate_otfs_reference_signal(512, 32, 40);
s = []; for b = 1:4, s = [s; 16*pdd; txOut(:, b)]; end %#ok<AGROW>
s = s / max(abs([real(s); imag(s)])) * 0.7;                                  % peak per component 0.7 FS
xs = round(s * 32767); xs = xs(1:8*floor(numel(xs)/8));
ys = run_cycles(xs, he, ho, CF);
fprintf('reference stream: %d words in (19.2 MHz) -> %d words out (38.4 MHz), saturated samples %d\n', ...
    numel(xs)/8, numel(ys)/8, nnz(abs(real(ys)) >= 32767 | abs(imag(ys)) >= 32767));
% spectrum and in-band check with random OTFS frames (the LFSR test data is not flat at the band edges)
rng(5); X = [(sign(randn(512, 32*6)) + 1i*sign(randn(512, 32*6))) / sqrt(2); zeros(40, 32*6)];
xr = []; for b = 1:6, z = ifft(X(:, (b-1)*32 + (1:32)), [], 2) * sqrt(32); xr = [xr; z(:)]; end %#ok<AGROW>
xr = round(xr / max(abs([real(xr); imag(xr)])) * 0.7 * 32767); xr = xr(1:8*floor(numel(xr)/8));
yr = run_cycles(xr, he, ho, CF);
[P, f] = pwelch(yr(4001:end-4000), hann(4096), 2048, 4096, 307.2e6, 'centered'); P = P / mean(P(abs(f) < 50e6));
lv = @(x) 10*log10(mean(P(abs(abs(f) - x) < 0.4e6)));
fprintf('output spectrum, random data (dB re +-50 MHz): 70:%.2f 74:%.2f 76:%.2f 78:%.1f 80:%.1f 81:%.1f 85:%.1f 100:%.1f 150:%.1f\n', ...
    lv(70e6), lv(74e6), lv(76e6), lv(78e6), lv(80e6), lv(81e6), lv(85e6), lv(100e6), lv(150e6));
% the centre tap (index 125, 0-based) is in the odd phase: y[2m+1] = x[m-62] + (band-edge terms)
od = yr(2:2:end); D = 62; k = (300:numel(xr)-300).';
e = od(k) - xr(k - D);
fprintf('odd outputs vs input delayed by %d samples: difference %.3f%% of the signal (energy the filter moves at the band edge)\n', ...
    D, 100*norm(e) / norm(xr(k - D)));

% DSP estimate for the Model Composer implementation (real coefficients, I and Q separate)
perOut = ceil(numel(he)/2);                                                 % symmetric pre-adder
fprintf('DSP estimate: 8 outputs per 38.4 MHz cycle x %d taps x 2 (I,Q) = %d DSP48E2 (of 4272)\n', perOut, 8*perOut*2);

% test vectors for the Model Composer testbench
W_in  = reshape(xs, 8, []).';                          % one row per 19.2 MHz word, lane 0 first
W_out = reshape(ys(1:8*floor(numel(ys)/8)), 8, []).';  % one row per 38.4 MHz cycle
save(fullfile(here, 'mc_test_vectors.mat'), 'W_in', 'W_out', 'h', 'CF');
fprintf('wrote mc_test_vectors.mat (%d input words, %d output words)\n', size(W_in, 1), size(W_out, 1));
R.W_in = W_in; R.W_out = W_out;
end

function y = run_cycles(x, he, ho, CF)
% explicit 38.4 MHz cycle loop: 4 new input samples per cycle, 8 outputs per cycle
x = x(:); nc = numel(x) / 4; L = numel(he);
dl = zeros(L + 3, 1);                                  % delay line, newest first
y = zeros(8*nc, 1);
for t = 0:nc-1
    for j = 0:3                                        % lane j of this cycle = x[4t+j]
        dl = [x(4*t + j + 1); dl(1:end-1)];
        win = dl(1:L);                                 % x[m], x[m-1], ...
        ae = he * win;  ao = ho(1:end) * win(1:numel(ho));
        y(8*t + 2*j + 1) = rq(real(ae), CF) + 1i*rq(imag(ae), CF);
        y(8*t + 2*j + 2) = rq(real(ao), CF) + 1i*rq(imag(ao), CF);
    end
end
end

function v = rq(a, CF)
v = max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
end

function z = read_words(fname)
t = strtrim(readlines(fname)); t = t(t ~= "");
z = zeros(8*numel(t), 1);
for k = 1:numel(t)
    s = char(t(k));
    for l = 0:7
        c0 = (7 - l)*8 + 1;
        q = double(typecast(uint16(hex2dec(s(c0:c0+3))), 'int16'));
        i = double(typecast(uint16(hex2dec(s(c0+4:c0+7))), 'int16'));
        z(8*(k-1) + l + 1) = i + 1i*q;
    end
end
end
