function tx_timedomain()
% Time-domain check of the PL 2x interpolator + RF-DAC 20x versus the current RF-DAC 40x, with OTFS frames
% (M=512, N=32, ZP 40, random 4-QAM), 18-bit coefficients. Receiver: ideal brickwall +-76.8 MHz, symbol-instant
% sampling, no equalizer (one complex gain) -> error = what the chain alone adds.
rng(1);
fin = 153.6e6; M = 512; N = 32; L = 40; nF = 6;
sym = @(h, c) [h, c, fliplr(h)];
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2  = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384);
fir34 = sym([-6,0,54,0,-254,0,1230], 2048);

% OTFS frames: X (M x N) with ZP rows, IFFT along Doppler, time = delay-major per Doppler column
x = [];
for k = 1:nF
    X = (sign(randn(M, N)) + 1i*sign(randn(M, N))) / sqrt(2);
    X = [X; zeros(L, N)]; %#ok<AGROW>
    s = ifft(X, [], 2) * sqrt(N);
    x = [x; s(:)]; %#ok<AGROW>
end
x = x / max(abs([real(x); imag(x)])) * 0.7;   % peak per component 0.7 FS like the hardware

q = @(h, b) round(h / max(abs(h)) * (2^(b-1) - 1)) / (2^(b-1) - 1) * max(abs(h));
fpl = 2*fin;
% sweep of the "pass to 76.8 MHz" design: transition width w, stopband A
fprintf('Sweep of PL 2x designs (pass edge 76.8 MHz), 18-bit coefficients:\n');
fprintf('%6s %4s | %5s %8s %8s | %8s %8s | %8s %8s | %7s %7s\n', 'w MHz', 'A', 'taps', 'DSP@307', 'DSP@19.2', ...
    'stop dB', 'ripple', 'EVMchain', 'out77dBc', 'PAPR4', 'peakPL');
best = struct();
for w = [2 4 6 8 12 16]*1e6
    for A = [50 60]
        [n, fo, ao, wt] = firpmord([76.8e6, 76.8e6 + w], [1 0], [1e-3 10^(-A/20)], fpl);
        n = n + mod(n, 2); h = firpm(n, fo, ao, wt); h = 2*h/sum(h); hq = q(h, 18);
        [e, o, papr, pk, st, rp] = run_chain(x, hq, fir1c, fir2, fir34, fin);
        fprintf('%6.0f %4d | %5d %8d %8d | %8.1f %8.3f | %7.3f%% %8.1f | %6.2f %7.3f\n', w/1e6, A, numel(h), ...
            2*ceil(numel(h)/4), 32*ceil(numel(h)/4), st, rp, e, o, papr, pk);
        if w == 4e6 && A == 60, best.h = hq; end
    end
end
[e, o, papr, pk] = run_chain(x, [], fir1c, fir2, fir34, fin);
fprintf('%-31s | %8s %8s | %7.3f%% %8.1f | %6.2f %7.3f\n', 'current RF-DAC 40x', '', '', e, o, papr, pk);
fprintf('(input PAPR at 1e-4, 153.6 MSps: %.2f dB)\n', papr_db(x));
end

function [evm, out, papr, pk, st, rp] = run_chain(x, h, fir1c, fir2, fir34, fin)
st = NaN; rp = NaN;
if isempty(h)
    y = x; r = fin; stages = {fir1c,5; fir2,2; fir34,2; fir34,2}; pk = 1;
else
    y = upfirdn(x, h, 2); y = y((numel(h)-1)/2 + (1:2*numel(x))); r = 2*fin;
    pk = max(abs([real(y); imag(y)])) / max(abs([real(x); imag(x)]));   % peak growth at the AXIS
    stages = {fir1c,5; fir2,2; fir34,2};
    Hh = freqz(h/sum(h)*1, 1, 2^16, r, 'whole'); fH = (0:2^16-1).'/2^16*r; fH(fH >= r/2) = fH(fH >= r/2) - r;
    st = 20*log10(max(abs(Hh(abs(fH) > 80.8e6 & abs(fH) <= r/2))));   % stopband (valid for w = 4)
    rp = max(abs(20*log10(abs(Hh(abs(fH) <= 76.8e6)))));
end
for k = 1:size(stages, 1)
    hk = stages{k,1}; Lk = stages{k,2};
    n0 = numel(y); y = upfirdn(y, hk / sum(hk) * Lk, Lk); y = y((numel(hk)-1)/2 + (1:Lk*n0)); r = r*Lk;
end
% y at 6.144 GSPS, aligned with x (zero-phase stages)
fs = r; Ly = numel(y);
Y = fft(y); f = (0:Ly-1).'/Ly*fs; f(f >= fs/2) = f(f >= fs/2) - fs;
P = abs(Y).^2; out = 10*log10(sum(P(abs(f) >= fin/2)) / sum(P(abs(f) < fin/2)));
papr = papr_db(y);
Y(abs(f) >= fin/2) = 0; yb = ifft(Y);
R = round(fs/fin); z = yb(1:R:end); z = z(1:numel(x));
g = (z' * x) / (x' * x); e = z - g*x;
cut = 2000; e = e(cut:end-cut); xx = x(cut:end-cut);
evm = 100*sqrt(mean(abs(e).^2) / mean(abs(g*xx).^2));
end

function p = papr_db(y)
pw = abs(y).^2; pw = sort(pw / mean(pw), 'descend');
p = 10*log10(pw(ceil(1e-4*numel(pw))));
end
