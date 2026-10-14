% =========================================================================
% PAPR / CCDF OF THE TRANSMITTED WAVEFORM (SIMULATED AND MEASURED)
% =========================================================================
% CCDF of the instantaneous power of the data frames, normalized to their
% mean power (the power-statistics CCDF of a signal analyzer), for:
%   - the reference waveform (LFSR test sequence) and the same waveform
%     with independent random symbols, for 4-QAM and 4096-QAM;
%   - a CP-OFDM signal with 512 subcarriers and random 4-QAM, as a
%     reference with the same sample rate;
%   - the data frames of the UXA captures (iq_pilot.mat for 4-QAM,
%     iq_4096_pilot.mat for 4096-QAM).
% Simulated signals are evaluated at the sample rate (1x, as captured by
% the analyzer) and oversampled by 4 (closer to the analog peaks).
%
% In the Zak/ZP OTFS of this work each time sample is an N = 32 point IFFT
% along the Doppler axis, so its PAPR is set by N, and not by M*N as for an
% OFDM symbol of M*N subcarriers or M for one of M subcarriers.
%% Repository bootstrap: locate the repository root from this file (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); cd(otfs_here); clear otfs_here   % the current folder would shadow the 4096-QAM code base
rng(3);

M = 512; N = 32; padLen = 40; padType = 'ZP'; Meff = M + padLen; Fs = 153.6e6; OS = 4;
probs = [1e-2 1e-3 1e-4];
res = struct('name', {}, 'papr', {}, 'peak', {}, 'x', {});

for mode = {'qam4', 'qam4096'}
    setup_otfs(mode{1});
    clear generate_otfs_reference_signal helperOTFSmod; rehash;   % same names in both code bases
    if strcmp(mode{1}, 'qam4')
        [blocks_3d, ~, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
        lbl = '4-QAM'; capFile = 'iq_pilot.mat';
        a = max(abs(real(blocks_3d(:))));
        randSym = @() a * (sign(randn(M, N)) + 1i*sign(randn(M, N)));
    else
        [blocks_3d, ~, num_blocks, ~, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
        lbl = '4096-QAM'; capFile = 'iq_4096_pilot.mat';
        lev = unique(abs(real(blocks_3d(abs(real(blocks_3d)) > 0))));   % the 64 amplitude levels per axis
        lev = [-flipud(lev(:)); lev(:)];
        randSym = @() lev(randi(numel(lev), M, N)) + 1i*lev(randi(numel(lev), M, N));
    end
    frame_len = size(txOut_matrix, 1);

    % scale between helperOTFSmod and the reference frames
    t1 = helperOTFSmod(blocks_3d(:,:,1), padLen, padType);
    g = (t1(:)' * txOut_matrix(:,1)) / (t1(:)' * t1(:));

    xl = txOut_matrix(:);                                  % data frames of the test sequence
    xr = zeros(frame_len, num_blocks);
    for b = 1:num_blocks
        X = blocks_3d(:,:,b); R = randSym(); mask = abs(X) > 0; X(mask) = R(mask);
        xr(:, b) = g * helperOTFSmod(X, padLen, padType);
    end
    xr = xr(:);
    res(end+1) = mk(['OTFS ' lbl ', test sequence (1x)'], xl, probs);  %#ok<SAGROW>
    res(end+1) = mk(['OTFS ' lbl ', random data (1x)'], xr, probs);    %#ok<SAGROW>
    res(end+1) = mk(['OTFS ' lbl ', random data (4x)'], resample(xr, OS, 1), probs); %#ok<SAGROW>

    % measured: data frames found by correlation with the reference frames (as in pratic_demod)
    d = load(otfs_datapath(capFile)); rx = double(d.Y(:)); rx = rx - mean(rx); rxn = rx / rms(rx);
    ha = zeros(num_blocks, 1); hp = zeros(num_blocks, 1);
    for i = 1:num_blocks, [ha(i), hp(i)] = corrMag(rxn, txOut_matrix(:, i)); end
    valid = find(hp > 0.25 & ha + frame_len <= numel(rx));
    xm = zeros(frame_len, numel(valid));
    for vi = 1:numel(valid), xm(:, vi) = rx(ha(valid(vi)) + (1:frame_len)); end
    res(end+1) = mk(sprintf('OTFS %s, measured (%d frames)', lbl, numel(valid)), xm(:), probs); %#ok<SAGROW>

    if strcmp(mode{1}, 'qam4')                             % CP-OFDM reference, 512 subcarriers, random 4-QAM
        nsym = 2000; Ncp = 36;
        S = (sign(randn(M, nsym)) + 1i*sign(randn(M, nsym))) / sqrt(2);
        o = ifft(S) * sqrt(M); o = [o(end-Ncp+1:end, :); o];
        res(end+1) = mk('CP-OFDM 512, random 4-QAM (1x)', o(:), probs); %#ok<SAGROW>
        res(end+1) = mk('CP-OFDM 512, random 4-QAM (4x)', resample(o(:), OS, 1), probs); %#ok<SAGROW>
    end
end

fprintf('\nPAPR (dB) exceeded with probability P (power relative to the mean of the data frames)\n');
fprintf('%-44s %8s %8s %8s %8s\n', 'Signal', 'P=1e-2', 'P=1e-3', 'P=1e-4', 'max');
for k = 1:numel(res)
    fprintf('%-44s %8.2f %8.2f %8.2f %8.2f\n', res(k).name, res(k).papr, res(k).peak);
end

% Figure: CCDF
fig = figure('Color', 'w', 'Position', [100 100 700 500]);
sel = {'OTFS 4-QAM, test sequence (1x)', 'OTFS 4-QAM, random data (4x)', 'OTFS 4-QAM, measured', ...
       'OTFS 4096-QAM, random data (4x)', 'OTFS 4096-QAM, measured', 'CP-OFDM 512, random 4-QAM (4x)'};
hold on;
for k = 1:numel(res)
    if ~any(startsWith(res(k).name, sel)), continue; end
    p = sort(res(k).x); c = 1 - (0:numel(p)-1).'/numel(p);
    semilogy(10*log10(p), c, 'LineWidth', 1.5, 'DisplayName', res(k).name);
end
set(gca, 'YScale', 'log'); grid on; ylim([1e-5 1]); xlim([0 14]);
xlabel('Instantaneous power above the mean (dB)'); ylabel('CCDF');
legend('Location', 'southwest');
try
    exportgraphics(fig, otfs_figpath('reference_model', 'papr_ccdf.pdf'), 'ContentType', 'vector');
catch
end

function r = mk(name, x, probs)
    p = abs(x(:)).^2; p = p / mean(p);
    ps = sort(p, 'descend'); n = numel(ps);
    papr = zeros(size(probs));
    for i = 1:numel(probs), papr(i) = 10*log10(ps(max(1, round(probs(i)*n)))); end
    r = struct('name', name, 'papr', papr, 'peak', 10*log10(ps(1)), 'x', p);
end

function [a, m] = corrMag(rx, blk)
    L = length(blk); r = abs(rx); r = r - mean(r);
    cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0; e = sqrt(e); e(e==0) = 1;
    t = abs(blk); t = t - mean(t); c = filter(flipud(t), 1, r); c = c(L:end);
    [m, idx] = max(abs(c) ./ (e * norm(t))); a = idx - 1;
end
