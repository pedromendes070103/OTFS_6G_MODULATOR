% LEO channel scenarios applied to the 4-QAM capture, for the article (one column, two panels stacked,
% same size and style as leo_ber_evm_art.pdf of af_plots.m).
%   Data: ntn_scenarios_capture.log (ntn_scenarios_capture.m) and af_required_snr.mat (af_required_snr.m).
%   Output: <repo>/figures/article/leo_scenarios_art.pdf
clear; close all;
here = fileparts(mfilename('fullpath'));
outDir = fullfile(fileparts(fileparts(here)), 'figures', 'article');
if ~exist(outDir, 'dir'), mkdir(outDir); end
FS = 8; cw = 8.4;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial', ...
    'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultAxesTitleFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS - 1);

% RESULT lines of ntn_scenarios_capture.log
t = splitlines(fileread(fullfile(here, 'ntn_scenarios_capture.log')));
C = struct(); snr = [];
for i = 1:numel(t)
    r = regexp(t{i}, 'RESULT (hardware|theory) \| (\w+)\s*\| SNR\s+(\d+) dB \| EVM\s+([\d.]+)% \| BER ([\d.e+-]+)', 'tokens', 'once');
    if isempty(r), continue; end
    if ~isfield(C, r{2}), C.(r{2}) = struct('hardware', struct('evm', [], 'ber', []), 'theory', struct('evm', [], 'ber', [])); end
    C.(r{2}).(r{1}).evm(end+1) = str2double(r{4}); C.(r{2}).(r{1}).ber(end+1) = str2double(r{5});
    if strcmp(r{1}, 'hardware') && strcmp(r{2}, 'reference'), snr(end+1) = str2double(r{3}); end %#ok<AGROW>
end
S = load(fullfile(here, 'af_required_snr.mat'));

cases = {'reference', 'train', 'scene', 'spread'};
lab = {'Capture, common Doppler', 'Capture, train 500 km/h', 'Capture, car and aircraft', 'Capture, train with spread'};
mk = {'o', '^', 's', 'd'}; cc = [0 0.447 0.741; 0.85 0.325 0.098; 0.466 0.674 0.188; 0.494 0.184 0.556];
shifts = [0 10 20 30 50]; gr = linspace(0.15, 0.7, numel(shifts));

f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 cw 8.2], 'Visible', 'off');
tl = tiledlayout(f, 2, 1, 'TileSpacing', 'compact', 'Padding', 'tight');
% (a) BER
ax = nexttile(tl); hold(ax, 'on');
sn = 8:0.25:20; Q = @(x) 0.5*erfc(x/sqrt(2));
semilogy(ax, sn, Q(sqrt(10.^(sn/10))), 'k:', 'LineWidth', 1.1); set(ax, 'YScale', 'log');
hsim = gobjects(1, numel(shifts));
for i = 1:numel(shifts)
    k = find(S.frac_shifts_pct == shifts(i));
    hsim(i) = plot(ax, S.curveSNR{k}, S.curveBER{k}, '-', 'Color', gr(i)*[1 1 1], 'LineWidth', 0.9);
    xs = S.curveSNR{k}; ys = S.curveBER{k};
    if xs(end) <= 19, text(ax, xs(end) + 0.2, ys(end), sprintf('%d%%', shifts(i)), 'FontSize', FS - 2, 'Color', gr(i)*[1 1 1]*0.8);
    else, text(ax, 19.9, ys(xs == 20) * 1.8, sprintf('%d%%', shifts(i)), 'FontSize', FS - 2, 'Color', gr(i)*[1 1 1]*0.8, ...
            'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom'); end
end
hc = gobjects(1, numel(cases));
for c = 1:numel(cases)
    b = C.(cases{c}).hardware.ber; b(b == 0) = NaN;
    if c == 4, fc = 'none'; ms = 5.5; else, fc = cc(c, :); ms = 4; end % hollow, so the train markers stay visible
    hc(c) = plot(ax, snr, b, mk{c}, 'Color', cc(c, :), 'MarkerFaceColor', fc, 'MarkerSize', ms, 'LineWidth', 0.9);
end
text(ax, 11.8, 4e-5, 'AWGN', 'FontSize', FS - 2, 'HorizontalAlignment', 'right');
lg = legend(ax, [hc hsim(1)], [lab, {'Simulation, frac. Doppler'}], 'NumColumns', 2, 'FontSize', FS - 2, 'Box', 'off');
lg.Layout.Tile = 'north'; lg.ItemTokenSize = [10 6];
grid(ax, 'on'); box(ax, 'on'); xlim(ax, [8 20]); ylim(ax, [1e-6 0.1]); set(ax, 'YTick', 10.^(-6:-1));
xlabel(ax, 'SNR [dB]'); ylabel(ax, 'BER'); title(ax, '(a)', 'FontWeight', 'normal');
% (b) EVM
ax = nexttile(tl); hold(ax, 'on');
for c = 1:numel(cases)
    plot(ax, snr, C.(cases{c}).hardware.evm, ['-' mk{c}], 'Color', cc(c, :), 'MarkerSize', 3.5, 'LineWidth', 1);
    plot(ax, snr, C.(cases{c}).theory.evm, '--', 'Color', 'k', 'LineWidth', 0.7);
end
ht = plot(ax, NaN, NaN, '--', 'Color', 'k', 'LineWidth', 0.7);
hcap = plot(ax, NaN, NaN, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1);
grid(ax, 'on'); box(ax, 'on'); xlim(ax, [10 40]);
xlabel(ax, 'SNR [dB]'); ylabel(ax, 'EVM [%]'); title(ax, '(b)', 'FontWeight', 'normal');
legend(ax, [hcap ht], {'Capture (markers as in (a))', 'Theoretical waveform'}, 'Location', 'northeast', 'FontSize', FS - 2);
exportgraphics(f, fullfile(outDir, 'leo_scenarios_art.pdf'), 'ContentType', 'vector');
close(f);
for c = 1:numel(cases)
    k = find(snr == 18); k15 = find(snr == 15);
    fprintf('%-10s 18 dB: capture %.2f%% theory %.2f%% | BER 15 dB %.2e | 40 dB %.2f%%\n', cases{c}, ...
        C.(cases{c}).hardware.evm(k), C.(cases{c}).theory.evm(k), C.(cases{c}).hardware.ber(k15), C.(cases{c}).hardware.evm(end));
end
