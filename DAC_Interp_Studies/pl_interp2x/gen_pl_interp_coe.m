function gen_pl_interp_coe()
%GEN_PL_INTERP_COE Coefficients and test vectors of the PL 2x interpolator (153.6 -> 307.2 MSps).
%   Filter: equiripple low-pass at 307.2 MSps, pass band 0-76.8 MHz (ripple 1e-3), stop band from 80.8 MHz (60 dB),
%   251 taps, gain 2 (interpolation by 2), 18-bit signed integers with 16 fractional bits.
%   Writes, in the folder of this file:
%     pl_interp2x_251.coe  - coefficients for the FIR Compiler (radix 10)
%     tb_in.hex            - test input: 256-bit words (8 lanes of {Q,I} 16-bit, lane 0 in the LSBs), one per line
%     tb_golden.hex        - expected output (same format) with the rounding/saturation of pl_interp2x.v
%   and prints the response of the quantized filter at the frequencies of interest.

here = fileparts(mfilename('fullpath'));
fin = 153.6e6; fpl = 2*fin; CF = 16;                       % coefficient fractional bits

[n, fo, ao, w] = firpmord([76.8e6, 80.8e6], [1 0], [1e-3 1e-3], fpl);
n = n + mod(n, 2);                                         % even order -> odd length, symmetric
h = firpm(n, fo, ao, w); h = 2*h / sum(h);
hi = round(h * 2^CF);                                      % 18-bit signed integers
assert(max(abs(hi)) < 2^17, 'coefficient overflow');
fprintf('taps %d, max |coef| %d (18-bit limit %d), sum %d (2^%d = %d)\n', numel(hi), max(abs(hi)), 2^17-1, ...
    sum(hi), CF+1, 2^(CF+1));

% response of the quantized filter (gain 2 -> 0 dB after interpolation)
fq = [0 61.44 70 74 76 76.8 78 80 80.8 85 100 150] * 1e6;
Hq = freqz(hi / 2^CF / 2, 1, fq, fpl);
fprintf('%8s', 'MHz'); fprintf('%8.1f', fq/1e6); fprintf('\n%8s', 'dB'); fprintf('%8.2f', 20*log10(abs(Hq))); fprintf('\n');
ff = linspace(80.8e6, fpl/2, 4000); fprintf('worst stop band (80.8-153.6 MHz): %.1f dB\n', 20*log10(max(abs(freqz(hi/2^CF/2, 1, ff, fpl)))));

% COE file
fid = fopen(fullfile(here, 'pl_interp2x_251.coe'), 'w');
fprintf(fid, '; PL 2x interpolator, 307.2 MSps, pass 0-76.8 MHz, stop 80.8 MHz (60 dB), 18-bit, 16 fractional bits\n');
fprintf(fid, 'radix=10;\ncoefdata=\n');
fprintf(fid, '%d,\n', hi(1:end-1)); fprintf(fid, '%d;\n', hi(end));
fclose(fid);

% test vectors: OTFS-like frames (M=512, N=32, ZP 40, 4-QAM), peak per component 0.7 FS, plus a full-scale burst
rng(7); M = 512; N = 32; L = 40;
X = [(sign(randn(M, N)) + 1i*sign(randn(M, N))) / sqrt(2); zeros(L, N)];
s = ifft(X, [], 2) * sqrt(N); x = s(:);
x = x(1:8192) / max(abs([real(x(1:8192)); imag(x(1:8192))])) * 0.7;
x(4001:4064) = 0.999 * sign(randn(64,1)) .* (1 + 1i);       % full-scale stretch: exercises the saturation
xi = round(x * 32767); xi = complex(max(min(real(xi), 32767), -32768), max(min(imag(xi), 32767), -32768));

% golden: zero-stuffed convolution with the integer coefficients, round half up at bit 16, saturate to 16 bits
acc = upfirdn(xi, hi, 2);                                  % exact integers (double is exact below 2^53)
rq = @(a) max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
y = complex(rq(real(acc)), rq(imag(acc)));
y = y(1:2*numel(xi));                                      % same number of samples as the RTL produces
fprintf('saturated output samples: %d\n', nnz(abs(real(y)) == 32767 | abs(imag(y)) == 32767 | real(y) == -32768 | imag(y) == -32768));

write_words(fullfile(here, 'tb_in.hex'), xi);
write_words(fullfile(here, 'tb_golden.hex'), y);
fprintf('wrote %d input words and %d golden words\n', numel(xi)/8, floor(numel(y)/8));
end

function write_words(fname, z)
% 8 samples per line, lane 7 first (MSBs) ... lane 0 last (LSBs); each lane = 4 hex Q then 4 hex I
nw = floor(numel(z)/8); fid = fopen(fname, 'w');
u = @(v) mod(v, 65536);
for k = 0:nw-1
    for l = 7:-1:0
        v = z(8*k + l + 1); fprintf(fid, '%04x%04x', u(imag(v)), u(real(v)));
    end
    fprintf(fid, '\n');
end
fclose(fid);
end
