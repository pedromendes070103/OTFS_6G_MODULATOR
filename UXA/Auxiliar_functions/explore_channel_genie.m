function T = explore_channel_genie(fileName, pilotGain, K_taps)
%EXPLORE_CHANNEL_GENIE Data-aided (genie) vs. pilot-based channel-estimate EVM.
%   Diagnostic for candidate #3 of the ~6% unexplained EVM residual
%   (chapter5.tex line 512): "imperfect channel estimate", caused by the
%   pilot burst carrying ~34-35 dB less energy than a data burst.
%
%   This is purely a diagnostic UPPER BOUND, not a proposed receiver: it
%   uses knowledge of the transmitted data (which a real receiver does not
%   have) to re-estimate the SAME K channel taps (same delays/Doppler bin
%   already found from the pilot) by least squares against the known clean
%   waveform of the data block itself, which carries far more energy than
%   the pilot. If EVM improves a lot with this genie estimate, the pilot's
%   weakness is a real, significant contributor to the measured EVM and a
%   hardware fix (e.g. raising the pilot amplitude) is worth pursuing. If
%   EVM barely moves, the channel estimate is not the bottleneck.
%
%   T = explore_channel_genie()             % data/uxa_captures/iq_start.mat (gain=1.5, thesis reference: EVM=7.16%)
%   T = explore_channel_genie('iq_gain16.mat')  % or another gain-sweep capture, if you add it to data/uxa_captures/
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

[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilotGain * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
Meff = padLen + M;
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

fprintf('=========== Channel-estimate genie test: %s ===========\n', fileLabel);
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

MN = Meff*N;

hist_evm_pilot = nan(num_blocks,1);
hist_evm_genie = nan(num_blocks,1);
hist_gainErr_pilot = nan(num_blocks,1);   % |pilot-based tap gain| vs |genie tap gain|, per dominant tap
hist_gainErr_pct = nan(num_blocks,1);
hist_evm_pilot_ks = nan(num_blocks,1);   % _ks: residual gain/phase from the known symbols
hist_evm_genie_ks = nan(num_blocks,1);
hist_ang_pilot_ks = nan(num_blocks,1);   % angle of that known-symbol correction (deg)
hist_ang_genie_ks = nan(num_blocks,1);

for b = 1:num_blocks
    atraso_pico = hist_atraso(b); max_pico = hist_pico(b);
    if max_pico <= limiar_pico, continue; end
    idx_start_data_b = atraso_pico + 1;
    idx_start_pilot_b = idx_start_data_b - frame_len;
    if idx_start_pilot_b < 1 || (idx_start_data_b + frame_len - 1) > length(rxRaw_cfo)
        continue;
    end

    % ---- standard pilot-based channel estimate ----
    rxIn_pilot_b = fracDelayFrame(rxRaw_cfo, idx_start_pilot_b, frame_len, tauOf(idx_start_pilot_b));
    Ydd_b = helperOTFSdemod(rxIn_pilot_b, M, padLen, 0, padType);
    Hdd_b = Ydd_b * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst_pilot = estimateMultipathTaps(Hdd_b, pilotBin, M, K_taps);

    rxWindow_b = fracDelayFrame(rxRaw_cfo, idx_start_data_b, frame_len, tauOf(idx_start_pilot_b));

    G_pilot = getG(M, N, chanEst_pilot, padLen, padType);
    y_pilot = ((G_pilot'*G_pilot) + n0_real*sum(abs(chanEst_pilot.pathGains).^2)*speye(MN)) \ (G_pilot'*rxWindow_b);
    Xhat_pilot = helperOTFSdemod(y_pilot, M, padLen, 0, padType);
    ref_b = reshape(blocks_3d(:,:,b),[],1);
    [hist_evm_pilot(b), hist_evm_pilot_ks(b), hist_ang_pilot_ks(b)] = ...
        evmBothCorrections(Xhat_pilot(:), ref_b, evmMeas);

    % ---- genie estimate: same K taps (same delays/Doppler), gains re-fit
    %      by least squares against the KNOWN clean data waveform of this
    %      block (txOut_matrix(:,b)), which carries ~34 dB more energy
    %      than the pilot used above. ----
    xClean_b = txOut_matrix(:, b);
    S = zeros(MN, K_taps);
    for kk = 1:K_taps
        tapSingle.pathGains = 1;
        tapSingle.pathDelays = chanEst_pilot.pathDelays(kk);
        tapSingle.pathDopplers = chanEst_pilot.pathDopplers(kk);
        Gk = getG(M, N, tapSingle, padLen, padType);
        S(:,kk) = Gk * xClean_b;
    end
    a_genie = S \ rxWindow_b;   % least-squares complex tap gains from the strong data burst

    % helperOTFSdemod scales its output by M (y = fft(Y.').'*M), so tap gains
    % read from Hdd are M times the physical time-domain gain fitted here.
    % (The EVM is unaffected, since the QPSK hard decision is scale-invariant,
    % but the tap-gain comparison below needs both on the same scale.)
    chanEst_genie = chanEst_pilot;
    chanEst_genie.pathGains = (M * a_genie).';

    G_genie = getG(M, N, chanEst_genie, padLen, padType);
    y_genie = ((G_genie'*G_genie) + n0_real*sum(abs(chanEst_genie.pathGains).^2)*speye(MN)) \ (G_genie'*rxWindow_b);
    Xhat_genie = helperOTFSdemod(y_genie, M, padLen, 0, padType);
    [hist_evm_genie(b), hist_evm_genie_ks(b), hist_ang_genie_ks(b)] = ...
        evmBothCorrections(Xhat_genie(:), ref_b, evmMeas);

    % how far off was the pilot-based dominant-tap gain from the genie one?
    [~, kdom] = max(abs(chanEst_genie.pathGains));
    hist_gainErr_pilot(b) = abs(chanEst_pilot.pathGains(kdom));
    hist_gainErr_pct(b) = 100*abs(abs(chanEst_pilot.pathGains(kdom)) - abs(chanEst_genie.pathGains(kdom))) / abs(chanEst_genie.pathGains(kdom));
end

valid = ~isnan(hist_evm_pilot) & ~isnan(hist_evm_genie);
blocksUsed = find(valid);
T = table(blocksUsed, hist_evm_pilot(valid), hist_evm_genie(valid), hist_gainErr_pct(valid), ...
    'VariableNames', {'Block','EVM_pilot_pct','EVM_genie_pct','DominantTapGainErr_pct'});
T.EVM_pilot_ks = hist_evm_pilot_ks(valid);
T.EVM_genie_ks = hist_evm_genie_ks(valid);
T.Angle_pilot_ks_deg = hist_ang_pilot_ks(valid);

fprintf('\n==================== CHANNEL-ESTIMATE GENIE TEST ====================\n');
fprintf('residual gain/phase from hard decisions (receiver); _ks = from known symbols (diagnostic)\n');
disp(T);
fprintf('Mean EVM  (pilot-based channel estimate): %.2f%%\n', mean(hist_evm_pilot(valid)));
fprintf('Mean EVM  (genie, data-refined tap gains): %.2f%%\n', mean(hist_evm_genie(valid)));
fprintf('Mean EVM  pilot channel, ks correction:    %.2f%%\n', mean(hist_evm_pilot_ks(valid)));
fprintf('Mean EVM  genie channel, ks correction:    %.2f%%\n', mean(hist_evm_genie_ks(valid)));
fprintf('Known-symbol correction angle, pilot channel: mean %.2f deg (std %.2f)\n', ...
    mean(hist_ang_pilot_ks(valid)), std(hist_ang_pilot_ks(valid)));
fprintf('Known-symbol correction angle, genie channel: mean %.2f deg (std %.2f)\n', ...
    mean(hist_ang_genie_ks(valid)), std(hist_ang_genie_ks(valid)));
fprintf('Mean absolute EVM improvement:             %.2f pp\n', mean(hist_evm_pilot(valid) - hist_evm_genie(valid)));
fprintf('Mean dominant-tap gain error (pilot vs genie): %.2f%%\n', mean(hist_gainErr_pct(valid)));
fprintf('=======================================================================\n');
end

function [evm_hd, evm_ks, ang_ks_deg] = evmBothCorrections(X, ref, evmMeas)
    hd = (sign(real(X)) + 1i*sign(imag(X))) * sqrt(2)/2;
    rg_hd = sum(conj(hd).*X) / sum(abs(hd).^2);
    rg_ks = sum(conj(ref).*X) / sum(abs(ref).^2);
    ang_ks_deg = angle(rg_ks / rg_hd) * 180/pi;
    evm_hd = evmMeas(ref, X / rg_hd);
    evm_ks = evmMeas(ref, X / rg_ks);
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
