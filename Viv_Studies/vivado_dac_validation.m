% =========================================================================
% VIVADO BEHAVIORAL SIMULATION - DAC OUTPUT VALIDATION
% =========================================================================
% Validates the DAC output captured from a Vivado behavioral simulation
% (data_otfs_simulation.csv, one 256-bit hex word per cycle, 8 lanes of
% 32-bit Q1.15 complex samples) against the theoretical (MATLAB,
% floating-point) reference. Self-contained: only needs
% Teo_Studies/generate_otfs_reference_signal.m (put on the path by setup_otfs).
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

csv_file = fullfile(otfs_root(), 'Viv_Studies', 'data_otfs_simulation.csv');   % Vivado behavioral-simulation capture

%% Configuration - must match the Vivado testbench/model configuration
M = 512; N = 32; padLen = 40;

%% Theoretical reference signal
[~, ~, ~, ~, tx_stream_pdd, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);

%% 1. Import and filter the CSV
% Force the hex data column to be read as text, so leading zeros survive
opts = detectImportOptions(csv_file);
opts = setvartype(opts, 'Data_Hex', 'string');
dados_csv = readtable(csv_file, opts);

% Keep only the cycles where Valid == 1
linhas_validas = dados_csv(dados_csv.Valid == 1, :);
hex_array = linhas_validas.Data_Hex;
N_amostras = height(linhas_validas);

%% 2. Extract the f0-f7 channels (32 bits each) from the 256-bit hex words
f0 = zeros(N_amostras, 1, 'uint32');
f1 = zeros(N_amostras, 1, 'uint32');
f2 = zeros(N_amostras, 1, 'uint32');
f3 = zeros(N_amostras, 1, 'uint32');
f4 = zeros(N_amostras, 1, 'uint32');
f5 = zeros(N_amostras, 1, 'uint32');
f6 = zeros(N_amostras, 1, 'uint32');
f7 = zeros(N_amostras, 1, 'uint32');

for i = 1:N_amostras
    str = char(hex_array(i));

    % Re-pad with leading zeros if Verilog trimmed them (must be 64 hex chars)
    if length(str) < 64
        str = [repmat('0', 1, 64 - length(str)), str];
    end

    % MSB (left) to LSB (right): sample 8 (f7) down to sample 1 (f0), matching
    % main_calc.m's packTo256Bit convention (sample 8 in the MSBs)
    f7(i) = uint32(hex2dec(str(1:8)));   % Bits 224-255
    f6(i) = uint32(hex2dec(str(9:16)));  % Bits 192-223
    f5(i) = uint32(hex2dec(str(17:24))); % Bits 160-191
    f4(i) = uint32(hex2dec(str(25:32))); % Bits 128-159
    f3(i) = uint32(hex2dec(str(33:40))); % Bits 96-127
    f2(i) = uint32(hex2dec(str(41:48))); % Bits 64-95
    f1(i) = uint32(hex2dec(str(49:56))); % Bits 32-63
    f0(i) = uint32(hex2dec(str(57:64))); % Bits 0-31
end

%% 3. Reassemble into a complex Q1.15 stream (8-lane -> serial)
matrix_DAC = [f0, f1, f2, f3, f4, f5, f6, f7];
packed_vector = matrix_DAC.';
packed_vector = packed_vector(:);

txOut_uint32 = uint32(packed_vector);
txOut_imag_uint16 = bitshift(txOut_uint32, -16);
txOut_real_uint16 = bitand(txOut_uint32, 65535);
txOut_real_int = typecast(uint16(txOut_real_uint16), 'int16');
txOut_imag_int = typecast(uint16(txOut_imag_uint16), 'int16');

scaling_factor = 2^15 - 1;
txOut_complex_DAC = double(txOut_real_int)/scaling_factor + 1i*(double(txOut_imag_int)/scaling_factor);
txOut_f_2 = txOut_complex_DAC(1:(6*(M+padLen)*N));

%% 4. Theoretical DAC data and error check
lfsr_teo_1 = txOut_matrix(:,1);
lfsr_teo_2 = txOut_matrix(:,2);
pdd_teo = tx_stream_pdd;
teo_f = [pdd_teo; lfsr_teo_1; pdd_teo; lfsr_teo_2] * 2; % Matches the DAC path's known 2x output gain

erro = abs(teo_f - txOut_f_2(1:length(teo_f)));
erro_max = max(erro);
erro_mean = mean(erro);
fprintf('Error Calculated: %e (mean: %e)\n', erro_max, erro_mean);
limiar_tolerancia = 6e-4;

if erro_max < limiar_tolerancia
    fprintf('Validated\n');
else
    FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
    set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
    figure;
    plot(abs(teo_f), 'b'); hold on;
    plot(abs(txOut_f_2(1:length(teo_f))), 'r--');
    legend('Theory (MATLAB)', 'Hardware (Vivado)');
    grid on;

    error('VALIDATION FAILED: the Vivado DAC output diverged from theory.');
end
