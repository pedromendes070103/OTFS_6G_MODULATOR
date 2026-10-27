function papr_v3c()
%PAPR_V3C PAPR (CCDF of the instantaneous power) of the data frames of the transmitted waveform, with the interpolation
%   filter of the PL (final build, Interp2x v3c), as Teo_Studies/papr_measurement.m but with the final captures:
%     - reference waveform (LFSR test sequence) at 153.6 MSps (1x) and at the output of the filter (307.2 MSps, 2x,
%       quantized coefficients), for 4-QAM and 4096-QAM;
%     - the same frames with independent random symbols, oversampled by 4 (closer to the analog peaks);
%     - CP-OFDM with 512 subcarriers and random 4-QAM (1x and 4x), as a reference with the same sample rate;
%     - the data frames of the UXA captures at 192 MSps (C:\OTFS_Repo\captures_interp\V3C\ATEN0DB, IF bandwidth
%       153.6 MHz), resampled at the symbol instants with the final timing of gen_thesis_figs_v3c (1x).
%   Also the peak of each I/Q component and the rms power of the data frames relative to the full scale of fix16_15,
%   with the digital gain of each build (1.5 for 4-QAM, 2 for 4096-QAM).
%   Output: papr_v3c.log (lines RESULT) and <repo>/figures/interp2x/papr_ccdf_v3c.pdf.
here = fileparts(mfilename('fullpath')); di = fileparts(here); rep = fileparts(di);
addpath(rep); addpath(fullfile(di, 'temporizacao'));
diary(fullfile(here, 'papr_v3c.log')); diary on
rng(3);
M = 512; N = 32; padLen = 40; padType = 'ZP'; OS = 4; probs = [1e-2 1e-3 1e-4];
V = load(fullfile(di, 'interp2x_mc', 'mc_test_vectors.mat')); h = V.h(:) / 2^V.CF;
% final timing of the 192 MSps captures (gen_thesis_figs_v3c_<mod>.log: refinement line)
cap = struct('mode', {'qam4', 'qam4096'}, 'lbl', {'4-QAM', '4096-QAM'}, 'file', {'4_QAM\iq_192.mat', '4096_QAM\iq_192.mat'}, ...
    'ppm', {-0.9306, -0.9305}, 'tau0', {-0.1834, -0.4812}, 'gain', {1.5, 2});
res = struct('name', {}, 'papr', {}, 'peak', {}, 'x', {});
for c = 1:numel(cap)
    setup_otfs(cap(c).mode); addpath(fullfile(di, 'temporizacao'));
    clear generate_otfs_reference_signal helperOTFSmod; rehash;
    if strcmp(cap(c).mode, 'qam4')
        [blocks_3d, ~, nb, ~, ~, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
        a = max(abs(real(blocks_3d(:)))); randSym = @() a * (sign(randn(M, N)) + 1i*sign(randn(M, N)));
    else
        [blocks_3d, ~, nb, ~, ~, ~, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
        lev = unique(abs(real(blocks_3d(abs(real(blocks_3d)) > 0)))); lev = [-flipud(lev(:)); lev(:)];
        randSym = @() lev(randi(numel(lev), M, N)) + 1i*lev(randi(numel(lev), M, N));
    end
    fl = size(tx, 1); lbl = cap(c).lbl; g = cap(c).gain;
    % test sequence at 1x and at the output of the filter (data frames only, each filtered with its neighbours)
    x1 = tx(:);
    up = zeros(2*numel(x1), 1); up(1:2:end) = x1;
    x2 = ifft(fft(up) .* fft([h; zeros(numel(up) - numel(h), 1)]));       % periodic, as the transmitted sequence
    res(end+1) = mk(['OTFS ' lbl ', test sequence (1x)'], x1, probs);              %#ok<AGROW>
    res(end+1) = mk(['OTFS ' lbl ', test sequence, PL filter (2x)'], x2, probs);   %#ok<AGROW>
    % random symbols, oversampled by 4
    t1 = helperOTFSmod(blocks_3d(:, :, 1), padLen, padType); sc = (t1(:)' * tx(:, 1)) / (t1(:)' * t1(:));
    xr = zeros(fl, nb);
    for b = 1:nb
        X = blocks_3d(:, :, b); R = randSym(); mk0 = abs(X) > 0; X(mk0) = R(mk0);
        xr(:, b) = sc * helperOTFSmod(X, padLen, padType);
    end
    res(end+1) = mk(['OTFS ' lbl ', random data (4x)'], resample(xr(:), OS, 1), probs);   %#ok<AGROW>
    % full-scale figures with the digital gain of the build
    pc = @(x) max(max(abs(real(x))), max(abs(imag(x))));
    fprintf('RESULT %s | gain %.1f | peak I/Q component: %.3f FS (1x), %.3f FS (PL filter) | rms of the data frames %.1f dBFS (complex)\n', ...
        lbl, g, g*pc(x1), g*pc(x2), 20*log10(g*rms(x2)));
    % measured
    S = load(fullfile('C:\OTFS_Repo\captures_interp\V3C\ATEN0DB', cap(c).file)); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
    Yn = resample_at_symbols(Y, 192e6, cap(c).ppm, cap(c).tau0, 'method', 'fft', 'cut', true);
    rxn = Yn / rms(Yn); ha = zeros(nb, 1); hp = ha;
    for i = 1:nb, [ha(i), hp(i)] = corrMag(rxn, tx(:, i)); end
    valid = find(hp > 0.25 & ha + fl <= numel(Yn));
    xm = zeros(fl, numel(valid));
    for vi = 1:numel(valid), xm(:, vi) = Yn(ha(valid(vi)) + (1:fl)); end
    res(end+1) = mk(sprintf('OTFS %s, measured (%d frames, 1x)', lbl, numel(valid)), xm(:), probs);   %#ok<AGROW>
    if strcmp(cap(c).mode, 'qam4')
        nsym = 2000; Ncp = 36;
        Sx = (sign(randn(M, nsym)) + 1i*sign(randn(M, nsym))) / sqrt(2);
        o = ifft(Sx) * sqrt(M); o = [o(end-Ncp+1:end, :); o];
        res(end+1) = mk('CP-OFDM 512, random 4-QAM (1x)', o(:), probs);                    %#ok<AGROW>
        res(end+1) = mk('CP-OFDM 512, random 4-QAM (4x)', resample(o(:), OS, 1), probs);   %#ok<AGROW>
    end
end
fprintf('\nPAPR (dB) exceeded with probability P (power relative to the mean of the data frames)\n');
fprintf('%-48s %8s %8s %8s %8s\n', 'Signal', 'P=1e-2', 'P=1e-3', 'P=1e-4', 'max');
for k = 1:numel(res)
    fprintf('RESULT %-48s %8.2f %8.2f %8.2f %8.2f\n', res(k).name, res(k).papr, res(k).peak);
end
% figure
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', 11);
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 11], 'Visible', 'off');
sel = {'OTFS 4-QAM, test sequence, PL filter (2x)', 'OTFS 4-QAM, random data (4x)', 'OTFS 4-QAM, measured', ...
       'OTFS 4096-QAM, test sequence, PL filter (2x)', 'OTFS 4096-QAM, measured', 'CP-OFDM 512, random 4-QAM (4x)'};
st = {'-', '--', ':', '-', ':', '-.'}; cl = [0 0.2 0.5; 0 0.2 0.5; 0 0.2 0.5; 0.85 0.33 0.1; 0.85 0.33 0.1; 0.3 0.3 0.3];
hold on;
for s = 1:numel(sel)
    k = find(startsWith({res.name}, sel{s}), 1);
    p = sort(res(k).x); cc = 1 - (0:numel(p)-1).'/numel(p);
    plot(10*log10(p), cc, st{s}, 'Color', cl(s, :), 'LineWidth', 1.6, 'DisplayName', res(k).name);
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]); xlim([0 13]);
xlabel('Instantaneous power above the mean [dB]'); ylabel('CCDF'); legend('Location', 'northeast');
out = fullfile(rep, 'figures', 'interp2x'); if ~isfolder(out), mkdir(out); end
exportgraphics(f, fullfile(out, 'papr_ccdf_v3c.pdf'), 'ContentType', 'vector'); close(f);
diary off
end

function r = mk(name, x, probs)
p = abs(x(:)).^2; p = p / mean(p); ps = sort(p, 'descend'); n = numel(ps);
papr = zeros(size(probs)); for i = 1:numel(probs), papr(i) = 10*log10(ps(max(1, round(probs(i)*n)))); end
r = struct('name', name, 'papr', papr, 'peak', 10*log10(ps(1)), 'x', p);
end

function [a, m] = corrMag(rx, blk)
L = length(blk); r = abs(rx); r = r - mean(r);
cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0; e = sqrt(e); e(e==0) = 1;
t = abs(blk); t = t - mean(t); c = filter(flipud(t), 1, r); c = c(L:end);
[m, idx] = max(abs(c) ./ (e * norm(t))); a = idx - 1;
end
