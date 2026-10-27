function R = vivado_interp2x_validation(simDir)
%VIVADO_INTERP2X_VALIDATION Behavioral simulation of the complete datapath of the final build (LFSR, QAM mapper,
%   OTFS modulator at 19.2 MHz and PL interpolation filter at 38.4 MHz, Vivado project of the 4-QAM build).
%   The testbench writes two files to the simulation folder SIMDIR (default: Viv_Studies/final_build, the outputs of
%   a run of 650 us of the 4-QAM project with the testbench of the project):
%     data_otfs_simulation.csv   - output of the modulator, one 256-bit word per 19.2 MHz cycle (Time_ps,Valid,Data_Hex);
%     data_interp_simulation.csv - output of the filter (s00_axis_tdata of the RFDC), one word per 38.4 MHz cycle.
%   The modulator output is compared with the floating-point reference waveform (digital gain read from the data),
%   and the filter output with the same reference interpolated by 2 with the quantized coefficients of the filter
%   (DAC_Interp_Studies/pl_interp2x/pl_interp2x_251.coe), from the release of the reset (zeros, then the sequence
%   from its first sample). Also reports the latency of the filter and the first valid cycles.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4');
if nargin < 1 || isempty(simDir), simDir = fullfile(otfs_root(), 'Viv_Studies', 'final_build'); end
M = 512; N = 32; padLen = 40;
[~, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
L = numel(pil); ref = zeros(2*L*nb, 1);
for b = 1:nb, ref((2*b-2)*L + (1:L)) = pil; ref((2*b-1)*L + (1:L)) = tx(:, b); end

% modulator output
[tO, vO, sO] = readSim(fullfile(simDir, 'data_otfs_simulation.csv'));
first = find(vO, 1); w = sO(:, vO); s = w(:);
n = min(numel(s), numel(ref)); r = ref(1:n); s = s(1:n);
g = real((r' * s) / (r' * r)); e = abs(s - g*r);
fprintf('Modulator (19.2 MHz): %d words, m_tvalid rises at %.3f us; %d valid samples\n', numel(vO), tO(first)*1e-6, n);
fprintf('   gain %.5f, max error %.2e, normalized error %.4f %% against the floating-point reference\n', ...
    g, max(e), 100*sqrt(mean(e.^2) / mean(abs(g*r).^2)));
R.otfs = struct('gain', g, 'maxErr', max(e), 'nrmse', sqrt(mean(e.^2) / mean(abs(g*r).^2)), 'tValid', tO(first));

% filter output
[tI, vI, sI] = readSim(fullfile(simDir, 'data_interp_simulation.csv'));
y = sI(:);
txt = fileread(fullfile(otfs_root(), 'DAC_Interp_Studies', 'pl_interp2x', 'pl_interp2x_251.coe'));
h = sscanf(regexprep(txt(strfind(txt, 'coefdata=') + 9:end), '[,;]', ' '), '%f') / 2^16;
nI = numel(y); up = zeros(2*numel(ref), 1); up(1:2:end) = ref;
x0 = filter(h, 1, up(1:nI)); ext = [zeros(nI, 1); x0];
c = abs(ifft(fft(ext) .* conj(fft([y; zeros(numel(ext) - nI, 1)]))));
[~, k] = max(c(1:nI+1)); d = k - 1; rr = ext(d + (1:nI));
gI = real((rr' * y) / (rr' * rr)); eI = abs(y - gI*rr);
firstI = find(vI, 1); firstNZ = find(any(sI ~= 0, 1), 1);
fprintf('Filter (38.4 MHz): %d words, tvalid rises at %.3f us, first non-zero word at %.3f us (%d cycles of 38.4 MHz after m_tvalid)\n', ...
    numel(vI), tI(firstI)*1e-6, tI(firstNZ)*1e-6, round((tI(firstNZ) - tO(first)) * 38.4e6 * 1e-12));
fprintf('   gain %.5f, max error %.2e (%.1f LSB), normalized error %.4f %% against the reference filtered with the quantized coefficients\n', ...
    gI, max(eI), max(eI)*2^15, 100*sqrt(mean(eI.^2) / mean(abs(gI*rr).^2)));
R.interp = struct('gain', gI, 'maxErr', max(eI), 'nrmse', sqrt(mean(eI.^2) / mean(abs(gI*rr).^2)), 'tValid', tI(firstI));
end

function [t, v, s] = readSim(file)
% Time_ps,Valid,Data_Hex; 8 samples per word, lane 0 in the least significant bits, Q above I in each lane
fid = fopen(file, 'r'); fgetl(fid); C = textscan(fid, '%s %s %s', 'Delimiter', ','); fclose(fid);
t = cellfun(@simTime, C{1}); v = strcmp(C{2}, '1'); hx = char(pad(C{3}, 64, 'left', '0'));
hx(hx == 'x' | hx == 'X' | hx == 'z' | hx == 'Z') = '0';
n = size(hx, 1); s = zeros(8, n);
for k = 0:7
    c0 = 64 - k*8 - 7;
    q = double(typecast(uint16(hex2dec(hx(:, c0:c0+3))), 'int16'));
    i = double(typecast(uint16(hex2dec(hx(:, c0+4:c0+7))), 'int16'));
    s(k+1, :) = ((i + 1i*q) / 32767).';
end
end

function t = simTime(str)
% $time as written by xsim, with or without a unit (ps, ns, us); returns picoseconds
tok = regexp(strtrim(str), '^([\d.]+)\s*([a-z]*)$', 'tokens', 'once');
scale = struct('ps', 1, 'ns', 1e3, 'us', 1e6, 'fs', 1e-3);
t = str2double(tok{1});
if ~isempty(tok{2}), t = t * scale.(tok{2}); end
end
