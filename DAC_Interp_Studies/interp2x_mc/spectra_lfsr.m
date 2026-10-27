% Spectra with the real test data (LFSR -> QAM -> OTFS data frames, generate_otfs_reference_signal) for 4-QAM and
% 4096-QAM: current chain (RF-DAC 40x) vs 2x interpolator (fixed point, = Model Composer) + RF-DAC 20x.
here = fileparts(mfilename('fullpath')); figdir = fullfile(here, 'figs'); if ~isfolder(figdir), mkdir(figdir); end
V = load(fullfile(here, 'mc_test_vectors.mat')); h = V.h; CF = V.CF;
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f;
fin = 153.6e6; fs4 = 4*fin;
C1 = [0.165 0.471 0.839]; C2 = [0.922 0.408 0.204];
TXT = [0.043 0.043 0.043]; TXT2 = [0.322 0.318 0.306]; GRID = [0.85 0.85 0.84]; SURF = [0.988 0.988 0.984];
rq = @(a) max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
fg = @(n) mod((0:n-1).'/n*fs4 + fs4/2, fs4) - fs4/2;
addpath('C:\OTFS_Repo');
for mode = {'qam4', 'qam4096'}
    setup_otfs(mode{1});
    [~, ~, nb, ~, ~, ~, txOut] = generate_otfs_reference_signal(512, 32, 40);
    x = txOut(:);                                                    % the 31 data frames (pilot frames left out)
    x = round(x / max(abs([real(x); imag(x)])) * 0.7 * 32767);
    a = upfirdn(x, h, 2); y = rq(real(a)) + 1i*rq(imag(a)); y = y(1:2*numel(x));
    sA = ifft(fft(upsample(x/32768, 4)) .* interp1(fr, R.R.dac.x40, fg(4*numel(x)), 'linear', 0)) * 4;
    sB = ifft(fft(upsample(y/32768, 2)) .* interp1(fr, R.R.dac.x20, fg(2*numel(y)), 'linear', 0)) * 2;
    nw = 16384; [PA, f] = pwelch(sA, hann(nw), nw/2, nw, fs4, 'centered'); PB = pwelch(sB, hann(nw), nw/2, nw, fs4, 'centered');
    r0 = mean(PA(abs(f) < 50e6)); PA = 10*log10(PA/r0); PB = 10*log10(PB/r0);
    lv = @(P, x0) mean(P(abs(f - x0) < 0.5e6));
    fq = [-76 -74 -70 70 74 76 78 80 81 85];
    fprintf('\n%s (%d data frames): dB at %s MHz\n', mode{1}, nb, mat2str(fq));
    fprintf('   current: %s\n   new:     %s\n', mat2str(round(arrayfun(@(q) lv(PA, q*1e6), fq), 1)), mat2str(round(arrayfun(@(q) lv(PB, q*1e6), fq), 1)));
    lab = struct('qam4', '4-QAM', 'qam4096', '4096-QAM');
    fig = figure('Visible', 'off', 'Color', SURF, 'Position', [100 100 900 480]);
    ax = axes(fig, 'Color', SURF, 'XColor', TXT2, 'YColor', TXT2, 'GridColor', GRID, 'GridAlpha', 1, 'FontSize', 11, 'Box', 'off');
    grid(ax, 'on'); hold(ax, 'on');
    plot(ax, f/1e6, PA, '-', 'Color', C1, 'LineWidth', 2); plot(ax, f/1e6, PB, '-', 'Color', C2, 'LineWidth', 2);
    xline(ax, [-76.8 76.8], ':', 'Color', TXT2, 'LineWidth', 1);
    xlim(ax, [-110 110]); ylim(ax, [-80 8]);
    xlabel(ax, 'Frequency relative to the carrier (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB, relative to \pm50 MHz)', 'Color', TXT);
    title(ax, sprintf('%s, LFSR test data (data frames): RF-DAC 40x vs PL 2x filter + RF-DAC 20x', lab.(mode{1})), ...
        'Color', TXT, 'FontWeight', 'normal', 'FontSize', 11);
    lg = legend(ax, {'RF-DAC 40x', 'PL 2x filter + RF-DAC 20x'}, 'Box', 'off', 'TextColor', TXT);
    lg.Position = [0.41 0.40 0.33 0.1];
    exportgraphics(fig, fullfile(figdir, sprintf('espetro_lfsr_%s.png', mode{1})), 'Resolution', 150); close(fig);
end
fprintf('figures in %s\n', figdir);
