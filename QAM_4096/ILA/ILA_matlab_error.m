% =========================================================================
% ILA CAPTURE vs. THEORY VALIDATION (4096-QAM)
% =========================================================================
% Adapted from ILA/03092026/ILA_matlab_error.m (4-QAM, validated against
% real hardware). Checks whether a Vivado ILA capture of the DAC output
% matches "what's supposed to be there" - the theoretical reference
% signal - for the 4096-QAM pipeline.
%
% Unlike the 4-QAM version, this script does NOT need a live Simulink run
% in the workspace (no txOut_f / txOut_complex_DAC variable): it builds
% its own theoretical reference stream via
% Teo_Studies/generate_otfs_reference_signal.m, then reconstructs the
% expected hardware TX timeline (one pilot frame immediately before every
% data block - the same convention UXA/pratic_demod.m and
% Sim_Studies/main_OTFS_pipeline_4096.m use).
%
% The DAC output itself is ALWAYS Q1.15 fixed-point (16-bit I + 16-bit Q
% per sample, per lane), regardless of QAM order - 4096-QAM only changes
% how the *symbols* were generated internally, not the DAC's output
% word format. So the CSV-parsing / hex-to-int16 / scaling logic below is
% unchanged from the 4-QAM version; only the reference-generation section
% at the top is new.
%
% Column layout note (kept from the 4-QAM version): the exact ILA probe
% column indices below (valid_str, re_str/im_str, data_256_str) depend on
% how YOUR Vivado ILA export orders its probes - adjust the "AJUSTA AQUI"
% lines if your capture's column order differs from what's assumed here.


%% Theoretical reference (see Teo_Studies/generate_otfs_reference_signal.m)
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
M = 512; N = 32; padLen = 40; padType = 'ZP';
[~, ~, num_blocks, ~, ~, tx_stream_pdd, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);

% Reconstruct the expected hardware TX timeline: pilot frame, then data
% block, repeated for every reference block - matches the pilot-per-block
% convention pratic_demod.m assumes when locating blocks in a real capture.
teo_f = zeros(0, 1);
for b = 1:num_blocks
    teo_f = [teo_f; tx_stream_pdd; txOut_matrix(:, b)]; %#ok<AGROW>
end

scaling_factor = 2^15 - 1;   % Q1.15 DAC convention - same for every QAM order

%% 1. Import the ILA CSV export
% ILA capture (CSV export from Vivado): set  ila_file = '<path>.csv'  before running (no 4096-QAM ILA capture is stored in the repository).
if ~exist('ila_file', 'var'), ila_file = fullfile(otfs_root(), 'ILA', 'iladata_begin_4096.csv'); end
if ~isfile(ila_file), error('ila:file', 'ILA capture not found: %s. Set ila_file to your CSV export.', ila_file); end
filename = ila_file;
opts = detectImportOptions(filename);
opts.DataLines = [3 Inf]; % Skip the two header rows (names and Radix)
opts.VariableTypes(:) = {'char'}; % Read everything as text so hex can be parsed manually
ila_table = readtable(filename, opts);

% Map the CSV columns - ADJUST HERE if your ILA probe export differs:
% 1:Buffer, 2:Window, 3:Trigger, 4:probe0, ..., 10:probe6(valid), 12:probe8(Re0), 13:probe9(Im0)
valid_str = ila_table{:, 10}; % Probe 6: m_valid
re_str    = ila_table{:, 12}; % Probe 8: dac_re_out0
im_str    = ila_table{:, 13}; % Probe 9: dac_im_out0

% Keep only the samples where valid = '1'
valid_idx = contains(valid_str, '1');
re_hex_valid = re_str(valid_idx);
im_hex_valid = im_str(valid_idx);

% Hex -> uint16 -> int16 (two's complement)
re_uint16 = uint16(hex2dec(re_hex_valid));
im_uint16 = uint16(hex2dec(im_hex_valid));
re_int16 = typecast(re_uint16, 'int16');
im_int16 = typecast(im_uint16, 'int16');

% Q1.15 -> complex double
ila_complex_out0 = double(re_int16)/scaling_factor + 1i * (double(im_int16)/scaling_factor);

%% Validate the very first hardware sample against theory
ila_first_sample    = ila_complex_out0(1);
matlab_first_sample = teo_f(1);

fprintf('\n--- COMPARISON RESULTS (Sample 1) ---\n');
fprintf('Hardware ILA : %12.8f + %12.8fi\n', real(ila_first_sample), imag(ila_first_sample));
fprintf('Theory MATLAB: %12.8f + %12.8fi\n', real(matlab_first_sample), imag(matlab_first_sample));

erro_absoluto = abs(ila_first_sample - matlab_first_sample);
fprintf('Absolute Error: %e\n\n', erro_absoluto);

%% 2. Extend the comparison to every valid sample captured (single lane)
num_samples = length(ila_complex_out0);

% txOut/teo_f interleaves 8 lanes per clock cycle - lane 0's samples sit
% at stride 8 within the serialized vector
idx_f0 = 1:8:(num_samples * 8);
matlab_out0_samples = teo_f(idx_f0);

error_magnitude = abs(ila_complex_out0(:) - matlab_out0_samples(:));

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig = figure('Name', 'Hardware Verification Error (4096-QAM)', 'Position', [100, 100, 850, 400], 'Color', 'w');
plot(1:num_samples, error_magnitude, 'LineWidth', 1.2, 'Color', [0.8500 0.3250 0.0980]);
grid on; grid minor;
ax = gca;
ax.FontName = 'Times New Roman';
ax.XColor = [0.15 0.15 0.15];
ax.YColor = [0.15 0.15 0.15];
ax.Box = 'on';

xlabel('Sample Index', 'FontWeight', 'normal', 'FontName', 'Times New Roman');
ylabel('Absolute Error Magnitude', 'FontWeight', 'normal', 'FontName', 'Times New Roman');

mean_err = mean(error_magnitude);
hold on;
yline(mean_err, '--k', 'LineWidth', 1.5, ...
    'Label', sprintf(' Mean Error: %.2e', mean_err), ...
    'LabelHorizontalAlignment', 'left', ...
    'LabelVerticalAlignment', 'bottom', ...
    'FontName', 'Times New Roman', 'FontSize', FS, 'FontWeight', 'normal');
hold off;

xlim([1 num_samples]);
max_err = max(error_magnitude);
if max_err > 0
    ylim([0 max_err * 1.2]);
else
    ylim([0 1e-4]);
end

exportgraphics(fig, otfs_figpath('ila', 'ILA_error_4096.png'), 'Resolution', 300);

%% 3. 256-bit bus variant (all 8 lanes packed in one wide bus)
% ADJUST HERE if your ILA probe columns differ:
% column 8 = the 256-bit (64 hex char) data bus, column 10 = valid
valid_str    = ila_table{:, 10};
data_256_str = ila_table{:, 8};

valid_idx = contains(valid_str, '1');
data_hex_valid = data_256_str(valid_idx);

hex_mat = char(data_hex_valid);
num_samples = size(hex_mat, 1);
ila_complex_matrix = zeros(num_samples, 8);

% Bus layout: 64 hex chars, MSB (left) = lane 7, LSB (right) = lane 0.
% Each lane is 32 bits: 4 hex chars imaginary, then 4 hex chars real.
for k = 0:7
    start_col = 64 - (k * 8) - 7;
    im_hex = hex_mat(:, start_col : start_col+3);
    re_hex = hex_mat(:, start_col+4 : start_col+7);

    re_int16 = typecast(uint16(hex2dec(re_hex)), 'int16');
    im_int16 = typecast(uint16(hex2dec(im_hex)), 'int16');

    ila_complex_matrix(:, k+1) = double(re_int16)/scaling_factor + 1i * (double(im_int16)/scaling_factor);
end

% Serialize the 8 lanes per cycle: S0(t1), S1(t1), ..., S7(t1), S0(t2), ...
ila_complex_serial = ila_complex_matrix.';
ila_complex_serial = ila_complex_serial(:);

total_valid_samples = length(ila_complex_serial);
matlab_samples = teo_f(1:total_valid_samples);

fprintf('\n--- COMPARISON RESULTS (First Clock Cycle - 8 Lanes) ---\n');
for i = 1:8
    fprintf('Lane %d | ILA: %10.6f + %10.6fi  |  MATLAB: %10.6f + %10.6fi\n', ...
        i-1, real(ila_complex_serial(i)), imag(ila_complex_serial(i)), ...
        real(matlab_samples(i)), imag(matlab_samples(i)));
end

error_magnitude = abs(ila_complex_serial - matlab_samples(:));
fprintf('\nMax Absolute Error over %d samples: %e\n\n', total_valid_samples, max(error_magnitude));
