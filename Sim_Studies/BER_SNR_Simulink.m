% =========================================================================
% OTFS THEORY vs HARDWARE - POST-CHANNEL BER, EVM AND CONSTELLATION
% =========================================================================
% The pilot frame carries the x16 amplification of the design (see
% common/otfs_pilot_gain.m) and the noise has the same level in the pilot
% and data frames (common/otfs_add_noise.m).
%
% Does NOT clear the workspace: run this right after
% Sim_Studies/main_OTFS_pipeline.m (same MATLAB session). Takes
% the DAC-captured hardware waveform (txOut_complex_DAC / hw_stream,
% fixed-point, already validated against theory bit-exactly with no
% channel) and, separately, the purely theoretical waveform (txOut_matrix,
% floating-point) and pushes BOTH through the identical simulated LEO
% wireless channel (delay + Doppler + AWGN) and LMMSE equalizer, so you can
% see what a real wireless link would do to each - and how much the two
% differ from each other, isolating the hardware fixed-point quantization
% effect from the channel effect.
%
% Mirrors what Teo_Studies/spectrum_plots.m does for the transmitted
% spectrum (theoretical vs simulated), but for the post-channel,
% equalized, demodulated constellation and its BER/EVM instead.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

required_vars = {'txOut_complex_DAC', 'blocks_3d', 'txOut_matrix', 'txOut_s_Pdd', 'Pdd', ...
    'num_blocks', 'num_data_frames', 'hw_stream', 'frame_len', 'output_matrix_16bit', 'M', 'N', 'padLen'};
existing_vars = who;
missing = required_vars(~ismember(required_vars, existing_vars));
if ~isempty(missing)
    error(['Missing variable(s): %s. Run Sim_Studies/main_OTFS_pipeline.m first, in the same MATLAB ' ...
           'session, then run this script without clearing the workspace.'], strjoin(missing, ', '));
end

%% Wireless channel model (same LEO profile as Teo_Studies/snr_sweep_study.m)
B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3;
v_kmh_target = sqrt((G_grav*M_e)/(RE+H_sat))*3.6;
c_light = physconst('LightSpeed');
v_ms_target = v_kmh_target/3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c_light (that assumes
% the full orbital velocity is radial, which a satellite passing overhead
% never achieves - see common/leo_doppler_profile.m). Use the
% radial-velocity component at the edge of the visible arc (min. elevation
% alpha_deg) instead - the true worst case for an observer directly below
% the orbital plane.
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H_sat)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H_sat)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
v_radial_max = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c_light;

T_sym = (M+padLen)/(M*df);
doppler_res = 1/(N*T_sym);
kd = fd_target_Hz/doppler_res;
k_d_integer = round(fd_target_Hz/doppler_res);

delays_ns = [0, 75.9, 151.8, 227.7];
delay_res = 1/B;
chanParams.pathDelays   = round(delays_ns*1e-9/delay_res);
chanParams.pathGains    = [1, 0.264, 0.16, 0.097];
chanParams.pathDopplers = [kd, kd, kd, kd];

fsamp = M*df; Meff = M+padLen; numSamps = Meff*N;
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T_sym);
Es = mean(abs(pskmod(0:3,4,pi/4).^2));

pilotBin = floor(N/2) + 1;   % Pdd (from main_calc) already has the pilot at this bin
pilotGain = otfs_pilot_gain();   % x16 amplification of the pilot frame (4-bit shift in the DAC Output Controller)
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
evmMeas = comm.EVM('Normalization', 'Average constellation power');

% Scale convention. helperOTFSmod (used by the Teo_Studies scripts) divides the time-domain signal by M and
% helperOTFSdemod multiplies by M to undo it, but the reference generator and the hardware use a bare ifft (no 1/M).
% Demodulating such signals with helperOTFSdemod leaves a spurious factor M in the channel estimate, so the
% regularization of the LMMSE (n0 = Es/SNR) becomes M^2 too small and the equalizer degenerates towards zero-forcing.
% demodNoM undoes the M of helperOTFSdemod, i.e. it is the plain FFT that inverts the hardware's bare ifft.
demodNoM = @(x) helperOTFSdemod(x, M, padLen, 0, 'ZP') / M;
hw_gain = 1.5;    % known gain of the DAC path (see main_OTFS_pipeline.m), removed so the hardware stream has the theoretical scale

num_cycle_frames = min(num_blocks, num_data_frames);
fprintf('Cycling through %d frame(s) common to both theory and hardware capture.\n', num_cycle_frames);

%% SNR sweep: theory and hardware pushed through the identical channel realization pattern
% SNR_vec = 0:5:40;
SNR_vec = 18;
snr_for_constellation = 18;   % Which SNR's last trial to keep for the constellation plots (must be in SNR_vec)

num_max_tramas_teste = 1000;

berTeo_vec = zeros(length(SNR_vec), 1);
berHw_vec  = zeros(length(SNR_vec), 1);
evmTeo_vec = zeros(length(SNR_vec), 1);
evmHw_vec  = zeros(length(SNR_vec), 1);

for idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(idx);
    n0 = Es/(10^(SNRdB/10));

    total_erros_teo = 0; total_bits_teo = 0; total_evm_teo = 0;
    total_erros_hw  = 0; total_bits_hw  = 0; total_evm_hw  = 0;

    for trial = 1:num_max_tramas_teste
        k = mod(trial-1, num_cycle_frames) + 1;
        Xgrid = blocks_3d(:, :, k);

        start_row = (k-1) * (M*N/8) + 1;
        idx_row_lfsr = mod(start_row - 1, size(output_matrix_16bit, 1)) + 1;
        tx_bits_reais = output_matrix_16bit(idx_row_lfsr : idx_row_lfsr + (M*N/8) - 1, :);

        % --- Theory path: floating-point tx waveform through the channel ---
        % The pilot carries the x16 amplification (pilotGain), on top of txOut_s_Pdd/Pdd from the pipeline workspace.
        % The noise has a common level in both frames, set by the power of the data frame (see common/otfs_add_noise.m).
        cleanData_teo = dopplerChannel(txOut_matrix(:,k), fsamp, chanParams);
        chOut_pilot_teo = otfs_add_noise(dopplerChannel(txOut_s_Pdd*pilotGain, fsamp, chanParams), SNRdB, cleanData_teo);
        Ydd_pilot_teo = demodNoM(chOut_pilot_teo(1:numSamps));
        Hdd_teo = Ydd_pilot_teo * conj(pilotGain*Pdd(1,pilotBin)) / (abs(pilotGain*Pdd(1,pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd_teo);
        chanEst_teo.pathGains = Hdd_teo(sub2ind(size(Hdd_teo), lp, vp));
        chanEst_teo.pathDelays = lp - 1;
        chanEst_teo.pathDopplers = vp - pilotBin;

        chOut_data_teo = otfs_add_noise(cleanData_teo, SNRdB, cleanData_teo);
        rxWindow_teo = chOut_data_teo(1:numSamps);
        G_teo = sparse(getG(M, N, chanEst_teo, padLen, 'ZP'));
        [y_teo, ~] = pcg((G_teo'*G_teo) + n0*speye(Meff*N), G_teo'*rxWindow_teo, 1e-3, 100);
        Xhat_otfs_teo = demodNoM(y_teo);

        total_evm_teo = total_evm_teo + evmMeas(Xgrid(:), Xhat_otfs_teo(:));
        rx_bits_teo = demap_to_bits(custom_demapper(Xhat_otfs_teo), M, N);
        total_erros_teo = total_erros_teo + biterr(tx_bits_reais, rx_bits_teo);
        total_bits_teo = total_bits_teo + numel(tx_bits_reais);

        % --- Hardware path: fixed-point DAC-captured tx waveform through the SAME channel model ---
        hw_pilot = hw_stream((2*k-2)*frame_len+1 : (2*k-1)*frame_len) / hw_gain;
        hw_data  = hw_stream((2*k-1)*frame_len+1 : 2*k*frame_len) / hw_gain;

        cleanData_hw = dopplerChannel(hw_data, fsamp, chanParams);
        chOut_pilot_hw = otfs_add_noise(dopplerChannel(hw_pilot, fsamp, chanParams), SNRdB, cleanData_hw);
        Ydd_pilot_hw = demodNoM(chOut_pilot_hw(1:numSamps));
        Hdd_hw = Ydd_pilot_hw * conj(pilotGain*Pdd(1,pilotBin)) / (abs(pilotGain*Pdd(1,pilotBin))^2 + n0);
        [lp2, vp2] = otfs_detect_taps(Hdd_hw);
        chanEst_hw.pathGains = Hdd_hw(sub2ind(size(Hdd_hw), lp2, vp2));
        chanEst_hw.pathDelays = lp2 - 1;
        chanEst_hw.pathDopplers = vp2 - pilotBin;

        chOut_data_hw = otfs_add_noise(cleanData_hw, SNRdB, cleanData_hw);
        rxWindow_hw = chOut_data_hw(1:numSamps);
        G_hw = sparse(getG(M, N, chanEst_hw, padLen, 'ZP'));
        [y_hw, ~] = pcg((G_hw'*G_hw) + n0*speye(Meff*N), G_hw'*rxWindow_hw, 1e-3, 100);
        Xhat_otfs_sim = demodNoM(y_hw);

        total_evm_hw = total_evm_hw + evmMeas(Xgrid(:), Xhat_otfs_sim(:));
        rx_bits_hw = demap_to_bits(custom_demapper(Xhat_otfs_sim), M, N);
        total_erros_hw = total_erros_hw + biterr(tx_bits_reais, rx_bits_hw);
        total_bits_hw = total_bits_hw + numel(tx_bits_reais);
    end

    berTeo_vec(idx) = total_erros_teo / total_bits_teo;
    berHw_vec(idx)  = total_erros_hw / total_bits_hw;
    evmTeo_vec(idx) = total_evm_teo / num_max_tramas_teste;
    evmHw_vec(idx)  = total_evm_hw / num_max_tramas_teste;

    fprintf('SNR %2d dB | BER teo: %.2e | BER hw: %.2e | EVM teo: %.2f%% | EVM hw: %.2f%%\n', ...
        SNRdB, berTeo_vec(idx), berHw_vec(idx), evmTeo_vec(idx), evmHw_vec(idx));

    if SNRdB == snr_for_constellation
        Xhat_otfs_teo_plot = Xhat_otfs_teo;
        Xhat_otfs_sim_plot = Xhat_otfs_sim;
        Xgrid_plot = Xgrid;
    end
end

disp(' ');
disp('=== THEORY vs HARDWARE (POST-CHANNEL) SUMMARY ===');
disp(table(SNR_vec', berTeo_vec, berHw_vec, evmTeo_vec, evmHw_vec, ...
    'VariableNames', {'SNR_dB', 'BER_Theory', 'BER_Hardware', 'EVM_Theory', 'EVM_Hardware'}));

%% BER comparison
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'BER: Theory vs Hardware', 'Color', 'w', 'Position', [100, 100, 700, 450]);
semilogy(SNR_vec, berTeo_vec, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0, 0.2, 0.5], 'DisplayName', 'Theoretical (Floating-Point)');
hold on;
semilogy(SNR_vec, berHw_vec, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'DisplayName', 'Hardware (Fixed-Point)');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xlabel('SNR [dB]', 'FontWeight', 'normal');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal');
legend('Location', 'southwest');
ylim([1e-6 1]);
hold off;
exportgraphics(gcf, otfs_figpath('simulink', 'BER_theory_vs_hardware.pdf'), 'ContentType', 'vector');

%% EVM comparison
figure('Name', 'EVM: Theory vs Hardware', 'Color', 'w', 'Position', [100, 100, 700, 450]);
plot(SNR_vec, evmTeo_vec, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0, 0.2, 0.5], 'DisplayName', 'Theoretical (Floating-Point)');
hold on;
plot(SNR_vec, evmHw_vec, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'DisplayName', 'Hardware (Fixed-Point)');
grid on;
xlabel('SNR [dB]', 'FontWeight', 'normal');
ylabel('EVM [%]', 'FontWeight', 'normal');
legend('Location', 'northeast');
hold off;
exportgraphics(gcf, otfs_figpath('simulink', 'EVM_theory_vs_hardware.pdf'), 'ContentType', 'vector');

%% Post-channel constellation - Theory only
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_teo_plot(:)), imag(Xhat_otfs_teo_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('simulink', 'constellation_theory_postchannel.pdf'), 'ContentType', 'vector');

%% Post-channel constellation - Hardware only
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_sim_plot(:)), imag(Xhat_otfs_sim_plot(:)), '.', 'Color', [0.8500 0.3250 0.0980], 'MarkerSize', 6);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('simulink', 'constellation_hardware_postchannel.pdf'), 'ContentType', 'vector');

%% Post-channel constellation overlay - Theory vs Hardware
% Finer received-point markers plus the ideal (unequalized) transmitted
% points overlaid as red crosses, same convention as
% Teo_Studies/snr_sweep_study.m's "received constellation with ideal
% transmitted points overlaid" plot.
fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
hold on;
plot(real(Xhat_otfs_teo_plot(:)), imag(Xhat_otfs_teo_plot(:)), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 4, 'DisplayName', 'Theoretical (Floating-Point)');
plot(real(Xhat_otfs_sim_plot(:)), imag(Xhat_otfs_sim_plot(:)), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 2, 'DisplayName', 'Hardware (Fixed-Point)');

tx_points = unique(round(Xgrid_plot(:), 6));
plot(real(tx_points), imag(tx_points), 'x', 'Color', [0.85, 0, 0], ...
    'MarkerSize', 7, 'LineWidth', 1.5, 'DisplayName', 'Ideal (Transmitted)');

xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
hold off;

ax = gca;
ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
legend('Location', 'best', 'FontName', 'Arial');
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');
exportgraphics(fig_export, otfs_figpath('simulink', 'const_sim_overlay.pdf'), 'ContentType', 'vector');
disp('Comparative post-channel constellation saved as "const_sim_overlay.pdf"');


%% Helper Functions
function rx_bits = demap_to_bits(rx_integers, M, N)
    rx_bits = zeros(M*N/8, 16);
    for col = 1:8
        rx_bits(:, 2*col - 1) = floor(rx_integers(:, col) / 2);
        rx_bits(:, 2*col)     = mod(rx_integers(:, col), 2);
    end
end

function y = dopplerChannel(x,fs,chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize+maxPathDelay,1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize+maxPathDelay,1);
        pathShift = frequencyOffset(x,fs,chanParams.pathDopplerFreqs(k));
        pathOut(1+chanParams.pathDelays(k):chanParams.pathDelays(k)+txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen;
        lmax = max(padLen, max(chanParams.pathDelays));
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N;
    P = length(chanParams.pathDelays);

    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end

    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
