function explore_evm()
%EXPLORE_EVM Standalone diagnostic (no figures) probing the residual ~24-34% EVM
% on Block 25 of the UXA iq_4qam.mat capture. Reuses the exact pipeline from
% pratic_demod.m up through Xhat_otfs, then sweeps a few suspects.

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
d = load(otfs_datapath('iq_pilot.mat'));
Y = d.Y;

M = 512; N = 32; padLen = 40; padType = 'ZP';
Fs = 153.6e6;
blockToAnalyze = 25;

[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = ...
    generate_otfs_reference_signal(M, N, padLen);

pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N);
Pdd(1, pilotBin) = otfs_capture_pilot_gain('iq_pilot.mat') * exp(1i*pi/4);   % pilot amplitude of the capture (16 for the design, 1 for the earlier build)
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');

rxRaw = Y(:);
rxRaw_norm = rxRaw / rms(rxRaw);
hist_atraso = zeros(num_blocks,1);
hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [atraso_pico, max_pico] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = atraso_pico;
    hist_pico(i) = max_pico;
end
fprintf('Block detection spikes: min=%.3f max=%.3f (blockToAnalyze spike=%.3f)\n', ...
    min(hist_pico), max(hist_pico), hist_pico(blockToAnalyze));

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
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
snr_insitu_dB = 10*log10(signal_power_est/noise_power_est);
n0_real = 1/10^(snr_insitu_dB/10);
fprintf('In-situ SNR: %.2f dB, n0_real=%.4e\n', snr_insitu_dB, n0_real);

% --- CFO search (coarse, as in pratic_demod.m) ---
cfo_test = -3500:1:-1000;
metrica = zeros(size(cfo_test));
for k = 1:length(cfo_test)
    rx_corr = rxWindow_raw .* exp(-1i*2*pi*cfo_test(k)*t_janela);
    Y_test = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
    Y_norm_test = Y_test(:)/rms(Y_test(:));
    metrica(k) = abs(mean(Y_norm_test.^4));
end
[~, idx_max] = max(metrica);
true_cfo = cfo_test(idx_max);
fprintf('Coarse CFO: %d Hz\n', true_cfo);

Meff = padLen + M;

    function [evm_pct, ber_val, Xhat] = runChain(cfoHz, tapSpan, thresholdFactor, n0Override)
        rxRaw_cfo_ = rxRaw_dc .* exp(-1i*2*pi*cfoHz*t_full);
        rxIn_pilot_ = rxRaw_cfo_(idx_start_pilot : idx_start_pilot+frame_len-1);
        Ydd_ = helperOTFSdemod(rxIn_pilot_, M, padLen, 0, padType);
        Hdd_ = Ydd_ * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
        chanEst_ = estimateMultipathTaps(Hdd_, pilotBin, M, tapSpan, thresholdFactor);

        if nargin >= 4 && ~isempty(n0Override)
            n0_ = n0Override;
        else
            n0_ = n0_real;
        end

        G_ = sparse(getG(M, N, chanEst_, padLen, padType));
        rxWindow_data_ = rxRaw_cfo_(idx_start_data : idx_start_data+frame_len-1);
        y_otfs_ = ((G_'*G_) + n0_*sum(abs(chanEst_.pathGains).^2)*speye(Meff*N)) \ (G_'*rxWindow_data_);
        Xhat = helperOTFSdemod(y_otfs_, M, padLen, 0, padType);

        hardDec_ = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
        residualGain_ = sum(conj(hardDec_(:)).*Xhat(:)) / sum(abs(hardDec_(:)).^2);
        Xhat = Xhat / residualGain_;

        evm_pct = evmMeas(reshape(blocks_3d(:,:,blockToAnalyze),[],1), Xhat(:));

        custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');
        rx_integers = custom_demapper(Xhat);
        rx_bits = zeros(M*N/8, 16);
        for c = 1:8
            rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
            rx_bits(:,2*c)   = mod(rx_integers(:,c),2);
        end
        tx_bits = output_matrix_16bit((blockToAnalyze-1)*(M*N/8)+1 : blockToAnalyze*(M*N/8), :);
        [~, ber_val] = biterr(tx_bits, rx_bits);
    end

fprintf('\n--- Tap-count sweep (fixed CFO=%d Hz) ---\n', true_cfo);
for tapSpan = [1 2 3 4 5 8 12 20]
    [evm_pct, ber_val] = runChain(true_cfo, tapSpan, 5);
    fprintf('  tapSpan=%2d -> EVM=%.2f%%  BER=%.3e\n', tapSpan, evm_pct, ber_val);
end

fprintf('\n--- Threshold-factor sweep (tapSpan=8, fixed CFO) ---\n');
for thr = [2 3 5 8 12 20 50]
    [evm_pct, ber_val] = runChain(true_cfo, 8, thr);
    fprintf('  thresholdFactor=%2d -> EVM=%.2f%%  BER=%.3e\n', thr, evm_pct, ber_val);
end

fprintf('\n--- Fine CFO sweep around coarse estimate (tapSpan=4, thr=5) ---\n');
for dcfo = -100:20:100
    [evm_pct, ~] = runChain(true_cfo+dcfo, 4, 5);
    fprintf('  CFO=%+6d Hz -> EVM=%.2f%%\n', true_cfo+dcfo, evm_pct);
end

fprintf('\n--- n0 (regularization) sweep (tapSpan=4, thr=5, CFO fixed) ---\n');
for n0mult = [0 0.01 0.1 1 10 100 1000]
    [evm_pct, ~] = runChain(true_cfo, 4, 5, n0_real*n0mult);
    fprintf('  n0 x %6g -> EVM=%.2f%%\n', n0mult, evm_pct);
end

% --- Per-position error breakdown at the best-so-far config ---
[evm_pct, ber_val, Xhat] = runChain(true_cfo, 4, 5);
fprintf('\nBaseline config (tapSpan=4,thr=5): EVM=%.2f%% BER=%.3e\n', evm_pct, ber_val);

Y_ref = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
err = Xhat - Y_ref;
errGrid = reshape(err, M, N);

evmPerRow = sqrt(mean(abs(errGrid).^2, 2)) / sqrt(mean(abs(Y_ref(:)).^2)) * 100;
evmPerCol = sqrt(mean(abs(errGrid).^2, 1)) / sqrt(mean(abs(Y_ref(:)).^2)) * 100;

fprintf('\nEVM%% by delay row (M=512), sampled every 32 rows:\n');
disp(evmPerRow(1:32:end).');
fprintf('\nEVM%% by Doppler column (N=32), all columns:\n');
disp(evmPerCol);

fprintf('\nError magnitude percentiles (all M*N symbols), fraction of unit magnitude:\n');
prc = prctile(abs(err(:)), [50 75 90 95 99 99.9 100]);
disp(prc);

end

function [atraso_pico, max_pico] = correlate_block_magnitude(rx_signal, block_waveform)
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
    acor_valido = acor_full(L_bloco:end);
    energia_cruzada = energia_local_rx * norm_bloco;
    acor_norm = abs(acor_valido) ./ energia_cruzada;
    [max_pico, idx_pico] = max(acor_norm);
    atraso_pico = idx_pico - 1;
end

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, tapSpan, thresholdFactor)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    noiseFloor = median(abs(Hdd(:)));
    candidateDelays = mod((lp-1) + (0:tapSpan-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    keep = abs(vals) > thresholdFactor * noiseFloor;
    chanEst.pathGains = vals(keep).';
    chanEst.pathDelays = candidateDelays(keep);
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, sum(keep));
end

function G = getG(M,N,chanParams,padLen,padType)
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
    G = zeros(MN,MN);
    for l = unique(chanParams.pathDelays)
        G = G + diag(g(l+1,l+1:end),-l);
    end
end
