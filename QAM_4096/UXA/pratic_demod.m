% =========================================================================
% OTFS HARDWARE DEMODULATION - UXA CAPTURED IQ DATA (4096-QAM)
% =========================================================================
% Demodulates OTFS IQ data captured from the UXA signal/spectrum analyzer:
% correlates the capture against the theoretical reference to locate each
% transmitted block, discovers the CFO, estimates the delay-Doppler
% channel from the pilot, equalizes (LMMSE), demodulates, and checks
% BER/EVM against the known LFSR reference. Same structure as the 4-QAM
% version; adapted for 4096-QAM (see Teo_Studies/README.md for the general
% differences, and the CFO note below for the one change specific to this
% file).
%
% Requires the captured IQ data already loaded into a variable named Y
% (a column vector of complex baseband samples) before running this script -
% e.g. from your UXA capture import routine. This script does NOT clear the
% workspace, so Y survives if you load it first and then run this file.
% Capture to analyse (files in data/uxa_captures/, see data/README.md):
%   - by default iq_4096_pilot.mat (31 blocks, design with the pilot amplified by 16);
%   - set  capture_file = '...';  before running to use another file. For the captures of the earlier
%     build with a pilot of unit amplitude (iq_4096_10ms.mat, iq_gain4096_*.mat, ...) also set
%     pilot_gain = 1; K_taps = 4; two_sided_taps = [];
%   - or load your own complex baseband column vector into Y before running.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if exist('capture_file', 'var') || ~exist('Y', 'var')
    if ~exist('capture_file', 'var'), capture_file = 'iq_4096_pilot.mat'; end
    qam4096_set_norm(capture_file);   % normalization of the build that produced the capture (see qam4096_set_norm)
    otfs_S = load(otfs_datapath(capture_file), 'Y'); Y = otfs_S.Y; clear otfs_S
end

%% General Parameters
M = 512; N = 32; padLen = 40; padType = 'ZP';
if ~exist('K_taps', 'var'), K_taps = 7; end   % delay taps kept in the delay-Doppler channel estimate (set before running to sweep)
if ~exist('two_sided_taps', 'var'), two_sided_taps = [20 39]; end   % [taps before, taps after] the pilot, read in the time domain (see estimateTwoSidedTaps); [] = one-sided model with K_taps
if ~exist('pilot_gain', 'var'), pilot_gain = otfs_pilot_gain(); end   % pilot amplitude of the capture: 16 (design), 1 for the earlier unit-pilot captures
Fs = 153.6e6;

% Which transmitted block to analyze in the single-block sanity-check
% section below (correlation plot, CFO/channel estimation, EVM, BER,
% debug graphs). Change only this value - it propagates everywhere.
blockToAnalyze = 1;

%% Theoretical reference signal (see Teo_Studies/generate_otfs_reference_signal.m)
[blocks_3d, output_matrix_16bit, num_blocks, fator_escala, ~, tx_stream_pdd, ~, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);

pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N);
Pdd(1, pilotBin) = pilot_gain * exp(1i*pi/4);

frame_len = size(txOut_matrix, 1);   % (M+padLen)*N, one block's sample count
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2));
% ^ real average power (~0.686) of the peak-scaled 4096-QAM reference; the default (1) would understate the EVM by ~17%

% Hard-decision demapper: undo fator_escala, demodulate, then undo the
% column flip applied by generate_otfs_reference_signal.m
custom_demapper = @(Grid) ...
    fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));

%% Theoretical correlation demo (proof of concept, before touching the real capture)
% Confirms the correlation-based block-detection method works on a
% synthetic noisy version of the theoretical signal. Unaffected by QAM
% order - it only correlates waveform magnitude, not symbol values.
SNRdB_demo = 20;
teo_noisy = awgn(txOut_matrix(:), SNRdB_demo, 'measured');
dados_rx_demo = teo_noisy / rms(teo_noisy);

fprintf('--- Theoretical correlation demo (SNR = %d dB) ---\n', SNRdB_demo);
for i = 1:2
    bloco_atual = txOut_matrix(:, i);
    [acor_loop, lags_loop] = xcorr(dados_rx_demo, bloco_atual);
    [max_pico, idx_pico] = max(abs(acor_loop));
    atraso_pico = lags_loop(idx_pico);
    fprintf('Block %d: complex-correlation spike %.2f at delay %d.\n', i, max_pico, atraso_pico);

    FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
    set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
    figure('Name', sprintf('Theoretical Complex Correlation - Block %d', i));
    plot(lags_loop, abs(acor_loop), 'LineWidth', 1.5); hold on;
    plot(atraso_pico, max_pico, 'ro', 'MarkerSize', 8, 'LineWidth', 2);
    xlabel('Delay [samples]'); ylabel('Magnitude'); grid on;
    xlim([max(0, atraso_pico - 4000), atraso_pico + 4000]);
end

% Robust magnitude-based correlation (immune to CFO/phase - see correlate_block_magnitude below)
fprintf('\n--- Theoretical magnitude correlation demo (%d blocks) ---\n', num_blocks);
for i = 1:num_blocks
    [atraso_pico, max_pico] = correlate_block_magnitude(teo_noisy, txOut_matrix(:, i));
    fprintf('Block %2d | Spike: %.4f | Delay: %d\n', i, max_pico, atraso_pico);
    if i == 1
        plot_magnitude_correlation(teo_noisy, txOut_matrix(:, i), i, 'Theoretical Magnitude Correlation');
    end
end

%% Locate each reference block in the real UXA capture (robust magnitude correlation)
rxRaw = Y(:);
rxRaw_norm = rxRaw / rms(rxRaw);
limiar_pico = 0.25;

fprintf('\n--- Locating %d reference blocks in the captured signal ---\n', num_blocks);
hist_atraso = zeros(num_blocks, 1);
hist_pico = zeros(num_blocks, 1);
for i = 1:num_blocks
    [atraso_pico, max_pico] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:, i));
    hist_atraso(i) = atraso_pico;
    hist_pico(i) = max_pico;
    fprintf('Block %2d | Spike: %.4f | Delay: %d\n', i, max_pico, atraso_pico);
    if i == 1
        plot_magnitude_correlation(rxRaw_norm, txOut_matrix(:, i), i, 'Hardware Magnitude Correlation');
    end
end
blocos_detetados = sum(hist_pico > limiar_pico);
fprintf('\n%d of %d blocks detected above threshold %.2f.\n', blocos_detetados, num_blocks, limiar_pico);

%% Confirm the signal sits where expected (visual sanity check)
init_data = hist_atraso(blockToAnalyze) + 1;   % Sample index where blockToAnalyze's data starts

figure('Name', 'Raw Hardware Signal Analysis');
subplot(2,1,1);
plot(abs(rxRaw));
xlabel('Sample'); ylabel('Amplitude'); grid on; hold on;
xline(init_data, 'r', 'LineWidth', 2, 'Label', 'Data Start');
xline(init_data - frame_len, 'g', 'LineWidth', 2, 'Label', 'Pilot Start');

subplot(2,1,2);
plot(real(rxRaw), 'b'); hold on;
plot(imag(rxRaw), 'Color', [1 0.5 0]);
legend('In-Phase (I)', 'Quadrature (Q)');
xlabel('Sample'); ylabel('Amplitude'); grid on;
xlim([init_data - 5000, init_data + 5000]);

%% CFO discovery and channel estimation (blockToAnalyze, reused for every block below)
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;

idx_start_data = init_data;
idx_start_pilot = idx_start_data - frame_len;

% --- In-situ SNR / n0 estimate, from this capture's own ZP guard samples ---
% (see UXA/pratic_demod.m's 4-QAM version for why this is preferred over an
% assumed/instrument-reported SNR: it uses the exact same gain/attenuation
% state as the data itself, with no analyzer calibration guesswork).
rxWindow_data_raw = rxRaw_dc(idx_start_data : idx_start_data + frame_len - 1);
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1 : (col+1)*padLen) = seg_start : seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_data_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_data_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
fprintf('\nIn-situ SNR (Block %d): %.2f dB\n', blockToAnalyze, snr_insitu_dB);

snr_est_linear = 10^(snr_insitu_dB/10);
n0_real = 1 / snr_est_linear;

% --- Fine CFO sweep, maximizing the pilot's delay-Doppler peak sharpness ---
% NOTE: the 4-QAM version of this script finds the CFO from the DATA window
% via a QPSK 4th-power metric (mean(Y.^4)), which works because QPSK is
% constant-modulus and 4-fold symmetric - raising it to the 4th power
% collapses all 4 phase states to one, leaving a clean peak at 4x CFO.
% 4096-QAM has 4096 different amplitude/phase combinations, so that trick
% no longer cleanly removes the modulation. Using the PILOT window instead
% works for any QAM order: the pilot is always the same fixed
% delay-Doppler impulse (exp(i*pi/4) at one bin) regardless of the data's
% modulation, and a wrong CFO smears/rotates that impulse across
% delay-Doppler bins, lowering its peak magnitude - so the CFO that
% maximizes the pilot's peak sharpness is the correct one.
rxWindow_pilot_raw = rxRaw_dc(idx_start_pilot : idx_start_pilot + frame_len - 1);
t_janela = (0:length(rxWindow_pilot_raw)-1)' / Fs;

fprintf('\nSearching for the exact CFO...\n');
cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_pilot_raw .* exp(-1i * 2 * pi * cfo_test(k) * t_janela);
    Ydd_test = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    metrica(k) = max(abs(Ydd_test(:)));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
fprintf('Hardware CFO (pilot peak): %d Hz.\n', true_cfo);

rxRaw_cfo = rxRaw_dc .* exp(-1i * 2 * pi * true_cfo * t_full);
fc_carrier = 3.5e9;                   % carrier frequency (Hz), used to predict the drift from the CFO

% --- Fine CFO from the phase of the pilot across blocks ---
% The pilot-peak metric above is almost flat within +-100 Hz of the true
% offset (0.02% drop), so a residual of ~100 Hz is left. For 4-QAM the
% resulting rotation is removed by the hard-decision residual correction,
% since every decision is right; for 4096-QAM it is not (a few degrees move
% the outer points by more than one grid step), so it is removed here: the
% phase of the dominant pilot tap advances from block to block at the rate
% of the residual offset, and the slope of a line fitted to it versus the
% pilot start time gives that offset. The pilots are delay-corrected for
% this estimate only (see the fractional-delay section below), so that the
% dominant tap is not distorted by the sub-sample delay.
if ~exist('apply_fine_cfo', 'var'), apply_fine_cfo = true; end   % set to false before running to reproduce the coarse-CFO results
if apply_fine_cfo
    fc_valid = find(hist_pico > limiar_pico);
    fc_starts = hist_atraso(fc_valid) + 1 - frame_len;
    fc_starts = fc_starts(fc_starts >= 1 & (fc_starts + 2*frame_len - 1) <= length(rxRaw_cfo));
    [~, ~, fc_fd] = estimateFracDelayModel(rxRaw_cfo, fc_starts, frame_len, ...
        M, N, padLen, padType, cfo_to_ppm(true_cfo, fc_carrier));
    [fc_pos, fc_ord] = sort(fc_fd.pos); fc_tau = fc_fd.tauBlock(fc_ord);
    fc_ph = zeros(numel(fc_starts), 1);
    for k = 1:numel(fc_starts)
        Ydd_k = helperOTFSdemod(fracDelayFrame(rxRaw_cfo, fc_starts(k), frame_len, ...
            interp1(fc_pos, fc_tau, fc_starts(k), 'nearest', 'extrap')), M, padLen, 0, padType);
        [~, i_pk] = max(abs(Ydd_k(:)));
        fc_ph(k) = angle(Ydd_k(i_pk));
    end
    [fc_t, fc_o] = sort(fc_starts / Fs);
    fc_ph = unwrap(fc_ph(fc_o));
    fc_p = polyfit(fc_t, fc_ph, 1);
    fine_cfo = fc_p(1) / (2*pi);
    fprintf('Fine CFO from the pilot phase: %+.1f Hz (fit residual %.2f deg rms over %.2f ms).\n', ...
        fine_cfo, rms(fc_ph - polyval(fc_p, fc_t))*180/pi, (fc_t(end) - fc_t(1))*1e3);
    true_cfo = true_cfo + fine_cfo;
    fprintf('Hardware CFO: %.1f Hz.\n', true_cfo);
    rxRaw_cfo = rxRaw_dc .* exp(-1i * 2 * pi * true_cfo * t_full);
end

%% Fractional sampling-delay (clock drift) correction
% The RF-DAC and the UXA do not share a sampling clock, so the fractional part
% of the delay between them drifts from block to block (about 1 sample every
% ~30 blocks for a ~1 ppm clock error). The block detection above only
% resolves whole samples, so this fractional part stays uncorrected and makes
% the EVM depend on the block (see Auxiliar_functions/README.md).
%
% Model: the fractional delay of a block whose pilot starts at sample p is
%       tau(p) = ppm*1e-6*p + tau0      (samples, wrapped to [-0.5, 0.5])
% It is estimated blindly, from the PILOT of every valid block only (no
% knowledge of the transmitted data): the tau that maximizes the sharpness of
% the pilot's delay-Doppler peak. The per-block values are then fitted with a
% line, using CFO/fc as prior for the drift rate (same relative clock error).
% Every block is delayed by tau(p) (FFT phase ramp) before demodulation.
if ~exist('apply_frac_delay_correction', 'var'), apply_frac_delay_correction = true; end   % set to false before running to reproduce the uncorrected results
frac_ppm = 0; frac_tau0 = 0;
if apply_frac_delay_correction
    fd_valid = find(hist_pico > limiar_pico);
    fd_pilotStarts = hist_atraso(fd_valid) + 1 - frame_len;
    fd_ok = fd_pilotStarts >= 1 & (fd_pilotStarts + 2*frame_len - 1) <= length(rxRaw_cfo);
    fd_pilotStarts = fd_pilotStarts(fd_ok);
    fprintf('\nEstimating the fractional sampling delay on %d blocks (pilot only)...\n', numel(fd_pilotStarts));
    [frac_ppm, frac_tau0, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
        M, N, padLen, padType, cfo_to_ppm(true_cfo, fc_carrier));
    fprintf('Drift fit: %+.3f ppm (CFO/fc prior: %+.3f ppm), tau0 = %+.3f sample, residual rms = %.3f sample (%d of %d blocks used).\n', ...
        frac_ppm, fd_info.ppm_prior, frac_tau0, fd_info.rmsRes, nnz(fd_info.keep), numel(fd_info.keep));
    if ~fd_info.ok
        warning('Fractional-delay fit is not reliable (few blocks or large residual): correction disabled.');
        apply_frac_delay_correction = false;
    end
end
if apply_frac_delay_correction
    % Per-block delay (model + integer-sample fix); blocks are looked up by their pilot start position.
    [fd_posSorted, fd_ord] = sort(fd_info.pos);
    fd_tauSorted = fd_info.tauBlock(fd_ord);
    tauOf = @(pilotStart) interp1(fd_posSorted, fd_tauSorted, pilotStart, 'nearest', 'extrap');
    if ~isempty(fd_info.fixedBlocks)
        fprintf('Integer-sample fix applied to %d block(s) whose delay sits at the +-0.5 boundary (pilot peak restored to delay row %d).\n', ...
            numel(fd_info.fixedBlocks), fd_info.refRow);
    end
    fprintf('tau at the analyzed block (%d): %+.3f sample.\n', blockToAnalyze, tauOf(idx_start_pilot));

    % Re-measure the in-situ noise on the corrected block: without the correction,
    % the delay error leaks signal energy into the ZP guard samples and n0 is overestimated.
    fd_guard = zeros(1, N*padLen);
    for col = 0:N-1
        seg_start = col*(M+padLen) + M + 1;
        fd_guard(col*padLen+1 : (col+1)*padLen) = seg_start : seg_start+padLen-1;
    end
    fd_win = fracDelayFrame(rxRaw_cfo, idx_start_data, frame_len, tauOf(idx_start_pilot));
    fd_noise = mean(abs(fd_win(fd_guard)).^2);
    fd_signal = mean(abs(fd_win).^2) - fd_noise;
    fprintf('In-situ SNR of the analyzed block after the correction: %.2f dB (before: %.2f dB).\n', ...
        10*log10(fd_signal/fd_noise), snr_insitu_dB);
    n0_real = fd_noise / fd_signal;
else
    tauOf = @(pilotStart) 0;
end

% --- Channel estimation from the pilot (single strongest path) ---
rxIn_pilot = fracDelayFrame(rxRaw_cfo, idx_start_pilot, frame_len, tauOf(idx_start_pilot));
Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);

% Single dominant path plus its adjacent-delay leakage taps (sub-sample
% timing offset - see estimateMultipathTaps below), instead of just the
% single strongest bin (see UXA/pratic_demod.m's 4-QAM version for how this
% tap count was determined empirically on this same RF chain).
chanEst = estimateMultipathTaps(Hdd, pilotBin, M, K_taps);
if ~isempty(two_sided_taps), chanEst = estimateTwoSidedTaps(rxIn_pilot, Hdd, pilotBin, M, N, padLen, two_sided_taps); end

figure('Name', 'Channel Response');
mesh(0:1:N-1, 0:1:M-1, abs(Hdd));
view([-9.441 62.412]);

%% Equalize and demodulate blockToAnalyze (sanity check before the automated loop)
Meff = padLen + M;
G = getGtwoSided(M, N, chanEst, padLen);   % same matrix as getG for delays >= 0

rxWindow_data = fracDelayFrame(rxRaw_cfo, idx_start_data, frame_len, tauOf(idx_start_pilot));
y_otfs = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow_data);
Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);

% --- Decision-directed residual gain/phase correction ---
% Same idea as the 4-QAM version: the pilot burst is far weaker than a
% data block (a single DD-domain impulse vs. a fully-loaded grid), so its
% channel estimate is noisy. Re-quantizing to the nearest ideal 4096-QAM
% points gives a data-driven reference to LS-fit and divide out any
% remaining constant complex gain/phase error.
rx_int_hardDec = qamdemod(Xhat_otfs / fator_escala, 4096, 'UnitAveragePower', false);
hardDec = qammod(rx_int_hardDec, 4096, 'UnitAveragePower', false) * fator_escala;
residualGain = sum(conj(hardDec(:)) .* Xhat_otfs(:)) / sum(abs(hardDec(:)).^2);
fprintf('Residual pilot-based channel-estimation error: %+.2f%% magnitude, %+.2f deg phase\n', ...
    100*(abs(residualGain)-1), rad2deg(angle(residualGain)));
Xhat_otfs = Xhat_otfs / residualGain;

constDiagOTFS = comm.ConstellationDiagram( ...
    'ReferenceConstellation', qammod(0:4095, 4096, 'UnitAveragePower', false) * fator_escala, ...
    'XLimits', [-1.2 1.2], 'YLimits', [-1.2 1.2], ...
    'Title', 'OTFS Hardware: LMMSE & CFO Correction (4096-QAM)');
constDiagOTFS(Xhat_otfs(:));

% EVM against the nearest ideal 4096-QAM points (no theoretical reference
% needed - hard-decision requantize, then measure the residual)
rx_int_nearest = qamdemod(Xhat_otfs / fator_escala, 4096, 'UnitAveragePower', false);
Y_ref = qammod(rx_int_nearest, 4096, 'UnitAveragePower', false) * fator_escala;
evm_rms_pct = sqrt(mean(abs(Xhat_otfs(:) - Y_ref(:)).^2) / mean(abs(Y_ref(:)).^2)) * 100;
fprintf('\n--- Analog Signal Quality (Block %d) ---\n', blockToAnalyze);
fprintf('EVM (RMS, vs. nearest ideal 4096-QAM points): %.2f%%\n', evm_rms_pct);

% EVM against the actual theoretical symbols of blockToAnalyze
EVM_vs_theory = evmMeas(reshape(blocks_3d(:,:,blockToAnalyze), [], 1), Xhat_otfs(:));
fprintf('EVM (RMS, vs. theoretical Block %d): %.2f%%\n', blockToAnalyze, EVM_vs_theory);

% --- BER (blockToAnalyze) ---
rx_integers = custom_demapper(Xhat_otfs);
rx_bits = zeros(M*N/8, 96);
p2 = 2.^(11:-1:0);
for col = 1:8
    sym_col = rx_integers(:, col);
    for b = 1:12
        rx_bits(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
    end
end

tx_bits_reais = output_matrix_16bit((blockToAnalyze-1)*(M*N/8)+1 : blockToAnalyze*(M*N/8), :);   % blockToAnalyze's known bits
[num_erros, ber_oficial] = biterr(tx_bits_reais, rx_bits);
fprintf('\n--- Digital Results (Hardware: Block %d) ---\n', blockToAnalyze);
fprintf('Physical Errors: %d in %d bits transmitted\n', num_erros, numel(rx_bits));
fprintf('BER Uncoded (No FEC): %.3e\n\n', ber_oficial);

%% Visual bit-error diagnostic (heatmap)
error_matrix = tx_bits_reais ~= rx_bits;
figure('Name', 'Visual Diagnostic - Bit Error Heatmap');
imagesc(error_matrix);
colormap([0.95 0.95 0.95; 1 0 0]);
xlabel('Bit Index (1 to 96)'); ylabel('Matrix Row (2048)');
colorbar('Ticks', [0.25, 0.75], 'TickLabels', {'Correct', 'Error'});

%% Manual diagnostic: search for a swapped I/Q channel or a rotated constellation
% Not part of the automated flow below - run this by hand if you suspect a
% swapped I/Q channel or an unexpected phase rotation on Block 1's result.
run_super_detective = false;
if run_super_detective
    fprintf('\nSearching for I/Q swaps and constellation rotation...\n');
    Xhat_norm = Xhat_otfs / rms(Xhat_otfs(:));
    rotacoes = [0, pi/2, pi, 3*pi/2];
    best_evm_global = inf;
    best_rot_idx = 1;
    bloco_correto = 1;
    precisa_inverter_IQ = false;

    for b = 1:num_blocks
        ref_teste = blocks_3d(:, :, b);
        for r = 1:4
            test_normal = Xhat_norm .* exp(1i * rotacoes(r));
            evm_norm = evmMeas(ref_teste(:), test_normal(:));

            test_espelho = conj(Xhat_norm) .* exp(1i * rotacoes(r));
            evm_espelho = evmMeas(ref_teste(:), test_espelho(:));

            if evm_norm < best_evm_global
                best_evm_global = evm_norm; best_rot_idx = r; bloco_correto = b; precisa_inverter_IQ = false;
            end
            if evm_espelho < best_evm_global
                best_evm_global = evm_espelho; best_rot_idx = r; bloco_correto = b; precisa_inverter_IQ = true;
            end
        end
    end

    if precisa_inverter_IQ
        fprintf('I/Q channels appear swapped (mirrored)!\n');
        Y_final_detective = conj(Xhat_norm) .* exp(1i * rotacoes(best_rot_idx));
    else
        fprintf('I/Q alignment looks correct.\n');
        Y_final_detective = Xhat_norm .* exp(1i * rotacoes(best_rot_idx));
    end
    fprintf('Best-matching block: %d | Rotation: %d deg | EVM: %.2f%%\n', ...
        bloco_correto, rad2deg(rotacoes(best_rot_idx)), best_evm_global);

    constDiagOTFS_fixed = comm.ConstellationDiagram( ...
        'ReferenceConstellation', qammod(0:4095, 4096, 'UnitAveragePower', false) * fator_escala, ...
        'XLimits', [-1.2 1.2], 'YLimits', [-1.2 1.2], ...
        'Title', sprintf('Hardware Corrected (Block %d | EVM: %.2f%%)', bloco_correto, best_evm_global));
    constDiagOTFS_fixed(Y_final_detective(:));

    rx_integers_d = custom_demapper(Y_final_detective);
    rx_bits_d = zeros(M*N/8, 96);
    for col = 1:8
        sym_col = rx_integers_d(:, col);
        for b = 1:12
            rx_bits_d(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
        end
    end
    start_row = (bloco_correto - 1) * (M*N/8) + 1;
    tx_bits_d = output_matrix_16bit(start_row : start_row + (M*N/8) - 1, :);
    [num_erros_d, ber_d] = biterr(tx_bits_d, rx_bits_d);
    fprintf('Corrected BER (Block %d): %.3e (%d errors)\n', bloco_correto, ber_d, num_erros_d);
end

%% Constellation diagrams
fig_export = scatterplot(Xhat_otfs(:));
axis([-1.5 1.5 -1.5 1.5]); grid on;
exportgraphics(fig_export, otfs_figpath('uxa', 'constelacao_otfs_4096.pdf'), 'ContentType', 'vector');

fig_export = figure('Color', 'w');
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2);
ax = gca;
ax.Color = 'w'; ax.XColor = 'k'; ax.YColor = 'k';
grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5;
axis([-1.5 1.5 -1.5 1.5]); axis square;
hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5);
hold off;
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');
exportgraphics(fig_export, otfs_figpath('uxa', 'const_otfs_4096.pdf'), 'ContentType', 'vector');

%% Debug graphs: I/Q transposition for the first symbols of blockToAnalyze
num_syms = 100;
block_teo = blocks_3d(:, :, blockToAnalyze);
tx_real = real(block_teo(1:num_syms)); tx_imag = imag(block_teo(1:num_syms));
rx_real = real(Xhat_otfs(1:num_syms)); rx_imag = imag(Xhat_otfs(1:num_syms));

figure('Name', 'Hardware I/Q Transposition', 'Units', 'centimeters', 'Position', [5, 5, 25, 12]);
subplot(2, 1, 1);
plot(tx_real, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
plot(rx_real, 'x-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('4096-QAM Symbol Index'); ylabel('Amplitude'); legend('TX', 'RX', 'Location', 'best'); grid on; ylim([-1.1 1.1]);

subplot(2, 1, 2);
plot(tx_imag, 'o-', 'LineWidth', 1.5, 'MarkerSize', 6); hold on;
plot(rx_imag, 'x-', 'LineWidth', 1.5, 'MarkerSize', 6);
xlabel('4096-QAM Symbol Index'); ylabel('Amplitude'); legend('TX', 'RX', 'Location', 'best'); grid on; ylim([-1.1 1.1]);

%% Automated flow: repeat detection + equalization + BER/EVM for every block
% Reuses the CFO and channel estimate found above for Block 1 (RF impairments
% are constant across one continuous capture, so re-discovering them per
% block would be redundant and slow).
fprintf('\n=== Automated processing of %d blocks ===\n', num_blocks);

hist_bloco   = zeros(num_blocks, 1);
hist_delay   = zeros(num_blocks, 1);
hist_offset  = zeros(num_blocks, 1);
hist_pico2   = zeros(num_blocks, 1);
hist_erros   = zeros(num_blocks, 1);
hist_ber     = zeros(num_blocks, 1);
hist_evm     = zeros(num_blocks, 1);

total_erros = 0;
total_bits = 0;
blocos_processados = 0;
expected_first_delay = hist_atraso(1);

for b = 1:num_blocks
    atraso_pico = hist_atraso(b);
    max_pico = hist_pico(b);

    if max_pico <= limiar_pico
        fprintf('Block %2d skipped: correlation spike %.3f below threshold %.2f.\n', b, max_pico, limiar_pico);
        continue;
    end

    idx_start_data_b = atraso_pico + 1;
    idx_start_pilot_b = idx_start_data_b - frame_len;
    if idx_start_pilot_b < 1 || (idx_start_data_b + frame_len - 1) > length(rxRaw_cfo)
        fprintf('Block %2d skipped: pilot/data window falls outside the capture.\n', b);
        continue;
    end

    rxIn_pilot_b = fracDelayFrame(rxRaw_cfo, idx_start_pilot_b, frame_len, tauOf(idx_start_pilot_b));
    Ydd_b = helperOTFSdemod(rxIn_pilot_b, M, padLen, 0, padType);
    Hdd_b = Ydd_b * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst_b = estimateMultipathTaps(Hdd_b, pilotBin, M, K_taps);
    if ~isempty(two_sided_taps), chanEst_b = estimateTwoSidedTaps(rxIn_pilot_b, Hdd_b, pilotBin, M, N, padLen, two_sided_taps); end

    G_b = getGtwoSided(M, N, chanEst_b, padLen);
    rxWindow_b = fracDelayFrame(rxRaw_cfo, idx_start_data_b, frame_len, tauOf(idx_start_pilot_b));
    y_otfs_b = ((G_b'*G_b) + n0_real*sum(abs(chanEst_b.pathGains).^2)*speye(Meff*N)) \ (G_b'*rxWindow_b);
    Xhat_b = helperOTFSdemod(y_otfs_b, M, padLen, 0, padType);

    % Same decision-directed residual gain/phase correction as the single-block
    % sanity check above.
    rx_int_hardDec_b = qamdemod(Xhat_b / fator_escala, 4096, 'UnitAveragePower', false);
    hardDec_b = qammod(rx_int_hardDec_b, 4096, 'UnitAveragePower', false) * fator_escala;
    residualGain_b = sum(conj(hardDec_b(:)) .* Xhat_b(:)) / sum(abs(hardDec_b(:)).^2);
    Xhat_b = Xhat_b / residualGain_b;

    rx_integers_b = custom_demapper(Xhat_b);
    rx_bits_b = zeros(M*N/8, 96);
    for col = 1:8
        sym_col = rx_integers_b(:, col);
        for bb = 1:12
            rx_bits_b(:, 12*(col-1) + bb) = bitand(floor(sym_col / p2(bb)), 1);
        end
    end

    start_row_b = (b - 1) * (M*N/8) + 1;
    tx_bits_b = output_matrix_16bit(start_row_b : start_row_b + (M*N/8) - 1, :);
    [erros_b, ber_b] = biterr(tx_bits_b, rx_bits_b);
    evm_b = evmMeas(reshape(blocks_3d(:,:,b), [], 1), Xhat_b(:));

    blocos_processados = blocos_processados + 1;
    hist_bloco(blocos_processados)  = b;
    hist_delay(blocos_processados)  = atraso_pico;
    hist_offset(blocos_processados) = atraso_pico - (expected_first_delay + (b-1)*frame_len);
    hist_pico2(blocos_processados)  = max_pico;
    hist_erros(blocos_processados)  = erros_b;
    hist_ber(blocos_processados)    = ber_b;
    hist_evm(blocos_processados)    = evm_b;

    total_erros = total_erros + erros_b;
    total_bits = total_bits + numel(rx_bits_b);
end

%% Final results and export
if total_bits > 0
    overall_ber = total_erros / total_bits;
    fprintf('\n========================================\n');
    fprintf('        OVERALL HARDWARE RESULTS\n');
    fprintf('========================================\n');
    fprintf('Blocks processed: %d\n', blocos_processados);
    fprintf('Total errors: %d in %d bits\n', total_erros, total_bits);
    fprintf('Overall Uncoded BER: %.3e\n', overall_ber);
    fprintf('EVM over the %d processed blocks: mean %.2f%% | worst %.2f%% | best %.2f%%\n', ...
        blocos_processados, mean(hist_evm(1:blocos_processados)), max(hist_evm(1:blocos_processados)), min(hist_evm(1:blocos_processados)));
    fprintf('Bits analysed: %d (no errors would bound the BER below ~%.1e at 95%% confidence)\n', total_bits, 3/total_bits);
    fprintf('========================================\n');

    idx_validos = 1:blocos_processados;
    Tabela_Resultados = table( ...
        hist_bloco(idx_validos), hist_delay(idx_validos), hist_offset(idx_validos), ...
        hist_pico2(idx_validos), hist_erros(idx_validos), hist_ber(idx_validos), hist_evm(idx_validos), ...
        'VariableNames', {'Bloco_TX', 'Delay_Hardware', 'Offset_Delay', 'Spike_Correlation', 'Bit_Errors', 'Local_BER', 'EVM_pct'});

    disp(' ');
    disp('--- First 10 blocks ---');
    disp(head(Tabela_Resultados, 10));

    %% Visualization: errors, BER and EVM per block
    figure('Name', 'Hardware Performance Analysis', 'Units', 'centimeters', 'Position', [2, 2, 20, 16]);
    subplot(3, 1, 1);
    stem(Tabela_Resultados.Bloco_TX, Tabela_Resultados.Bit_Errors, 'filled', 'LineWidth', 1);
 xlabel('Block Index'); ylabel('Count'); grid on;

    subplot(3, 1, 2);
    stem(Tabela_Resultados.Bloco_TX, Tabela_Resultados.Local_BER, 'filled', 'Color', [0.85 0.33 0.1], 'LineWidth', 1);
 xlabel('Block Index'); ylabel('BER'); grid on;

    subplot(3, 1, 3);
    stem(Tabela_Resultados.Bloco_TX, Tabela_Resultados.EVM_pct, 'filled', 'Color', [0.4660 0.6740 0.1880], 'LineWidth', 1);
 xlabel('Block Index'); ylabel('EVM [%]'); grid on;

    figure('Name', 'Correlation Spike per Block');
    stem(Tabela_Resultados.Bloco_TX, Tabela_Resultados.Spike_Correlation, 'filled', 'Color', [0.85 0.33 0.1], 'LineWidth', 1);
 xlabel('Block Index'); ylabel('Spike Amplitude'); grid on;
else
    fprintf('\nNo blocks were successfully processed.\n');
end

%% Helper Functions
function [atraso_pico, max_pico, acor_norm] = correlate_block_magnitude(rx_signal, block_waveform)
%CORRELATE_BLOCK_MAGNITUDE Robust magnitude-based correlation (immune to CFO/phase)
%   Correlates the MAGNITUDE of RX_SIGNAL against BLOCK_WAVEFORM (removing
%   the DC/mean of both first), normalized by local RX energy. ATRASO_PICO
%   is the sample index (0-based) where BLOCK_WAVEFORM starts in RX_SIGNAL,
%   and MAX_PICO is the peak normalized correlation value.
    L_bloco = length(block_waveform);
    rx_mag = abs(rx_signal);
    rx_mag_zm = rx_mag - mean(rx_mag);

    rx_mag_zm_sq = rx_mag_zm.^2;
    cum = cumsum([0; rx_mag_zm_sq]);
    energia_local_sq = cum(L_bloco+1:end) - cum(1:end-L_bloco);
    energia_local_sq(energia_local_sq < 0) = 0;
    energia_local_rx = sqrt(energia_local_sq);
    energia_local_rx(energia_local_rx == 0) = 1;

    tx_mag = abs(block_waveform);
    tx_mag_zm = tx_mag - mean(tx_mag);
    norm_bloco = norm(tx_mag_zm);

    acor_full = filter(flipud(tx_mag_zm), 1, rx_mag_zm);
    acor_valido = acor_full(L_bloco:end);   % filter()'s peak lands at the tail of the window

    energia_cruzada = energia_local_rx * norm_bloco;
    acor_norm = abs(acor_valido) ./ energia_cruzada;

    [max_pico, idx_pico] = max(acor_norm);
    atraso_pico = idx_pico - 1;
end

function plot_magnitude_correlation(rx_signal, block_waveform, block_idx, fig_title)
    [atraso_pico, max_pico, acor_norm] = correlate_block_magnitude(rx_signal, block_waveform);
    lags_loop = 0 : (length(acor_norm) - 1);

    figure('Name', sprintf('%s - Block %d', fig_title, block_idx), 'Position', [200 200 900 450]);
    plot(lags_loop, acor_norm, 'b', 'LineWidth', 1.2); hold on;
    plot(atraso_pico, max_pico, 'ro', 'MarkerSize', 10, 'LineWidth', 2);
    xlabel('Delay [samples]'); ylabel('Normalized Magnitude'); grid on;
    xlim([max(0, atraso_pico - 4000), min(lags_loop(end), atraso_pico + 4000)]);
    text(atraso_pico + 200, max_pico, sprintf('Delay: %d', atraso_pico), ...
        'FontSize', 11, 'FontWeight', 'bold', 'Color', 'r');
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

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
%ESTIMATEMULTIPATHTAPS Single dominant path plus its adjacent-delay leakage taps
%   Finds the strongest delay-Doppler bin in HDD, then unconditionally keeps
%   the next NUMTAPS-1 delay bins (same Doppler, wrapping at M) as well. The
%   dominant bin's delay isn't aligned to an integer sample, so its response
%   leaks into adjacent delay bins as a decaying tail (see UXA/pratic_demod.m's
%   4-QAM version for the empirical tap-count sweep this value was chosen from).
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);

    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);

    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
end

function chanEst = estimateTwoSidedTaps(pil, Hdd, pilotBin, M, N, padLen, K2)
%ESTIMATETWOSIDEDTAPS Channel taps on both sides of the pilot, read in the time domain.
%   The delay-Doppler estimate only sees the taps AFTER the pilot (what precedes it falls in the guard of the
%   previous column). Here the samples around each pilot impulse, from K2(1) before to K2(2) after, are read in
%   the received pilot frame, divided by the impulse itself and averaged over the columns. Needs the pilot well
%   above the noise (amplified pilot) and a single path without Doppler (direct loopback).
    [~, ix] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), ix);
    Meff = M + padLen; dl = -K2(1):K2(2);
    acc = zeros(1, numel(dl)); mainPow = 0;
    for c = 2:N-1                                   % columns with a full neighbourhood inside the frame
        i0 = (c-1)*Meff + lp;                       % pilot impulse of this column
        acc = acc + pil(i0 + dl).' * conj(pil(i0));
        mainPow = mainPow + abs(pil(i0))^2;
    end
    chanEst.pathGains = (acc / mainPow) * Hdd(lp, vp);   % same scale as the delay-Doppler estimate
    chanEst.pathDelays = (lp - 1) + dl;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numel(dl));
end

function G = getGtwoSided(M, N, chanParams, padLen)
%GETGTWOSIDED Time-domain channel matrix for delays of either sign (ZP frame).
    MN = (M + padLen) * N;
    G = sparse(MN, MN);
    for p = 1:numel(chanParams.pathDelays)
        l = chanParams.pathDelays(p); gp = chanParams.pathGains(p); vp = chanParams.pathDopplers(p);
        if l >= 0, rows = (1+l):MN; cols = 1:(MN-l); else, rows = 1:(MN+l); cols = (1-l):MN; end
        G = G + sparse(rows, cols, gp * exp(1i*2*pi/MN * vp * (cols-1)), MN, MN);
    end
end

function G = getG(M,N,chanParams,padLen,padType)
%GETG Build the time-domain channel matrix as a sparse matrix directly.
%   diag(v,-l) on a length-MN vector allocates a full MN-by-MN dense
%   matrix per path; with only 1 path (the original single-tap model)
%   that was fine, but it becomes prohibitively slow/memory-heavy once
%   chanEst carries several taps (multipath / delay leakage), since each
%   one allocates its own dense MN-by-MN matrix. Placing each diagonal's
%   values directly via sparse(row,col,val,...) avoids that entirely.
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen;
        lmax = padLen;
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N;
    P = length(chanParams.pathDelays);

    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = chanParams.pathDelays(p);
        vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end

    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays(:)).'
        v = g(l+1, l+1:end);
        G = G + sparse((1+l):MN, 1:(MN-l), v, MN, MN);
    end
end

function [ppm, tau0, info] = estimateFracDelayModel(x, pilotStarts, frame_len, M, N, padLen, padType, ppm_prior)
%ESTIMATEFRACDELAYMODEL Blind (pilot-only) fit of tau(p) = ppm*1e-6*p + tau0.
%   For every block, finds the fractional delay tau in [-0.5,0.5) that
%   maximizes the peak of the pilot's delay-Doppler response (a single impulse
%   when the sampling instants are aligned; a sinc-shaped spread otherwise),
%   refined with a parabola. The values are then fitted with a line whose
%   slope is PPM_PRIOR (predicted from CFO/fc) plus a small correction.
    tauGrid = -0.5:0.01:0.49;            % periodic in 1 sample: 100 points, circular neighbours
    nG = numel(tauGrid);
    dtau = tauGrid(2) - tauGrid(1);        % grid step, used below to scale the parabolic refinement
    pos = pilotStarts(:);
    nb = numel(pos);
    tauB = zeros(nb, 1);
    for i = 1:nb
        metric = zeros(1, nG);
        for k = 1:nG
            pil = fracDelayFrame(x, pos(i), frame_len, tauGrid(k));
            Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
            metric(k) = max(abs(Ydd(:)))^2;
        end
        [~, k0] = max(metric);
        km = mod(k0-2, nG) + 1;  kp = mod(k0, nG) + 1;
        den = metric(km) - 2*metric(k0) + metric(kp);
        t = tauGrid(k0);
        if den < 0
            t = t + dtau * 0.5 * (metric(km) - metric(kp)) / den;
        end
        tauB(i) = t;
    end

    % Line fit on the residual w.r.t. the CFO/fc prediction (avoids the 1-sample wrapping ambiguity)
    pred = ppm_prior*1e-6*pos;
    c0 = angle(mean(exp(1i*2*pi*(tauB - pred)))) / (2*pi);
    r = tauB - pred - c0;
    r = r - round(r);
    keep = true(nb, 1);
    cf = [0 0];
    for it = 1:3
        if nnz(keep) < 2, break; end
        cf = polyfit(pos(keep) - pos(1), r(keep), 1);
        res = r - polyval(cf, pos - pos(1));
        keep = abs(res - median(res(keep))) < 0.15;
    end
    res = r - polyval(cf, pos - pos(1));
    ppm  = ppm_prior + cf(1)*1e6;
    tau0 = c0 + cf(2) - cf(1)*pos(1);
    % Integer-sample ambiguity near +-0.5. The block start comes from a whole-sample detection, so a block whose
    % fractional delay is close to +-0.5 can sit one sample away from the neighbouring blocks (tau and tau-1 look
    % alike to the fit). When aligned, the pilot peak falls on the same delay row for every block: use the blocks
    % far from the boundary to learn that row, and for the others pick among tau, tau-1 and tau+1 the value that
    % puts the pilot peak back on it.
    tauModel = ppm*1e-6*pos + tau0;
    tauModel = tauModel - round(tauModel);
    peakRow = zeros(nb, 1); peakMag = zeros(nb, 1);
    for i = 1:nb
        pil = fracDelayFrame(x, pos(i), frame_len, tauModel(i));
        Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
        [peakMag(i), ix] = max(abs(Ydd(:)));
        peakRow(i) = mod(ix - 1, M);
    end
    safe = abs(tauModel) < 0.35;
    if any(safe), refRow = mode(peakRow(safe)); else, refRow = 0; end
    % A block that is one sample late pushes the pilot (first sample of each column) into the previous
    % column's guard, where it is discarded: what is left can still peak on refRow, only much weaker. So
    % the peak must also have the magnitude seen in the aligned blocks, not just the right row.
    if any(safe), minMag = 0.5*median(peakMag(safe)); else, minMag = 0; end
    tauBlock = tauModel;
    fixedBlocks = [];
    for i = 1:nb
        if safe(i) || (peakRow(i) == refRow && peakMag(i) >= minMag), continue; end
        cs = [-1 1]; [~, oo] = sort(abs(tauModel(i) + cs));   % try the candidate closest to zero first
        for c = cs(oo)
            tc = tauModel(i) + c;
            pil = fracDelayFrame(x, pos(i), frame_len, tc);
            Ydd = helperOTFSdemod(pil, M, padLen, 0, padType);
            [mg, ix] = max(abs(Ydd(:)));
            if mod(ix - 1, M) == refRow && mg >= minMag
                tauBlock(i) = tc;
                fixedBlocks(end+1) = i; %#ok<AGROW>
                break;
            end
        end
    end
    info.tauBlock = tauBlock;
    info.refRow = refRow;
    info.fixedBlocks = fixedBlocks;
    info.ppm_prior = ppm_prior;
    info.tauB = tauB;
    info.pos = pos;
    info.keep = keep;
    info.rmsRes = sqrt(mean(res(keep).^2));
    info.ok = nnz(keep) >= 4 && info.rmsRes < 0.1;
end

function y = fracDelayFrame(x, startIdx, L, tau)
%FRACDELAYFRAME L samples of X starting at STARTIDX, delayed by TAU samples (TAU may be fractional).
    if tau == 0
        y = x(startIdx : startIdx + L - 1);
        return;
    end
    m = 64;   % margin so the circular FFT shift does not wrap inside the frame
    lo = max(1, startIdx - m);
    hi = min(numel(x), startIdx + L - 1 + m);
    s = fracDelay(x(lo:hi), tau);
    off = startIdx - lo;
    y = s(off + 1 : off + L);
end

function y = fracDelay(x, tau)
%FRACDELAY Delays X by TAU samples (tau>0 delays) with an FFT phase ramp (Fourier shift theorem).
    n = numel(x);
    f = [0:ceil(n/2)-1, -floor(n/2):-1].' / n;      % cycles/sample
    y = ifft(fft(x(:)) .* exp(-1i*2*pi*f*tau));
end
