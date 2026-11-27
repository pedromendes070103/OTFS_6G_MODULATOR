% Response of the transmit interpolation chain at the edge of the band, for the article: a lower version of
% interp2x_response_zoom.pdf of thesis_figs/interp2x_design_figs.m (left unchanged), whose filter part is copied here.
% The figure is drawn at its printed size (one column, 8.4 cm wide) with an 8 pt font.
% Output: <repo>/figures/article/interp2x_response_zoom_art.pdf
clear; close all;
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); repo = otfs_here; clear otfs_here
outDir = fullfile(repo, 'figures', 'article'); if ~exist(outDir, 'dir'), mkdir(outDir); end

fin = 153.6e6; fpl = 2*fin;
[fir1c, fir2, fir34] = pg269_dac_filters();
x40 = {fir1c, 5; fir2, 10; fir34, 20; fir34, 40};
x20 = {fir1c, 5; fir2, 10; fir34, 20};
hpl = read_coe(fullfile(repo, 'DAC_Interp_Studies', 'pl_interp2x', 'pl_interp2x_251.coe'));
hpl = hpl / sum(hpl);
df = 10e3; f = (-3*fin:df:3*fin).';
zp = @(h, rate) real(exp(-1i*2*pi*(f/rate) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / sum(h);
chain = @(st, f0) prod(cell2mat(cellfun(@(h, r) zp(h, r*f0), st(:,1), st(:,2), 'UniformOutput', false).'), 2);
H40 = chain(x40, fin);
Hnew = zp(hpl, fpl) .* chain(x20, fpl);
dB = @(H) 20*log10(abs(H) + 1e-12);

FS = 8; cols = lines(3);
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 8.4 4.0]);
ax = axes(fig); hold(ax, 'on');
z = f >= 50e6 & f <= 90e6;
plot(ax, f(z)/1e6, dB(H40(z)), 'Color', cols(1,:), 'LineWidth', 1.2);
plot(ax, f(z)/1e6, dB(Hnew(z)), 'Color', cols(3,:), 'LineWidth', 1.2);
xline(ax, 61.44, ':k', 'HandleVisibility', 'off'); xline(ax, 76.8, '--k', 'HandleVisibility', 'off');
grid(ax, 'on'); box(ax, 'on'); xlim(ax, [50 90]); ylim(ax, [-12 1]);
set(ax, 'FontSize', FS, 'FontName', 'Arial');
xlabel(ax, 'Frequency [MHz]'); ylabel(ax, 'Magnitude [dB]');
legend(ax, {'RFDC, interpolation by 40', 'PL filter + RFDC, interpolation by 20'}, 'Location', 'southwest', 'FontSize', FS - 1);
exportgraphics(fig, fullfile(outDir, 'interp2x_response_zoom_art.pdf'), 'ContentType', 'vector');
close all force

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
