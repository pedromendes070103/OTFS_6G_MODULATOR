% =========================================================================
% OTFS THEORY vs HARDWARE - POST-CHANNEL BER, EVM AND CONSTELLATION (4096-QAM)
% =========================================================================
% Does NOT clear the workspace: run this right after
% QAM_4096/Sim_Studies/main_OTFS_pipeline_4096.m (same MATLAB session).
% Takes the DAC-captured hardware waveform (txOut_complex_DAC / hw_stream,
% fixed-point, already validated against theory bit-exactly with no
% channel - see scripts/validation.m) and, separately, the purely
% theoretical waveform (txOut_matrix, floating-point) and pushes BOTH
% through the identical simulated LEO wireless channel (delay + Doppler +
% AWGN) and LMMSE equalizer, so you can see what a real wireless link
% would do to each - and how much the two differ from each other,
% isolating the hardware fixed-point quantization effect from the channel
% effect.
%
% Same structure as Sim_Studies/BER_SNR_Simulink.m (4-QAM); adapted for
% 4096-QAM: the simplified 3-path channel (see Teo_Studies/snr_sweep_study.m
% for why, vs. the 4-path profile the 4-QAM version uses), the qamdemod
% demapper, 96-bit bit-packing, and the tightened PCG settings 4096-QAM
% needs (see Teo_Studies/README.md).

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
required_vars = {'txOut_complex_DAC', 'blocks_3d', 'txOut_matrix', 'txOut_s_Pdd', 'Pdd', ...
    'num_blocks', 'num_data_frames', 'hw_stream', 'frame_len', 'output_matrix_16bit', ...
    'M', 'N', 'padLen', 'fator_escala'};
existing_vars = who;
missing = required_vars(~ismember(required_vars, existing_vars));
if ~isempty(missing)
    error(['Missing variable(s): %s. Run QAM_4096/Sim_Studies/main_OTFS_pipeline_4096.m first, in the ' ...
           'same MATLAB session, then run this script without clearing the workspace.'], strjoin(missing, ', '));
end

%% Wireless channel model - simplified 3-path profile (see Teo_Studies/snr_sweep_study.m)
B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3;
v_kmh_target = sqrt((G_grav*M_e)/(RE+H_sat))*3.6;
c_light = physconst('LightSpeed');
v_ms_target = v_kmh_target/3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c_light (that assumes
% the full orbital velocity is radial, which a satellite passing overhead
% never achieves - see Teo_Studies/leo_doppler_profile.m). Use the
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
k_d_integer = round(fd_target_Hz/doppler_res);

delays_ns = [0, 5, 10];
delay_res = 1/B;
chanParams.pathDelays   = round(delays_ns*1e-9/delay_res);
chanParams.pathGains    = [1, 0.5, 0.25];
chanParams.pathDopplers = [k_d_integer, k_d_integer, k_d_integer];

fsamp = M*df; Meff = M+padLen; numSamps = Meff*N;
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T_sym);

% Kept as the QPSK reference energy (Es=1), matching the originally
% validated otfs_ofdm_pilot_4096.m - awgn(...,'measured') sets the real
% noise from the ACTUAL signal power regardless of this value, so Es only
% tunes the assumed LMMSE regularization strength (n0 below), not the
% true SNR.
Es = mean(abs(pskmod(0:3,4,pi/4).^2));

pilotBin = floor(N/2) + 1;   % Pdd (from main_calc) already has the pilot at this bin
pilotGain = otfs_pilot_gain();              % x16 boost of the pilot frame (4-bit shift in the DAC Output Controller)
pilotRef  = pilotGain * Pdd(1,pilotBin);    % pilot symbol as transmitted

% Hard-decision demapper: undo fator_escala, demodulate, then undo the
% column flip applied by generate_otfs_reference_signal.m
custom_demapper = @(Grid) ...
    fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2));
% ^ real average power (~0.686) of the peak-scaled 4096-QAM reference; the default (1) would understate the EVM by ~17%

num_cycle_frames = min(num_blocks, num_data_frames);
fprintf('Cycling through %d frame(s) common to both theory and hardware capture.\n', num_cycle_frames);

%% SNR sweep: theory and hardware pushed through the identical channel realization pattern
% SNR_vec = 0:5:40;
SNR_vec = 48;
snr_for_constellation = 48;   % Which SNR's last trial to keep for the constellation plots (must be in SNR_vec)
num_zoom_frames = 31;         % frames accumulated (at snr_for_constellation) for the zoomed constellation, so every point appears
show_theory_cloud = true;     % zoomed constellation: also plot the floating-point symbols (light blue) besides the ideal points

num_max_tramas_teste = 1000;

berTeo_vec = zeros(length(SNR_vec), 1);
berHw_vec  = zeros(length(SNR_vec), 1);
evmTeo_vec = zeros(length(SNR_vec), 1);
evmHw_vec  = zeros(length(SNR_vec), 1);

for idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(idx);
    n0 = Es/(10^(SNRdB/10));
    if SNRdB > 45
        regularizacao = 1e-10 * speye(Meff*N);
    else
        regularizacao = n0 * speye(Meff*N);
    end

    total_erros_teo = 0; total_bits_teo = 0; total_evm_teo = 0;
    total_erros_hw  = 0; total_bits_hw  = 0; total_evm_hw  = 0;

    for trial = 1:num_max_tramas_teste
        k = mod(trial-1, num_cycle_frames) + 1;
        Xgrid = blocks_3d(:, :, k);

        start_row = (k-1) * (M*N/8) + 1;
        idx_row_lfsr = mod(start_row - 1, size(output_matrix_16bit, 1)) + 1;
        tx_bits_reais = output_matrix_16bit(idx_row_lfsr : idx_row_lfsr + (M*N/8) - 1, :);

        % --- Theory path: floating-point tx waveform through the channel ---
        % The pilot frame carries the x16 boost of the DAC Output Controller, and the noise has a common level
        % in both frames, set by the power of the data frame (see common/otfs_add_noise.m).
        cleanData_teo = dopplerChannel(txOut_matrix(:,k), fsamp, chanParams);
        chOut_pilot_teo = otfs_add_noise(dopplerChannel(txOut_s_Pdd*pilotGain, fsamp, chanParams), SNRdB, cleanData_teo);
        Ydd_pilot_teo = helperOTFSdemod(chOut_pilot_teo(1:numSamps), M, padLen, 0, 'ZP');
        Hdd_teo = Ydd_pilot_teo * conj(pilotRef) / (abs(pilotRef)^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd_teo);
        chanEst_teo.pathGains = Hdd_teo(sub2ind(size(Hdd_teo), lp, vp));
        chanEst_teo.pathDelays = lp - 1;
        chanEst_teo.pathDopplers = vp - pilotBin;

        chOut_data_teo = otfs_add_noise(cleanData_teo, SNRdB, cleanData_teo);
        rxWindow_teo = chOut_data_teo(1:numSamps);
        G_teo = sparse(getG(M, N, chanEst_teo, padLen, 'ZP'));
        [y_teo, ~] = pcg((G_teo'*G_teo) + regularizacao * sum(abs(chanEst_teo.pathGains).^2), G_teo'*rxWindow_teo, 1e-8, 800);
        Xhat_otfs_teo = helperOTFSdemod(y_teo, M, padLen, 0, 'ZP');

        total_evm_teo = total_evm_teo + evmMeas(Xgrid(:), Xhat_otfs_teo(:));
        rx_bits_teo = demap_to_bits(custom_demapper(Xhat_otfs_teo));
        total_erros_teo = total_erros_teo + biterr(tx_bits_reais, rx_bits_teo);
        total_bits_teo = total_bits_teo + numel(tx_bits_reais);

        % --- Hardware path: fixed-point DAC-captured tx waveform through the SAME channel model ---
        hw_pilot = hw_stream((2*k-2)*frame_len+1 : (2*k-1)*frame_len);
        hw_data  = hw_stream((2*k-1)*frame_len+1 : 2*k*frame_len);

        cleanData_hw = dopplerChannel(hw_data, fsamp, chanParams);
        chOut_pilot_hw = otfs_add_noise(dopplerChannel(hw_pilot, fsamp, chanParams), SNRdB, cleanData_hw);
        Ydd_pilot_hw = helperOTFSdemod(chOut_pilot_hw(1:numSamps), M, padLen, 0, 'ZP');
        Hdd_hw = Ydd_pilot_hw * conj(pilotRef) / (abs(pilotRef)^2 + n0);
        [lp2, vp2] = otfs_detect_taps(Hdd_hw);
        chanEst_hw.pathGains = Hdd_hw(sub2ind(size(Hdd_hw), lp2, vp2));
        chanEst_hw.pathDelays = lp2 - 1;
        chanEst_hw.pathDopplers = vp2 - pilotBin;

        chOut_data_hw = otfs_add_noise(cleanData_hw, SNRdB, cleanData_hw);
        rxWindow_hw = chOut_data_hw(1:numSamps);
        G_hw = sparse(getG(M, N, chanEst_hw, padLen, 'ZP'));
        [y_hw, ~] = pcg((G_hw'*G_hw) + regularizacao * sum(abs(chanEst_hw.pathGains).^2), G_hw'*rxWindow_hw, 1e-8, 800);
        Xhat_otfs_sim = helperOTFSdemod(y_hw, M, padLen, 0, 'ZP');

        total_evm_hw = total_evm_hw + evmMeas(Xgrid(:), Xhat_otfs_sim(:));
        rx_bits_hw = demap_to_bits(custom_demapper(Xhat_otfs_sim));
        total_erros_hw = total_erros_hw + biterr(tx_bits_reais, rx_bits_hw);
        total_bits_hw = total_bits_hw + numel(tx_bits_reais);

        if SNRdB == snr_for_constellation && trial <= num_zoom_frames   % symbols kept for the zoomed constellation
            if trial == 1, zoom_teo = []; zoom_hw = []; end
            zoom_teo = [zoom_teo; Xhat_otfs_teo(:)]; %#ok<AGROW>
            zoom_hw  = [zoom_hw;  Xhat_otfs_sim(:)]; %#ok<AGROW>
        end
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
    end
end

disp(' ');
disp('=== THEORY vs HARDWARE (POST-CHANNEL) SUMMARY - 4096-QAM ===');
disp(table(SNR_vec', berTeo_vec, berHw_vec, evmTeo_vec, evmHw_vec, ...
    'VariableNames', {'SNR_dB', 'BER_Theory', 'BER_Hardware', 'EVM_Theory', 'EVM_Hardware'}));

%% BER comparison
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'BER: Theory vs Hardware (4096-QAM)', 'Color', 'w', 'Position', [100, 100, 700, 450]);
semilogy(SNR_vec, berTeo_vec, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0, 0.2, 0.5], 'DisplayName', 'Theoretical (Floating-Point)');
hold on;
semilogy(SNR_vec, berHw_vec, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'DisplayName', 'MC Implementation (Fixed-Point)');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xlabel('SNR [dB]', 'FontWeight', 'normal');
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal');
legend('Location', 'southwest');
ylim([1e-4 1]);
hold off;
exportgraphics(gcf, otfs_figpath('simulink', 'BER_theory_vs_hardware_4096.pdf'), 'ContentType', 'vector');

%% EVM comparison
figure('Name', 'EVM: Theory vs Hardware (4096-QAM)', 'Color', 'w', 'Position', [100, 100, 700, 450]);
plot(SNR_vec, evmTeo_vec, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0, 0.2, 0.5], 'DisplayName', 'Theoretical (Floating-Point)');
hold on;
plot(SNR_vec, evmHw_vec, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.8500 0.3250 0.0980], 'DisplayName', 'MC Implementation (Fixed-Point)');
grid on;
xlabel('SNR [dB]', 'FontWeight', 'normal');
ylabel('EVM [%]', 'FontWeight', 'normal');
legend('Location', 'northeast');
hold off;
exportgraphics(gcf, otfs_figpath('simulink', 'EVM_theory_vs_hardware_4096.pdf'), 'ContentType', 'vector');

%% Post-channel constellation - Theory only
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_teo_plot(:)), imag(Xhat_otfs_teo_plot(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 4);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('simulink', 'constellation_theory_postchannel_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);

%% Post-channel constellation - Hardware only
figure('Color', 'w', 'Position', [100, 100, 500, 500]);
plot(real(Xhat_otfs_sim_plot(:)), imag(Xhat_otfs_sim_plot(:)), '.', 'Color', [0.8500 0.3250 0.0980], 'MarkerSize', 4);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
exportgraphics(gcf, otfs_figpath('simulink', 'constellation_hardware_postchannel_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);

%% Post-channel constellation overlay - Theory vs Hardware
fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);
hold on;
plot(real(Xhat_otfs_teo_plot(:)), imag(Xhat_otfs_teo_plot(:)), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 6, 'DisplayName', 'Theoretical (Floating-Point)');
plot(real(Xhat_otfs_sim_plot(:)), imag(Xhat_otfs_sim_plot(:)), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 3, 'DisplayName', 'MC Implementation (Fixed-Point)');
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
exportgraphics(fig_export, otfs_figpath('simulink', 'constellation_theory_vs_hardware_overlay_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);
disp('Comparative post-channel constellation saved as "constellation_theory_vs_hardware_overlay_4096.pdf"');

%% Zoom on the central decision regions - Theory vs Hardware
% With 4096 points the full overlay is a cloud. Zooming in on the 4 x 4 central decision regions shows that the equalized
% hardware symbols are well inside their regions, around the ideal points (red crosses). The symbols of num_zoom_frames
% frames are accumulated, so that every region of the window is populated; the window covers whole regions only.
d_lvl = 2 * qam4096_scale();                  % spacing between adjacent levels of the 4096-QAM constellation
half_win = 2 * d_lvl;                         % 4 x 4 whole decision regions (boundaries at -2d ... 2d)
lv = (-1.5:1:1.5) * d_lvl;                    % ideal levels inside the window: +-d/2, +-3d/2
[LI, LQ] = meshgrid(lv, lv);
in_win = @(z) abs(real(z)) < half_win & abs(imag(z)) < half_win;
fig_zoom = figure('Color', 'w', 'Position', [100, 100, 550, 650]);   % taller, for the legend below the square axes
hold on;
if show_theory_cloud
    plot(real(zoom_teo(in_win(zoom_teo))), imag(zoom_teo(in_win(zoom_teo))), '.', ...
        'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 5, 'DisplayName', 'Theoretical (Floating-Point)');
end
plot(real(zoom_hw(in_win(zoom_hw))), imag(zoom_hw(in_win(zoom_hw))), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 4, 'DisplayName', 'MC Implementation (Fixed-Point)');
plot(LI(:), LQ(:), 'x', 'Color', [0.85 0 0], 'MarkerSize', 8, 'LineWidth', 1.8, 'DisplayName', 'Ideal constellation point');
for kb = -2:2                                 % decision boundaries between adjacent points
    xline(kb * d_lvl, '--', 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5, 'HandleVisibility', 'off');
    yline(kb * d_lvl, '--', 'Color', [0.7 0.7 0.7], 'LineWidth', 0.5, 'HandleVisibility', 'off');
end
hold off;
fprintf('Zoomed constellation: %d hardware symbols in the window (%d frames)\n', nnz(in_win(zoom_hw)), num_zoom_frames);
ax = gca; ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
axis([-half_win half_win -half_win half_win]); axis square;
legend('Location', 'southoutside', 'Orientation', 'vertical', 'FontName', 'Arial', 'Box', 'on');   % one entry per line, centred below the axes
xlabel('In-Phase (I)', 'FontName', 'Arial'); ylabel('Quadrature (Q)', 'FontName', 'Arial');
exportgraphics(fig_zoom, otfs_figpath('simulink', 'constellation_zoom_theory_vs_hardware_4096.pdf'), 'ContentType', 'image', 'Resolution', 600);
disp('Zoomed constellation saved as "constellation_zoom_theory_vs_hardware_4096.pdf"');

%% Helper Functions
function rx_bits = demap_to_bits(rx_integers)
    rx_bits = zeros(size(rx_integers, 1), 96);
    p2 = 2.^(11:-1:0);
    for col = 1:8
        sym_col = rx_integers(:, col);
        for b = 1:12
            rx_bits(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
        end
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
