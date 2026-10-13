function explore_evm3()
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
d = load(otfs_datapath('iq_pilot.mat'));
Y = d.Y;
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6; blockToAnalyze = 25;
[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = otfs_capture_pilot_gain('iq_pilot.mat') * exp(1i*pi/4);   % pilot amplitude of the capture (16 for the design, 1 for the earlier build)
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
init_data = hist_atraso(blockToAnalyze) + 1;
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;
idx_start_data = init_data; idx_start_pilot = idx_start_data - frame_len;
rxWindow_raw = rxRaw_dc(idx_start_data : idx_start_data + frame_len - 1);
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    seg_start = col*(M+padLen) + M + 1;
    guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
end
noise_power_est = mean(abs(rxWindow_raw(guard_idx)).^2);
signal_power_est = mean(abs(rxWindow_raw).^2) - noise_power_est;
n0_real = 1/10^(10*log10(signal_power_est/noise_power_est)/10);
true_cfo = -3180;
Meff = padLen + M;
rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);
rxIn_pilot = rxRaw_cfo(idx_start_pilot : idx_start_pilot+frame_len-1);
Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
[~, idx_max_path] = max(abs(Hdd(:)));
[lp, vp] = ind2sub(size(Hdd), idx_max_path);
rxWindow_data = rxRaw_cfo(idx_start_data : idx_start_data+frame_len-1);

custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');
tx_bits = output_matrix_16bit((blockToAnalyze-1)*(M*N/8)+1 : blockToAnalyze*(M*N/8), :);

fprintf('Unconditional K-tap sweep (sparse getG), delays lp..lp+K-1, doppler fixed at vp:\n');
tic;
for K = [1 2 3 4 5 6 8 10 15 20 25 30 35 40]
    candidateDelays = mod((lp-1) + (0:K-1), M);
    gains = Hdd(candidateDelays+1, vp);
    chanEst.pathGains = gains.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp-pilotBin)*ones(1,K);
    G = getG_sparse(M, N, chanEst, padLen, padType);
    y_otfs = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow_data);
    Xhat = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
    hardDec = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
    rg = sum(conj(hardDec(:)).*Xhat(:)) / sum(abs(hardDec(:)).^2);
    Xhat = Xhat / rg;
    evm_pct = evmMeas(reshape(blocks_3d(:,:,blockToAnalyze),[],1), Xhat(:));
    rx_integers = custom_demapper(Xhat);
    rx_bits = zeros(M*N/8, 16);
    for c = 1:8
        rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
        rx_bits(:,2*c) = mod(rx_integers(:,c),2);
    end
    [~, ber_val] = biterr(tx_bits, rx_bits);
    fprintf('  K=%2d -> EVM=%.2f%%  BER=%.3e  (t=%.1fs)\n', K, evm_pct, ber_val, toc);
end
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

function G = getG_sparse(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen; lmax = padLen;
    else
        Meff = M; lmax = max(chanParams.pathDelays);
    end
    MN = Meff*N; P = length(chanParams.pathDelays);
    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p); lp_ = chanParams.pathDelays(p); vp_ = chanParams.pathDopplers(p);
        g(lp_+1,:) = g(lp_+1,:) + gp*exp(1i*2*pi/MN * vp_*((0:MN-1)-lp_));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        v = g(l+1, l+1:end);
        row_idx = (1+l):MN;
        col_idx = 1:(MN-l);
        G = G + sparse(row_idx, col_idx, v, MN, MN);
    end
end
