% Spectra of the current transmit chain (RF-DAC 40x) and of the new one (2x interpolator of interp2x_tb, bit-exact
% fixed-point model, + RF-DAC 20x). Random OTFS frames (the LFSR test data is not flat at the band edges).
% Writes PNG figures to .\figs and prints the levels at the frequencies of interest.
here = fileparts(mfilename('fullpath')); figdir = fullfile(here, 'figs'); if ~isfolder(figdir), mkdir(figdir); end
V = load(fullfile(here, 'mc_test_vectors.mat')); h = V.h; CF = V.CF;
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f;
fin = 153.6e6; fs4 = 4*fin;
C1 = [0.165 0.471 0.839]; C2 = [0.922 0.408 0.204];          % palette slots 1 (blue) and 2 (orange)
TXT = [0.043 0.043 0.043]; TXT2 = [0.322 0.318 0.306]; GRID = [0.85 0.85 0.84]; SURF = [0.988 0.988 0.984];

% random OTFS frames, 16-bit like the hardware (peak per component 0.7 FS)
rng(11); nF = 24; X = [(sign(randn(512, 32*nF)) + 1i*sign(randn(512, 32*nF))) / sqrt(2); zeros(40, 32*nF)];
x = []; for b = 1:nF, z = ifft(X(:, (b-1)*32 + (1:32)), [], 2) * sqrt(32); x = [x; z(:)]; end %#ok<AGROW>
x = round(x / max(abs([real(x); imag(x)])) * 0.7 * 32767);

% new chain: fixed-point interpolator (same arithmetic as the Model Composer model) -> 307.2 MSps int16
rq = @(a) max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
a = upfirdn(x, h, 2); y307 = rq(real(a)) + 1i*rq(imag(a)); y307 = y307(1:2*numel(x));
% to 614.4 MSps through the RF-DAC chains (responses from the PG269 coefficients)
toFs4 = @(s, L, Hd) ifft(fft(upsample(s, L)) .* interp1(fr, Hd, freqgrid(numel(s)*L, fs4), 'linear', 0)) * L;
sA = toFs4(x / 32768, 4, R.R.dac.x40);                       % current: 153.6 MSps -> RF-DAC 40x
sB = toFs4(y307 / 32768, 2, R.R.dac.x20);                    % new: 307.2 MSps -> RF-DAC 20x
nw = 16384; [PA, f] = pwelch(sA, hann(nw), nw/2, nw, fs4, 'centered'); PB = pwelch(sB, hann(nw), nw/2, nw, fs4, 'centered');
ref = mean(PA(abs(f) < 50e6)); PA = 10*log10(PA/ref); PB = 10*log10(PB/ref);

lv = @(P, x0) mean(P(abs(abs(f) - x0) < 0.3e6));
fprintf('%-30s', 'MHz'); fq = [50 61.44 70 74 76 76.8 78 80 81 85 92.16 100 150]; fprintf('%8.2f', fq); fprintf('\n');
fprintf('%-30s', 'current (RF-DAC 40x), dB'); fprintf('%8.2f', arrayfun(@(q) lv(PA, q*1e6), fq)); fprintf('\n');
fprintf('%-30s', 'new (interp2x + 20x), dB'); fprintf('%8.2f', arrayfun(@(q) lv(PB, q*1e6), fq)); fprintf('\n');
pw = @(P, lo, hi) 10*log10(sum(10.^(P(abs(f) >= lo & abs(f) < hi)/10)) / sum(10.^(P(abs(f) < 76.8e6)/10)));
fprintf('power outside +-76.8 MHz: current %.1f dBc, new %.1f dBc; outside +-80.8 MHz: current %.1f dBc, new %.1f dBc\n', ...
    pw(PA, 76.8e6, 307e6), pw(PB, 76.8e6, 307e6), pw(PA, 80.8e6, 307e6), pw(PB, 80.8e6, 307e6));

% ---------- figure 1: emitted spectrum, +-200 MHz ----------
fig = newfig(SURF); ax = newax(fig, SURF, TXT2, GRID);
plot(ax, f/1e6, PA, '-', 'Color', C1, 'LineWidth', 2); plot(ax, f/1e6, PB, '-', 'Color', C2, 'LineWidth', 2);
xline(ax, [-76.8 76.8], ':', 'Color', TXT2, 'LineWidth', 1);
xlim(ax, [-200 200]); ylim(ax, [-90 8]);
xlabel(ax, 'Frequency relative to the carrier (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB, relative to \pm50 MHz)', 'Color', TXT);
title(ax, 'Emitted spectrum: RF-DAC 40x vs PL 2x filter + RF-DAC 20x', 'Color', TXT, 'FontWeight', 'normal');
lg = legend(ax, {'RF-DAC 40x', 'PL 2x filter + RF-DAC 20x'}, 'Box', 'off', 'TextColor', TXT);
lg.Position = [0.41 0.42 0.33 0.1];   % empty area inside the band, below 0 dB
text(ax, 78, 4, '\pm76.8 MHz', 'Color', TXT2, 'FontSize', 10);
exportgraphics(fig, fullfile(figdir, 'espetro_emitido.png'), 'Resolution', 150); close(fig);

% ---------- figure 2: band edge zoom ----------
fig = newfig(SURF); ax = newax(fig, SURF, TXT2, GRID);
plot(ax, f/1e6, PA, '-', 'Color', C1, 'LineWidth', 2); plot(ax, f/1e6, PB, '-', 'Color', C2, 'LineWidth', 2);
xline(ax, 76.8, ':', 'Color', TXT2, 'LineWidth', 1); xline(ax, 80.8, ':', 'Color', TXT2, 'LineWidth', 1);
xlim(ax, [55 95]); ylim(ax, [-70 3]);
xlabel(ax, 'Frequency (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB)', 'Color', TXT);
title(ax, 'Ponta da banda (lado positivo)', 'Color', TXT, 'FontWeight', 'normal');
legend(ax, {'RF-DAC 40x', 'PL 2x filter + RF-DAC 20x'}, 'Location', 'southwest', 'Box', 'off', 'TextColor', TXT);
text(ax, 77.1, 1.2, '76,8', 'Color', TXT2, 'FontSize', 10); text(ax, 81.1, 1.2, '80,8', 'Color', TXT2, 'FontSize', 10);
exportgraphics(fig, fullfile(figdir, 'espetro_ponta_banda.png'), 'Resolution', 150); close(fig);

% ---------- figure 3: what a receiver at 153.6 MS/s with a clean cut sees ----------
cutdec = @(s) decim4(s, fs4, fin);
rA = cutdec(sA); rB = cutdec(sB);
nw2 = 4096; [QA, f2] = pwelch(rA, hann(nw2), nw2/2, nw2, fin, 'centered'); QB = pwelch(rB, hann(nw2), nw2/2, nw2, fin, 'centered');
r2 = mean(QA(abs(f2) < 50e6)); QA = 10*log10(QA/r2); QB = 10*log10(QB/r2);
fig = newfig(SURF); ax = newax(fig, SURF, TXT2, GRID);
plot(ax, f2/1e6, QA, '-', 'Color', C1, 'LineWidth', 2); plot(ax, f2/1e6, QB, '-', 'Color', C2, 'LineWidth', 2);
xlim(ax, [-76.8 76.8]); ylim(ax, [-10 2]);
xlabel(ax, 'Frequency (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB)', 'Color', TXT);
title(ax, 'Seen by a receiver at 153.6 MS/s (clean cut at \pm76.8 MHz)', 'Color', TXT, 'FontWeight', 'normal');
legend(ax, {'RF-DAC 40x: edges attenuated (-6 dB at \pm76.8 MHz)', 'PL filter: flat up to \pm76.8 MHz'}, 'Location', 'south', 'Box', 'off', 'TextColor', TXT);
exportgraphics(fig, fullfile(figdir, 'espetro_no_recetor.png'), 'Resolution', 150); close(fig);
fprintf('receiver view at +-74 MHz: current %.2f dB, new %.2f dB; at +-76 MHz: current %.2f dB, new %.2f dB\n', ...
    mean(QA(abs(abs(f2) - 74e6) < 0.3e6)), mean(QB(abs(abs(f2) - 74e6) < 0.3e6)), mean(QA(abs(abs(f2) - 76e6) < 0.4e6)), mean(QB(abs(abs(f2) - 76e6) < 0.4e6)));

% ---------- figure 4: Model Composer simulation vs fixed-point model ----------
S = load(fullfile(here, 'run_sim_check_out.mat'));
w0 = S.w0; lat = 71; n = size(S.Y, 1) - lat - 50;
mc = reshape(S.Y(lat + (1:n), :).', [], 1); md = reshape(V.W_out(2*(w0-1) + (1:n), :).', [], 1);
fprintf('Model Composer vs model over %d samples: max |difference| = %g LSB\n', numel(mc), max(abs(mc - md)));
fig = newfig(SURF); ax = newax(fig, SURF, TXT2, GRID);
k = 2001:2096; stem(ax, k-1, real(md(k)), 'Color', C1, 'LineWidth', 2, 'Marker', 'o', 'MarkerSize', 8);
plot(ax, k-1, real(mc(k)), 'x', 'Color', C2, 'LineWidth', 2, 'MarkerSize', 9);
xlabel(ax, 'Output sample (307.2 MSps)', 'Color', TXT); ylabel(ax, 'I component (LSB)', 'Color', TXT);
title(ax, sprintf('Model Composer simulation vs reference model (largest difference: %g LSB in %d samples)', max(abs(mc - md)), numel(mc)), ...
    'Color', TXT, 'FontWeight', 'normal', 'FontSize', 10);
legend(ax, {'Reference model (MATLAB)', 'Model Composer (interp2x\_tb)'}, 'Location', 'southwest', 'Box', 'off', 'TextColor', TXT);
exportgraphics(fig, fullfile(figdir, 'model_composer_vs_modelo.png'), 'Resolution', 150); close(fig);
fprintf('figures in %s\n', figdir);

function f = freqgrid(n, fs)
f = (0:n-1).'/n*fs; f(f >= fs/2) = f(f >= fs/2) - fs;
end
function r = decim4(s, fs, fin)
F = fft(s); f = freqgrid(numel(s), fs); F(abs(f) >= fin/2) = 0; z = ifft(F); r = z(1:round(fs/fin):end);
end
function fig = newfig(SURF)
fig = figure('Visible', 'off', 'Color', SURF, 'Position', [100 100 900 480]);
end
function ax = newax(fig, SURF, TXT2, GRID)
ax = axes(fig, 'Color', SURF, 'XColor', TXT2, 'YColor', TXT2, 'GridColor', GRID, 'GridAlpha', 1, 'FontSize', 11, 'Box', 'off');
grid(ax, 'on'); hold(ax, 'on');
end
