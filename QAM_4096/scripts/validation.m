% =========================================================================
% OTFS 4096-QAM HARDWARE VALIDATION (Pre-IFFT, After-IFFT, DAC)
% =========================================================================
% Adapted from Sim_Studies/main_OTFS_pipeline.m's validation flow (4-QAM):
% runs the hardware simulation once, then compares the fixed-point
% Simulink datapath against the theoretical (floating-point) reference at
% three points - pre-IFFT (delay-Doppler memory), post-IFFT, and the final
% DAC output.
%
% Called from main_OTFS_pipeline_4096.m via `validation;`, after main_calc,
% model creation and vitis_update have already run - reuses M, N, padLen,
% padType, B_MHz, T_sim, novo_modelo and Pdd (from main_calc) already in
% the base workspace.

%% Theoretical reference signal (see Teo_Studies/generate_otfs_reference_signal.m)
% Pdd (the pilot grid) already comes from main_calc - reuse it so the theory
% side matches exactly what was packed into the pilot ROM there.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
[blocks_3d, output_matrix_16bit, num_blocks, fator_escala, ~, ~, y_s_all, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);

y_s_Pdd = ifft(Pdd, [], 2);
y_zp_s_Pdd = [y_s_Pdd; zeros(padLen, size(y_s_Pdd, 2))];
txOut_s_Pdd = y_zp_s_Pdd(:);

%% Run the hardware simulation once, long enough for every validation step below
tempo_reset = 40 * T_sim;
tempo_proc = 2*(M*N/8)*T_sim;
tempo_frames = (34*2*(M+padLen)*N/8)*T_sim;
tempo_t = tempo_reset + tempo_proc + tempo_frames;

set_param(novo_modelo, 'StopTime', num2str(tempo_t));
out = sim(novo_modelo, 'SimulationMode', 'normal');

scaling_factor = 2^15 - 1;   % DAC output is always Q1.15, regardless of QAM order
rows_per_bram = M/8;         % 8-lane architecture: M/8 delay rows packed per BRAM word
elements_per_block = rows_per_bram * N;

validation_summary = table('Size', [0 4], 'VariableTypes', {'string', 'double', 'double', 'double'}, ...
    'VariableNames', {'Step', 'MaxError', 'MeanError', 'Tolerance'});

%% Pre-IFFT Validation (delay-Doppler memory, before the IFFT stage)
valid = out.memDD_valid == 1;
matrix = [out.memDD_0(valid), out.memDD_1(valid), out.memDD_2(valid), out.memDD_3(valid), ...
          out.memDD_4(valid), out.memDD_5(valid), out.memDD_6(valid), out.memDD_7(valid)];

txOut_f = unpack_hw_samples(matrix, rows_per_bram, N, elements_per_block, M*N, scaling_factor);
txOut_f = txOut_f(1:(31*2*M*N));

num_blocks = 31; 
lfsr_matrix = reshape(blocks_3d(:,:,1:num_blocks), [], num_blocks);
pdd_teo = Pdd(:);
pdd_matrix = repmat(pdd_teo, 1, num_blocks);
combined_matrix = [pdd_matrix; lfsr_matrix];
teo_f = combined_matrix(:);

validation_summary = [validation_summary; validate_step('Pre-IFFT (Delay-Doppler Memory)', teo_f, txOut_f, 1e-4)];

%% Read-FIFO Effect Check
% Compares the pre-IFFT FIFO output against the delay-Doppler memory capture
% above; any nonzero difference printed here means the FIFO read introduced
% a mismatch. NOTE: 12464 is a fixed sample count matched to this M/N/padLen
% configuration - it needs recalculating (as a function of M, N) if those change.
% valid_p = out.ifft_pre_valid == 1;
% matrix_p = [out.ifft_pre_0(valid_p), out.ifft_pre_1(valid_p), out.ifft_pre_2(valid_p), out.ifft_pre_3(valid_p), ...
%             out.ifft_pre_4(valid_p), out.ifft_pre_5(valid_p), out.ifft_pre_6(valid_p), out.ifft_pre_7(valid_p)];
% 
% matrix_dif = matrix_p - matrix(1:12464, :);
% fprintf('Read-FIFO effect: %d mismatched samples found (expect 0).\n', numel(find(matrix_dif ~= 0)));

%% After-IFFT Validation
valid_i = out.ifft_valid == 1;
matrix_i = [out.ifft_0(valid_i), out.ifft_1(valid_i), out.ifft_2(valid_i), out.ifft_3(valid_i), ...
            out.ifft_4(valid_i), out.ifft_5(valid_i), out.ifft_6(valid_i), out.ifft_7(valid_i)];

txOut_f = unpack_hw_samples(matrix_i, rows_per_bram, N, elements_per_block, M*N, scaling_factor);
txOut_f = txOut_f(1:(31*2*M*N));

num_blocks = 31;
lfsr_matrix = reshape(y_s_all(:,:,1:num_blocks), [], num_blocks);
pdd_teo = y_s_Pdd(:);
pdd_matrix = repmat(pdd_teo, 1, num_blocks);
combined_matrix = [pdd_matrix; lfsr_matrix];
teo_f = combined_matrix(:);

validation_summary = [validation_summary; validate_step('After-IFFT', teo_f, txOut_f, 6e-5)];

%% DAC Output Validation (final fixed-point waveform)
matrix_DAC = [out.data_out_f0(out.dac_valid==1), out.data_out_f1(out.dac_valid==1), ...
              out.data_out_f2(out.dac_valid==1), out.data_out_f3(out.dac_valid==1), ...
              out.data_out_f4(out.dac_valid==1), out.data_out_f5(out.dac_valid==1), ...
              out.data_out_f6(out.dac_valid==1), out.data_out_f7(out.dac_valid==1)];

packed_vector = matrix_DAC.';   % 8-lane -> serial, matching the FPGA output's time order
packed_vector = packed_vector(:);

txOut_uint32 = uint32(packed_vector);
txOut_imag_uint16 = bitshift(txOut_uint32, -16);
txOut_real_uint16 = bitand(txOut_uint32, 65535);
txOut_real_int = typecast(uint16(txOut_real_uint16), 'int16');
txOut_imag_int = typecast(uint16(txOut_imag_uint16), 'int16');
txOut_complex_DAC = double(txOut_real_int)/scaling_factor + 1i*(double(txOut_imag_int)/scaling_factor);
txOut_f = txOut_complex_DAC(1:(31*2*(M+padLen)*N));

num_cols = 31;
pdd_teo = txOut_s_Pdd * otfs_pilot_gain();   % the DAC output is downstream of the 4-bit shift of the pilot frame (x16)
pdd_matrix = repmat(pdd_teo, 1, num_cols);
combined_matrix = [pdd_matrix; txOut_matrix(:, 1:num_cols)];
teo_f = combined_matrix(:)*1.5;

validation_summary = [validation_summary; validate_step('DAC Output', teo_f, txOut_f, 6e-4)];

%% Validation Summary
disp(' ');
disp('=== VALIDATION SUMMARY ===');
disp(validation_summary);

%% Float vs Fixed-Point Spectrum and Constellation
% Reuses every data frame captured for the DAC validation above (not just
% the 2 the pass/fail check needs) for a smoother PSD and a denser
% constellation scatter. To use more frames, increase tempo_frames above
% (longer simulation) - how many extra frames the hardware testbench's
% seed-cycling schedule (select_lfsr/load_lfsr in main_calc.m) can support
% has not been verified here.
frame_len = (M+padLen)*N;
num_frame_slots = floor(length(txOut_complex_DAC) / frame_len);
num_data_frames = floor(num_frame_slots / 2);   % Captured stream alternates pilot, data, pilot, data, ...
fprintf('\nSpectrum/constellation comparison built from %d captured data frame(s).\n', num_data_frames);

hw_stream = txOut_complex_DAC(1 : num_data_frames*2*frame_len);
teo_stream = zeros(num_data_frames*2*frame_len, 1);
Xhat_otfs_teo = [];
Xhat_otfs_sim = [];

for k = 1:num_data_frames
    data_block = txOut_matrix(:, mod(k-1, num_blocks) + 1);
    teo_stream((2*k-2)*frame_len+1 : (2*k-1)*frame_len) = txOut_s_Pdd * otfs_pilot_gain();   % pilot frame carries the x16 boost (data does not)
    teo_stream((2*k-1)*frame_len+1 : 2*k*frame_len) = data_block;

    hw_data_frame = hw_stream((2*k-1)*frame_len+1 : 2*k*frame_len);
    Xhat_otfs_teo = [Xhat_otfs_teo; helperOTFSdemod(data_block, M, padLen, 0, padType)]; %#ok<AGROW>
    Xhat_otfs_sim = [Xhat_otfs_sim; helperOTFSdemod(hw_data_frame, M, padLen, 0, padType)]; %#ok<AGROW>
end

fsamp = B_MHz * 1e6; L = 2; fsamp_new = fsamp * L;
teo_stream = teo_stream.*1.5;
txOut_oversampled_float = resample(teo_stream, L, 1);
[pxx_float, f] = pwelch(txOut_oversampled_float, hanning(2048), 1024, 4096, fsamp_new, 'centered');

txOut_oversampled_fixed = resample(hw_stream, L, 1);
[pxx_fixed, ~] = pwelch(txOut_oversampled_fixed, hanning(2048), 1024, 4096, fsamp_new, 'centered');

% Normalize both to the theoretical (floating-point) peak, so the noise floor rise is visible
mag_dB_float = 10*log10(pxx_float / max(pxx_float));
mag_dB_fixed = 10*log10(pxx_fixed / max(pxx_float));

set(groot, 'DefaultAxesFontSize', 12, 'DefaultLegendFontSize', 10);
figure('Color', 'w', 'Position', [100, 100, 500, 400]);
plot(f/1e6, mag_dB_float, 'Color', [0 0.4470 0.7410], 'LineWidth', 2, 'DisplayName', 'Theoretical (Floating-Point 64-bit)');
hold on;
plot(f/1e6, mag_dB_fixed, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'MC Implementation (Fixed-Point 16-bit)');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-120 10]);
xlabel('Frequency [MHz]', 'FontSize', 12, 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontSize', 12, 'FontWeight', 'normal');
legend('Location', 'southoutside', 'FontSize', 10);
exportgraphics(gcf, otfs_figpath('simulink', 'PSD_sim_4096.pdf'), 'ContentType', 'vector');

% Quantization error between the theoretical and fixed-point waveforms
erro_quantizacao = txOut_oversampled_float - txOut_oversampled_fixed;
mse_hw = mean(abs(erro_quantizacao).^2);
potencia_sinal = mean(abs(txOut_oversampled_float).^2);
nrmse_hw_pct = sqrt(mse_hw / potencia_sinal) * 100;
fprintf('Hardware quantization MSE: %e\n', mse_hw);
fprintf('Normalized Error (NRMSE): %.4f%%\n', nrmse_hw_pct);

%% Demodulated Constellation Overlay (Theory vs Hardware)
% No wireless channel involved - this isolates the fixed-point quantization
% effect alone. Both sides normalized to unit RMS power so only distortion
% shape is compared, not the DAC path's known gain difference - this makes
% the plot axes comparable regardless of QAM order.
Xhat_teo_norm = Xhat_otfs_teo(:) / rms(Xhat_otfs_teo(:));
Xhat_sim_norm = Xhat_otfs_sim(:) / rms(Xhat_otfs_sim(:));

evmMeas = comm.EVM('Normalization', 'Average constellation power');
rmsEVM_percent = evmMeas(Xhat_teo_norm, Xhat_sim_norm);
fprintf('RMS EVM (Hardware vs Theory, demodulated constellation): %.2f%%\n', rmsEVM_percent);

fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
hold on;
plot(real(Xhat_teo_norm), imag(Xhat_teo_norm), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 4, 'DisplayName', 'Theoretical (Floating-Point)');
plot(real(Xhat_sim_norm), imag(Xhat_sim_norm), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 3, 'DisplayName', 'Implementation (Fixed-Point)');
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
hold off;

ax = gca;
ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
legend('Location', 'northeast', 'FontSize', 14, 'FontName', 'Arial');
xlabel('In-Phase (I)', 'FontSize', 16, 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontSize', 16, 'FontName', 'Arial');
exportgraphics(fig_export, otfs_figpath('simulink', 'const_otfs_overlay_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);
disp('Comparative constellation saved as "const_otfs_overlay_4096.pdf"');

%% Helper Functions
function row = validate_step(name, teo_f, txOut_f, tolerancia)
%VALIDATE_STEP Compare a theoretical and a hardware-captured signal
%   Prints the max/mean error, plots and aborts the script (via error())
%   if the max error exceeds the tolerance - stopping before any time is
%   spent on IP generation for a design that doesn't match the theory.
    erro = abs(teo_f - txOut_f);
    erro_max = max(erro);
    erro_mean = mean(erro);
    fprintf('[%s] Max error: %e | Mean error: %e (tolerance: %e)\n', name, erro_max, erro_mean, tolerancia);
    % Residual EVM of the fixed-point stream against the theoretical one (no channel, no noise):
    % rms error over the rms of the reference, i.e. the EVM a receiver would measure on this stage alone.
    evm_res = 100 * sqrt(mean(abs(teo_f - txOut_f).^2) / mean(abs(teo_f).^2));
    fprintf('[%s] Residual EVM (fixed vs. floating point): %.4f %% (%.1f dB)\n', name, evm_res, 20*log10(evm_res/100));

    if erro_max >= tolerancia
        figure;
        plot(abs(teo_f), 'b'); hold on;
        plot(abs(txOut_f), 'r--');
        legend('Theory (MATLAB)', 'Hardware (Simulink)');
        grid on;

        error('VALIDATION FAILED at step "%s": hardware output diverged from theory. IP generation cancelled.', name);
    end

    row = table({name}, erro_max, erro_mean, tolerancia, ...
        'VariableNames', {'Step', 'MaxError', 'MeanError', 'Tolerance'});
end

function txOut = unpack_hw_samples(matrix, rows_per_bram, N, elements_per_block, samples_per_frame, scaling_factor)
%UNPACK_HW_SAMPLES Reassemble the 8-lane hardware capture into a complex Q1.15 stream
%   MATRIX has one column per FPGA lane (8 columns). Each block of
%   ELEMENTS_PER_BLOCK rows is one frame's worth of BRAM words, stored as
%   [Doppler x delay-lane] and interleaved 8-wide; this undoes that packing
%   and returns one complex sample per original delay-Doppler grid entry.
    num_blocks_hw = floor(size(matrix, 1) / elements_per_block);
    final_vectors_complex = zeros(samples_per_frame, num_blocks_hw);

    for b = 1:num_blocks_hw
        start_idx = (b-1) * elements_per_block + 1;
        end_idx = b * elements_per_block;
        current_block = matrix(start_idx:end_idx, :);

        block_3d = reshape(current_block, N, rows_per_bram, 8);
        permutated_block = permute(block_3d, [3, 2, 1]);
        packed_vector = permutated_block(:);

        txOut_uint32 = uint32(packed_vector);
        txOut_imag_uint16 = bitshift(txOut_uint32, -16);
        txOut_real_uint16 = bitand(txOut_uint32, 65535);
        txOut_real_int = typecast(uint16(txOut_real_uint16), 'int16');
        txOut_imag_int = typecast(uint16(txOut_imag_uint16), 'int16');

        final_vectors_complex(:, b) = double(txOut_real_int)/scaling_factor + 1i*(double(txOut_imag_int)/scaling_factor);
    end

    txOut = final_vectors_complex(:);
end
