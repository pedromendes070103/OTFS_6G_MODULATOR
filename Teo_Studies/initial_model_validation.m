% Validation for case M=512, N=32, Parallelism P=8

clear; clk = 1;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

% 1. System Parameters
M = 512;
N = 32;
num_mem = 8;     % Parallelism factor (P)
padLen = 40;     % ZP length

% Generate Dummy Input Data (Simulating the DD Grid Input)
Xgrid = randn(M, N) + 1j*randn(M, N);

%% APPROACH A: Theoretical Model (Simplified)
y_s = ifft(Xgrid, [], 2); % IFFT across lines (N=32)
y_zp_s = [y_s; zeros(padLen, N)]; % ZP insertion at the end of the columns
txOut_theoretical = y_zp_s(:); % Column serialization

%% APPROACH B: Hardware Digital Twin Emulation
rows_per_mem = M / num_mem; % Each RAM holds 32 lines

% Storage for 8 RAMs of Double Buffer (P x M/P x N)
bram_storage = zeros(num_mem, rows_per_mem, N);

% STEP 1: Grid Partitioning & Parallel IFFT Execution (Write Cycle)
for m = 1:num_mem
    % The bus Slicing distributes the lines as explained (m : P : M)
    rows_m = m : num_mem : M;
    X_dd_slice = Xgrid(rows_m, :); 
    
    % Line to Line IFFT processing
    for i = 1:rows_per_mem
        current_row = X_dd_slice(i, :);
        bram_storage(m, i, :) = ifft(current_row, N);
    end
end

% STEP 2: Hardware Stream Reconstruction (Read & DAC Output Cycle)
txOut_hardware = zeros((M + padLen) * N, 1);
idx_stream = 1;

% Read Controller reads matrix column to column (j = 1 to N)
for j = 1:N
    
    % For each column, the Read Controller scans the addresses of RAMs (i = 1 to M/P)
    for i = 1:rows_per_mem
        % In each clock cycle, P=8 samples are output in parallel from the memories
        parallel_bus = bram_storage(:, i, j); 
        
        % The Concat Block converts the parallel bus into the final serial stream
        txOut_hardware(idx_stream : idx_stream + num_mem - 1) = parallel_bus;
        idx_stream = idx_stream + num_mem;
    end
    
    % ZP Controller active: DAC Output Controller injects padLen zeros
    idx_stream = idx_stream + padLen;
end

%% STEP 3: Error Calculation & Mathematical Validation
error_re = real(txOut_hardware) - real(txOut_theoretical);
error_im = imag(txOut_hardware) - imag(txOut_theoretical);

max_error_re = max(abs(error_re));
max_error_im = max(abs(error_im));

% Main Plots
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'Theoretical Validation of the Parallel Hardware Architecture');
subplot(2,1,1);
plot(error_re, 'b', 'LineWidth', 1.5);
xlabel('Sample Index'); ylabel('Error Amplitude'); grid on;

subplot(2,1,2);
plot(error_im, 'r', 'LineWidth', 1.5);
xlabel('Sample Index'); ylabel('Error Amplitude'); grid on;

if max_error_re < 1e-12 && max_error_im < 1e-12
    disp('VALIDATION SUCCESSFUL: Hardware emulation matches the OTFS mathematical model.');
else
    disp('VALIDATION FAILED: There is a mismatch in the reconstruction logic.');
end