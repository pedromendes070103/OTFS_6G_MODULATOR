% Trade-off: power left outside +-76.8 MHz vs what the receiver loses, for different placements of the 2x
% interpolator transition band. Chain = PL filter (60 dB, 18-bit) + RF-DAC 20x; receiver with a clean cut at
% +-76.8 MHz, ideal timing. Metrics:
%   out76.8 / out78.8 / out80.8 : power outside +-f relative to the power inside +-76.8 MHz
%   ISI 1 tap / 4 taps / 60 taps : chain error left by a channel model with that many taps (no noise)
%   MMSE@36dB : best possible error of a linear receiver with perfect knowledge of the chain at SNR 36 dB (shows the
%              information destroyed by attenuating the band edge; the noise alone gives 1.58%)
%   DSP(MC) : DSP48E2 of the Model Composer implementation (8 outputs per 38.4 MHz cycle, I and Q)
here = fileparts(mfilename('fullpath'));
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f; Hd20 = R.R.dac.x20;
fin = 153.6e6; fpl = 2*fin; N0 = 10^(-36/10);
cases = {'76.8 -> 80.8 (atual, "fora")', 76.8, 80.8; '76.8 -> 78.8 ("fora", mais estreito)', 76.8, 78.8; ...
         '75.8 -> 77.8 (centrado em 76.8)', 75.8, 77.8; '74.8 -> 78.8 (centrado, Nyquist)', 74.8, 78.8; ...
         '75.8 -> 76.8 ("dentro", 1 MHz)', 75.8, 76.8; '74.8 -> 76.8 ("dentro", 2 MHz)', 74.8, 76.8; ...
         '72.8 -> 76.8 ("dentro", 4 MHz)', 72.8, 76.8};
df = 25e3; f = (-2*fin:df:2*fin-df).';
fprintf('%-38s %5s %6s | %8s %8s %8s | %7s %7s %7s | %8s\n', 'transicao (MHz)', 'coef', 'DSP', 'out76.8', 'out78.8', 'out80.8', ...
    'ISI1', 'ISI4', 'ISI60', 'MMSE36');
for k = 1:size(cases, 1)
    fp = cases{k,2}*1e6; fs_ = cases{k,3}*1e6;
    [n, fo, ao, w] = firpmord([fp fs_], [1 0], [1e-3 1e-3], fpl); n = n + mod(n, 2);
    h = firpm(n, fo, ao, w); h = 2*h/sum(h); h = round(h*2^16)/2^16;
    Hp = real(exp(-1i*2*pi*(f/fpl) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / 2;
    H = Hp .* interp1(fr, Hd20, f, 'linear', 0);
    P = abs(H).^2; in = abs(f) < fin/2;
    po = @(x) 10*log10(sum(P(abs(f) >= x)) / sum(P(in)));
    fb = f >= -fin/2 & f < fin/2; Hb = H(fb); m = nnz(fb)/2 + 1;
    c = real(ifftshift(ifft(ifftshift(Hb)))); [~, im] = max(abs(c)); c = c / c(im); E = sum(c.^2);
    isi = @(keep) 100*sqrt(max(E - sum(c(im + keep).^2), 0) / 1);
    mmse = 100*sqrt(mean(N0 ./ (abs(Hb).^2 / mean(abs(Hb).^2) + N0)));
    dsp = 8 * ceil(ceil(numel(h)/2)/2) * 2;
    fprintf('%-38s %5d %6d | %8.1f %8.1f %8.1f | %6.2f%% %6.2f%% %6.2f%% | %7.2f%%\n', cases{k,1}, numel(h), dsp, ...
        po(76.8e6), po(78.8e6), po(80.8e6), isi(0), isi(0:3), isi(-20:39), mmse);
end
% reference: current chain (RF-DAC 40x)
H = R.R.dac.x40; H = interp1(fr, H, f, 'linear', 0); P = abs(H).^2; in = abs(f) < fin/2;
po = @(x) 10*log10(sum(P(abs(f) >= x)) / sum(P(in)));
Hb = H(f >= -fin/2 & f < fin/2); c = real(ifftshift(ifft(ifftshift(Hb)))); [~, im] = max(abs(c)); c = c/c(im); E = sum(c.^2);
isi = @(keep) 100*sqrt(max(E - sum(c(im + keep).^2), 0));
fprintf('%-38s %5s %6s | %8.1f %8.1f %8.1f | %6.2f%% %6.2f%% %6.2f%% | %7.2f%%\n', 'atual: RF-DAC 40x', '-', '0', po(76.8e6), po(78.8e6), ...
    po(80.8e6), isi(0), isi(0:3), isi(-20:39), 100*sqrt(mean(N0 ./ (abs(Hb).^2 / mean(abs(Hb).^2) + N0))));
