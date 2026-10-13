function explore_cfo_drift()
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
d = load(otfs_datapath('iq_pilot.mat'));
Y = d.Y;
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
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
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
Meff = padLen + M;

validBlocks = find(hist_pico > 0.42);
fprintf('Valid blocks: %s\n', num2str(validBlocks.'));

custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

cfo_test = -3500:1:-1000;

fprintf('\n--- Per-block independent CFO search ---\n');
per_block_cfo = zeros(size(validBlocks));
for bi = 1:numel(validBlocks)
    b = validBlocks(bi);
    idx_start_data_b = hist_atraso(b) + 1;
    rxWindow_raw_b = rxRaw_dc(idx_start_data_b : idx_start_data_b+frame_len-1);
    t_janela = (0:length(rxWindow_raw_b)-1)' / Fs;
    metrica = zeros(size(cfo_test));
    for k = 1:length(cfo_test)
        rx_corr = rxWindow_raw_b .* exp(-1i*2*pi*cfo_test(k)*t_janela);
        Yt = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
        Yt = Yt(:)/rms(Yt(:));
        metrica(k) = abs(mean(Yt.^4));
    end
    [~, idx_max] = max(metrica);
    per_block_cfo(bi) = cfo_test(idx_max);
    fprintf('  Block %2d (sample %8d): CFO = %+6d Hz\n', b, idx_start_data_b, per_block_cfo(bi));
end

fprintf('\n--- EVM/BER using GLOBAL (block 25) CFO vs PER-BLOCK CFO ---\n');
true_cfo_global = per_block_cfo(1);  % block 25 is validBlocks(1)
t_full = (0:length(rxRaw_dc)-1)' / Fs;
rxRaw_cfo_global = rxRaw_dc .* exp(-1i*2*pi*true_cfo_global*t_full);

for bi = 1:numel(validBlocks)
    b = validBlocks(bi);
    idx_start_data_b = hist_atraso(b) + 1;
    idx_start_pilot_b = idx_start_data_b - frame_len;
    tx_bits = output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :);

    % --- using global CFO ---
    [evm_g, ber_g] = equalizeAndScore(rxRaw_cfo_global, idx_start_pilot_b, idx_start_data_b, frame_len, M, N, padLen, padType, Pdd, pilotBin, Meff, blocks_3d, b, tx_bits, custom_demapper, evmMeas);

    % --- using this block's own CFO ---
    rxRaw_cfo_local = rxRaw_dc .* exp(-1i*2*pi*per_block_cfo(bi)*t_full);
    [evm_l, ber_l] = equalizeAndScore(rxRaw_cfo_local, idx_start_pilot_b, idx_start_data_b, frame_len, M, N, padLen, padType, Pdd, pilotBin, Meff, blocks_3d, b, tx_bits, custom_demapper, evmMeas);

    fprintf('  Block %2d: global-CFO EVM=%.2f%% BER=%.3e  |  own-CFO EVM=%.2f%% BER=%.3e\n', ...
        b, evm_g, ber_g, evm_l, ber_l);
end
end

function [evm_pct, ber_val] = equalizeAndScore(rxRaw_cfo, idx_start_pilot, idx_start_data, frame_len, M, N, padLen, padType, Pdd, pilotBin, Meff, blocks_3d, b, tx_bits, custom_demapper, evmMeas)
    n0_real = 1e-6; % negligible regularization, as established
    rxIn_pilot = rxRaw_cfo(idx_start_pilot : idx_start_pilot+frame_len-1);
    Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
    Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
    chanEst = estimateMultipathTaps(Hdd, pilotBin, M, 8);
    G = getG(M, N, chanEst, padLen, padType);
    rxWindow_data = rxRaw_cfo(idx_start_data : idx_start_data+frame_len-1);
    y_otfs = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow_data);
    Xhat = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
    hardDec = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
    rg = sum(conj(hardDec(:)).*Xhat(:)) / sum(abs(hardDec(:)).^2);
    Xhat = Xhat / rg;
    evm_pct = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat(:));
    rx_integers = custom_demapper(Xhat);
    rx_bits = zeros(M*N/8, 16);
    for c = 1:8
        rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
        rx_bits(:,2*c) = mod(rx_integers(:,c),2);
    end
    [~, ber_val] = biterr(tx_bits, rx_bits);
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

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, idx_max_path] = max(abs(Hdd(:)));
    [lp, vp] = ind2sub(size(Hdd), idx_max_path);
    candidateDelays = mod((lp-1) + (0:numTaps-1), M);
    vals = Hdd(candidateDelays + 1, vp);
    chanEst.pathGains = vals.';
    chanEst.pathDelays = candidateDelays;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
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
