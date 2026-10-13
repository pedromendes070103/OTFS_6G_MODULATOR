% SIMULATION-ONLY RUN (no IP export, the .slx is NOT saved).
% Same steps as Sim_Studies/main_OTFS_pipeline_maxfreq.m up to the validation and the spectrum comparison
% (the channel comparison of BER_SNR_Simulink.m is not repeated for this bandwidth). Everything printed is also written to <repo>/mc_log_maxfreq.txt.
% =========================================================================
% OTFS 4-QAM SIMULATION PIPELINE, 2048 MHz BANDWIDTH (Vitis Model Composer / OTFS_4_maxfreq.slx)
% =========================================================================
% MAXIMUM-BANDWIDTH VARIANT of Sim_Studies/main_OTFS_pipeline.m: B = 2048 MHz, i.e. a 256 MHz clock for
% the 8-lane datapath, model Models/OTFS_4_maxfreq.slx, IPs exported to IPS/QAM4/B2048/.
%
% Targets Models/OTFS_4_maxfreq.slx, the design in which the DAC Output
% Controller amplifies the pilot frame by 16 (a 4-bit shift, see
% common/otfs_pilot_gain.m). The version for the earlier models with a
% pilot of unit amplitude (OTFS_4, OTFS_4_maxfreq) is kept in
% Sim_Studies/legacy_unit_pilot/.
%
% THIS SCRIPT OPENS, RUNS, AND SAVES OVER THE .slx MODEL, AND EXPORTS IP IF
% VALIDATION PASSES - it is not a read-only analysis script. To simulate
% and validate only (no IP export, model not saved), use
% Sim_Studies/run_sim_only_4qam.m instead.
%
% Computes the hardware configuration variables the OTFS_4_maxfreq Simulink
% model reads from the base workspace, opens it, runs it once, and
% validates the hardware datapath (Simulink, fixed-point) against the
% theoretical (MATLAB, floating-point) reference at three points: pre-IFFT
% (the delay-Doppler memory), post-IFFT, and the final DAC output. IP
% export only runs if every validation step passes.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4');
if isfile(fullfile(otfs_root(), 'mc_log_maxfreq.txt')), delete(fullfile(otfs_root(), 'mc_log_maxfreq.txt')); end
diary(fullfile(otfs_root(), 'mc_log_maxfreq.txt'));
raiz_projeto = otfs_here;   % repository root
clear otfs_here

%% User Variables
M = 512; N = 32; padLen = 40;
padType = 'ZP';   % Matches the ZP framing generate_otfs_reference_signal.m and the model both use
novo_modelo = 'OTFS_4_maxfreq'; % Models/OTFS_4_maxfreq.slx
B_MHz = 2048;   % -> f_block = 256 MHz, T_fpga = 3.90625 ns
PILOT_GAIN_BOOST = otfs_pilot_gain(); % pilot frame amplified by 16 after the IFFT, in the DAC Output Controller (before the external x1.5 DIGITAL_GAIN)

% Clock properties - read directly by blocks inside OTFS_4_maxfreq.slx, keep names/values in sync with the model
f_block = B_MHz/8;
T_fpga = 1000 / f_block;
T_sim = 1/(f_block*1e6);
f_ifft = round(f_block);

%% Load the Vitis Model Composer environment (OTFS_4_maxfreq.slx uses Model Composer blocks)
model_composer;

%% Open the OTFS_4_maxfreq model
caminho_ficheiro_slx = fullfile(raiz_projeto, 'Models', [novo_modelo, '.slx']);
load_system(caminho_ficheiro_slx);

%% Compute the derived hardware/theory variables (4-QAM LUT, pilot ROM, LFSR seeds)
main_calc;

%% Configure the Model Composer Hub, one block at a time, in isolation
% This has to run BEFORE the simulation: it sets the FPGA clock period and the Simulink system
% period of the Hub (from f_block / T_fpga / T_sim above) so that they match the blocks of the
% model, and it also chooses the export folder and defines hub, subsystems, nome_pastas_ips,
% raiz_exportacao, T_fpga_str, T_Sim_str and stopTime_original, which generate_IP.m uses when
% the IPs are exported at the end.
hub = [novo_modelo, '/Vitis Model Composer Hub'];
subsystems = {
    [novo_modelo, '/LFSR_Tx'], ...
    [novo_modelo, '/QAM_Mapper'], ...
    [novo_modelo, '/OTFS_Tx']
};

nome_pastas_ips = {'IP_LFSR', 'IP_QAM', 'IP_OTFS'};
raiz_exportacao = strrep(fullfile(raiz_projeto, 'IPS', 'QAM4', sprintf('B%d', round(B_MHz))), '\', '/');   % IPS/QAM4/B2048

stopTime_original = '0.0006';
set_param(novo_modelo, 'StopTime', '0.0006');

T_fpga_str = sprintf('%.16e', T_fpga);
T_Sim_str = sprintf('%.16e', T_sim);

% Simulation-only taps of Mem_DD (OR, Delay, a To Workspace sink; not synthesizable). The Hub only accepts
% OTFS_Tx as a valid subsystem while they are commented out, and the validation simulation needs them active.
% So: commented out here, whatever state the model was saved in; uncommented right before the simulation;
% commented out again for the IP generation, and left like that when the model is saved.
mem_dd_path = [novo_modelo, '/OTFS_Tx/Mem_DD'];
tap_names = {'OR', 'Delay', 'To Workspace15'};
tap_blocks = {};
for b = 1:numel(tap_names)
    if ~isempty(find_system(mem_dd_path, 'SearchDepth', 1, 'IncludeCommented', 'on', 'Name', tap_names{b}))
        tap_blocks{end+1} = [mem_dd_path, '/', tap_names{b}]; %#ok<SAGROW>
    else
        fprintf('   Warning: simulation tap "%s/%s" not found - skipping it.\n', mem_dd_path, tap_names{b});
    end
end
for b = 1:numel(tap_blocks), set_param(tap_blocks{b}, 'Commented', 'on'); end

    for i = 1:length(subsystems)
        sub_alvo = subsystems{i};
        [~, nome_limpo_sub] = fileparts(sub_alvo);

        fprintf('\n-> Focusing the pipeline on block: %s...\n', nome_limpo_sub);

        % Isolate this node: only the current subsystem is selected for generation
        for j = 1:length(subsystems)
            sub_aux = subsystems{j};
            if i == j
                vmchub_set_param(hub, sub_aux, 'SelectSubsystem', 1);
            else
                vmchub_set_param(hub, sub_aux, 'SelectSubsystem', 0);
            end
        end

        pasta_final_ip = sprintf('%s/%s', raiz_exportacao, nome_pastas_ips{i});
        fprintf('   DEBUG: pasta_final_ip = "%s" (isfolder: %d)\n', pasta_final_ip, isfolder(pasta_final_ip));
        vmchub_set_param(hub, sub_alvo, 'ExportDirectory', pasta_final_ip);
        vmchub_set_param(hub, sub_alvo, 'TargetDirectory', pasta_final_ip);
        vmchub_set_param(hub, sub_alvo, 'PerformAnalysis', 'None');
        vmchub_set_param(hub, sub_alvo, 'FPGAClockPeriod', T_fpga_str);
        vmchub_set_param(hub, sub_alvo, 'SimulinkSystemPeriod', T_Sim_str);

    end

for b = 1:numel(tap_blocks), set_param(tap_blocks{b}, 'Commented', 'off'); end   % taps active for the validation simulation

%% Theoretical reference signal (see Teo_Studies/generate_otfs_reference_signal.m)
% Pdd (the pilot grid) already comes from main_calc - reuse it so the theory
% side matches exactly what was packed into the pilot ROM above.
[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, y_s_all, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);

y_s_Pdd = ifft(Pdd, [], 2);
y_zp_s_Pdd = [y_s_Pdd; zeros(padLen, size(y_s_Pdd, 2))];
txOut_s_Pdd = y_zp_s_Pdd(:);

%% Run the hardware simulation once, long enough for every validation step below
tempo_reset = 40 * T_sim;
tempo_proc = 2*(M*N/8)*T_sim;
tempo_frames = (33*2*(M+padLen)*N/8)*T_sim;
tempo_t = tempo_reset + tempo_proc + tempo_frames;

set_param(novo_modelo, 'StopTime', num2str(tempo_t));
out = sim(novo_modelo, 'SimulationMode', 'normal');

scaling_factor = 2^15 - 1;
rows_per_bram = M/8;   % 8-lane architecture: M/8 delay rows packed per BRAM word
elements_per_block = rows_per_bram * N;

validation_summary = table('Size', [0 4], 'VariableTypes', {'string', 'double', 'double', 'double'}, ...
    'VariableNames', {'Step', 'MaxError', 'MeanError', 'Tolerance'});

%% LFSR VALIDATION
    max_samples = 63488;
    seed   = hex2dec('ACE1');
    poly   = hex2dec('002D');
    n_bits = 16;

    % Size the LFSR run to cover a whole number of M x N reference frames
    linhas_por_trama = (M * N) / 8;
    num_tramas_disponiveis = floor(max_samples / linhas_por_trama);
    if num_tramas_disponiveis < 1
        num_tramas_disponiveis = 1;
    end
    n_steps = num_tramas_disponiveis * linhas_por_trama;
output_decimal = lfsr_galois_xnor(seed, poly, n_bits, n_steps);

output_lfsr_sim = out.lfsr_data(out.en_lfsr~=0);
output_lfsr_sim_valid = double(output_lfsr_sim(1:63488));
error_lfsr = output_lfsr_sim_valid-output_decimal;


%% Pre-IFFT Validation (delay-Doppler memory, before the IFFT stage)
valid = out.memDD_valid == 1;
matrix = [out.memDD_0(valid), out.memDD_1(valid), out.memDD_2(valid), out.memDD_3(valid), ...
          out.memDD_4(valid), out.memDD_5(valid), out.memDD_6(valid), out.memDD_7(valid)];

txOut_f = unpack_hw_samples(matrix, rows_per_bram, N, elements_per_block, M*N, scaling_factor);
txOut_f = txOut_f(1:(30*2*M*N));

num_blocks = 30;
lfsr_matrix = reshape(blocks_3d(:,:,1:num_blocks), [], num_blocks);
pdd_teo = Pdd(:);
pdd_matrix = repmat(pdd_teo, 1, num_blocks);
combined_matrix = [pdd_matrix; lfsr_matrix];
teo_f = combined_matrix(:);

validation_summary = [validation_summary; validate_step('Pre-IFFT (Delay-Doppler Memory)', teo_f, txOut_f, 5e-5)];

%% Read-FIFO Effect Check
% Compares the pre-IFFT FIFO output against the delay-Doppler memory capture
% above; any nonzero difference printed here means the FIFO read introduced
% a mismatch. NOTE: 12464 is a fixed sample count matched to this M/N/padLen
% configuration - it needs recalculating (as a function of M, N) if those change.
try
valid_p = out.ifft_pre_valid == 1;
matrix_p = [out.ifft_pre_0(valid_p), out.ifft_pre_1(valid_p), out.ifft_pre_2(valid_p), out.ifft_pre_3(valid_p), ...
            out.ifft_pre_4(valid_p), out.ifft_pre_5(valid_p), out.ifft_pre_6(valid_p), out.ifft_pre_7(valid_p)];

matrix_dif = matrix_p - matrix(1:12464, :);
fprintf('Read-FIFO effect: %d mismatched samples found (expect 0).\n', numel(find(matrix_dif ~= 0)));
catch fifoErr
    fprintf('Read-FIFO check skipped (%s).\n', fifoErr.message);
end

%% After-IFFT Validation
valid_i = out.ifft_valid == 1;
matrix_i = [out.ifft_0(valid_i), out.ifft_1(valid_i), out.ifft_2(valid_i), out.ifft_3(valid_i), ...
            out.ifft_4(valid_i), out.ifft_5(valid_i), out.ifft_6(valid_i), out.ifft_7(valid_i)];

txOut_f = unpack_hw_samples(matrix_i, rows_per_bram, N, elements_per_block, M*N, scaling_factor);
txOut_f = txOut_f(1:(30*2*M*N));


num_blocks = 30;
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
pdd_teo = txOut_s_Pdd * PILOT_GAIN_BOOST;  % DAC output is downstream of the shift, unlike the Pre-IFFT/After-IFFT checks above
pdd_matrix = repmat(pdd_teo, 1, num_cols);
combined_matrix = [pdd_matrix; txOut_matrix(:, 1:num_cols)];
teo_f = combined_matrix(:)*1.5;

%% DAC Output Saturation Diagnostic
% Runs BEFORE validate_step on purpose: validate_step aborts the script via
% error() as soon as the DAC Output check fails (which it currently does),
% so any diagnostic placed after that call would never execute.
erro_dac = abs(teo_f - txOut_f);
idx_bad = find(erro_dac >= 1e-5);
if ~isempty(idx_bad)
    frame_len_dac = M + padLen;
    fprintf('\n[DAC Diagnostic] %d/%d amostra(s) fora de tolerancia (%.4f%%).\n', ...
        numel(idx_bad), numel(erro_dac), 100*numel(idx_bad)/numel(erro_dac));
    fprintf('[DAC Diagnostic] |teo_f| nesses pontos: max = %.4f, mean = %.4f (full-scale Q1.15 = 1.0)\n', ...
        max(abs(teo_f(idx_bad))), mean(abs(teo_f(idx_bad))));
    fprintf('[DAC Diagnostic] Indices (1-based) dos primeiros 20: %s\n', mat2str(idx_bad(1:min(20,numel(idx_bad))).'));
    fprintf('[DAC Diagnostic] Posicao dentro da trama (mod %d, 0 = inicio do piloto): %s\n', ...
        frame_len_dac, mat2str(mod(idx_bad(1:min(20,numel(idx_bad))).' - 1, frame_len_dac)));
else
    fprintf('\n[DAC Diagnostic] Nenhuma amostra fora de tolerancia.\n');
end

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
    data_block = txOut_matrix(:, mod(k-1, size(txOut_matrix, 2)) + 1);   % the transmitted sequence has size(txOut_matrix,2) blocks (num_blocks was reduced to 30 for the checks above)
    % *1.5 matches the DAC path's known output gain (see DAC Output Validation above),
    % so teo_stream is on the same scale as hw_stream (captured from hardware).
    % the pilot frame additionally carries the x16 boost (data does not).
    teo_stream((2*k-2)*frame_len+1 : (2*k-1)*frame_len) = txOut_s_Pdd * PILOT_GAIN_BOOST * 1.5;
    teo_stream((2*k-1)*frame_len+1 : 2*k*frame_len) = data_block * 1.5;

    hw_data_frame = hw_stream((2*k-1)*frame_len+1 : 2*k*frame_len);
    Xhat_otfs_teo = [Xhat_otfs_teo; helperOTFSdemod(data_block, M, padLen, 0, padType)]; %#ok<AGROW>
    Xhat_otfs_sim = [Xhat_otfs_sim; helperOTFSdemod(hw_data_frame, M, padLen, 0, padType)]; %#ok<AGROW>
end

% MSE/NRMSE between the theoretical and simulated Tx signals, at native
% sample rate (before the oversampling done below for PSD estimation).
erro_sinal = teo_stream - hw_stream;
mse_sinal = mean(abs(erro_sinal).^2);
potencia_sinal_teo = mean(abs(teo_stream).^2);
nrmse_sinal_pct = sqrt(mse_sinal / potencia_sinal_teo) * 100;
fprintf('Tx signal MSE (theoretical vs simulated): %e\n', mse_sinal);
fprintf('Tx signal NRMSE (theoretical vs simulated): %.4f%%\n', nrmse_sinal_pct);

fsamp = B_MHz * 1e6; L = 2; fsamp_new = fsamp * L;

txOut_oversampled_float = resample(teo_stream, L, 1);
[pxx_float, f] = pwelch(txOut_oversampled_float, hanning(2048), 1024, 4096, fsamp_new, 'centered');

txOut_oversampled_fixed = resample(hw_stream, L, 1);
[pxx_fixed, ~] = pwelch(txOut_oversampled_fixed, hanning(2048), 1024, 4096, fsamp_new, 'centered');

% Normalize both to the theoretical (floating-point) peak, so the noise floor rise is visible
mag_dB_float = 10*log10(pxx_float / max(pxx_float));
mag_dB_fixed = 10*log10(pxx_fixed / max(pxx_float));

% In-band mask, same convention as Teo_Studies/spectrum_plots.m: the signal's
% native band is |f| <= fsamp/2 (fsamp, not fsamp_new, which is only the
% oversampling used for plotting); guardBW skips the shaping filter's
% roll-off skirt just outside fsamp/2.
guardBW = 20e6;
inBand  = abs(f) <= fsamp/2;
outBand = abs(f) > fsamp/2 + guardBW;

% Type-A SNR: mean PSD inside the 153.6 MHz band vs. mean PSD outside it.
% For the fixed-point spectrum this mainly reflects the fixed-point
% quantization noise floor, not an over-the-air channel SNR.
SNR_A_float_dB = 10*log10(mean(pxx_float(inBand)) / mean(pxx_float(outBand)));
SNR_A_fixed_dB = 10*log10(mean(pxx_fixed(inBand)) / mean(pxx_fixed(outBand)));
fprintf('Type-A SNR (theoretical Tx spectrum, in-band vs out-of-band): %.2f dB\n', SNR_A_float_dB);
fprintf('Type-A SNR (fixed-point Tx spectrum, in-band vs out-of-band): %.2f dB\n', SNR_A_fixed_dB);

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Color', 'w', 'Position', [100, 100, 450, 400]);
plot(f/1e6, mag_dB_float, 'Color', [0 0.4470 0.7410], 'LineWidth', 2, 'DisplayName', 'Theoretical (Floating-Point 64-bit)');
hold on;
plot(f/1e6, mag_dB_fixed, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'MC Implementation (Fixed-Point 16-bit)');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-120 10]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
legend('Location', 'southoutside');
exportgraphics(gcf, otfs_figpath('simulink', 'PSD_sim_maxfreq.pdf'), 'ContentType', 'vector');

%% Quantization error between the theoretical and fixed-point waveforms
erro_quantizacao = txOut_oversampled_float - txOut_oversampled_fixed;
mse_hw = mean(abs(erro_quantizacao).^2);
potencia_sinal = mean(abs(txOut_oversampled_float).^2);
nrmse_hw_pct = sqrt(mse_hw / potencia_sinal) * 100;
fprintf('Hardware quantization MSE: %e\n', mse_hw);
fprintf('Normalized Error (NRMSE): %.4f%%\n', nrmse_hw_pct);

%% Demodulated Constellation Overlay (Theory vs Hardware)
% No wireless channel involved - this isolates the fixed-point quantization
% effect alone. Both sides normalized to unit RMS power so only distortion
% shape is compared, not the DAC path's known gain difference.
Xhat_teo_norm = Xhat_otfs_teo(:) / rms(Xhat_otfs_teo(:));
Xhat_sim_norm = Xhat_otfs_sim(:) / rms(Xhat_otfs_sim(:));

evmMeas = comm.EVM('Normalization', 'Average constellation power');
rmsEVM_percent = evmMeas(Xhat_teo_norm, Xhat_sim_norm);
fprintf('RMS EVM (Hardware vs Theory, demodulated constellation): %.2f%%\n', rmsEVM_percent);

fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
hold on;
plot(real(Xhat_teo_norm), imag(Xhat_teo_norm), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 8, 'DisplayName', 'Theoretical (Floating-Point)');
plot(real(Xhat_sim_norm), imag(Xhat_sim_norm), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 6, 'DisplayName', 'Implementation (Fixed-Point)');
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
hold off;

ax = gca;
ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
legend('Location', 'northeast', 'FontName', 'Arial');
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');
exportgraphics(fig_export, otfs_figpath('simulink', 'const_otfs_overlay_maxfreq.pdf'), 'ContentType', 'vector');
disp('Comparative constellation saved as "const_otfs_overlay_maxfreq.pdf"');

%% Simulation only: no IP export, model closed WITHOUT saving
close_system(novo_modelo, 0);
diary off;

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
