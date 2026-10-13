function T = explore_channel_pilot_averaging(fileName)
%EXPLORE_CHANNEL_PILOT_AVERAGING Coherent averaging of independent per-block
%   pilot-based channel estimates, as a receiver-realizable complement to
%   the genie-aided test (explore_channel_genie.m).
%
%   The genie test uses knowledge of the transmitted DATA (not available to
%   a real receiver) to get an upper bound. This script instead averages
%   the channel-tap gains estimated from the PILOT of every valid block -
%   all real, independent noisy measurements of what is very plausibly the
%   same static channel (cable + RF-DAC + ADC/analyzer front end, no real
%   wireless fading in this loopback). Averaging N independent noisy
%   estimates of the same quantity reduces the estimate's noise VARIANCE by
%   ~N (an SNR gain of ~10*log10(N) dB - here N=31, so ~15 dB), and unlike
%   the genie test, this is something an actual receiver could do (at the
%   cost of waiting for several blocks before equalizing).
%
%   T = explore_channel_pilot_averaging()             % data/uxa_captures/iq_pilot.mat (gain 1.5, pilot x16)
%   T = explore_channel_pilot_averaging('iq_gain16.mat')  % or another gain-sweep capture, if you add it to data/uxa_captures/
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
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

fprintf('=========== Pilot-averaging channel-estimate test: %s ===========\n', fileLabel);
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

% --- in-situ noise / n0 (see note in the other scripts: this is the
%     simplified, pre-correction estimate - fine for the LMMSE
%     regularization term, not meant for absolute SNR comparisons) ---
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
n0_real = 1/10^(snr_insitu_dB/10);

% --- fractional sampling-delay correction (pilot-only, essential: without
%     it, the per-block channel phases would not line up and averaging
%     the pilots would partially cancel instead of reinforcing) ---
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

%% Pass 1: collect every block's pilot-based DD-domain channel response Hdd_b
validList = [];
Hdd_sum = zeros(M,N);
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
    Hdd_each{end+1} = Hdd_b; %#ok<AGROW>
    Hdd_sum = Hdd_sum + Hdd_b;
end
nValid = numel(validList);
Hdd_avg = Hdd_sum / nValid;

% Sanity check: is the averaging coherent (phases aligned) or cancelling?
% Compare the dominant tap's magnitude in the AVERAGE against the mean of
% the per-block magnitudes - if coherent, |avg| should be comparable to (or
% only mildly below, from the residual noise) the mean |per-block|; if
% incoherent, |avg| collapses towards zero relative to the per-block values.
[~, idx_dom] = max(abs(Hdd_avg(:)));
magAvg = abs(Hdd_avg(idx_dom));
magEach = cellfun(@(H) abs(H(idx_dom)), Hdd_each);
fprintf('\nCoherence check at the dominant averaged tap: |avg|=%.4g vs mean(|per-block|)=%.4g (ratio %.2f; ~1 = coherent, ~0 = cancelling)\n', ...
    magAvg, mean(magEach), magAvg/mean(magEach));

chanEst_avg = estimateMultipathTaps(Hdd_avg, pilotBin, M, K_taps);
fprintf('Averaged-pilot channel estimate: delays=[%s], doppler=%d (N=%d pilots averaged)\n', ...
    num2str(chanEst_avg.pathDelays), chanEst_avg.pathDopplers(1), nValid);

%% Pass 2: equalize every block with (a) its own per-block pilot estimate
%%         and (b) the single shared averaged-pilot estimate
G_avg = getG(M, N, chanEst_avg, padLen, padType);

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

    % (b) shared averaged-pilot estimate (same for every block)
    y_avg = ((G_avg'*G_avg) + n0_real*sum(abs(chanEst_avg.pathGains).^2)*speye(MN)) \ (G_avg'*rxWindow_b);
    Xhat_avg = helperOTFSdemod(y_avg, M, padLen, 0, padType);
    hd2 = (sign(real(Xhat_avg)) + 1i*sign(imag(Xhat_avg))) * sqrt(2)/2;
    rg2 = sum(conj(hd2(:)).*Xhat_avg(:)) / sum(abs(hd2(:)).^2);
    Xhat_avg = Xhat_avg / rg2;
    hist_evm_avgpilot(b) = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat_avg(:));
end

valid = ~isnan(hist_evm_std);
T = table(find(valid), hist_evm_std(valid), hist_evm_avgpilot(valid), ...
    'VariableNames', {'Block','EVM_perBlockPilot_pct','EVM_averagedPilot_pct'});

fprintf('\n==================== PILOT-AVERAGING TEST ====================\n');
disp(T);
fprintf('Mean EVM (standard, per-block pilot):     %.2f%%\n', mean(hist_evm_std(valid)));
fprintf('Mean EVM (shared, %2d-pilot average):      %.2f%%\n', nValid, mean(hist_evm_avgpilot(valid)));
fprintf('Mean absolute EVM improvement:             %.2f pp\n', mean(hist_evm_std(valid) - hist_evm_avgpilot(valid)));
fprintf('================================================================\n');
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
