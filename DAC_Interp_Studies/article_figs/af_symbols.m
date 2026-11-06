function af_symbols(which)
%AF_SYMBOLS Equalized symbols for the constellation figures of the article (copy of the receiver part of
%   thesis_figs/gen_thesis_figs_v3c.m, which is left unchanged).
%   WHICH = '4qam' or '4096'. The capture C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\<mod>\iq_192.mat is resampled
%   once at the symbol instants with the final timing of gen_thesis_figs_v3c_<which>.log and demodulated with the
%   4-tap receiver. For '4qam' the capture and the theoretical waveform are also passed through the static 4-path
%   LEO channel with a common Doppler shift at 18 dB (as thesis_figs/ntn_doppler_v3c.m), and their equalized
%   symbols are kept.
%   Output: af_symbols_<which>.mat and af_symbols_<which>.log in this folder.
here = fileparts(mfilename('fullpath')); di = fileparts(here); tp = fullfile(di, 'temporizacao');
addpath(di); addpath(tp); addpath('C:\OTFS_Repo');
diary(fullfile(here, ['af_symbols_' which '.log'])); diary on
tmp = make_receiver_copies(di);
d = 'C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\';
if strcmp(which, '4qam'), file = '4_QAM\iq_192.mat'; ppm = -0.9306; tau0 = -0.1834;
else, file = '4096_QAM\iq_192.mat'; ppm = -0.9305; tau0 = -0.4812; end
S = load([d file]); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
Yn = resample_at_symbols(Y, 192e6, ppm, tau0, 'method', 'fft', 'cut', true);
o = runscript(which, tmp, Yn, 4, []);
addpath(di); addpath(tp); addpath(tmp);
fprintf('RESULT %s loopback | 4 taps | EVM %.2f%% | BER %.2e (%d of %d bits) | %d blocks\n', ...
    which, mean(o.evm), o.err / o.bits, o.err, o.bits, numel(o.evm));
X = cat(1, o.allX{:}); X = X(:); evm = mean(o.evm); ber = o.err / o.bits;
out = fullfile(here, ['af_symbols_' which '.mat']);
save(out, 'X', 'evm', 'ber');
if strcmp(which, '4qam')
    M = 512; N = 32; padLen = 40; setup_otfs('qam4'); addpath(di); addpath(tp); addpath(tmp);
    [~, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
    fl = numel(pil); oi = o; oi.rx = zeros(2*fl*nb, 1);
    for b = 1:nb, oi.rx((2*b-2)*fl + (1:fl)) = pil; oi.rx((2*b-1)*fl + (1:fl)) = tx(:, b); end
    oi.atraso = ((1:nb).' * 2 - 1) * fl; oi.pico = ones(nb, 1); oi.lim = 0.5;
    oi.atraso = oi.atraso(:); o.atraso = o.atraso(:); o.pico = o.pico(:);
    [evmH, Xleo_hw] = inject(o, 18);
    [evmT, Xleo_th] = inject(oi, 18);
    fprintf('RESULT LEO common Doppler 18 dB | capture EVM %.2f%% | theory EVM %.2f%%\n', evmH, evmT);
    save(out, 'Xleo_hw', 'Xleo_th', 'evmH', 'evmT', '-append');
end
diary off
close all force
end

% =====================================================================================================================
function [evm, Xall] = inject(o, SNRdB)
% Static 4-path LEO channel, common Doppler of the 700 km orbit rounded to a bin, same noise level in the pilot and
% data frames, taps detected from the pilot (as thesis_figs/ntn_doppler_v3c.m, case 'common').
M = 512; N = 32; padLen = 40; padType = 'ZP'; Meff = M + padLen; B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3; c_light = physconst('LightSpeed');
v_ms = sqrt((G_grav*M_e)/(RE+H_sat)); T_orbit = (2*pi*(RE+H_sat)) / v_ms;
theta_max = acos(RE*cos(deg2rad(5)) / (RE+H_sat)) - deg2rad(5);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
fd = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max * fc / c_light;
T_sym = (M+padLen)/(M*df); kd = round(fd*N*T_sym); dbin = 1/(N*T_sym);
ch.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B); ch.pathGains = [1, 0.264, 0.16, 0.097];
ch.pathDopplers = kd*[1 1 1 1]; ch.pathDopplerFreqs = ch.pathDopplers * dbin; fsamp = M*df;
evmMeas = comm.EVM('Normalization', 'Average constellation power');
valid = find(o.pico > o.lim); fl = o.frame_len;
valid = valid(o.atraso(valid) + 1 - fl >= 1 & o.atraso(valid) + fl <= numel(o.rx));
nT = 31; rng(1); n0 = 1/(10^(SNRdB/10)); tv = 0; Xall = zeros(M*N, nT);
for t = 1:nT
    k = valid(mod(t-1, numel(valid)) + 1); s0 = o.atraso(k) + 1;
    hw_p = o.rx(s0 - fl : s0 - 1); hw_d = o.rx(s0 : s0 + fl - 1);
    cleanD = dopplerChannel(hw_d, fsamp, ch);
    chP = otfs_add_noise(dopplerChannel(hw_p, fsamp, ch), SNRdB, cleanD);
    Hdd = helperOTFSdemod(chP(1:Meff*N), M, padLen, 0, padType) * conj(o.Pdd(1, o.pilotBin)) / (abs(o.Pdd(1, o.pilotBin))^2 + n0);
    [lp, vp] = otfs_detect_taps(Hdd);
    ce.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); ce.pathDelays = lp - 1; ce.pathDopplers = vp - o.pilotBin;
    chD = otfs_add_noise(cleanD, SNRdB, cleanD);
    G = sparse(getG(M, N, ce, padLen));
    [y, ~] = pcg((G'*G) + n0*sum(abs(ce.pathGains).^2)*speye(Meff*N), G'*chD(1:Meff*N), 1e-3, 100);
    X = helperOTFSdemod(y, M, padLen, 0, padType);
    tv = tv + evmMeas(reshape(o.blocks_3d(:, :, k), [], 1), X(:));
    Xall(:, t) = X(:);
end
evm = tv/nT;
end

function y = dopplerChannel(x, fs, ch)
maxD = max(ch.pathDelays); n = length(x); y = zeros(n + maxD, 1);
for k = 1:numel(ch.pathDelays)
    po = zeros(n + maxD, 1); ps = frequencyOffset(x, fs, ch.pathDopplerFreqs(k));
    po(1 + ch.pathDelays(k) : ch.pathDelays(k) + n) = ps * ch.pathGains(k); y = y + po;
end
end

function G = getG(M, N, ch, padLen)
Meff = M + padLen; lmax = max(padLen, max(ch.pathDelays)); MN = Meff*N; g = zeros(lmax+1, MN);
for p = 1:numel(ch.pathDelays)
    lp = round(ch.pathDelays(p)); g(lp+1, :) = g(lp+1, :) + ch.pathGains(p)*exp(1i*2*pi/MN * ch.pathDopplers(p)*((0:MN-1) - lp));
end
G = sparse(MN, MN); for l = unique(ch.pathDelays(:)).', G = G + spdiags(g(l+1, :).', -l, MN, MN); end
end

function tmp = make_receiver_copies(di)
% Copies of pd_copy / pd4096_copy that keep the equalized symbols of every block (allX)
tmp = fullfile(tempdir, 'article_figs_rx'); if ~isfolder(tmp), mkdir(tmp); end
for f = {'pd_copy', 'pd4096_copy'}
    t = fileread(fullfile(di, [f{1} '.m']));
    t = strrep(t, 'hist_evm     = zeros(num_blocks, 1);', 'hist_evm     = zeros(num_blocks, 1); allX = cell(num_blocks, 1);');
    t = strrep(t, 'Xhat_b = Xhat_b / residualGain_b;', 'Xhat_b = Xhat_b / residualGain_b; allX{b} = Xhat_b;');
    assert(contains(t, 'allX{b} = Xhat_b;') && contains(t, 'allX = cell('), 'receiver copy: injection point not found');
    fid = fopen(fullfile(tmp, [f{1} '_f.m']), 'w'); fwrite(fid, t); fclose(fid);
end
addpath(tmp); rehash;
end

function out = runscript(md, tmp, Y, K_taps, two_sided_taps) %#ok<INUSL,INUSD>
pilot_gain = 16; apply_frac_delay_correction = false; drift_prior_zero = false; %#ok<NASGU>
if strcmp(md, '4096'), scr = 'pd4096_copy_f'; else, scr = 'pd_copy_f'; end
setappdata(0, 'thesis_v3c_md', md);
set(0, 'DefaultFigureVisible', 'off');
evalc(scr);
nb = blocos_processados;
out.evm = hist_evm(1:nb); out.err = total_erros; out.bits = total_bits;
out.allX = allX(~cellfun(@isempty, allX));
out.pico = hist_pico; out.atraso = hist_atraso; out.lim = limiar_pico; out.frame_len = frame_len;
if strcmp(getappdata(0, 'thesis_v3c_md'), '4qam')
    out.rx = rxRaw_cfo; out.blocks_3d = blocks_3d; out.bits_ref = output_matrix_16bit; out.Pdd = Pdd; out.pilotBin = pilotBin;
end
close all force; drawnow;
end
