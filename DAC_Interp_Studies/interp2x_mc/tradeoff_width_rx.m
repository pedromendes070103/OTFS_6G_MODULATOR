% Is a 2 MHz transition (503 coef., ~2016 DSP in Model Composer) worth it against the 4 MHz one (251 coef., ~1008)?
% Equivalent channel seen at 153.6 MS/s with correct timing, for different receive filters: the part of the
% 76.8-80.8 MHz strip that the receive filter lets through aliases onto the opposite band edge.
%   Heq(f) = sum_k H(f - k fs) G(f - k fs), |f| < fs/2 ;  noise folded the same way through |G|^2.
% Metrics: chain error left by 1 / 4 (0..3) / 60 (-20..39) taps, and the best linear receiver at SNR 36 dB.
here = fileparts(mfilename('fullpath'));
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f;
fin = 153.6e6; fpl = 2*fin; N0 = 10^(-36/10);
df = 12.5e3; f = (-3*fin:df:3*fin-df).'; fb = f >= -fin/2 & f < fin/2; fbv = f(fb);
tx = struct('name', {}, 'H', {});
for w = [4 2]
    [n, fo, ao, wt] = firpmord([76.8e6 76.8e6 + w*1e6], [1 0], [1e-3 1e-3], fpl); n = n + mod(n, 2);
    h = firpm(n, fo, ao, wt); h = 2*h/sum(h); h = round(h*2^16)/2^16;
    Hp = real(exp(-1i*2*pi*(f/fpl) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / 2;
    tx(end+1) = struct('name', sprintf('interp. 2x, %d MHz (%d coef.)', w, numel(h)), 'H', Hp .* interp1(fr, R.R.dac.x20, f, 'linear', 0)); %#ok<SAGROW>
end
tx(end+1) = struct('name', 'atual, RF-DAC 40x', 'H', interp1(fr, R.R.dac.x40, f, 'linear', 0));
rc = @(a, b) (abs(f) <= a) + (abs(f) > a & abs(f) < b) .* 0.5 .* (1 + cos(pi*(abs(f) - a)/(b - a)));
rx = {'corte limpo +-76.8 (software a >=200 MS/s)', double(abs(f) < fin/2) + 0.5*(abs(abs(f) - fin/2) < df/2); ...
      'RC 75 -> 79 MHz', rc(75e6, 79e6); 'RC 74 -> 80 MHz', rc(74e6, 80e6); ...
      'RC 72 -> 82 MHz', rc(72e6, 82e6); 'RC 70 -> 85 MHz', rc(70e6, 85e6)};
fprintf('%-34s %-44s | %7s %7s %7s | %7s\n', 'transmissor', 'filtro do recetor', '1 tap', '4 taps', '60 taps', 'MMSE36');
for i = 1:numel(tx)
    for j = 1:size(rx, 1)
        HG = tx(i).H .* rx{j, 2}; G2 = rx{j, 2}.^2;
        Heq = zeros(nnz(fb), 1); Nf = zeros(nnz(fb), 1);
        for k = -2:2
            Heq = Heq + interp1(f, HG, fbv + k*fin, 'linear', 0);
            Nf = Nf + interp1(f, G2, fbv + k*fin, 'linear', 0);
        end
        c = real(ifftshift(ifft(ifftshift(Heq)))); [~, im] = max(abs(c)); c = c / c(im); E = sum(c.^2);
        isi = @(keep) 100*sqrt(max(E - sum(c(im + keep).^2), 0));
        S = abs(Heq).^2 / mean(abs(Heq).^2); Nn = N0 * Nf / mean(Nf(abs(fbv) < 50e6));
        mm = 100*sqrt(mean(Nn ./ (S + Nn)));
        fprintf('%-34s %-44s | %6.2f%% %6.2f%% %6.2f%% | %6.2f%%\n', tx(i).name, rx{j, 1}, isi(0), isi(0:3), isi(-20:39), mm);
    end
end
