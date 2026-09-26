% =========================================================================
% LEO DYNAMIC DOPPLER PROFILE - VISUALIZATION
% =========================================================================
% Plots the instantaneous Doppler shift of a LEO pass, both zoomed into a
% single OTFS frame (to see how much it actually drifts within one frame -
% the assumption dynamic_doppler_study.m stress-tests) and over the full
% pass (the classic S-shaped Doppler curve). Self-contained: only needs
% leo_doppler_profile.m.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

fc = 3.5e9;   % Carrier frequency (Hz), matching the other Teo_Studies scripts
H  = 700e3;   % Satellite altitude (m)

%% Plot A: Doppler drift within a single OTFS frame (centered on zenith)
M = 512; N = 32; padLen = 40; fsamp = 153.6e6;
T_frame = (M + padLen) * N / fsamp; % One OTFS frame duration (s)

t_offset = 0; % 0 = frame centered on the zenith crossing (worst-case Doppler rate)
t_frame_vec = t_offset + linspace(0, T_frame, 1000);
fd_frame = leo_doppler_profile(fc, H, t_frame_vec);

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'Doppler Drift Within One OTFS Frame', 'Color', 'w');
plot(t_frame_vec*1e6, fd_frame, 'LineWidth', 1.5);
grid on;
xlabel('Time within frame (\mus)');
ylabel('Doppler Shift (Hz)');
fprintf('Doppler drift across one %.1f us frame: %.2f Hz (%.4f%% of the frame''s Doppler resolution)\n', ...
    T_frame*1e6, range(fd_frame), 100*range(fd_frame)/(1/T_frame));

%% Plot B: Full pass Doppler profile (classic LEO S-curve)
[~, T_orbit] = leo_doppler_profile(fc, H, 0);
alpha_deg = 5; % Minimum elevation angle (deg) to define the visible arc
RE = 6371e3;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE + H)) - deg2rad(alpha_deg);
t_horizon_to_zenith = T_orbit * (theta_max / (2*pi));

t_pass = linspace(-t_horizon_to_zenith, t_horizon_to_zenith, 1000);
fd_pass = leo_doppler_profile(fc, H, t_pass);

figure('Name', 'Full-Pass LEO Doppler Profile', 'Color', 'w');
plot(t_pass, fd_pass/1e3, 'LineWidth', 2);
grid on;
xlabel('Time from zenith crossing (s)');
ylabel('Doppler Shift (kHz)');
xline(0, '--', 'Zenith', 'Color', [0.5 0.5 0.5]);
