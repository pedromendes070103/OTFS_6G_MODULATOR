function T = channel_genie_4096(fileName, pilotGain, K_taps)
%CHANNEL_GENIE_4096 Data-aided (genie) vs. pilot-based channel-estimate EVM, for 4096-QAM.
%   4096-QAM counterpart of UXA/Auxiliar_functions/explore_channel_genie.m,
%   isolating the SAME question already answered for 4-QAM (where the pilot
%   carries ~35 dB less energy than a data burst, so the K=4 pilot-based
%   channel estimate is noisy): how much of the persistent 4096-QAM EVM
%   floor (chapter5.tex) comes from that weak-pilot channel estimate. Also
%   reports the residual gain/phase correction computed from the known
%   symbols, since at this BER the hard-decision one cannot see a small
%   common rotation (the fine CFO of pratic_demod.m removes most of it).
%
%   This is purely a diagnostic UPPER BOUND, not a proposed receiver: it
%   uses knowledge of the transmitted data (which a real receiver does not
%   have) to re-estimate the SAME K channel taps (same delays/Doppler bin
%   already found from the pilot) by least squares against the known clean
%   waveform of the data block itself. If EVM improves a lot with this
%   genie estimate, the pilot's weakness is a real, significant contributor
%   - as it already is for 4-QAM (7.12% -> 6.07%) - and more so for
%   4096-QAM, whose tighter decision regions are less tolerant of any given
%   absolute channel-gain error. If EVM barely moves, the channel estimate
%   is not the (main) bottleneck.
%
%   T = channel_genie_4096()                  % data/uxa_captures/iq_4096_pilot.mat (pilot x16), 7 taps
%   T = channel_genie_4096('iq_4096_10ms.mat', 1, 4)   % earlier capture with a pilot of unit amplitude
%   T = channel_genie_4096('iq_gain4096_16.mat')  % or another gain-sweep capture
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

if nargin < 1 || isempty(fileName)
    fn = otfs_datapath('iq_4096_pilot.mat');
    fileLabel = 'iq_4096_pilot.mat (pilot x16)';
else
    fn = otfs_datapath(fileName);
    fileLabel = fileName;
end
qam4096_set_norm(fn);   % normalization of the build that produced the capture (see qam4096_set_norm)

M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
if nargin < 2 || isempty(pilotGain), pilotGain = otfs_pilot_gain(); end   % 1 for the unit-pilot captures
if nargin < 3 || isempty(K_taps), K_taps = 7; end                         % taps of the one-sided model tested here
fc_carrier = 3.5e9;
limiar_pico = 0.25;      % same threshold as QAM_4096/UXA/pratic_demod.m

[blocks_3d, output_matrix_16bit, num_blocks, fator_escala, ~, ~, ~, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = pilotGain * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power', ...
    'AverageConstellationPower', mean(abs(qammod(0:4095, 4096, 'UnitAveragePower', false) * qam4096_scale()).^2));
Meff = padLen + M;

fprintf('=========== Channel-estimate genie test (4096-QAM): %s ===========\n', fileLabel);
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
idx_start_pilot = idx_start_data - frame_len;
rxWindow_data_raw = rxRaw_dc(idx_start_data:idx_start_data+frame_len-1);

% --- in-situ noise / n0 (before any correction, same as pratic_demod.m) ---
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_data_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_data_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est / noise_power_est);
n0_real = 1/10^(snr_insitu_dB/10);
fprintf('In-situ SNR = %.2f dB\n', snr_insitu_dB);

% --- CFO from the pilot's peak sharpness (4096-QAM: the QPSK 4th-power trick does not apply) ---
rxWindow_pilot_raw = rxRaw_dc(idx_start_pilot:idx_start_pilot+frame_len-1);
t_janela = (0:length(rxWindow_pilot_raw)-1)'/Fs;
cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_pilot_raw .* exp(-1i*2*pi*cfo_test(k)*t_janela);
    Ydd_test = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    metrica(k) = max(abs(Ydd_test(:)));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);

% --- fine CFO from the pilot phase across blocks (same as QAM_4096/UXA/pratic_demod.m) ---
fc_starts = hist_atraso(validBlocks) + 1 - frame_len;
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
fc_p = polyfit(fc_t, unwrap(fc_ph(fc_o)), 1);
true_cfo = true_cfo + fc_p(1)/(2*pi);
rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);
fprintf('CFO = %.1f Hz (pilot peak + fine estimate from the pilot phase)\n', true_cfo);

% --- fractional sampling-delay correction (pilot-only, same as pratic_demod.m) ---
fd_pilotStarts = hist_atraso(validBlocks) + 1 - frame_len;
fd_ok = fd_pilotStarts >= 1 & (fd_pilotStarts + 2*frame_len - 1) <= length(rxRaw_cfo);
fd_pilotStarts = fd_pilotStarts(fd_ok);
[frac_ppm, ~, fd_info] = estimateFracDelayModel(rxRaw_cfo, fd_pilotStarts, frame_len, ...
    M, N, padLen, padType, cfo_to_ppm(true_cfo, fc_carrier));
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
        evmBothCorrections(Xhat_pilot(:), ref_b, fator_escala, evmMeas);

    % ---- genie estimate: same K taps (same delays/Doppler), gains re-fit
    %      by least squares against the KNOWN clean data waveform of this
    %      block (txOut_matrix(:,b)), which carries far more energy than
    %      the pilot used above. ----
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
    % qamdemod is scale-sensitive, so the genie gains must use the same scale.
    chanEst_genie = chanEst_pilot;
    chanEst_genie.pathGains = (M * a_genie).';

    G_genie = getG(M, N, chanEst_genie, padLen, padType);
    y_genie = ((G_genie'*G_genie) + n0_real*sum(abs(chanEst_genie.pathGains).^2)*speye(MN)) \ (G_genie'*rxWindow_b);
    Xhat_genie = helperOTFSdemod(y_genie, M, padLen, 0, padType);
    [hist_evm_genie(b), hist_evm_genie_ks(b), hist_ang_genie_ks(b)] = ...
        evmBothCorrections(Xhat_genie(:), ref_b, fator_escala, evmMeas);

    % how far off was the pilot-based dominant-tap gain from the genie one?
    [~, kdom] = max(abs(chanEst_genie.pathGains));
    hist_gainErr_pct(b) = 100*abs(abs(chanEst_pilot.pathGains(kdom)) - abs(chanEst_genie.pathGains(kdom))) / abs(chanEst_genie.pathGains(kdom));
end

valid = ~isnan(hist_evm_pilot) & ~isnan(hist_evm_genie);
blocksUsed = find(valid);
T = table(blocksUsed, hist_evm_pilot(valid), hist_evm_pilot_ks(valid), hist_evm_genie(valid), ...
    hist_evm_genie_ks(valid), hist_ang_pilot_ks(valid), hist_ang_genie_ks(valid), hist_gainErr_pct(valid), ...
    'VariableNames', {'Block','EVM_pilot_hd','EVM_pilot_ks','EVM_genie_hd','EVM_genie_ks', ...
    'Angle_pilot_ks_deg','Angle_genie_ks_deg','DominantTapGainErr_pct'});

fprintf('\n==================== CHANNEL-ESTIMATE GENIE TEST (4096-QAM) ====================\n');
fprintf('hd = residual gain/phase from hard decisions (receiver); ks = from known symbols (diagnostic)\n');
disp(T);
fprintf('Mean EVM  pilot channel, hd correction: %.2f%%\n', mean(hist_evm_pilot(valid)));
fprintf('Mean EVM  pilot channel, ks correction: %.2f%%\n', mean(hist_evm_pilot_ks(valid)));
fprintf('Mean EVM  genie channel, hd correction: %.2f%%\n', mean(hist_evm_genie(valid)));
fprintf('Mean EVM  genie channel, ks correction: %.2f%%\n', mean(hist_evm_genie_ks(valid)));
fprintf('Known-symbol correction angle, pilot channel: mean %.2f deg (std %.2f)\n', ...
    mean(hist_ang_pilot_ks(valid)), std(hist_ang_pilot_ks(valid)));
fprintf('Known-symbol correction angle, genie channel: mean %.2f deg (std %.2f)\n', ...
    mean(hist_ang_genie_ks(valid)), std(hist_ang_genie_ks(valid)));
fprintf('Mean dominant-tap gain error (pilot vs genie): %.2f%%\n', mean(hist_gainErr_pct(valid)));
fprintf('===================================================================================\n');
end

function [evm_hd, evm_ks, ang_ks_deg] = evmBothCorrections(X, ref, fator_escala, evmMeas)
    dec = qamdemod(X / fator_escala, 4096, 'UnitAveragePower', false);
    hd = qammod(dec, 4096, 'UnitAveragePower', false) * fator_escala;
    rg_hd = sum(conj(hd).*X) / sum(abs(hd).^2);
    rg_ks = sum(conj(ref).*X) / sum(abs(ref).^2);
    % the ks correction is expressed relative to the hd one, so its angle is
    % the rotation the hard-decision correction leaves behind
    ang_ks_deg = angle(rg_ks / rg_hd) * 180/pi;
    evm_hd = evmMeas(ref, X / rg_hd);
    evm_ks = evmMeas(ref, X / rg_ks);
end

%% ---- Local copies of the helper functions QAM_4096/UXA/pratic_demod.m already uses ----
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
