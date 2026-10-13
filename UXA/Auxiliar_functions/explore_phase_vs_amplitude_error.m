function T = explore_phase_vs_amplitude_error(fileName, pilotGain, K_taps)
%EXPLORE_PHASE_VS_AMPLITUDE_ERROR Radial vs. tangential decomposition of the error vector.
%   Diagnostic for candidate #2 of the ~6% unexplained EVM residual
%   (chapter5.tex line 512): "phase noise".
%
%   Phase noise (or any residual, uncompensated CFO/clock-phase drift)
%   rotates each received symbol TANGENTIALLY around the constellation
%   circle, roughly independent of amplitude. Amplitude-domain impairments
%   (quantization, AWGN, DAC compression) push the symbol mostly RADIALLY
%   (towards/away from the origin), and isotropic noise splits about evenly
%   between the two. For every demodulated symbol (relative to its
%   hard-decision QPSK reference point), this script decomposes the error
%   vector e = Xhat - Yref into:
%     radial component      = Re( conj(u_r) .* e )   where u_r = Yref/|Yref|
%     tangential component   = Im( conj(u_r) .* e )
%   and reports the RMS of each, plus their ratio, overall and per block.
%   A tangential RMS clearly larger than the radial one points to phase
%   noise (or uncompensated CFO/timing); comparable values point away from
%   it and back towards an amplitude-domain cause (DAC, AWGN).
%
%   No new hardware capture is needed - this only re-analyzes captures
%   already on disk, reusing the same corrected pipeline as pratic_demod.m.
%
%   T = explore_phase_vs_amplitude_error()             % data/uxa_captures/iq_start.mat (gain=1.5)
%   T = explore_phase_vs_amplitude_error('iq_gain16.mat')  % or another gain-sweep capture, if you add it to data/uxa_captures/
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

if nargin < 1 || isempty(fileName)
    fn = otfs_datapath('iq_pilot.mat');
    fileLabel = 'iq_pilot.mat (gain 1.5, pilot x16)';
else
    fn = otfs_datapath(fileName);   % e.g. a gain-sweep capture (iq_gain*.mat); not included in the repository's data/ - add it to data/uxa_captures/ to use this
    fileLabel = fileName;
end

M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
if nargin < 2 || isempty(pilotGain), pilotGain = otfs_capture_pilot_gain(fn); end   % 16 for the design, 1 for the captures in legacy_unit_pilot
if nargin < 3 || isempty(K_taps), K_taps = 4; end         % consecutive delay taps of the channel model
fc_carrier = 3.5e9;
limiar_pico = 0.4;

[~, ~, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilotGain * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
Meff = padLen + M;
MN = Meff*N;

fprintf('=========== Radial vs. tangential error decomposition: %s ===========\n', fileLabel);
d = load(fn); Y = d.Y;
rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);

hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
validBlocks = find(hist_pico > limiar_pico);
if numel(validBlocks) < 4
    error('Only %d valid blocks detected, aborting.', numel(validBlocks));
end

rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;

b0 = validBlocks(1);
idx_start_data = hist_atraso(b0) + 1;
rxWindow_raw = rxRaw_dc(idx_start_data:idx_start_data+frame_len-1);
t_janela = (0:length(rxWindow_raw)-1)'/Fs;

% --- CFO ---
cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_raw .* exp(-1i*2*pi*cfo_test(k)*t_janela);
    Yt = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    Yt = Yt(:)/rms(Yt(:));
    metrica(k) = abs(mean(Yt.^4));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);
fprintf('CFO = %d Hz\n', true_cfo);

% --- in-situ noise / n0 ---
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
n0_real = 1/10^(snr_insitu_dB/10);
fprintf('In-situ SNR = %.2f dB\n', snr_insitu_dB);

% --- fractional sampling-delay correction (pilot-only, same as pratic_demod.m) ---
fd_pilotStarts = hist_atraso(validBlocks) + 1 - frame_len;
fd_ok = fd_pilotStarts >= 1 & (fd_pilotStarts + 2*frame_len - 1) <= length(rxRaw_cfo);
fd_pilotStarts = fd_pilotStarts(fd_ok);
[frac_ppm, ~, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
    M, N, padLen, padType, true_cfo/fc_carrier*1e6);
if fd_info.ok
    [fd_posSorted, fd_ord] = sort(fd_info.pos);
    fd_tauSorted = fd_info.tauBlock(fd_ord);
    tauOf = @(pilotStart) interp1(fd_posSorted, fd_tauSorted, pilotStart, 'nearest', 'extrap');
    fprintf('Fractional-delay drift = %.3f ppm\n', frac_ppm);
else
    warning('Fractional-delay fit unreliable, correction disabled.');
    tauOf = @(pilotStart) 0;
end

hist_block = zeros(num_blocks,1);
hist_radial_rms = nan(num_blocks,1);
hist_tangential_rms = nan(num_blocks,1);
hist_evm_check = nan(num_blocks,1);

allRadial = [];
allTangential = [];

for b = 1:num_blocks
    atraso_pico = hist_atraso(b); max_pico = hist_pico(b);
    if max_pico <= limiar_pico, continue; end
    idx_start_data_b = atraso_pico + 1;
    idx_start_pilot_b = idx_start_data_b - frame_len;
    if idx_start_pilot_b < 1 || (idx_start_data_b + frame_len - 1) > length(rxRaw_cfo)
        continue;
    end

    rxIn_pilot_b = fracDelayFrame(rxRaw_cfo, idx_start_pilot_b, frame_len, tauOf(idx_start_pilot_b));
    Ydd_b = helperOTFSdemod(rxIn_pilot_b, M, padLen, 0, padType);
    Hdd_b = Ydd_b * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst_b = estimateMultipathTaps(Hdd_b, pilotBin, M, K_taps);

    G_b = getG(M, N, chanEst_b, padLen, padType);
    rxWindow_b = fracDelayFrame(rxRaw_cfo, idx_start_data_b, frame_len, tauOf(idx_start_pilot_b));
    y_otfs_b = ((G_b'*G_b) + n0_real*sum(abs(chanEst_b.pathGains).^2)*speye(MN)) \ (G_b'*rxWindow_b);
    Xhat_b = helperOTFSdemod(y_otfs_b, M, padLen, 0, padType);

    hardDec_b = (sign(real(Xhat_b)) + 1i*sign(imag(Xhat_b))) * sqrt(2)/2;
    residualGain_b = sum(conj(hardDec_b(:)).*Xhat_b(:)) / sum(abs(hardDec_b(:)).^2);
    Xhat_b = Xhat_b / residualGain_b;

    % Reference = hard-decision ideal QPSK point (matches pratic_demod.m's
    % EVM-vs-ideal-points metric; independent of any theoretical reference).
    Yref_b = (sign(real(Xhat_b)) + 1i*sign(imag(Xhat_b))) * sqrt(2)/2;
    e = Xhat_b(:) - Yref_b(:);
    u_r = Yref_b(:) ./ abs(Yref_b(:));           % unit vector towards the ideal point (all four QPSK points have equal |.|)

    radial = real(conj(u_r) .* e);               % towards/away from the origin
    tangential = imag(conj(u_r) .* e);            % perpendicular, i.e. rotation around the origin

    hist_block(b) = b;
    hist_radial_rms(b) = sqrt(mean(radial.^2));
    hist_tangential_rms(b) = sqrt(mean(tangential.^2));
    hist_evm_check(b) = 100*sqrt(mean(abs(e).^2) / mean(abs(Yref_b(:)).^2));   % sanity check vs. comm.EVM-style RMS EVM

    allRadial = [allRadial; radial]; %#ok<AGROW>
    allTangential = [allTangential; tangential]; %#ok<AGROW>
end

valid = hist_block > 0;
T = table(hist_block(valid), hist_radial_rms(valid), hist_tangential_rms(valid), ...
    100*hist_tangential_rms(valid)./hist_radial_rms(valid), hist_evm_check(valid), ...
    'VariableNames', {'Block','Radial_RMS','Tangential_RMS','TangentialOverRadial_pct','EVM_check_pct'});

fprintf('\n==================== RADIAL vs. TANGENTIAL ERROR ====================\n');
disp(T);

radial_overall = sqrt(mean(allRadial.^2));
tangential_overall = sqrt(mean(allTangential.^2));
fprintf('Overall radial RMS (amplitude-domain error):   %.4f\n', radial_overall);
fprintf('Overall tangential RMS (phase-domain error):    %.4f\n', tangential_overall);
fprintf('Tangential / radial ratio: %.2f (>1 points to phase noise / residual CFO-timing; ~1 points away from it)\n', ...
    tangential_overall/radial_overall);
fprintf('=======================================================================\n');

FS = 14;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
outDir = fileparts(otfs_figpath('uxa_diagnostics', 'x'));
if ~exist(outDir, 'dir'), mkdir(outDir); end
fig = figure('Color','w','Units','centimeters','Position',[2 2 16 10]);
plot(T.Block, T.Radial_RMS, 'o-', 'LineWidth', 1.5, 'DisplayName', 'Radial (amplitude)'); hold on;
plot(T.Block, T.Tangential_RMS, 's-', 'LineWidth', 1.5, 'DisplayName', 'Tangential (phase)');
xlabel('Block index'); ylabel('RMS error component'); legend('Location','best'); grid on;
title(sprintf('Radial vs. tangential error per block (%s)', fileLabel), 'Interpreter', 'none');
exportgraphics(fig, fullfile(outDir, 'diag_radial_tangential_error.pdf'), 'ContentType', 'vector');
end

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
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

function G = getG(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen; lmax = padLen;
    else
        Meff = M; lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N; P = length(chanParams.pathDelays);
    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p); lp = chanParams.pathDelays(p); vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        v = g(l+1, l+1:end);
        G = G + sparse((1+l):MN, 1:(MN-l), v, MN, MN);
    end
end
