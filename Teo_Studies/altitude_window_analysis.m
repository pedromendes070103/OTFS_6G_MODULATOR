% =========================================================================
% OTFS LEO ALTITUDE OPERATING WINDOW - FRACTIONAL DOPPLER TOLERANCE
% =========================================================================
% Extends doppler_frac_study.m's worst-case Doppler index calculation
% (same v_radial_max-at-min-elevation formula, unchanged) across a range
% of satellite altitudes H, to find:
%   1) the altitude H0 where the continuous Doppler index k_d(H) aligns
%      exactly with an integer DD grid bin (zero fractional leakage);
%   2) the local sensitivity depsilon/dH near H0;
%   3) the altitude window around H0 that keeps the fractional Doppler
%      offset within a given tolerance (e.g. the 2%/8% BER/EVM-derived
%      limits from doppler_frac_study.m's Figure, at 16/18 dB).
%
% This does not change or duplicate the channel/grid logic used elsewhere
% - it reuses exactly the same worst-case Doppler formula as
% doppler_frac_study.m (radial velocity at the minimum elevation angle),
% only evaluated at multiple altitudes instead of a single fixed one.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

%% Grid and scenario parameters (must match doppler_frac_study.m / Table 3.4)
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40;
alpha_deg = 5;   % Minimum elevation angle (deg) defining the visible arc

G_grav = 6.6743e-11;
M_e = 5.9722e24;
RE = 6371e3;
c = 299792458;   % physconst('LightSpeed')

T = (M+padLen)/(M*df);   % One OTFS symbol duration (T_sym)
doppler_res = 1/(N*T);   % Grid Doppler resolution, Delta_nu (independent of H)

%% Reference point: the altitude used throughout this work (700 km)
H_ref = 700e3;
kd_ref = doppler_index(H_ref, fc, c, RE, alpha_deg, doppler_res, G_grav, M_e);
target_bin = round(kd_ref);

fprintf('Reference altitude H_ref = %.0f km\n', H_ref/1e3);
fprintf('k_d(H_ref) = %.4f -> nearest integer grid bin = %d\n', kd_ref, target_bin);
fprintf('epsilon(H_ref) = %+.4f (%.2f%%)\n\n', kd_ref-target_bin, 100*(kd_ref-target_bin));

%% Sweep altitude to locate the zero-leakage alignment point H0
Hs = (600:0.2:1000)*1e3;   % 600-1000 km, 200 m resolution
kd_H = arrayfun(@(H) doppler_index(H, fc, c, RE, alpha_deg, doppler_res, G_grav, M_e), Hs);
eps_H = kd_H - target_bin;

[~, ix0] = min(abs(eps_H));
H0 = Hs(ix0);
fprintf('Alignment altitude for k_d = %d exactly: H0 = %.2f km (k_d = %.5f)\n', ...
    target_bin, H0/1e3, kd_H(ix0));

%% Local sensitivity depsilon/dH at H0 (central finite difference)
dH = 1e3; % 1 km
slope = (doppler_index(H0+dH, fc, c, RE, alpha_deg, doppler_res, G_grav, M_e) - ...
         doppler_index(H0-dH, fc, c, RE, alpha_deg, doppler_res, G_grav, M_e)) / (2*dH);
fprintf('Local sensitivity: depsilon/dH = %.6e per m (%.4f%% per km)\n\n', slope, slope*1000*100);

%% Altitude window for the BER/EVM-derived fractional Doppler tolerances
% (2% @ 16 dB and 8% @ 18 dB, read from doppler_frac_study.m's Fig. 3.21)
tolerances = [0.02 0.08];
fprintf('%-6s | %-8s | %-22s\n', 'Tol.', '+/- (km)', 'Window (km)');
fprintf('-------|----------|------------------------\n');
for tol = tolerances
    dHtol = tol/abs(slope);
    fprintf('%4.0f%%  | %7.2f  | [%.1f, %.1f]\n', ...
        tol*100, dHtol/1e3, (H0-dHtol)/1e3, (H0+dHtol)/1e3);
end

fprintf('\nAt the reference H_ref = %.0f km: epsilon = %+.4f (%.2f%% of an %.0f%%-tolerance budget)\n', ...
    H_ref/1e3, kd_ref-target_bin, 100*abs(kd_ref-target_bin), 8);

%% Plot: fractional Doppler offset vs. altitude, with tolerance bands
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'LEO Altitude Operating Window', 'Color', [1 1 1]);
plot(Hs/1e3, eps_H*100, 'LineWidth', 2, 'Color', [0 0.4470 0.7410], 'DisplayName', 'Fractional Doppler offset \epsilon(H)');
hold on;
yline(0, ':', 'Color', [0.4 0.4 0.4], 'HandleVisibility', 'off');
xline(H0/1e3, '--', sprintf('H_0 = %.0f km (k_d=%d)', H0/1e3, target_bin), ...
    'Color', [0.3 0.3 0.3], 'LabelVerticalAlignment', 'bottom', 'HandleVisibility', 'off');
colors = [0.4660 0.6740 0.1880; 0.8500 0.3250 0.0980];
labels = {'2%% (16 dB)', '8%% (18 dB)'};
for i = 1:numel(tolerances)
    tol = tolerances(i);
    yline(tol*100, ':', 'Color', colors(i,:), 'LineWidth', 1.2, 'DisplayName', labels{i});
    yline(-tol*100, ':', 'Color', colors(i,:), 'LineWidth', 1.2, 'HandleVisibility', 'off');
end
plot(H_ref/1e3, (kd_ref-target_bin)*100, 'o', 'MarkerFaceColor', [0.6350 0.0780 0.1840], ...
    'MarkerEdgeColor', 'none', 'MarkerSize', 7, 'DisplayName', sprintf('H_{ref} = %.0f km', H_ref/1e3));
hold off;
grid on;
xlabel('Satellite altitude H [km]');
ylabel('Fractional Doppler offset \epsilon [%]');
legend('Location', 'best', 'FontSize',10);
xlim([Hs(1) Hs(end)]/1e3);

exportgraphics(gcf, otfs_figpath('reference_model', 'altitude_window_analysis.pdf'), 'ContentType', 'vector');
fprintf('\nPlot saved as "altitude_window_analysis.pdf"\n');

%% Helper function
function kd = doppler_index(H, fc, c, RE, alpha_deg, doppler_res, G_grav, M_e)
    v_ms = sqrt((G_grav*M_e)/(RE+H));
    T_orbit = (2*pi*(RE+H))/v_ms;
    theta_max = acos(RE*cos(deg2rad(alpha_deg))/(RE+H)) - deg2rad(alpha_deg);
    SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
    v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit))/SU_max;
    fd = (v_radial_max*fc)/c;
    kd = fd/doppler_res;
end
