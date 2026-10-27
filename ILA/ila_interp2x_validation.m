function R = ila_interp2x_validation(mode)
%ILA_INTERP2X_VALIDATION  ILA captures of the build with the PL interpolation filter (Interp2x).
%   R = ila_interp2x_validation('qam4')      data/ila_v3c/iladata4qam_otfs.csv and iladata4qam_interp.csv
%   R = ila_interp2x_validation('qam4096')   data/ila_v3c/iladata4096qam_otfs.csv and iladata4096qam_interp.csv
%
%   The two System ILAs of the design run on the two clocks of the datapath:
%     *_otfs.csv   - 19.2 MHz: output of the modulator (otfs_m_tdata/tvalid), reset, s_tready, digital gain;
%                    triggered by the release of the reset;
%     *_interp.csv - 38.4 MHz: output of the interpolation filter (s00_axis_tdata/tvalid of the RFDC).
%   The 19.2 MHz capture is compared with the floating-point reference by ila_dac_validation. The 38.4 MHz capture
%   is compared with the same reference interpolated by 2 with the quantized coefficients of the filter
%   (DAC_Interp_Studies/pl_interp2x/pl_interp2x_251.coe). Two models of the expected output are tried: the
%   steady state (periodic reference, circular alignment) and the start-up (zeros, then the sequence from its first
%   sample), and the one that matches best is kept. Figures in figures/<mode>/ila.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); addpath(fullfile(otfs_here, 'ILA'));
if nargin < 1 || isempty(mode), mode = 'qam4'; end
setup_otfs(mode);
tag = strrep(mode, 'qam', ''); if strcmp(tag, '4'), tag = '4qam'; else, tag = '4096qam'; end
dataDir = fullfile(otfs_root(), 'data', 'ila_v3c');
fOtfs = fullfile(dataDir, ['iladata' tag '_otfs.csv']); fInterp = fullfile(dataDir, ['iladata' tag '_interp.csv']);

%% 19.2 MHz: output of the modulator against the floating-point reference
R.otfs = ila_dac_validation(mode, fOtfs);
close all force;
[hdrO, TO] = readIla(fOtfs);
col = @(p) find(contains(hdrO, ['/' p '[']), 1);
rst = strcmp(strtrim(TO{:, col('probe1')}), '1');
vld = strcmp(strtrim(TO{:, col('probe6')}), '1');
rdy = strcmp(strtrim(TO{:, col('probe7')}), '1');
re0 = double(typecast(uint16(hex2dec(char(TO{:, col('probe8')}))), 'int16')) / (2^15 - 1);
gainReg = hex2dec(char(TO{1, col('probe5')})) / 2^15;
t0 = find(~rst, 1); t1 = find(vld, 1);
fprintf('19.2 MHz: reset released at sample %d, m_tvalid rises %d cycles later (%.1f us); digital gain register %.5f\n', ...
    t0, t1 - t0, (t1 - t0) / 19.2, gainReg);
R.latencyCycles = t1 - t0; R.gainRegister = gainReg;

%% Reference at 153.6 MSps (one period of the transmitted sequence, as in ila_dac_validation)
M = 512; N = 32; padLen = 40;
if strcmp(mode, 'qam4'), [~, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
else, [~, ~, nb, ~, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen); end
L = numel(pil); ref = zeros(2*L*nb, 1);
for b = 1:nb, ref((2*b-2)*L + (1:L)) = pil; ref((2*b-1)*L + (1:L)) = tx(:, b); end
P = numel(ref);

%% Filter coefficients (18 bits, 16 fractional) and reference at 307.2 MSps
txt = fileread(fullfile(otfs_root(), 'DAC_Interp_Studies', 'pl_interp2x', 'pl_interp2x_251.coe'));
txt = regexprep(txt, ';[^\n]*\n', newline); txt = txt(strfind(txt, 'coefdata=') + 9:end);
h = sscanf(strrep(strrep(txt, ',', ' '), ';', ' '), '%f') / 2^16;
up = zeros(2*P, 1); up(1:2:end) = ref;
refPer = ifft(fft(up) .* fft([h; zeros(2*P - numel(h), 1)]));              % steady state, periodic

%% 38.4 MHz: output of the filter
[hdrI, TI] = readIla(fInterp);
busCol = find(contains(hdrI, '[255:0]'), 1); vCol = find(contains(hdrI, '[0:0]'), 1);
s = unpackBus(char(TI{:, busCol})); n = numel(s);
vI = strcmp(strtrim(TI{:, vCol}), '1');
fprintf('38.4 MHz: %d words, tvalid high in %d of them\n', numel(vI), nnz(vI));
% model 1: steady state
[off, g1, sc1] = alignToReference(s, refPer);
e1 = s - g1 * refPer(mod(off + (0:n-1).', 2*P) + 1);
% model 2: start-up, zeros and then the sequence from its first sample (linear filtering)
x0 = conv(up(1:2*n), h); x0 = x0(1:2*n);
ext = [zeros(n, 1); x0];
c = abs(ifft(fft(ext) .* conj(fft([s; zeros(numel(ext) - n, 1)]))));
[~, k] = max(c(1:n+1)); d = k - 1; r2 = ext(d + (1:n));
g2 = real((r2' * s) / (r2' * r2)); e2 = s - g2 * r2; sc2 = abs(r2' * s) / (norm(r2) * norm(s) + eps);
if sc2 > sc1, e = e2; g = g2; rr = r2; model = 'start-up'; else, e = e1; g = g1; rr = refPer(mod(off + (0:n-1).', 2*P) + 1); model = 'steady state'; end
fprintf('38.4 MHz: best model %s (match %.6f; steady state %.6f, start-up %.6f)\n', model, max(sc1, sc2), sc1, sc2);
nrm = sqrt(mean(abs(e).^2) / mean(abs(g*rr).^2));
fprintf('38.4 MHz: gain %.5f, normalized error against the reference filtered with the quantized coefficients %.4f %% (%.1f dB), max abs error %.2e (1 LSB = %.2e)\n', ...
    g, 100*nrm, 20*log10(nrm), max(abs(e)), 2^-15);
fprintf('38.4 MHz: peak |output| %.4f (full scale 1)\n', max(abs(s)));
R.interp = struct('model', model, 'gain', g, 'nrmse', nrm, 'maxErr', max(abs(e)), 'peak', max(abs(s)), 'nSamples', n, 'validAll', all(vI));

%% Figures
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
outDir = fullfile(otfs_root(), 'figures', mode, 'ila'); if ~isfolder(outDir), mkdir(outDir); end
% start-up at 19.2 MHz
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 12], 'Visible', 'off');
tus = ((1:numel(rst)) - t0) / 19.2;
ax(1) = subplot(4, 1, 1); stairs(tus, ~rst, 'LineWidth', 1.4, 'Color', [0 0.2 0.5]); ylim([-0.2 1.2]); ylabel({'Reset', 'released'}); yticks([0 1]);
ax(2) = subplot(4, 1, 2); stairs(tus, rdy, 'LineWidth', 1.4, 'Color', [0 0.2 0.5]); ylim([-0.2 1.2]); ylabel('s\_tready'); yticks([0 1]);
ax(3) = subplot(4, 1, 3); stairs(tus, vld, 'LineWidth', 1.4, 'Color', [0 0.2 0.5]); ylim([-0.2 1.2]); ylabel('m\_tvalid'); yticks([0 1]);
ax(4) = subplot(4, 1, 4); plot(tus, re0, 'LineWidth', 0.8, 'Color', [0.85 0.33 0.1]); ylabel('Lane 0, I'); xlabel('Time after the release of the reset [\mus]');
for a = ax, grid(a, 'on'); xlim(a, [tus(1) tus(end)]); end
linkaxes(ax, 'x');
exportgraphics(f, fullfile(outDir, ['ILA_startup_' tag '.pdf']), 'ContentType', 'vector'); close(f);
% window of the filter output at 38.4 MHz, captured and expected
[~, i0] = max(abs(s)); w = max(1, i0 - 120):min(n, i0 + 120);
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 11], 'Visible', 'off');
subplot(2, 1, 1);
tw = (w - w(1)) / 307.2;                                       % microseconds from the start of the window
plot(tw, real(s(w)), '-', 'LineWidth', 1.2, 'Color', [0 0.2 0.5]); hold on;
plot(tw, real(g*rr(w)), 'o', 'MarkerSize', 3, 'Color', [0.85 0.33 0.1]);
grid on; ylabel('I'); xlabel('Time [\mus]'); xlim([tw(1) tw(end)]);
legend('ILA capture', 'Reference', 'Location', 'northoutside', 'Orientation', 'horizontal');
subplot(2, 1, 2);
plot((0:n-1), abs(e) * 2^15, '.', 'MarkerSize', 3, 'Color', [0 0.2 0.5]); grid on; xlim([0 n-1]);
xlabel('Sample index at 307.2 MSps'); ylabel({'|Error|', '[LSB]'});
exportgraphics(f, fullfile(outDir, ['ILA_interp_' tag '.pdf']), 'ContentType', 'vector'); close(f);
fprintf('Figures in %s\n', outDir);
end

function [hdr, T] = readIla(file)
fid = fopen(file, 'r'); hdr = strsplit(fgetl(fid), ','); fclose(fid);
opts = detectImportOptions(file); opts.DataLines = [3 Inf]; opts.VariableTypes(:) = {'char'};
T = readtable(file, opts);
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
