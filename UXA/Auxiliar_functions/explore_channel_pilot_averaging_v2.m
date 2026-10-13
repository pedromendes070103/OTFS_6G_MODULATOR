function T = explore_channel_pilot_averaging_v2(fileName)
%EXPLORE_CHANNEL_PILOT_AVERAGING_V2 Pilot averaging with a fitted residual-
%   phase-drift correction, fixing the incoherent averaging found in
%   explore_channel_pilot_averaging.m (v1).
%
%   v1 summed the per-block pilot-based Hdd_b directly and found the sum
%   nearly cancels (coherence ratio 0.33): the single global CFO estimate
%   (20 Hz grid, no refinement) leaves a residual frequency error that
%   accumulates into a non-negligible phase drift over the ~10 ms capture,
%   on top of the per-block noise.
%
%   This version separates the two: it fits a LINEAR model of the dominant
%   pilot tap's phase versus the absolute sample position of each block
%   (same idea as estimateFracDelayModel.m for the delay), the same way an
%   actual receiver could track a slow residual-CFO drift. Each block's Hdd_b
%   is de-rotated by this smooth FITTED phase (not by its own noisy
%   per-block phase) before averaging, so only the genuine per-block
%   measurement noise is averaged out, while the deterministic drift is
%   removed explicitly. When equalizing a given block, the shared,
%   noise-reduced averaged estimate is rotated back into that block's own
%   (fitted, smooth) phase frame.
%
%   T = explore_channel_pilot_averaging_v2()             % data/uxa_captures/iq_pilot.mat (gain 1.5, pilot x16)
%   T = explore_channel_pilot_averaging_v2('iq_gain16.mat')  % or another gain-sweep capture, if you add it to data/uxa_captures/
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
K_taps = 4;
fc_carrier = 3.5e9;
limiar_pico = 0.4;

[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = otfs_capture_pilot_gain(fn) * exp(1i*pi/4);   % pilot amplitude of the capture (16 for the design, 1 for the earlier build)
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
Meff = padLen + M;
MN = Meff*N;
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).'); %#ok<NASGU>

fprintf('=========== Pilot-averaging test v2 (fitted phase-drift correction): %s ===========\n', fileLabel);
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

% --- CFO (same coarse, 20 Hz-grid global estimate as the other scripts) ---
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

% --- in-situ noise / n0 (simplified estimate, see note in the other scripts) ---
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
n0_real = 1/10^(snr_insitu_dB/10);

% --- fractional sampling-delay correction (pilot-only, same as the other scripts) ---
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

%% Pass 1: collect every block's pilot-based Hdd_b and its pilot-start position
validList = [];
pilotPos = [];
Hdd_each = {};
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

    validList(end+1) = b; %#ok<AGROW>
    pilotPos(end+1) = idx_start_pilot_b; %#ok<AGROW>
    Hdd_each{end+1} = Hdd_b; %#ok<AGROW>
end
nValid = numel(validList);

% Dominant tap location, from the (incoherent-but-fine-for-|.|) magnitude sum
Hdd_magSum = zeros(M,N);
for ii = 1:nValid, Hdd_magSum = Hdd_magSum + abs(Hdd_each{ii}); end
[~, idx_dom] = max(Hdd_magSum(:));

%% Fit a linear phase-drift model: phi_b = phi0 + 2*pi*df*t_b (t_b in seconds)
phiRaw = cellfun(@(H) angle(H(idx_dom)), Hdd_each);
phiRaw = phiRaw(:);   % force column, to avoid ambiguous row/column indexing below
tSec = pilotPos(:) / Fs;
[tSecSorted, ord] = sort(tSec);
phiUnwrapped = unwrap(phiRaw(ord));
% simple 1-pass outlier-robust linear fit (same spirit as estimateFracDelayModel)
cf = polyfit(tSecSorted - tSecSorted(1), phiUnwrapped, 1);
res = phiUnwrapped - polyval(cf, tSecSorted - tSecSorted(1));
keep = abs(res - median(res)) < 3*std(res);
if nnz(keep) >= 4
    cf = polyfit(tSecSorted(keep) - tSecSorted(1), phiUnwrapped(keep), 1);
end
df_residual = cf(1) / (2*pi);
fprintf('\nFitted residual phase drift: %.3f Hz (%.4f rad over the %.2f ms capture)\n', ...
    df_residual, cf(1)*(tSecSorted(end)-tSecSorted(1)), 1e3*(tSecSorted(end)-tSecSorted(1)));

% Fitted (smooth) phase for every block, back in the ORIGINAL (unsorted) order
phiFit = zeros(1, nValid);
for ii = 1:nValid
    phiFit(ii) = polyval(cf, tSec(ii) - tSecSorted(1));
end
phiFitRef = phiFit(1);   % reference: first valid block

%% Align each block's Hdd_b by the FITTED phase (not its own noisy phi), then average
Hdd_sum = zeros(M,N);
for ii = 1:nValid
    dphi = phiFit(ii) - phiFitRef;
    Hdd_sum = Hdd_sum + Hdd_each{ii} * exp(-1i*dphi);
end
Hdd_avg = Hdd_sum / nValid;

magAvg = abs(Hdd_avg(idx_dom));
magEach = cellfun(@(H) abs(H(idx_dom)), Hdd_each);
fprintf('Coherence check at the dominant averaged tap: |avg|=%.4g vs mean(|per-block|)=%.4g (ratio %.2f; ~1 = coherent, ~0 = cancelling)\n', ...
    magAvg, mean(magEach), magAvg/mean(magEach));

chanEst_avg = estimateMultipathTaps(Hdd_avg, pilotBin, M, K_taps);
fprintf('Averaged-pilot channel estimate (phase-aligned): delays=[%s], doppler=%d (N=%d pilots averaged)\n', ...
    num2str(chanEst_avg.pathDelays), chanEst_avg.pathDopplers(1), nValid);

%% Pass 2: equalize every block with (a) its own per-block pilot estimate,
%%         (b) the shared phase-aligned averaged estimate rotated back into
%%             that block's own fitted phase frame
hist_evm_std = nan(num_blocks,1);
hist_evm_avgpilot = nan(num_blocks,1);

for ii = 1:nValid
    b = validList(ii);
    atraso_pico = hist_atraso(b);
    idx_start_data_b = atraso_pico + 1;
    idx_start_pilot_b = idx_start_data_b - frame_len;
    rxWindow_b = fracDelayFrame(rxRaw_cfo, idx_start_data_b, frame_len, tauOf(idx_start_pilot_b));

    % (a) standard per-block pilot estimate
    Hdd_b = Hdd_each{ii};
    chanEst_b = estimateMultipathTaps(Hdd_b, pilotBin, M, K_taps);
    G_b = getG(M, N, chanEst_b, padLen, padType);
    y_std = ((G_b'*G_b) + n0_real*sum(abs(chanEst_b.pathGains).^2)*speye(MN)) \ (G_b'*rxWindow_b);
    Xhat_std = helperOTFSdemod(y_std, M, padLen, 0, padType);
    hd = (sign(real(Xhat_std)) + 1i*sign(imag(Xhat_std))) * sqrt(2)/2;
    rg = sum(conj(hd(:)).*Xhat_std(:)) / sum(abs(hd(:)).^2);
    Xhat_std = Xhat_std / rg;
    hist_evm_std(b) = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat_std(:));

    % (b) shared averaged estimate, rotated back into this block's fitted phase frame
    dphi_b = phiFit(ii) - phiFitRef;
    chanEst_rot = chanEst_avg;
    chanEst_rot.pathGains = chanEst_avg.pathGains * exp(1i*dphi_b);
    G_avg_b = getG(M, N, chanEst_rot, padLen, padType);
    y_avg = ((G_avg_b'*G_avg_b) + n0_real*sum(abs(chanEst_rot.pathGains).^2)*speye(MN)) \ (G_avg_b'*rxWindow_b);
    Xhat_avg = helperOTFSdemod(y_avg, M, padLen, 0, padType);
    hd2 = (sign(real(Xhat_avg)) + 1i*sign(imag(Xhat_avg))) * sqrt(2)/2;
    rg2 = sum(conj(hd2(:)).*Xhat_avg(:)) / sum(abs(hd2(:)).^2);
    Xhat_avg = Xhat_avg / rg2;
    hist_evm_avgpilot(b) = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat_avg(:));
end

valid = ~isnan(hist_evm_std);
T = table(find(valid), hist_evm_std(valid), hist_evm_avgpilot(valid), ...
    'VariableNames', {'Block','EVM_perBlockPilot_pct','EVM_phaseAlignedAvgPilot_pct'});

fprintf('\n==================== PILOT-AVERAGING TEST v2 ====================\n');
disp(T);
fprintf('Mean EVM (standard, per-block pilot):          %.2f%%\n', mean(hist_evm_std(valid)));
fprintf('Mean EVM (phase-aligned, %2d-pilot average):    %.2f%%\n', nValid, mean(hist_evm_avgpilot(valid)));
fprintf('Mean absolute EVM improvement:                  %.2f pp\n', mean(hist_evm_std(valid) - hist_evm_avgpilot(valid)));
fprintf('===================================================================\n');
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
