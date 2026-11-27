% Figures of the article, drawn at their printed size with an 8 pt font, from
%   af_symbols_4qam.mat, af_symbols_4096.mat (af_symbols.m), af_required_snr.mat (af_required_snr.m) and
%   ../thesis_figs/ntn_doppler_v3c.log (thesis_figs/ntn_doppler_v3c.m).
% Output in <repo>/figures/article:
%   const_loopback_art.pdf  - equalized loopback constellations, 4-QAM and the whole 4096-QAM (one column);
%   const_three_art.pdf     - the same two and the LEO channel at 18 dB, capture over theory (two columns);
%   leo_ber_evm_art.pdf     - BER (simulated curves with fractional Doppler, capture points) and EVM (capture and
%                             theory) versus SNR in the LEO channel (one column, two panels stacked);
%   leo_ber_evm_wide_art.pdf - the same two panels side by side (two columns).
clear; close all;
here = fileparts(mfilename('fullpath'));
outDir = fullfile(fileparts(fileparts(here)), 'figures', 'article'); if ~exist(outDir, 'dir'), mkdir(outDir); end
FS = 8; cw = 8.4; tw = 17.4;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial', ...
    'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultAxesTitleFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS - 1);
navy = [0 0.2 0.5]; red = [0.85 0 0];

%% Constellations
A = load(fullfile(here, 'af_symbols_4qam.mat')); B = load(fullfile(here, 'af_symbols_4096.mat'));
fprintf('4-QAM loopback EVM %.2f%%, 4096-QAM loopback EVM %.2f%%, LEO 18 dB capture %.2f%% theory %.2f%%\n', ...
    A.evm, B.evm, A.evmH, A.evmT);
ip4 = exp(1i*(pi/4 + (0:3)*pi/2));
for layout = 1:2
    if layout == 1, f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 cw 4.3]); np = 2;
    else, f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 tw 5.2]); np = 3; end
    tl = tiledlayout(f, 1, np, 'TileSpacing', 'compact', 'Padding', 'tight');
    ax = nexttile(tl);
    % thin ideal points on top, small enough to leave the equalized symbols visible
    plot(ax, real(A.X), imag(A.X), '.', 'Color', navy, 'MarkerSize', 2); hold(ax, 'on');
    plot(ax, real(ip4), imag(ip4), '+', 'Color', red, 'MarkerSize', 5, 'LineWidth', 0.4);
    axis(ax, [-1.2 1.2 -1.2 1.2]); axis(ax, 'square'); grid(ax, 'on'); box(ax, 'on');
    xlabel(ax, 'In-phase'); ylabel(ax, 'Quadrature'); title(ax, '(a)', 'FontWeight', 'normal');
    ax = nexttile(tl);
    % density of the symbols, so that the 64 x 64 points stay visible at print size
    e = linspace(-0.75, 0.75, 701); Hc = histcounts2(real(B.X), imag(B.X), e, e);
    imagesc(ax, e, e, log1p(Hc).'); set(ax, 'YDir', 'normal'); colormap(ax, [linspace(1, navy(1), 256).' linspace(1, navy(2), 256).' linspace(1, navy(3), 256).']);
    clim(ax, [0 0.6*max(log1p(Hc(:)))]);
    axis(ax, [-0.75 0.75 -0.75 0.75]); axis(ax, 'square'); box(ax, 'on');
    xlabel(ax, 'In-phase'); ylabel(ax, 'Quadrature'); title(ax, '(b)', 'FontWeight', 'normal');
    if np == 3
        ax = nexttile(tl);
        % capture as points, theory as contours of its density (10, 50 and 90% of the peak)
        plot(ax, real(A.Xleo_hw(:)), imag(A.Xleo_hw(:)), '.', 'Color', [0.55 0.65 0.85], 'MarkerSize', 0.5); hold(ax, 'on');
        e = linspace(-1.6, 1.6, 161); c = (e(1:end-1) + e(2:end))/2;
        Ht = histcounts2(real(A.Xleo_th(:)), imag(A.Xleo_th(:)), e, e).';
        Ht = conv2(Ht, ones(3)/9, 'same');
        contour(ax, c, c, Ht, max(Ht(:)) * [0.1 0.5 0.9], 'Color', [0.85 0.33 0.1], 'LineWidth', 0.8);
        plot(ax, real(ip4), imag(ip4), 'x', 'Color', 'k', 'MarkerSize', 6, 'LineWidth', 1);
        axis(ax, [-1.6 1.6 -1.6 1.6]); axis(ax, 'square'); grid(ax, 'on'); box(ax, 'on');
        xlabel(ax, 'In-phase'); ylabel(ax, 'Quadrature'); title(ax, '(c)', 'FontWeight', 'normal');
        h1 = plot(ax, NaN, NaN, '-', 'Color', [0.85 0.33 0.1], 'LineWidth', 0.8);
        h2 = plot(ax, NaN, NaN, '.', 'Color', [0.55 0.65 0.85], 'MarkerSize', 10);
        legend(ax, [h2 h1], {'Capture', 'Theory'}, 'Location', 'southoutside', 'Orientation', 'horizontal', 'Box', 'off');
    end
    if layout == 1, save_image(f, fullfile(outDir, 'const_loopback_art.pdf'));
    else, save_image(f, fullfile(outDir, 'const_three_art.pdf')); end
    close(f);
end

%% LEO channel: BER and EVM versus SNR
L = parse_ntn(fullfile(fileparts(here), 'thesis_figs', 'ntn_doppler_v3c.log'));
S = load(fullfile(here, 'af_required_snr.mat'));
cases = {'common', 'integer', 'terminal'};
lab = {'Common Doppler', 'Different bins per path', 'Terminal at 500 km/h'};
mk = {'o', 's', '^'}; cc = [0 0.447 0.741; 0.466 0.674 0.188; 0.85 0.325 0.098];
shifts = [0 10 20 30 50]; gr = linspace(0.15, 0.7, numel(shifts));
for layout = 1:2
    if layout == 1, f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 cw 8.2]); tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'tight');
    else, f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 tw 5.0]); tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'tight'); end
    % (a) BER
    ax = nexttile(tl); hold(ax, 'on');
    snr = 8:0.25:20; Q = @(x) 0.5*erfc(x/sqrt(2));
    hs = semilogy(ax, snr, Q(sqrt(10.^(snr/10))), 'k:', 'LineWidth', 1.1); set(ax, 'YScale', 'log');
    hsim = gobjects(1, numel(shifts));
    for i = 1:numel(shifts)
        k = find(S.frac_shifts_pct == shifts(i));
        hsim(i) = plot(ax, S.curveSNR{k}, S.curveBER{k}, '-', 'Color', gr(i)*[1 1 1], 'LineWidth', 0.9);
        xs = S.curveSNR{k}; ys = S.curveBER{k};
        if xs(end) <= 19, text(ax, xs(end) + 0.2, ys(end), sprintf('%d%%', shifts(i)), 'FontSize', FS - 2, 'Color', gr(i)*[1 1 1]*0.8);
        else, text(ax, 19.9, ys(xs == 20) * 1.8, sprintf('%d%%', shifts(i)), 'FontSize', FS - 2, 'Color', gr(i)*[1 1 1]*0.8, ...
                'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom'); end
    end
    hc = gobjects(1, 3);
    for c = 1:3
        b = L.(cases{c}).hardware.ber; b(b == 0) = NaN;
        hc(c) = plot(ax, L.snr, b, mk{c}, 'Color', cc(c, :), 'MarkerFaceColor', cc(c, :), 'MarkerSize', 4);
    end
    % legend above the two panels; the grey curves are labelled with their fractional Doppler
    text(ax, 11.8, 4e-5, 'AWGN', 'FontSize', FS - 2, 'HorizontalAlignment', 'right');
    lg = legend(ax, [hc hsim(1)], {'Capture, common Doppler', 'Capture, bins per path', 'Capture, terminal 500 km/h', 'Simulation, frac. Doppler'}, ...
        'NumColumns', 2, 'FontSize', FS - 2, 'Box', 'off'); lg.Layout.Tile = 'north';
    lg.ItemTokenSize = [10 6];
    grid(ax, 'on'); box(ax, 'on'); xlim(ax, [8 20]); ylim(ax, [1e-6 0.1]);
    set(ax, 'YTick', 10.^(-6:-1));
    xlabel(ax, 'SNR [dB]'); ylabel(ax, 'BER'); title(ax, '(a)', 'FontWeight', 'normal');
    % (b) EVM
    ax = nexttile(tl); hold(ax, 'on');
    he = gobjects(1, 3);
    for c = 1:3
        he(c) = plot(ax, L.snr, L.(cases{c}).hardware.evm, ['-' mk{c}], 'Color', cc(c, :), 'MarkerSize', 3.5, 'LineWidth', 1);
        plot(ax, L.snr, L.(cases{c}).theory.evm, '--', 'Color', 'k', 'LineWidth', 0.7);
    end
    ht = plot(ax, NaN, NaN, '--', 'Color', 'k', 'LineWidth', 0.7);
    grid(ax, 'on'); box(ax, 'on'); xlim(ax, [10 40]);
    xlabel(ax, 'SNR [dB]'); ylabel(ax, 'EVM [%]'); title(ax, '(b)', 'FontWeight', 'normal');
    hcap = plot(ax, NaN, NaN, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1);
    legend(ax, [hcap ht], {'Capture (markers as in (a))', 'Theoretical waveform'}, 'Location', 'northeast', 'FontSize', FS - 2);
    if layout == 1, exportgraphics(f, fullfile(outDir, 'leo_ber_evm_art.pdf'), 'ContentType', 'vector');
    else, exportgraphics(f, fullfile(outDir, 'leo_ber_evm_wide_art.pdf'), 'ContentType', 'vector'); end
    close(f);
end
close all force

function L = parse_ntn(file)
% RESULT lines of ntn_doppler_v3c.log
t = splitlines(fileread(file));
L = struct(); L.snr = [];
for i = 1:numel(t)
    r = regexp(t{i}, 'RESULT (\w+) \| (\w+)\s*\| SNR\s+(\d+) dB \| EVM\s+([\d.]+)% \| BER ([\d.e+-]+)', 'tokens', 'once');
    if isempty(r), continue; end
    w = r{1}; c = r{2}; s = str2double(r{3});
    if ~isfield(L, c), L.(c) = struct('hardware', struct('evm', [], 'ber', []), 'theory', struct('evm', [], 'ber', [])); end
    L.(c).(w).evm(end+1) = str2double(r{4}); L.(c).(w).ber(end+1) = str2double(r{5});
    if strcmp(w, 'hardware') && strcmp(c, 'common'), L.snr(end+1) = s; end
end
end

function save_image(f, file)
% Raster PDF at 600 dpi (as save_image of thesis_figs/gen_thesis_figs_v3c.m)
u = f.Units; f.Units = 'centimeters'; p = f.Position; f.Units = u;
set(f, 'PaperUnits', 'centimeters', 'PaperPosition', [0 0 p(3) p(4)], 'PaperSize', [p(3) p(4)]);
print(f, file, '-dpdf', '-image', '-r600');
end
