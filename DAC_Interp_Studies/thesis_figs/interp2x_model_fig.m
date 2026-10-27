function interp2x_model_fig()
%INTERP2X_MODEL_FIG Figure of the Model Composer model of the interpolation filter (Interp2x, final version v3c).
%   Opens a copy of DAC_Interp_Studies/interp2x_mc/interp2x_ip_v3c.slx (load_system only, the original is not
%   touched), prints the Interp2x subsystem at 400 dpi and crops the white margins:
%   <repo>/figures/interp2x/interp2x_mc_model.png.
%   Run with HDI_APPROOT set to the Model Composer folder (see interp2x_mc/mc_env.m).
here = fileparts(mfilename('fullpath')); mc = fullfile(fileparts(here), 'interp2x_mc');
addpath(mc); mc_env;
src = fullfile(mc, 'interp2x_ip_v3c.slx');
tmp = fullfile(tempdir, 'interp2x_fig'); if ~isfolder(tmp), mkdir(tmp); end
mdl = 'interp2x_ip_v3c_fig'; cp = fullfile(tmp, [mdl '.slx']);
if bdIsLoaded(mdl), close_system(mdl, 0); end
copyfile(src, cp, 'f'); fileattrib(cp, '+w');
assignin('base', 'T_sim', 1/(153.6e6/8));
V = load(fullfile(mc, 'mc_test_vectors.mat')); assignin('base', 'h_interp', V.h / 2^V.CF);
load_system(cp);
out = fullfile(fileparts(fileparts(here)), 'figures', 'interp2x'); if ~isfolder(out), mkdir(out); end
dut = [mdl '/Interp2x'];
% only the appearance of the copy changes: smaller port labels on the two FIR blocks, so that they do not overlap
for p = {'I', 'Q'}, set_param([dut '/fir_' p{1}], 'FontSize', 6); end
raw = fullfile(tmp, 'interp2x_mc_model_raw.png');
print(['-s' dut], '-dpng', '-r400', raw);
close_system(mdl, 0);
% crop the white margins of the page
I = imread(raw); ink = any(I < 245, 3);
r = find(any(ink, 2)); c = find(any(ink, 1)); m = 20;
I = I(max(1, r(1) - m):min(end, r(end) + m), max(1, c(1) - m):min(end, c(end) + m), :);
f = fullfile(out, 'interp2x_mc_model.png'); imwrite(I, f);
fprintf('Figure: %s (%d x %d pixels)\n', f, size(I, 2), size(I, 1));
end
