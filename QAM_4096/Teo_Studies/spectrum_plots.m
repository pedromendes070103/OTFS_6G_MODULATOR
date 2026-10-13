% =========================================================================
% OTFS SPECTRUM PLOTS (4096-QAM) - THEORETICAL, AND SIMULATED IF AVAILABLE
% =========================================================================
% Does NOT clear the workspace: run this right after one of the BER/EVM
% study scripts (nvalue_study.m, doppler_frac_study.m, snr_sweep_study.m)
% to also plot the actual transmitted/received spectra from that run.
% Run it on its own for just the theoretical (noiseless) spectrum.
%
% The PSD itself is QAM-agnostic (same math as the 4-QAM version) - the
% only difference is generate_otfs_reference_signal.m's extra FATOR_ESCALA
% output, which shifts TX_STREAM_FINAL/TX_STREAM_PDD one slot to the right.
%
% M, N and padLen below must match whatever the simulation script used,
% for the received/combined/final plots to be a meaningful comparison.

% Force this script's own folder to the top of the MATLAB path. There is a
% same-named (but QPSK, different-signature) generate_otfs_reference_signal.m
% in the root Teo_Studies/ folder; without this, running from outside this
% folder can silently resolve to the wrong one depending on path order.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

M = 512;
N = 32;
padLen = 40;
fsamp = 153.6e6;
L = 2;              % Oversampling factor used only for the spectrum plots
fsamp_new = fsamp * L;

%% Theoretical reference signal (always available, self-contained)
[~, ~, ~, ~, tx_stream_final, tx_stream_pdd] = generate_otfs_reference_signal(M, N, padLen);
tx_stream_combined = [tx_stream_pdd; tx_stream_final];

txOut_oversampled = resample(tx_stream_combined, L, 1);
[pxx_tx, f] = pwelch(txOut_oversampled, hanning(2048), 1024, 4096, fsamp_new, 'centered');
mag_dB_tx = 10*log10(pxx_tx / max(pxx_tx));

% In-band mask reused below: the signal's native band is |f| <= fsamp/2
% (fsamp, not fsamp_new, since fsamp_new is only the oversampling used for plotting).
% guardBW skips the shaping filter's roll-off skirt just outside fsamp/2: those
% bins are still several dB above the true floor, and since the averages below
% are taken in LINEAR power, even a few such bins would dominate the mean and
% collapse the ratio. Widen guardBW if the plot still shows visible roll-off
% just past fsamp/2 + guardBW.
guardBW = 20e6;
inBand  = abs(f) <= fsamp/2;
outBand = abs(f) > fsamp/2 + guardBW;

%% "Type A" SNR: mean PSD inside the 153.6 MHz band vs. mean PSD outside it
% Needs no noiseless reference (unlike the exact time-domain SNR below), so it
% is the only one of the two that can also be applied to the noiseless theoretical
% spectrum -- there it measures spectral containment (sidelobe/leakage floor),
% not a true channel SNR, since there is no additive noise to begin with.
SNR_A_teo_dB = 10*log10(mean(pxx_tx(inBand)) / mean(pxx_tx(outBand)));
fprintf('Type-A SNR (theoretical Tx spectrum, in-band vs out-of-band): %.2f dB\n', SNR_A_teo_dB);

FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Color', 'w', 'Position', [100, 100, 500, 300]);
plot(f/1e6, mag_dB_tx, 'Color', [0 0.4470 0.7410], 'LineWidth', 1.5);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-90 5]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_teo_4096.pdf'), 'ContentType', 'vector');

%% Received / combined / final plots - only if a study script has just run
has_sim_data = exist('chOut_pilot', 'var') && exist('chOut_otfs_d', 'var') && exist('numSamps', 'var');

if ~has_sim_data
    disp('No simulation data found in the workspace: only the theoretical spectrum was plotted.');
    disp('Run nvalue_study.m, doppler_frac_study.m or snr_sweep_study.m first for the received/combined/final plots.');
    return;
end

%% Received spectrum (simulated)
rx_stream_combined = [chOut_pilot(1:numSamps); chOut_otfs_d(1:numSamps)];
rxOut_oversampled = resample(rx_stream_combined, L, 1);
[pxx_rx, ~] = pwelch(rxOut_oversampled, hanning(2048), 1024, 4096, fsamp_new, 'centered');
mag_dB_rx = 10*log10(pxx_rx / max(pxx_rx));

% Type-A SNR on the received spectrum: here the in-band power is signal+noise
% and the out-of-band power is (approximately) noise alone, since the OTFS
% signal itself does not occupy beyond |f| > fsamp/2. This is only an estimate
% (assumes the noise PSD is flat across the whole simulated band).
SNR_A_sim_dB = 10*log10(mean(pxx_rx(inBand)) / mean(pxx_rx(outBand)));
fprintf('Type-A SNR (simulated Rx spectrum, in-band vs out-of-band): %.2f dB\n', SNR_A_sim_dB);

figure('Color', 'w', 'Position', [100, 100, 500, 300]);
plot(f/1e6, mag_dB_rx, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1.5);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-90 5]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_rx_4096.pdf'), 'ContentType', 'vector');

%% Combined Tx/Rx spectrum (simple overlay, Rx referenced to Tx's peak so relative loss stays visible)
mag_dB_rx_ref = 10*log10(pxx_rx / max(pxx_tx));

figure('Color', 'w', 'Position', [100, 100, 650, 450]);
hold on;
plot(f/1e6, mag_dB_tx, 'Color', [0, 0.2, 0.5], 'LineWidth', 2, 'DisplayName', 'Transmitted Signal (Tx_{BB})');
plot(f/1e6, mag_dB_rx_ref, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'Received Signal (Rx_{BB})');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-140 5]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
legend('Location', 'best');
hold off;
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_combined_4096.pdf'), 'ContentType', 'vector');

%% Final version: AGC-compensated comparison + exact time-domain SNR
% Only possible if the study script kept the noiseless dopplerOut_pilot/dopplerOut_otfs_d
% (currently only snr_sweep_study.m does; nvalue_study.m/doppler_frac_study.m apply
% awgn(dopplerChannel(...)) inline without storing the intermediate).
has_noiseless_data = exist('dopplerOut_pilot', 'var') && exist('dopplerOut_otfs_d', 'var');

if ~has_noiseless_data
    disp('Skipping the AGC-compensated final comparison: run snr_sweep_study.m first.');
    return;
end

doppler_stream_combined = [dopplerOut_pilot(1:numSamps); dopplerOut_otfs_d(1:numSamps)];

% Exact SNR: noise = noisy signal minus its own noiseless (post-channel) version
pot_sinal_total = mean(abs(doppler_stream_combined).^2);
vetor_ruido_puro = rx_stream_combined - doppler_stream_combined;
pot_ruido_total = mean(abs(vetor_ruido_puro).^2);
SNR_estimado_dB = 10*log10(pot_sinal_total / pot_ruido_total);

fprintf('\n=== Spectral Analysis (Validated) ===\n');
fprintf('Actual channel SNR at the receiver: %.2f dB\n', SNR_estimado_dB);
fprintf('Type-A SNR (in-band vs out-of-band, spectral estimate): %.2f dB (exact method: %.2f dB)\n', ...
    SNR_A_sim_dB, SNR_estimado_dB);

% Virtual AGC: compensates propagation loss without masking the noise floor
ganho_compensacao = max(pxx_tx) / max(pxx_rx(f > -60e6 & f < 60e6));
pxx_rx_compensado = pxx_rx * ganho_compensacao;
mag_dB_rx_final = 10*log10(pxx_rx_compensado / max(pxx_tx));

figure('Color', 'w', 'Position', [100, 100, 600, 350]);
hold on;
plot(f/1e6, mag_dB_tx, 'Color', [0, 0.2, 0.5], 'LineWidth', 2, 'DisplayName', 'Transmitted Signal (Tx_{BB})');
plot(f/1e6, mag_dB_rx_final, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'Received Signal (Rx_{BB})');
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-fsamp/2e6, fsamp/2e6], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-120 5]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal');
ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
legend('Location', 'south');
hold off;
exportgraphics(gcf, otfs_figpath('reference_model', 'PSD_tx_rx_comparison_4096.pdf'), 'ContentType', 'vector');
disp('Final vector plot saved successfully as "PSD_tx_rx_comparison_4096.pdf".');
