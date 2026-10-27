% =========================================================================
% PL 2x INTERPOLATOR: DESIGN FIGURES AND PREDICTED ACPR (VALUES FOR THE THESIS)
% =========================================================================
% Frequency responses of the transmit chain, from the 153.6 MSps output of the
% modulator to the 6.144 GSPS of the RF-DAC:
%   - RF-DAC alone, interpolation by 40 (FIR1c x5, FIR2, FIR3, FIR4; PG269 v2.6, pp. 123-125);
%   - PL 2x interpolator alone (pl_interp2x/pl_interp2x_251.coe, 251 taps, 18-bit, at 307.2 MSps);
%   - PL 2x interpolator followed by the RF-DAC with interpolation by 20 (FIR1c x5, FIR2, FIR3).
% All responses are zero-phase magnitudes referred to the input band, as in tx_options.m.
%
% It also predicts the emitted PSD and the ACPR (adjacent channels of 153.6 MHz)
% of the 4-QAM test stream (31 pilot/data pairs, LFSR data) and of the same frames
% with independent random symbols, for both chains. The emitted PSD is the PSD of
% the 153.6 MSps stream (periodic) times |H(f)|^2 of the chain, which is exact for
% a cascade of interpolators. Inverse sinc and DAC sinc are not modelled (together
% flat within +-0.03 dB in the band).
%
% Output (figures/qam4/interp2x): interp2x_response.pdf, interp2x_response_zoom.pdf,
% interp2x_psd_prediction.pdf; printed table of the responses and of the ACPR.
clear; clc; close all;
%% Repository bootstrap
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); repo = otfs_here; clear otfs_here
rng(7);

fin = 153.6e6; fpl = 2*fin;

%% Filters
[fir1c, fir2, fir34] = pg269_dac_filters();
x40 = {fir1c, 5; fir2, 10; fir34, 20; fir34, 40};     % {filter, output rate / fin}
x20 = {fir1c, 5; fir2, 10; fir34, 20};                % input at 2*fin
hpl = read_coe(fullfile(repo, 'DAC_Interp_Studies', 'pl_interp2x', 'pl_interp2x_251.coe'));
hpl = hpl / sum(hpl);                                 % unit DC gain (the x2 of the interpolation is not part of the shape)
fprintf('PL interpolator: %d taps, 18-bit coefficients\n', numel(hpl));

df = 10e3; f = (-3*fin:df:3*fin).';
zp = @(h, rate) real(exp(-1i*2*pi*(f/rate) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / sum(h);
chain = @(st, f0) prod(cell2mat(cellfun(@(h, r) zp(h, r*f0), st(:,1), st(:,2), 'UniformOutput', false).'), 2);
H40 = chain(x40, fin);
Hpl = zp(hpl, fpl);
Hnew = Hpl .* chain(x20, fpl);

dB = @(H) 20*log10(abs(H) + 1e-12);
fq = [61.44 70 74 76 76.8 78 80 80.8 85 92.16] * 1e6;
pick = @(H, x) arrayfun(@(v) dB(H(abs(f - v) < df/2)), x);
fprintf('\nResponse (dB) at f (MHz):\n%-26s', ''); fprintf('%8.2f', fq/1e6); fprintf('\n');
fprintf('%-26s', 'RF-DAC 40x'); fprintf('%8.2f', pick(H40, fq)); fprintf('\n');
fprintf('%-26s', 'PL 2x alone'); fprintf('%8.2f', pick(Hpl, fq)); fprintf('\n');
fprintf('%-26s', 'PL 2x + RF-DAC 20x'); fprintf('%8.2f', pick(Hnew, fq)); fprintf('\n');
inb = abs(f) <= 76.8e6;
fprintf('Ripple in +-76.8 MHz: RF-DAC 40x %.2f dB, PL 2x + RF-DAC 20x %.4f dB (peak to peak)\n', ...
    max(dB(H40(inb))) - min(dB(H40(inb))), max(dB(Hnew(inb))) - min(dB(Hnew(inb))));
sb = f >= 80.8e6 & f <= 3*fin;
fprintf('Worst stop band above 80.8 MHz: RF-DAC 40x %.1f dB, PL 2x + RF-DAC 20x %.1f dB\n', max(dB(H40(sb))), max(dB(Hnew(sb))));

%% Test stream (as in Teo_Studies/acpr_random_vs_lfsr.m)
M = 512; N = 32; padLen = 40; padType = 'ZP';
[blocks_3d, ~, num_blocks, tx_stream_final, tx_stream_pdd] = generate_otfs_reference_signal(M, N, padLen);
t1 = helperOTFSmod(blocks_3d(:,:,1), padLen, padType);
ref1 = tx_stream_final(1:numel(t1)); g = (t1(:)' * ref1(:)) / (t1(:)' * t1(:));
a = max(abs(real(blocks_3d(:))));
pil = tx_stream_pdd(:); tx_lfsr = []; tx_rand = [];
for b = 1:num_blocks
    X = blocks_3d(:,:,b);
    tx_lfsr = [tx_lfsr; pil; g * helperOTFSmod(X, padLen, padType)]; %#ok<AGROW>
    mask = abs(X) > 0;
    R = a * (sign(randn(M, N)) + 1i*sign(randn(M, N)));
    Xr = X; Xr(mask) = R(mask);
    tx_rand = [tx_rand; pil; g * helperOTFSmod(Xr, padLen, padType)]; %#ok<AGROW>
end

%% Emitted PSD and ACPR
nfft = 16384;
psd_per = @(x) periodic_psd(x, fin, nfft, f);
S = {psd_per(tx_lfsr), psd_per(tx_rand)}; Snm = {'LFSR test sequence', 'random data'};
Hs = {H40, Hnew}; Hnm = {'RF-DAC 40x', 'PL 2x + RF-DAC 20x'};
P = @(p, mask) sum(p(mask)) * df;
fprintf('\nPredicted ACPR (dBc), adjacent channels of %.1f MHz:\n', fin/1e6);
for i = 1:2
    for k = 1:2
        p = S{k} .* abs(Hs{i}).^2;
        Pm = P(p, abs(f) <= fin/2);
        lo = 10*log10(P(p, f >= -3*fin/2 & f < -fin/2) / Pm);
        hi = 10*log10(P(p, f > fin/2 & f <= 3*fin/2) / Pm);
        % same channel width, starting after the 4 MHz transition of the PL filter (offset 157.6 MHz)
        lo4 = 10*log10(P(p, f >= -3*fin/2 - 4e6 & f < -fin/2 - 4e6) / Pm);
        hi4 = 10*log10(P(p, f > fin/2 + 4e6 & f <= 3*fin/2 + 4e6) / Pm);
        fprintf('  %-20s %-20s lower %7.1f  upper %7.1f | channels 4 MHz further out: %7.1f %7.1f\n', Hnm{i}, Snm{k}, lo, hi, lo4, hi4);
    end
end

%% Figures
FS = 14;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS, ...
    'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial');
cols = lines(3);
pos = f >= 0 & f <= 250e6;

fig1 = figure('Color', 'w', 'Position', [100 100 650 520]); hold on;
patch([0 76.8 76.8 0], [-130 -130 10 10], [0.92 0.92 0.92], 'EdgeColor', 'none', 'HandleVisibility', 'off');
plot(f(pos)/1e6, dB(H40(pos)), 'Color', cols(1,:), 'LineWidth', 1.6);
plot(f(pos)/1e6, dB(Hpl(pos)), '--', 'Color', cols(2,:), 'LineWidth', 0.8);
plot(f(pos)/1e6, dB(Hnew(pos)), 'Color', cols(3,:), 'LineWidth', 1.6);
grid on; box on; xlim([0 250]); ylim([-120 5]);
xlabel('Frequency [MHz]'); ylabel('Magnitude [dB]');
legend({'RF-DAC, interpolation by 40', 'PL interpolator (2\times, 251 taps)', 'PL 2\times + RF-DAC, interpolation by 20'}, 'Location', 'southoutside');
exportgraphics(fig1, otfs_figpath('interp2x', 'interp2x_response.pdf'), 'ContentType', 'vector');

fig2 = figure('Color', 'w', 'Position', [100 100 650 520]); hold on;
z = f >= 50e6 & f <= 90e6;
plot(f(z)/1e6, dB(H40(z)), 'Color', cols(1,:), 'LineWidth', 1.6);
plot(f(z)/1e6, dB(Hnew(z)), 'Color', cols(3,:), 'LineWidth', 1.6);
xline(61.44, ':k', 'HandleVisibility', 'off'); xline(76.8, '--k', 'HandleVisibility', 'off');
grid on; box on; xlim([50 90]); ylim([-12 1]);
xlabel('Frequency [MHz]'); ylabel('Magnitude [dB]');
legend({'RF-DAC, interpolation by 40', 'PL 2\times + RF-DAC, interpolation by 20'}, 'Location', 'southoutside');
exportgraphics(fig2, otfs_figpath('interp2x', 'interp2x_response_zoom.pdf'), 'ContentType', 'vector');

fig3 = figure('Color', 'w', 'Position', [100 100 1000 520]); hold on;
w = abs(f) <= 230.4e6; ref = mean(S{1}(abs(f) <= 50e6) .* abs(H40(abs(f) <= 50e6)).^2);
plot(f(w)/1e6, 10*log10(S{1}(w) .* abs(H40(w)).^2 / ref), 'Color', cols(1,:), 'LineWidth', 1.0);
plot(f(w)/1e6, 10*log10(S{1}(w) .* abs(Hnew(w)).^2 / ref), 'Color', cols(3,:), 'LineWidth', 1.0);
for xb = [-230.4 -76.8 76.8 230.4], xline(xb, '--', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off'); end
grid on; box on; xlim([-230.4 230.4]); ylim([-120 10]);
xlabel('Frequency [MHz]'); ylabel('Normalized PSD [dB]');
legend({'RF-DAC, interpolation by 40', 'PL 2\times + RF-DAC, interpolation by 20'}, 'Location', 'southoutside');
exportgraphics(fig3, otfs_figpath('interp2x', 'interp2x_psd_prediction.pdf'), 'ContentType', 'vector');
close all force

%% Local functions
function [fir1c, fir2, fir34] = pg269_dac_filters()
% RF-DAC interpolation filters (Gen 3), PG269 v2.6 pp. 123-125, as in tx_options.m
sym = @(h, c) [h, c, fliplr(h)];
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2  = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384);
fir34 = sym([-6,0,54,0,-254,0,1230], 2048);
end

function h = read_coe(fname)
% Coefficients of a FIR Compiler .coe file (radix 10)
txt = fileread(fname);
txt = txt(strfind(txt, 'coefdata=') + numel('coefdata='):end);
h = str2double(regexp(txt, '-?\d+', 'match'));
end

function S = periodic_psd(x, fs, nfft, f)
% Two-sided PSD of the stream at fs, extended periodically to the frequencies f
[p, fp] = pwelch(x(:), hanning(4096), 2048, nfft, fs, 'centered');
S = interp1(fp, p, mod(f + fs/2, fs) - fs/2, 'linear', 'extrap');
end
