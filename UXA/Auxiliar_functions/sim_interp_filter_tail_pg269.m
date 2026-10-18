function R = sim_interp_filter_tail_pg269()
%SIM_INTERP_FILTER_TAIL_PG269 Response and channel tail of the actual RF-DAC interpolation chain (Gen 3, 40x).
%   The coefficients of the DUC interpolation filters of the Gen 3/DFE RF Data Converter are published in PG269 v2.6
%   (pp. 123-125). With a 153.6 MSps input and a 6.144 GSPS DAC the interpolation is 40x: FIR1c (5x), then FIR2, FIR3
%   and FIR4 (2x each; FIR3 and FIR4 have the same coefficients). This script
%     1. gives the magnitude response of the cascade, referred to the 153.6 MHz input band;
%     2. gives the equivalent channel seen at the input rate by a receiver that keeps +-fs/2 and samples at the right
%        instant (zero-phase response; the linear-phase delay of the filters is removed, as the receiver timing does);
%     3. prints the taps of that channel around the main one and the energy left outside the channel models used by
%        the receivers of this work (one tap, four taps 0..3, two-sided window -20..39).
%   It replaces the generic 80%-passband filter of sim_interp_filter_tail.m with the coefficients of the device.
%   Result: flat up to 61.44 MHz (80% of the band), -0.81 dB at 70 MHz, -3.0 dB at 74 MHz, -6.0 dB at the edge.

fs_in = 153.6e6;
sym = @(h, c) [h, c, fliplr(h)];
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2  = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384);
fir34 = sym([-6,0,54,0,-254,0,1230], 2048);
chain = {fir1c, 5; fir2, 10; fir34, 20; fir34, 40};   % filter and the rate (x fs_in) at which it runs

% Zero-phase magnitude of the cascade on a fine grid of the input band (each filter is symmetric, so linear phase)
Nf = 2^14;
f = (-Nf/2:Nf/2-1).' / Nf * fs_in;                    % -fs_in/2 ... fs_in/2
A = ones(Nf, 1);
for k = 1:size(chain, 1)
    h = chain{k, 1}; r = chain{k, 2};
    n = (0:numel(h)-1) - (numel(h)-1)/2;              % centred taps -> real (zero-phase) response
    A = A .* real(exp(-1i*2*pi*(f/(r*fs_in)) * n) * h(:)) / sum(h);
end
R.f = f; R.A = A;

fq = [0 30 50 61.44 65 70 74 76.8] * 1e6;
fprintf('Magnitude of the 40x chain (dB re DC), referred to the 153.6 MSps input:\n');
for x = fq
    [~, i] = min(abs(f - x)); fprintf('  %6.2f MHz: %+6.2f dB\n', x/1e6, 20*log10(abs(A(i))));
end

% Equivalent channel at the input rate (receiver band-limited to +-fs_in/2, ideal timing)
c = ifftshift(ifft(ifftshift(A)));                    % taps at the input rate, main tap at the centre
c = real(c); m = Nf/2 + 1; c = c / c(m);
k = -8:8; v = c(m + k);
fprintf('\nEquivalent taps (dB rel. main tap) at delays -8..8:\n');
fprintf('%7.1f', 20*log10(abs(v) + 1e-12)); fprintf('\n signs: '); fprintf('%s ', char(43 + 2*(v < 0))); fprintf('\n');
E = sum(c.^2);
out = @(keep) 100*sqrt((E - sum(c(m + keep).^2)) / 1);
fprintf('Energy outside the main tap: EVM %.2f%% with a one-tap equalizer\n', out(0));
fprintf('Outside delays 0..3 (four-tap model): %.2f%%;  outside -20..39 (two-sided window): %.3f%%\n', out(0:3), out(-20:39));
R.taps = c; R.main = m;
end
