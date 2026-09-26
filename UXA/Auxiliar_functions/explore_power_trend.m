function explore_power_trend()
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
d = load(otfs_datapath('iq_start.mat'));
Y = d.Y;
M = 512; N = 32; padLen = 40; padType = 'ZP';
[~, ~, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
frame_len = size(txOut_matrix, 1);
rxRaw = Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [ap, mp] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
    hist_atraso(i) = ap; hist_pico(i) = mp;
end
validBlocks = find(hist_pico > 0.42);
fprintf('Block  SampleStart   RawPower(mean|.|^2)   RMS|.|\n');
for b = validBlocks.'
    idx0 = hist_atraso(b)+1;
    seg = rxRaw(idx0 : idx0+frame_len-1);
    fprintf('  %2d  %9d   %.4e            %.4e\n', b, idx0, mean(abs(seg).^2), rms(abs(seg)));
end
fprintf('\nWhole-capture power envelope (block-size non-overlapping windows):\n');
winLen = frame_len;
nWin = floor(length(rxRaw)/winLen);
pw = zeros(nWin,1);
for w = 1:nWin
    seg = rxRaw((w-1)*winLen+1 : w*winLen);
    pw(w) = mean(abs(seg).^2);
end
fprintf('Window  Power\n');
for w = 1:nWin
    fprintf('  %3d   %.4e\n', w, pw(w));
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
