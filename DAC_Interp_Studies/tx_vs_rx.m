function tx_vs_rx()
% Current RF-DAC 40x vs PL 2x filter (pass to 76.8, 4 MHz transition) + RF-DAC 20x, seen by a NON-ideal receiver
% at 153.6 MS/s: anti-alias filter with a raised-cosine transition (lets part of 76.8-fx alias), sampling phase
% phi not locked, then FFT-ramp timing correction at 153.6 MS/s (as pratic_demod). Error after the best
% linear equalizer with taps -20..39 (two-sided model, genie LS) and with 1 tap.
rng(1);
fin = 153.6e6; M = 512; N = 32; L = 40;
sym = @(h, c) [h, c, fliplr(h)];
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2  = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384);
fir34 = sym([-6,0,54,0,-254,0,1230], 2048);
x = [];
for k = 1:4
    X = [(sign(randn(M, N)) + 1i*sign(randn(M, N))) / sqrt(2); zeros(L, N)];
    s = ifft(X, [], 2) * sqrt(N); x = [x; s(:)]; %#ok<AGROW>
end
[n, fo, ao, w] = firpmord([76.8e6, 80.8e6], [1 0], [1e-3 1e-3], 2*fin); h = firpm(n + mod(n,2), fo, ao, w); h = 2*h/sum(h);
yA = chain(x, [], {fir1c,5; fir2,2; fir34,2; fir34,2});
yB = chain(x, h,  {fir1c,5; fir2,2; fir34,2});
fprintf('%-28s %-7s | %-22s | %-22s\n', 'receiver filter', 'phase', 'current 40x: 1 tap / -20..39', 'PL 2x + 20x: 1 tap / -20..39');
for rx = {[76.8 76.8], [72 82], [70 85], [66 88]}
    for phi = [0 0.25 0.5]
        [a1, a2] = rxerr(yA, x, rx{1}*1e6, phi); [b1, b2] = rxerr(yB, x, rx{1}*1e6, phi);
        fprintf('RC %5.1f -> %5.1f MHz        %5.2f   | %6.2f%% / %6.3f%%       | %6.2f%% / %6.3f%%\n', rx{1}, phi, a1, a2, b1, b2);
    end
end
end

function y = chain(x, h, st)
y = x;
if ~isempty(h), n0 = numel(y); y = upfirdn(y, h, 2); y = y((numel(h)-1)/2 + (1:2*n0)); end
for k = 1:size(st, 1)
    hk = st{k,1}; Lk = st{k,2}; n0 = numel(y);
    y = upfirdn(y, hk/sum(hk)*Lk, Lk); y = y((numel(hk)-1)/2 + (1:Lk*n0));
end
end

function [e1, e2] = rxerr(y, x, rc, phi)
fs = 6.144e9; R = 40; Ly = numel(y);
f = (0:Ly-1).'/Ly*fs; f(f >= fs/2) = f(f >= fs/2) - fs; a = abs(f);
G = double(a <= rc(1));
if rc(2) > rc(1), t = a > rc(1) & a < rc(2); G(t) = 0.5*(1 + cos(pi*(a(t) - rc(1))/(rc(2) - rc(1)))); end
yr = ifft(fft(y) .* G);
off = round(phi*R); z = yr(1 + off : R : end); z = z(1:numel(x)-1);
% timing correction at 153.6 MS/s by FFT ramp (advance by phi)
nz = numel(z); fz = [0:ceil(nz/2)-1, -floor(nz/2):-1].' / nz;
z = ifft(fft(z) .* exp(-1i*2*pi*fz*off/R));
xx = x(1:nz);
cut = 300; idx = (cut:nz-cut).';
g = (xx(idx)' * z(idx)) / (xx(idx)' * xx(idx));
e1 = 100*norm(z(idx) - g*xx(idx)) / norm(g*xx(idx));
D = -39:20; A = zeros(numel(idx), numel(D));              % z[n] = sum_d c_d x[n-d], d in -20..39
for k = 1:numel(D), A(:, k) = xx(idx - D(k)); end
D = -20:39; for k = 1:numel(D), A(:, k) = xx(idx - D(k)); end
c = A \ z(idx);
e2 = 100*norm(z(idx) - A*c) / norm(A*c);
end
