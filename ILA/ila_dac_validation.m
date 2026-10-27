function R = ila_dac_validation(mode, ilaFile)
%ILA_DAC_VALIDATION  Compares an ILA capture of the modulator output with the reference waveform.
%   R = ila_dac_validation('qam4')       data/iladata_4qam.csv    (design with the pilot amplified by 16)
%   R = ila_dac_validation('qam4096')    data/iladata_4096qam.csv
%   R = ila_dac_validation(mode, file)   another CSV export of the Vivado ILA
%
%   The CSV must contain the 256-bit output bus of the modulator (8 lanes per clock cycle, each lane with
%   16 bits of Q above 16 bits of I, in Q1.15; lane 0 in the least significant bits) and the 1-bit probes
%   of the design. No column index has to be set: the 256-bit bus is found by its width in the header, and
%   the valid flag is the 1-bit probe whose selected words match the reference best.
%
%   The reference is the floating-point waveform of generate_otfs_reference_signal (pilot frame amplified by
%   16, then a data frame, for the 31 blocks, repeated), so the comparison includes the fixed-point error of
%   the modulator (about 1e-4 at most, see Sim_Studies/main_OTFS_pipeline.m). The position of the capture in
%   the transmitted sequence and the digital gain are estimated from the capture itself.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here);
if nargin < 1 || isempty(mode), mode = 'qam4'; end
setup_otfs(mode);
if nargin < 2 || isempty(ilaFile)
    if strcmp(mode, 'qam4'), ilaFile = fullfile(otfs_root(), 'data', 'iladata_4qam.csv');
    else, ilaFile = fullfile(otfs_root(), 'data', 'iladata_4096qam.csv'); end
end
M = 512; N = 32; padLen = 40;
if strcmp(mode, 'qam4')
    [~, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
else
    [~, ~, nb, ~, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
end
ref = zeros(2*numel(pil)*nb, 1); L = numel(pil);
for b = 1:nb, ref((2*b-2)*L + (1:L)) = pil; ref((2*b-1)*L + (1:L)) = tx(:, b); end   % one period of the transmitted sequence

%% Read the CSV (two header rows: names and radix)
fid = fopen(ilaFile, 'r'); hdr = strsplit(fgetl(fid), ','); fclose(fid);
opts = detectImportOptions(ilaFile); opts.DataLines = [3 Inf]; opts.VariableTypes(:) = {'char'};
T = readtable(ilaFile, opts);
busCol = find(contains(hdr, '[255:0]'), 1);
assert(~isempty(busCol), 'No 256-bit probe found in %s.', ilaFile);
oneBit = find(contains(hdr, '[0:0]'));
hexAll = char(T{:, busCol});

%% Choose the valid flag: the 1-bit probe whose words match the reference best
best = struct('score', -inf);
for c = oneBit
    v = strcmp(strtrim(T{:, c}), '1');
    if nnz(v) < 64, continue; end
    s = unpackBus(hexAll(v, :));
    [off, g, score] = alignToReference(s, ref);
    if score > best.score, best = struct('score', score, 'col', c, 'offset', off, 'gain', g, 'stream', s); end
end
assert(isfinite(best.score), 'No usable 1-bit probe found.');
s = best.stream; n = numel(s);
idx = mod(best.offset + (0:n-1).', numel(ref)) + 1;
gainNominal = round(best.gain * 2^10) / 2^10;                 % the gain register is ufix16_15; the estimate is good to about 1e-4
e = abs(s - gainNominal * ref(idx));
frameIdx = floor((idx - 1) / L); isPilot = mod(frameIdx, 2) == 0;

fprintf('\n=== ILA vs reference (%s): %s ===\n', mode, ilaFile);
fprintf('Valid flag: column %d (%s), %d valid words of %d -> %d samples\n', best.col, hdr{best.col}, n/8, size(hexAll,1), n);
fprintf('Position in the transmitted sequence: sample %d of %d (block %d, %s frame)\n', best.offset, numel(ref), ...
    floor(best.offset/(2*L)) + 1, ternary(mod(floor(best.offset/L), 2) == 0, 'pilot', 'data'));
fprintf('Digital gain estimated from the capture: %.5f (0x%04X)\n', best.gain, round(gainNominal*2^15));
fprintf('Absolute error against the floating-point reference: max %.3e, mean %.3e (1 LSB = %.3e)\n', max(e), mean(e), 2^-15);
fprintf('   pilot frames: %d samples, max %.3e | data frames: %d samples, max %.3e\n', nnz(isPilot), max([e(isPilot); 0]), nnz(~isPilot), max([e(~isPilot); 0]));
pk = max(abs(s(isPilot))); pkRef = max(abs(gainNominal * ref(idx(isPilot))));
if any(isPilot), fprintf('   pilot peak in the capture %.4f (reference with the x16 amplification %.4f; without it %.4f)\n', pk, pkRef, pkRef/otfs_pilot_gain()); end
fprintf('Residual EVM of the captured stream: %.4f %%\n', 100*sqrt(mean(e.^2)/mean(abs(gainNominal*ref(idx)).^2)));
big = find(e > 1e-3);                                         % far above the fixed-point error: not quantization
if isempty(big)
    fprintf('No sample deviates by more than 1e-3: the captured output is the reference waveform.\n');
else
    Meff = M + padLen; inFrame = mod(idx(big) - 1, L);
    fprintf('%d samples deviate by more than 1e-3 (max %.4f), all others by at most %.3e.\n', numel(big), max(e(big)), max(e(setdiff(1:n, big))));
    fprintf('   blocks: %s | delay rows: %s | time columns: %s\n', mat2str(unique(floor(frameIdx(big)/2) + 1).'), ...
        mat2str(unique(mod(inFrame, Meff) + 1).'), mat2str(unique(floor(inFrame/Meff) + 1).'));
    fprintf('   (for 4096-QAM compare the rows with the prediction of QAM_4096/UXA/Auxiliar_functions/ifft_overflow_4096.m)\n');
end

FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig = figure('Color', 'w', 'Position', [100, 100, 850, 400]);
plot(e, 'LineWidth', 1, 'Color', [0.8500 0.3250 0.0980]); grid on;
xlabel('Sample index'); ylabel('Absolute error'); xlim([1 n]);
exportgraphics(fig, otfs_figpath('ila', ['ILA_error_' mode '.png']), 'Resolution', 300);
R = struct('file', ilaFile, 'nSamples', n, 'offset', best.offset, 'gain', best.gain, 'maxError', max(e), 'meanError', mean(e), ...
    'validColumn', hdr{best.col}, 'pilotSamples', nnz(isPilot), 'nDeviating', numel(big));
end

function s = unpackBus(hexMat)
% 64 hex characters per word: lane 7 on the left, lane 0 on the right; each lane is 4 hex of Q then 4 hex of I.
    n = size(hexMat, 1); X = zeros(n, 8);
    for k = 0:7
        c0 = 64 - k*8 - 7;
        q = double(typecast(uint16(hex2dec(hexMat(:, c0:c0+3))), 'int16'));
        i = double(typecast(uint16(hex2dec(hexMat(:, c0+4:c0+7))), 'int16'));
        X(:, k+1) = (i + 1i*q) / (2^15 - 1);
    end
    s = X.'; s = s(:);
end

function [off, g, score] = alignToReference(s, ref)
% Offset of the captured stream inside one period of the reference (circular cross-correlation), LS gain and
% normalized match (1 = identical up to the gain).
    P = numel(ref); n = min(numel(s), P); x = zeros(P, 1); x(1:n) = s(1:n);
    c = ifft(fft(x) .* conj(fft(ref)));          % c(k+1) = sum_m x(m+k) conj(ref(m)): x starts at ref(-k)
    [~, k] = max(abs(c)); off = mod(-(k - 1), P);
    r = ref(mod(off + (0:n-1).', P) + 1);
    g = real((r' * s(1:n)) / (r' * r));
    score = abs(r' * s(1:n)) / (norm(r) * norm(s(1:n)) + eps);
end

function o = ternary(c, a, b), if c, o = a; else, o = b; end, end
