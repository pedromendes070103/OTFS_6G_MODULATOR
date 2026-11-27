% Thesis figures of the scenario study, drawn from saved results (written to <repo>/figures/qam4/uxa_v3c):
%  1) otfs_vs_ofdm_scenarios.pdf: BER against SNR, OTFS (solid) and OFDM (dashed), from leo_otfs_vs_ofdm_snr.mat
%  2) UXA_LEO_scenarios_v3c.pdf: BER and EVM against SNR of the four 3.5 GHz scenarios injected on the capture,
%     from ntn_scenarios_capture.log, with the simulated fractional-Doppler curves (af_required_snr.mat)
here = fileparts(mfilename('fullpath')); outd = fullfile(fileparts(fileparts(here)), 'figures', 'qam4', 'uxa_v3c'); if ~exist(outd, 'dir'), mkdir(outd); end
FS = 10; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesFontName', 'Arial', 'DefaultTextFontName', 'Arial');
% ---- 1
L = load(fullfile(here, 'leo_otfs_vs_ofdm_snr.mat'));
fg = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 10], 'Visible', 'off');
cl = [0 0.447 0.741; 0.85 0.325 0.098; 0.466 0.674 0.188; 0.494 0.184 0.556]; mk = {'o', '^', 's', 'd'};
ids = L.S(:,1); h = gobjects(0); lab = {};
for si = 1:numel(ids)
    r = L.R.(ids{si}); fl = 1 ./ r.bits;
    h(end+1) = semilogy(L.SNRs, max(r.otfs.ber, fl), ['-' mk{si}], 'Color', cl(si,:), 'LineWidth', 1.5, 'MarkerFaceColor', cl(si,:)); hold on; %#ok<SAGROW>
    lab{end+1} = ['OTFS, ' r.name]; %#ok<SAGROW>
    h(end+1) = semilogy(L.SNRs, max(r.ofdm.ber, fl), ['--' mk{si}], 'Color', cl(si,:), 'LineWidth', 1.2); %#ok<SAGROW>
    lab{end+1} = ['OFDM, ' r.name]; %#ok<SAGROW>
end
yline(1e-5, ':k', 'LineWidth', 1); grid on; xlabel('SNR [dB]'); ylabel('BER'); ylim([1e-6 0.02]); xlim([10 24]);
lg = legend(h, lab, 'Location', 'northoutside', 'FontSize', FS - 1, 'NumColumns', 2); lg.Box = 'off';
exportgraphics(fg, fullfile(outd, 'otfs_vs_ofdm_scenarios.pdf'), 'ContentType', 'vector'); close(fg);
% ---- 2
run_capture_fig(here, outd, FS);

function run_capture_fig(here, outd, FS)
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
labs = {'Terminal still (reference)', 'Train, 500 km/h', 'Car and aircraft as reflectors', 'Train, Doppler spread'};
mk = {'o', '^', 's', 'd'}; cc = [0 0.447 0.741; 0.85 0.325 0.098; 0.466 0.674 0.188; 0.494 0.184 0.556];
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 7.5], 'Visible', 'off');
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact', 'Padding', 'tight');
ax = nexttile(tl); hold(ax, 'on'); set(ax, 'YScale', 'log');
sn = 8:0.25:20; Q = @(x) 0.5*erfc(x/sqrt(2));
semilogy(ax, sn, Q(sqrt(10.^(sn/10))), 'k:', 'LineWidth', 1.1);
shifts = [0 10 20 30 50]; gr = linspace(0.15, 0.7, numel(shifts)); hs = gobjects(1, numel(shifts));
for i = 1:numel(shifts)
    k = find(S.frac_shifts_pct == shifts(i));
    hs(i) = plot(ax, S.curveSNR{k}, S.curveBER{k}, '-', 'Color', gr(i)*[1 1 1], 'LineWidth', 0.9);
    xs = S.curveSNR{k}; ys = S.curveBER{k};
    if xs(end) <= 19, text(ax, xs(end) + 0.2, ys(end), sprintf('%d%%', shifts(i)), 'FontSize', FS - 2, 'Color', gr(i)*[1 1 1]*0.8); end
end
hc = gobjects(1, 4);
for c = 1:4
    b = C.(cases{c}).hardware.ber; b(b == 0) = NaN;
    hc(c) = plot(ax, snr, b, mk{c}, 'Color', cc(c, :), 'MarkerFaceColor', cc(c, :), 'MarkerSize', 5);
end
grid(ax, 'on'); box(ax, 'on'); xlim(ax, [8 20]); ylim(ax, [1e-6 0.1]); set(ax, 'YTick', 10.^(-6:-1));
xlabel(ax, 'SNR [dB]'); ylabel(ax, 'BER'); title(ax, '(a)', 'FontWeight', 'normal');
lg = legend(ax, [hc hs(1)], [labs, {'Simulation, fractional Doppler'}], 'NumColumns', 3, 'FontSize', FS - 2, 'Box', 'off');
lg.Layout.Tile = 'north';
ax = nexttile(tl); hold(ax, 'on');
for c = 1:4
    plot(ax, snr, C.(cases{c}).hardware.evm, ['-' mk{c}], 'Color', cc(c, :), 'MarkerSize', 4, 'LineWidth', 1);
    plot(ax, snr, C.(cases{c}).theory.evm, '--', 'Color', 'k', 'LineWidth', 0.7);
end
hcap = plot(ax, NaN, NaN, '-', 'Color', [0.4 0.4 0.4], 'LineWidth', 1); ht = plot(ax, NaN, NaN, '--k', 'LineWidth', 0.7);
grid(ax, 'on'); box(ax, 'on'); xlim(ax, [10 40]); xlabel(ax, 'SNR [dB]'); ylabel(ax, 'EVM [%]'); title(ax, '(b)', 'FontWeight', 'normal');
legend(ax, [hcap ht], {'Capture (markers as in (a))', 'Theoretical waveform'}, 'Location', 'northeast', 'FontSize', FS - 2);
exportgraphics(f, fullfile(outd, 'UXA_LEO_scenarios_v3c.pdf'), 'ContentType', 'vector'); close(f);
end
