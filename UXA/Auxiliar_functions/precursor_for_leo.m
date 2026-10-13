function S = precursor_for_leo(capture_file, pilot_boost)
%PRECURSOR_FOR_LEO  Lightweight preprocessing of the UXA 4-QAM capture.
%   S = precursor_for_leo()
%
%   Returns a struct with everything channel_leo_static_fast needs
%   (rxRaw_cfo, hist_atraso, hist_pico, limiar_pico, frame_len, blocks_3d,
%   output_matrix_16bit, Pdd, pilotBin, num_blocks, custom_demapper, evmMeas,
%   Meff, M, N, padLen, padType), skipping the slow parts of the full
%   pratic_demod.m: the theoretical xcorr demo, the ConstellationDiagram /
%   scatterplot figures and the automated per-block EVM/BER sweep.
%   It detects the blocks, measures the in-situ SNR and the CFO, applies the
%   CFO correction and fits the fractional sampling-delay model: S.tauOf(p)
%   gives the delay (in samples) to apply to the block starting at sample p
%   (use it with fracDelayFrame).

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
blockToAnalyze = 25;

[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
if nargin < 1 || isempty(capture_file), capture_file = 'iq_pilot.mat'; end   % capture of the design with the pilot amplified by 16
if nargin < 2 || isempty(pilot_boost), pilot_boost = otfs_pilot_gain(); end % pilot amplitude of that capture (1 for the earlier unit-pilot captures, e.g. 'iq_start.mat')
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilot_boost * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
Meff = padLen + M;
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

d = load(otfs_datapath(capture_file));
Y = d.Y;
rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
limiar_pico = 0.42;

hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
fprintf('Block detection done: %d blocks above the peak threshold.\n', sum(hist_pico > limiar_pico));

init_data = hist_atraso(blockToAnalyze) + 1;
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;
idx_start_data = init_data;
idx_start_pilot = idx_start_data - frame_len;
rxWindow_raw = rxRaw_dc(idx_start_data : idx_start_data + frame_len - 1);
t_janela = (0:length(rxWindow_raw)-1)' / Fs;

guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1 : (col+1)*padLen) = seg_start : seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
n0_real = 1 / 10^(snr_insitu_dB/10);
fprintf('In-situ SNR (Block %d): %.2f dB\n', blockToAnalyze, snr_insitu_dB);

cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_raw .* exp(-1i * 2 * pi * cfo_test(k) * t_janela);
    Y_test = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    Y_norm_test = Y_test(:) / rms(Y_test(:));
    metrica(k) = abs(mean(Y_norm_test.^4));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
fprintf('Hardware CFO: %d Hz.\n', true_cfo);
rxRaw_cfo = rxRaw_dc .* exp(-1i * 2 * pi * true_cfo * t_full);

% Fractional sampling-delay (clock drift) correction, blind and pilot-only (same model as gen_thesis_figs)
fc_carrier = 3.5e9;
validBlocks = find(hist_pico > limiar_pico);
fd_pilotStarts = hist_atraso(validBlocks) + 1 - frame_len;
fd_pilotStarts = fd_pilotStarts(fd_pilotStarts >= 1 & fd_pilotStarts + 2*frame_len - 1 <= length(rxRaw_cfo));
[frac_ppm, frac_tau0, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
    M, N, padLen, padType, true_cfo/fc_carrier*1e6);
fprintf('Fractional delay: %+.3f ppm (CFO/fc prior %+.3f), tau0 = %+.3f sample, residual rms %.3f sample.\n', ...
    frac_ppm, fd_info.ppm_prior, frac_tau0, fd_info.rmsRes);
if fd_info.ok
    [fd_posSorted, fd_ord] = sort(fd_info.pos);
    fd_tauSorted = fd_info.tauBlock(fd_ord);
    tauOf = @(p) interp1(fd_posSorted, fd_tauSorted, p, 'nearest', 'extrap');
else
    warning('Fractional-delay fit is not reliable: correction disabled.');
    tauOf = @(p) 0;
end

fprintf('Precursor done.\n');
S = struct('M',M,'N',N,'padLen',padLen,'padType',padType,'blocks_3d',blocks_3d, ...
    'output_matrix_16bit',output_matrix_16bit,'num_blocks',num_blocks,'pilotBin',pilotBin, ...
    'Pdd',Pdd,'frame_len',frame_len,'evmMeas',evmMeas,'Meff',Meff,'custom_demapper',custom_demapper, ...
    'hist_atraso',hist_atraso,'hist_pico',hist_pico,'limiar_pico',limiar_pico,'rxRaw_cfo',rxRaw_cfo, ...
    'tauOf',tauOf,'frac_ppm',frac_ppm,'frac_tau0',frac_tau0,'true_cfo',true_cfo,'snr_insitu_dB',snr_insitu_dB);
end

function [atraso_pico, max_pico] = correlate_block_magnitude(rx_signal, block_waveform)
    L_bloco = length(block_waveform);
    rx_mag = abs(rx_signal); rx_mag_zm = rx_mag - mean(rx_mag);
    cum = cumsum([0; rx_mag_zm.^2]);
    energia_local_sq = cum(L_bloco+1:end) - cum(1:end-L_bloco);
    energia_local_sq(energia_local_sq < 0) = 0;
    energia_local_rx = sqrt(energia_local_sq); energia_local_rx(energia_local_rx==0)=1;
    tx_mag = abs(block_waveform); tx_mag_zm = tx_mag - mean(tx_mag);
    norm_bloco = norm(tx_mag_zm);
    acor_full = filter(flipud(tx_mag_zm), 1, rx_mag_zm);
    acor_valido = acor_full(L_bloco:end);
    acor_norm = abs(acor_valido) ./ (energia_local_rx * norm_bloco);
    [max_pico, idx_pico] = max(acor_norm);
    atraso_pico = idx_pico - 1;
end
