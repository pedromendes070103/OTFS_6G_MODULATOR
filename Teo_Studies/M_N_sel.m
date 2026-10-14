%% System and channel parameters
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
B_MHz     = 153.6;    % Total bandwidth (MHz)
M_current = 512;      % Currently selected M (marked in the results table)
N_current = 32;       % Currently selected N (marked in the results table)
fc_GHz    = 3.5;      % Carrier frequency (GHz)

% Doppler the grid is sized for
%   'total'    : the uncompensated common Doppler of the satellite (the case of the thesis);
%                the maximum shift must span at least 9 Doppler bins.
%   'residual' : the common Doppler is pre-compensated by the terminal from its GNSS position and
%                the ephemeris (3GPP TS 38.300), and the grid is sized for what remains (residual of
%                the pre-compensation plus the differential Doppler of the terminal and scatterers):
%                this must stay below eps_max of a Doppler bin, the fractional Doppler that the
%                reference receiver tolerates (Section 4.1.2: about 20% at 18 dB, 10% with margin).
doppler_mode = 'total';
fd_res_Hz    = 1.6e3;  % residual Doppler to support in 'residual' mode (1.6 kHz: terminal at 500 km/h)
eps_max      = 0.2;    % tolerated fractional Doppler in 'residual' mode

% Orbital parameters, used to derive the worst-case Doppler shift
G  = 6.6743e-11;      % Gravitational constant
M_e = 5.9722e24;      % Earth mass (kg)
RE  = 6371e3;         % Earth radius (m)
H   = 700e3;          % Satellite altitude (m)
c   = 3e8;            % Speed of light (m/s)

max_delay_ns = 250;   % Maximum expected physical delay spread (ns)

v_kmh = sqrt((G * M_e) / (RE + H)) * 3.6;  % Circular orbital velocity
v_ms  = v_kmh * (1000 / 3600);
fc    = fc_GHz * 1e9;

% Maximum Doppler shift (Hz): NOT v_ms*fc/c (that assumes the full orbital
% velocity is radial, which a satellite passing overhead never achieves -
% see leo_doppler_profile.m/doppler_profile_plots.m). The true worst case,
% for an observer directly below the orbital plane, is the radial-velocity
% component at the edge of the visible arc (min. elevation alpha_deg).
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H)) / v_ms;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd = fc * (v_radial_max / c);              % Maximum Doppler shift (Hz)

%% Bandwidth and zero-padding
B         = B_MHz * 1e6;
fsamp     = B;
delay_res = 1 / B;

% Auto-size the ZP length from the max delay spread, rounded up to a multiple of 8
padLen_min = ceil((max_delay_ns * 1e-9) / delay_res);
padLen = ceil(padLen_min / 8) * 8;
if padLen == 0, padLen = 8; end   % Minimum hardware padding

%% Candidate grid dimensions
M_vec = 2.^(3:12);   % 8 to 4096
N_vec = 2.^(3:12);   % 8 to 4096
[M_grid, N_grid] = meshgrid(M_vec, N_vec);

%% Performance metrics for every (M, N) combination
df_grid             = B ./ M_grid;
T_sym_grid          = (M_grid + padLen) ./ fsamp;
T_frame_grid        = N_grid .* T_sym_grid;
doppler_res_grid    = 1 ./ T_frame_grid;
eff_grid            = (M_grid ./ (M_grid + padLen)) * 100;
max_doppler_cov     = 1 ./ (2 * T_sym_grid);
ratio_doppler_grid  = fd ./ doppler_res_grid;   % Doppler bins available across fd

%% Validity constraints
cond_eff   = eff_grid >= 90;           % ZP overhead below 10%
if strcmp(doppler_mode, 'residual')
    fd_grid = fd_res_Hz;                % Doppler that the grid has to handle
    cond_bins = doppler_res_grid >= fd_res_Hz / eps_max;   % residual below eps_max of a bin
else
    fd_grid = fd;
    cond_bins = ratio_doppler_grid >= 9;                   % at least 9 Doppler bins across fd
end
cond_frame = df_grid > 2 * fd_grid;    % Subcarrier spacing large enough vs. Doppler
cond_cov   = max_doppler_cov >= fd_grid; % Doppler coverage reaches the shift to support
cond_res   = T_frame_grid <= 1e-3;     % Frame duration within the 1 ms latency ceiling
cond_leak  = true;                     % Placeholder: Doppler-rate leakage constraint disabled

valid_region = cond_eff & cond_frame & cond_cov & cond_res & cond_bins & cond_leak;

%% Extract, sort and tabulate the valid combinations
valid_M      = M_grid(valid_region);
valid_N      = N_grid(valid_region);
valid_eff    = round(eff_grid(valid_region), 2);
valid_tframe = round(T_frame_grid(valid_region) * 1e6, 2);          % us
valid_maxcov = round(max_doppler_cov(valid_region) / 1e3, 1);       % kHz
valid_dres   = round(doppler_res_grid(valid_region) / 1e3, 3);      % kHz
valid_bins   = round(ratio_doppler_grid(valid_region), 3);

[valid_M, sort_idx] = sort(valid_M);
valid_N      = valid_N(sort_idx);
valid_eff    = valid_eff(sort_idx);
valid_tframe = valid_tframe(sort_idx);
valid_maxcov = valid_maxcov(sort_idx);
valid_dres   = valid_dres(sort_idx);
valid_bins   = valid_bins(sort_idx);

chosen = repmat("", numel(valid_M), 1);
chosen(valid_M == M_current & valid_N == N_current) = "<-- Chosen";

resultsTable = table(valid_M, valid_N, valid_eff, valid_tframe, valid_maxcov, valid_dres, valid_bins, chosen, ...
    'VariableNames', {'M', 'N', 'Efficiency_pct', 'T_frame_us', 'MaxDopplerCov_kHz', 'DopplerRes_kHz', 'DopplerBins', 'Chosen'});

%% Display results
if strcmp(doppler_mode, 'residual')
    fprintf('\nGrid sized for a residual Doppler of %.2f kHz (common %.2f kHz pre-compensated), tolerance %.0f%% of a bin\n', fd_res_Hz/1e3, fd/1e3, 100*eps_max);
else
    fprintf('\nGrid sized for the uncompensated common Doppler of %.2f kHz (at least 9 bins)\n', fd/1e3);
end
fprintf('\nValid OTFS parameter combinations: %d found\n\n', height(resultsTable));
if isempty(resultsTable)
    fprintf('No configuration satisfies all the defined hardware and channel constraints.\n');
else
    disp(resultsTable);
end

% Also save the table as a CSV so it can be opened outside MATLAB (Excel, etc.)
writetable(resultsTable, otfs_figpath('tables', 'valid_MN_combinations.csv'));
