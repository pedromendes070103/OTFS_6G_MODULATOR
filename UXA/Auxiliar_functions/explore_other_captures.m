function explore_other_captures()
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
files = {'iq_pilot.mat', 'iq_pilot_start.mat', 'iq_pilot_2ghz.mat'};   % captures of the design (pilot x16)
M = 512; N = 32; padLen = 40; padType = 'ZP';
[blocks_3d, output_matrix_16bit, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot amplitude of the capture (16 for the design, 1 for the earlier build)
frame_len = size(txOut_matrix, 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');
Meff = padLen + M;
custom_demapper = @(Grid) fliplr(reshape((imag(Grid)<0)*2+(real(Grid)<0), 8, M*N/8).');

for fi = 1:numel(files)
    fn = otfs_datapath(files{fi});
    fprintf('\n=========== %s ===========\n', files{fi});
    d = load(fn);
    Y = d.Y;
    rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
    hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
    for i = 1:num_blocks
        [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
        hist_atraso(i) = ap; hist_pico(i) = mp;
    end
    validBlocks = find(hist_pico > 0.5);
    fprintf('Valid blocks (spike>0.5): %s\n', num2str(validBlocks.'));
    fprintf('Spikes: %s\n', num2str(hist_pico(validBlocks).', '%.3f '));
    if numel(validBlocks) < 2
        fprintf('(not enough valid blocks to analyze)\n');
        continue;
    end
    fprintf('Delays: %s\n', num2str(hist_atraso(validBlocks).'));
    fprintf('Delay diffs: %s\n', num2str(diff(hist_atraso(validBlocks)).'));

    rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
    Fs = 153.6e6;
    t_full = (0:length(rxRaw_dc)-1)' / Fs;

    % CFO from first valid block
    b0 = validBlocks(1);
    idx0 = hist_atraso(b0)+1;
    rxWindow_raw0 = rxRaw_dc(idx0:idx0+frame_len-1);
    t_janela = (0:length(rxWindow_raw0)-1)'/Fs;
    cfo_test = -3500:1:-1000;
    metrica = zeros(size(cfo_test));
    for k = 1:length(cfo_test)
        rx_corr = rxWindow_raw0 .* exp(-1i*2*pi*cfo_test(k)*t_janela);
        Yt = helperOTFSdemod(rx_corr, M, padLen, 0, padType);
        Yt = Yt(:)/rms(Yt(:));
        metrica(k) = abs(mean(Yt.^4));
    end
    [~, idx_max] = max(metrica);
    true_cfo = cfo_test(idx_max);
    rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*true_cfo*t_full);

    guard_idx = zeros(1, N*padLen);
    for col = 0:N-1
        seg_start = col*(M+padLen) + M + 1;
        guard_idx(col*padLen+1:(col+1)*padLen) = seg_start:seg_start+padLen-1;
    end
    noise_power_est = mean(abs(rxWindow_raw0(guard_idx)).^2);
    signal_power_est = mean(abs(rxWindow_raw0).^2) - noise_power_est;
    n0_real = 1/10^(10*log10(signal_power_est/noise_power_est)/10);

    fprintf('CFO(block %d)=%d Hz\n', b0, true_cfo);
    fprintf('%-6s %-10s %-10s %-12s %-10s\n','Block','RawPower','EVM%','BER','Spike');
    for bi = 1:numel(validBlocks)
        b = validBlocks(bi);
        idx_start_data_b = hist_atraso(b)+1;
        idx_start_pilot_b = idx_start_data_b - frame_len;
        if idx_start_pilot_b < 1 || idx_start_data_b+frame_len-1 > length(rxRaw_cfo)
            continue;
        end
        rawPower = mean(abs(rxRaw(idx_start_data_b:idx_start_data_b+frame_len-1)).^2);
        rxIn_pilot = rxRaw_cfo(idx_start_pilot_b:idx_start_pilot_b+frame_len-1);
        Ydd = helperOTFSdemod(rxIn_pilot, M, padLen, 0, padType);
        Hdd = Ydd * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
        chanEst = estimateMultipathTaps(Hdd, pilotBin, M, 8);
        G = getG(M, N, chanEst, padLen, padType);
        rxWindow_data = rxRaw_cfo(idx_start_data_b:idx_start_data_b+frame_len-1);
        y_otfs = ((G'*G) + n0_real*sum(abs(chanEst.pathGains).^2)*speye(Meff*N)) \ (G'*rxWindow_data);
        Xhat = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
        hardDec = (sign(real(Xhat)) + 1i*sign(imag(Xhat))) * sqrt(2)/2;
        rg = sum(conj(hardDec(:)).*Xhat(:)) / sum(abs(hardDec(:)).^2);
        Xhat = Xhat / rg;
        evm_pct = evmMeas(reshape(blocks_3d(:,:,b),[],1), Xhat(:));
        tx_bits = output_matrix_16bit((b-1)*(M*N/8)+1 : b*(M*N/8), :);
        rx_integers = custom_demapper(Xhat);
        rx_bits = zeros(M*N/8, 16);
        for c = 1:8
            rx_bits(:,2*c-1) = floor(rx_integers(:,c)/2);
            rx_bits(:,2*c) = mod(rx_integers(:,c),2);
        end
        [~, ber_val] = biterr(tx_bits, rx_bits);
        fprintf('%-6d %-10.4e %-10.2f %-12.3e %-10.3f\n', b, rawPower, evm_pct, ber_val, hist_pico(b));
    end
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
