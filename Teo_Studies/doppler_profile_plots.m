% =========================================================================
% LEO DYNAMIC DOPPLER PROFILE - VISUALIZATION
% =========================================================================
% Plots the instantaneous Doppler shift of a LEO pass, both zoomed into a
% pilot+data frame pair (to see how much it actually drifts within one
% transmission cycle - the assumption dynamic_doppler_study.m stress-tests)
% and over the full pass (the classic S-shaped Doppler curve, plus its
% rate of change). Self-contained: only needs leo_doppler_profile.m.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

fc = 3.5e9;   % Carrier frequency (Hz), matching the other Teo_Studies scripts
H  = 700e3;   % Satellite altitude (m)

%% Plot A: Doppler drift within two OTFS frames (pilot + data, from zenith)
% 2 frames because a transmission cycle is one pilot frame followed by one
% data frame (see teo_stream in main_OTFS_pipeline.m) - that pair, not a
% single frame, is the span the channel needs to stay quasi-static over.
M = 512; N = 32; padLen = 40; fsamp = 153.6e6;
T_frame = (M + padLen) * N / fsamp; % One OTFS frame duration (s)
n_frames_window = 2;
T_window = n_frames_window * T_frame;

t_offset = 0; % 0 = window starts at the zenith crossing (worst-case Doppler rate)
t_frame_vec = t_offset + linspace(0, T_window, 2000);
fd_frame = leo_doppler_profile(fc, H, t_frame_vec);

[fd_max, idx_max] = max(fd_frame);
[fd_min, idx_min] = min(fd_frame);
doppler_span_hz = fd_max - fd_min; % Worst-case Doppler swing (y_max - y_min) across the window

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'Doppler Drift Within Two OTFS Frames', 'Color', 'w');
plot(t_frame_vec*1e6, fd_frame, 'LineWidth', 1.5, 'Color', [0 0.4470 0.7410]);
hold on;
yline(fd_max, ':', sprintf('max = %.2f Hz', fd_max), 'Color', [0.5 0.5 0.5]);
yline(fd_min, ':', 'Color', [0.5 0.5 0.5]);
plot(t_frame_vec([idx_max idx_min])*1e6, [fd_max fd_min], 'o', 'MarkerFaceColor', [0.8500 0.3250 0.0980], ...
    'MarkerEdgeColor', 'none', 'HandleVisibility', 'off');
text(t_frame_vec(idx_min)*1e6, fd_min, sprintf('min = %.2f Hz  ', fd_min), ...
    'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'Color', [0.5 0.5 0.5]);
text(mean(t_frame_vec([idx_max idx_min]))*1e6, (fd_max+fd_min)/2, ...
    sprintf('  \\DeltaDoppler = %.2f Hz', doppler_span_hz), 'FontWeight', 'bold', 'FontSize', 14);
hold off;
grid on;
xlabel('Time within window (\mus)');
ylabel('Doppler Shift (Hz)');
exportgraphics(gcf, otfs_figpath('reference_model', 'doppler_frame_drift.pdf'), 'ContentType', 'vector');

fprintf('Doppler drift across %d frames (%.1f us): %.2f Hz (max-min), %.4f%% of one frame''s Doppler resolution\n', ...
    n_frames_window, T_window*1e6, doppler_span_hz, 100*doppler_span_hz/(1/T_frame));

%% Plot B: Full pass Doppler shift and Doppler rate (classic LEO S-curve)
% Doppler rate is the numerical derivative d(fd)/dt of the shift profile -
% leo_doppler_profile.m only returns the shift itself, not its rate.
[~, T_orbit] = leo_doppler_profile(fc, H, 0);
alpha_deg = 5; % Minimum elevation angle (deg) to define the visible arc
RE = 6371e3;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE + H)) - deg2rad(alpha_deg);
t_horizon_to_zenith = T_orbit * (theta_max / (2*pi));

t_pass = linspace(-t_horizon_to_zenith, t_horizon_to_zenith, 2000);
fd_pass = leo_doppler_profile(fc, H, t_pass);
rate_pass = gradient(fd_pass, t_pass); % Hz/s

figure('Name', 'Full-Pass LEO Doppler Profile and Rate', 'Color', 'w', 'Position', [100 100 600 420]);
yyaxis left
h_fd = plot(t_pass, fd_pass/1e3, 'LineWidth', 2, 'Color', [0 0.4470 0.7410]);
ylabel('Doppler frequency (kHz)');
set(gca, 'YColor', [0 0.4470 0.7410]);

yyaxis right
h_rate = plot(t_pass, rate_pass, '--', 'LineWidth', 1.5, 'Color', [0.8500 0.3250 0.0980]);
ylabel('Doppler Rate (Hz/s)');
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

% Align both y-axes: round limits/ticks, same number of intervals on both sides,
% so the grid lines coincide and each curve fills most of the height.
n_int = 4;
[lo_l, hi_l] = nice_axis(fd_pass/1e3, n_int);
[lo_r, hi_r] = nice_axis(rate_pass, n_int);
yyaxis left;  ylim([lo_l hi_l]); yticks(linspace(lo_l, hi_l, n_int+1));
yyaxis right; ylim([lo_r hi_r]); yticks(linspace(lo_r, hi_r, n_int+1));

grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline(0, ':', 'Zenith (Max Doppler Rate)', 'Color', [0.3 0.3 0.3], 'LabelVerticalAlignment', 'bottom');
xlabel('Time relative to the zenith (s)');
legend([h_fd h_rate], {'Doppler frequency', 'Doppler rate'}, ...
    'Location', 'southoutside', 'Orientation', 'horizontal');

exportgraphics(gcf, otfs_figpath('reference_model', 'doppler_curve.pdf'), 'ContentType', 'vector');

[~, idx_max_rate] = max(abs(rate_pass));
fprintf('Max Doppler rate: %.2f Hz/s at t = %.2f s from zenith (t_offset=0 in the frame-drift study above targets this point)\n', ...
    rate_pass(idx_max_rate), t_pass(idx_max_rate));
if abs(t_pass(idx_max_rate)) > range(t_pass)*0.02
    warning('Max |Doppler rate| is not at zenith (t=0) - check the model.');
end

function [lo, hi] = nice_axis(v, n)
% Smallest 'round' step (1, 2, 2.5, 5 x 10^k) giving n equal intervals that cover v.
    r = max(v) - min(v);
    e0 = floor(log10(r/n));
    steps = sort(reshape([1 2 2.5 5]' * 10.^(e0-1:e0+2), 1, []));
    for st = steps
        lo = floor(min(v)/st) * st;
        hi = lo + n*st;
        if hi >= max(v), return; end
    end
end
