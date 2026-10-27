function ntn_doppler_v3c()
%NTN_DOPPLER_V3C Injection of the static 4-path LEO channel with a different Doppler shift on each path, on the final
%   4-QAM capture (C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\4_QAM\iq_192.mat, receiver of gen_thesis_figs_v3c.m with
%   the refined timing) and, with the same channel, noise and receiver, on the theoretical waveform. Cases:
%     common     - common Doppler only, aligned with a bin (9 bins), as in the thesis (control);
%     terminal   - common + terminal at 500 km/h, paths at 60, 0, 90 and 180 degrees from its velocity
%                  (+0.81, +1.62, 0, -1.62 kHz, below one bin: fractional on each path; case B of
%                  Teo_Studies/differential_doppler_study.m, here with an integer common shift);
%     integer    - common + 0, +1, -2 and +3 bins on the four paths (whole bins, a stress case that a single
%                  frequency correction cannot compensate).
%   The channel taps are detected from the pilot above the threshold of the reference receiver (otfs_detect_taps),
%   each at its own delay and Doppler bin. Output: ntn_doppler_v3c.log (lines RESULT) and figure
%   <repo>/figures/qam4/uxa_v3c/UXA_LEO_doppler_v3c.pdf.
here = fileparts(mfilename('fullpath')); di = fileparts(here); tp = fullfile(di, 'temporizacao');
addpath(di); addpath(tp); addpath('C:\OTFS_Repo');
diary(fullfile(here, 'ntn_doppler_v3c.log')); diary on
tmp = make_receiver_copies(di);
S = load('C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\4_QAM\iq_192.mat'); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
ppm = -0.9306; tau0 = -0.1834;                                  % final timing of gen_thesis_figs_v3c_4qam.log
Yn = resample_at_symbols(Y, 192e6, ppm, tau0, 'method', 'fft', 'cut', true);
o = runscript(tmp, Yn, 4, []);
addpath(di); addpath(tp); addpath(tmp);
fprintf('RESULT receiver check | 4 taps | EVM %.2f%% | BER %.2e | %d blocks\n', mean(o.evm), o.err / o.bits, numel(o.evm));
% theoretical waveform with the same frame positions
M = 512; N = 32; padLen = 40; setup_otfs('qam4'); addpath(di); addpath(tp); addpath(tmp);
[~, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
fl = numel(pil); oi = o; oi.rx = zeros(2*fl*nb, 1);
for b = 1:nb, oi.rx((2*b-2)*fl + (1:fl)) = pil; oi.rx((2*b-1)*fl + (1:fl)) = tx(:, b); end
oi.atraso = ((1:nb).' * 2 - 1) * fl; oi.pico = ones(nb, 1); oi.lim = 0.5;
oi.atraso = oi.atraso(:); o.atraso = o.atraso(:); o.pico = o.pico(:);
cases = {'common', [0 0 0 0]; 'terminal', [0.81 1.62 0 -1.62] * 1e3; 'integer', [0 1 -2 3]};
SNR = [10 13 15 18 20 25 30 40];
R = struct();
for c = 1:size(cases, 1)
    for w = {'hardware', 'theory'}
        if strcmp(w{1}, 'hardware'), src = o; else, src = oi; end
        [R.(cases{c, 1}).(w{1}).evm, R.(cases{c, 1}).(w{1}).ber] = inject(src, cases{c, 1}, cases{c, 2}, SNR, w{1});
    end
end
% figure: EVM versus SNR, hardware (solid) and theory (dashed)
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', 11);
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 17 10], 'Visible', 'off');
cl = lines(3); lab = {'Common Doppler', 'Terminal at 500 km/h', 'Different bins per path'};
for c = 1:size(cases, 1)
    plot(SNR, R.(cases{c, 1}).hardware.evm, '-o', 'Color', cl(c, :), 'LineWidth', 1.6, 'DisplayName', [lab{c} ', capture']); hold on;
    plot(SNR, R.(cases{c, 1}).theory.evm, '--', 'Color', cl(c, :), 'LineWidth', 1.3, 'DisplayName', [lab{c} ', theory']);
end
grid on; xlabel('SNR [dB]'); ylabel('EVM [%]'); legend('Location', 'northeast');
exportgraphics(f, fullfile('C:\OTFS_Repo\figures\qam4\uxa_v3c', 'UXA_LEO_doppler_v3c.pdf'), 'ContentType', 'vector'); close(f);
diary off
close all force
end

% =====================================================================================================================
function [evm, ber] = inject(o, name, dop, SNR_vec, src)
% Static 4-path LEO channel of the reference model, common Doppler of the 700 km orbit rounded to a bin, plus the
% differential shifts dop (Hz, or bins when all are integers below 10), same noise level in the pilot and data frames.
M = 512; N = 32; padLen = 40; padType = 'ZP'; Meff = M + padLen; B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3; c_light = physconst('LightSpeed');
v_ms = sqrt((G_grav*M_e)/(RE+H_sat)); T_orbit = (2*pi*(RE+H_sat)) / v_ms;
theta_max = acos(RE*cos(deg2rad(5)) / (RE+H_sat)) - deg2rad(5);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
fd = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max * fc / c_light;
T_sym = (M+padLen)/(M*df); kd = round(fd*N*T_sym); dbin = 1/(N*T_sym);
if all(abs(dop) < 10 & dop == round(dop)), extra = dop; else, extra = dop / dbin; end   % in bins
ch.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B); ch.pathGains = [1, 0.264, 0.16, 0.097];
ch.pathDopplers = kd + extra; ch.pathDopplerFreqs = ch.pathDopplers * dbin; fsamp = M*df;
fprintf('RESULT %s | %-8s | path Dopplers (bins): %s | (kHz): %s\n', src, name, mat2str(ch.pathDopplers, 4), mat2str(ch.pathDopplerFreqs/1e3, 4));
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
valid = find(o.pico > o.lim); fl = o.frame_len;
valid = valid(o.atraso(valid) + 1 - fl >= 1 & o.atraso(valid) + fl <= numel(o.rx));
nT = 31; ber = zeros(size(SNR_vec)); evm = ber; rng(1);
for i = 1:numel(SNR_vec)
    SNRdB = SNR_vec(i); n0 = 1/(10^(SNRdB/10)); te = 0; tb = 0; tv = 0; ntap = 0;
    for t = 1:nT
        k = valid(mod(t-1, numel(valid)) + 1); s0 = o.atraso(k) + 1;
        hw_p = o.rx(s0 - fl : s0 - 1); hw_d = o.rx(s0 : s0 + fl - 1);
        cleanD = dopplerChannel(hw_d, fsamp, ch);
        chP = otfs_add_noise(dopplerChannel(hw_p, fsamp, ch), SNRdB, cleanD);
        Hdd = helperOTFSdemod(chP(1:Meff*N), M, padLen, 0, padType) * conj(o.Pdd(1, o.pilotBin)) / (abs(o.Pdd(1, o.pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd); ntap = ntap + numel(lp);
        ce.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); ce.pathDelays = lp - 1; ce.pathDopplers = vp - o.pilotBin;
        chD = otfs_add_noise(cleanD, SNRdB, cleanD);
        G = sparse(getG(M, N, ce, padLen));
        [y, ~] = pcg((G'*G) + n0*sum(abs(ce.pathGains).^2)*speye(Meff*N), G'*chD(1:Meff*N), 1e-3, 100);
        X = helperOTFSdemod(y, M, padLen, 0, padType);
        tv = tv + evmMeas(reshape(o.blocks_3d(:, :, k), [], 1), X(:));
        ri = custom_demapper(X); rb = zeros(M*N/8, 16);
        for cc = 1:8, rb(:, 2*cc-1) = floor(ri(:, cc)/2); rb(:, 2*cc) = mod(ri(:, cc), 2); end
        r0 = (k-1)*(M*N/8) + 1; txb = o.bits_ref(r0 : r0 + M*N/8 - 1, :);
        te = te + biterr(txb, rb); tb = tb + numel(txb);
    end
    ber(i) = te/tb; evm(i) = tv/nT;
    fprintf('RESULT %s | %-8s | SNR %2d dB | EVM %6.2f%% | BER %.2e (%d errors in %d bits) | taps %.1f\n', src, name, SNRdB, evm(i), ber(i), te, tb, ntap/nT);
end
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
tmp = fullfile(tempdir, 'thesis_figs_v3c_rx'); if ~isfolder(tmp), mkdir(tmp); end
t = fileread(fullfile(di, 'pd_copy.m'));
t = strrep(t, 'hist_evm     = zeros(num_blocks, 1);', 'hist_evm     = zeros(num_blocks, 1); allX = cell(num_blocks, 1);');
t = strrep(t, 'Xhat_b = Xhat_b / residualGain_b;', 'Xhat_b = Xhat_b / residualGain_b; allX{b} = Xhat_b;');
assert(contains(t, 'allX{b} = Xhat_b;'), 'receiver copy: injection point not found');
fid = fopen(fullfile(tmp, 'pd_copy_f.m'), 'w'); fwrite(fid, t); fclose(fid);
addpath(tmp); rehash;
end

function out = runscript(tmp, Y, K_taps, two_sided_taps) %#ok<INUSD>
pilot_gain = 16; apply_frac_delay_correction = false; %#ok<NASGU>
set(0, 'DefaultFigureVisible', 'off');
evalc('pd_copy_f');
nb = blocos_processados;
out.evm = hist_evm(1:nb); out.err = total_erros; out.bits = total_bits;
out.pico = hist_pico; out.atraso = hist_atraso; out.lim = limiar_pico; out.frame_len = frame_len;
out.rx = rxRaw_cfo; out.blocks_3d = blocks_3d; out.bits_ref = output_matrix_16bit; out.Pdd = Pdd; out.pilotBin = pilotBin;
close all force; drawnow;
end
