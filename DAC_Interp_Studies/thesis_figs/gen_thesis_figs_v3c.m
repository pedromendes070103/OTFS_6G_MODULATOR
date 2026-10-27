function gen_thesis_figs_v3c(which)
%GEN_THESIS_FIGS_V3C Demodulation figures and numbers of the thesis, from the final captures with the interpolation
%   filter (C:\OTFS_Repo\captures_interp\V3C\ATEN0DB: Interp2x v3c, UXA input attenuation 0 dB, 192 MS/s with an IF
%   digital bandwidth of 153.6 MHz on the analyzer).
%   WHICH = '4qam' or '4096' (one modulation per MATLAB session, so that both can run in parallel).
%   Receiver (as temporizacao/recetor_temporizacao.m with 'refine' true):
%     pass 1 - the capture, resampled to 153.6 MS/s, goes through the receiver with the per-block delay correction,
%              which estimates the clock drift (ppm) and the initial delay (tau0) from the pilot frames only;
%     refinement - the capture resampled with that model goes through the same estimate again (drift fit started
%              from 0), and the residual drift and offset are added to the first ones;
%     pass 2 - the whole capture is resampled once at the symbol instants (resample_at_symbols.m, band-limited
%              interpolation, cut at +-76.8 MHz) and demodulated with no further timing correction, with a channel
%              model of 1 tap, 4 taps (the receiver adopted in the thesis) and the two-sided model (-20..39).
%   Then the 4-QAM capture of pass 2 is pushed through the static 4-path LEO channel of the reference model (as
%   UXA/Auxiliar_functions/channel_leo_static_fast.m), with the taps detected from the pilot above the noise.
%   Output: figures in <repo>/figures/qam4/uxa_v3c and <repo>/figures/qam4096/uxa_v3c (PDF), numbers in
%   gen_thesis_figs_v3c_<which>.log (lines starting with RESULT). The same receiver is also run on the 200 MS/s
%   (band cut in software) and 153.6 MS/s captures and on the 200 MS/s capture with an attenuation of 6 dB
%   (C:\OTFS_Repo\captures_interp\V3C), for the summary table of the thesis.
here = fileparts(mfilename('fullpath')); di = fileparts(here); tp = fullfile(di, 'temporizacao');
addpath(di); addpath(tp); addpath('C:\OTFS_Repo');
diary(fullfile(here, ['gen_thesis_figs_v3c_' which '.log'])); diary on
d = 'C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\';
tmp = make_receiver_copies(di);
FS = 14;
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
cols = lines(3);
mods = {'4qam', '4_QAM\iq_192.mat', 'qam4'; '4096', '4096_QAM\iq_192.mat', 'qam4096'};
for m = find(strcmp(mods(:, 1), which)).'
    md = mods{m, 1}; fs = 192e6;
    outDir = fullfile('C:\OTFS_Repo', 'figures', mods{m, 3}, 'uxa_v3c'); if ~isfolder(outDir), mkdir(outDir); end
    S = load([d mods{m, 2}]); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
    % ---------- pass 1: timing estimate ----------
    [ppm, tau0, r1, rr] = estimate_timing(md, tmp, Y, fs, true, di, tp);
    fprintf('RESULT %s pass 1 | CFO %.1f Hz | drift %+.3f ppm (CFO/fc prior %+.3f) | tau0 %+.3f | fit residual %.4f samples rms | %d of %d blocks in the fit\n', ...
        md, r1.cfo, r1.ppm, r1.fd.ppm_prior, r1.tau0, r1.fd.rmsRes, nnz(r1.fd.keep), numel(r1.fd.keep));
    fprintf('RESULT %s pass 1 | per-block delay correction, two-sided model: EVM %.2f%% (BER %.2e)\n', md, mean(r1.evm), r1.err / r1.bits);
    fprintf('RESULT %s refinement | residual drift %+.4f ppm, residual offset %+.4f samples (rms %.4f) | final drift %+.4f ppm, tau0 %+.4f\n', ...
        md, rr.ppm, rr.tau0, rr.fd.rmsRes, ppm, tau0);
    % ---------- pass 2: one resampling at the symbol instants, then 1 / 4 taps / two-sided ----------
    addpath(di); addpath(tp); addpath(tmp);                       % the receiver (setup_otfs) resets the path
    Yn = resample_at_symbols(Y, fs, ppm, tau0, 'method', 'fft', 'cut', true);
    R = struct('name', {'1 tap', '4 taps', 'two-sided'}, 'K', {1, 4, 7}, 'ts', {[], [], [20 39]});
    for k = 1:3
        R(k).o = runscript(md, tmp, Yn, R(k).K, R(k).ts, false);
        addpath(di); addpath(tp); addpath(tmp);
        o = R(k).o;
        fprintf('RESULT %s pass 2 | %-9s | EVM mean %.2f%% (min %.2f, max %.2f) | BER %.2e (%d of %d bits) | %d blocks | in-situ SNR %.1f dB\n', ...
            md, R(k).name, mean(o.evm), min(o.evm), max(o.evm), o.err / o.bits, o.err, o.bits, numel(o.evm), o.snr);
    end
    o4 = R(2).o;
    fprintf('RESULT %s pass 2 | CFO %.1f Hz | correlation peaks %.2f to %.2f (threshold %.2f)\n', md, o4.cfo, ...
        min(o4.pico(o4.pico > o4.lim)), max(o4.pico(o4.pico > o4.lim)), o4.lim);

    % ---------- figure: fractional delay per block (pass 1) and fitted model ----------
    f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 9]);
    Fs = 153.6e6; tms = @(p) p / Fs * 1e3; posB = r1.fd.pos;
    plot(tms(posB), r1.fd.tauB, 'o', 'MarkerSize', 6, 'Color', [0.75 0.2 0.1], 'LineWidth', 1.2); hold on;
    pg = linspace(min(posB), max(posB), 4000).'; tm = ppm*1e-6*pg + tau0; tauW = tm - round(tm);
    tauW([false; abs(diff(tauW)) > 0.5]) = NaN;
    plot(tms(pg), tauW, '-', 'LineWidth', 1.8, 'Color', [0 0.2 0.5]);
    yline(0.5, ':', 'Color', [0.5 0.5 0.5]); yline(-0.5, ':', 'Color', [0.5 0.5 0.5]);
    xlabel('Capture time [ms]'); ylabel('Fractional delay [samples]'); grid on;
    ylim([-0.6 0.6]); xlim([tms(min(posB)) tms(max(posB))]);
    legend('Estimated per block (pilot only)', 'Fitted model', 'Location', 'northoutside', 'Orientation', 'horizontal');
    exportgraphics(f, fullfile(outDir, 'fig_frac_delay_tau_v3c.pdf'), 'ContentType', 'vector'); close(f);

    % ---------- figure: EVM (and BER for 4096-QAM) per block, three channel models ----------
    if strcmp(md, '4096'), f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 13]); subplot(2, 1, 1);
    else, f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 8]); end
    mk = {'s-', 'o-', 'd-'};
    for k = 1:3
        plot(R(k).o.blk, R(k).o.evm, mk{k}, 'Color', cols(k, :), 'LineWidth', 1.2, 'MarkerSize', 4); hold on;
    end
    grid on; xlabel('Block index'); ylabel('EVM [%]'); xlim([0 32]);
    legend('1 tap', '4 taps', 'Two-sided (-20 to 39)', 'Location', 'northoutside', 'Orientation', 'horizontal');
    if strcmp(md, '4096')
        subplot(2, 1, 2);
        for k = 1:3
            semilogy(R(k).o.blk, max(R(k).o.ber, 1e-6), mk{k}, 'Color', cols(k, :), 'LineWidth', 1.2, 'MarkerSize', 4); hold on;
        end
        grid on; xlabel('Block index'); ylabel('BER'); xlim([0 32]);
    end
    exportgraphics(f, fullfile(outDir, 'fig_evm_ber_per_block_v3c.pdf'), 'ContentType', 'vector'); close(f);

    % ---------- figure: constellation with the 4-tap receiver ----------
    X = cat(1, o4.allX{:}); X = X(:);
    if strcmp(md, '4qam')
        f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 13 13]);
        plot(real(X), imag(X), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 2); hold on;
        ip = exp(1i*(pi/4 + (0:3)*pi/2)); plot(real(ip), imag(ip), 'x', 'Color', [0.85 0 0], 'MarkerSize', 9, 'LineWidth', 1.5);
        axis([-1.2 1.2 -1.2 1.2]); axis square; grid on; xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
        save_image(f, fullfile(outDir, 'fig_constellation_v3c.pdf')); close(f);
    else
        s = 1 / qam4096_scale('modulus'); st = 2 / s;                 % spacing of the grid
        f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 13 13]);
        plot(real(X), imag(X), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 1); hold on;
        axis([-0.8 0.8 -0.8 0.8]); axis square; grid on; xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
        save_image(f, fullfile(outDir, 'fig_constellation_v3c.pdf')); close(f);
        f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 13 13]);
        z = abs(real(X)) < 2.2*st & abs(imag(X)) < 2.2*st;
        plot(real(X(z)), imag(X(z)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
        g = (-3:2:3) * st / 2; [gi, gq] = meshgrid(g, g);
        plot(gi(:), gq(:), 'x', 'Color', [0.85 0 0], 'MarkerSize', 10, 'LineWidth', 1.5);
        for b = [-1 0 1] * st                                     % decision boundaries, halfway between the points
            xline(b, '--', 'Color', [0.5 0.5 0.5]); yline(b, '--', 'Color', [0.5 0.5 0.5]);
        end
        axis([-2*st 2*st -2*st 2*st]); axis square; grid off; xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
        save_image(f, fullfile(outDir, 'fig_constellation_zoom_v3c.pdf')); close(f);
    end

    % ---------- figure: block detection (4-QAM) ----------
    if strcmp(md, '4qam')
        f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 16 10]);
        v = find(o4.pico > o4.lim, 1); init_data = o4.atraso(v) + 1; fl = o4.frame_len;
        plot(abs(Yn), 'Color', [0 0.2 0.5]); hold on;
        xline(init_data, 'r', 'LineWidth', 1.5, 'Label', 'Data Start');
        xline(init_data - fl, '--', 'Color', [0.1 0.6 0.1], 'LineWidth', 1.5, 'Label', 'Pilot Start');
        xlim([init_data - fl - 3000, init_data + fl + 3000]); xlabel('Sample Index'); ylabel('|Y|'); grid on;
        exportgraphics(f, fullfile(outDir, 'fig_pilot_data_detection_v3c.pdf'), 'ContentType', 'vector'); close(f);
        ntn_injection(o4, outDir);
    end
    % ---------- summary table: the same receiver on the other captures ----------
    sub = mods{m, 2}(1:strfind(mods{m, 2}, '\') - 1);
    caps = {'200 MS/s, cut in software, 0 dB', [d sub '\iq_200.mat'], 200e6, true; ...
            '153.6 MS/s, 0 dB', [d sub '\iq_153.mat'], 153.6e6, false; ...
            '200 MS/s, cut in software, 6 dB', ['C:\OTFS_Repo\captures_interp\V3C\' sub '\iq_200.mat'], 200e6, true};
    for c = 1:size(caps, 1)
        S = load(caps{c, 2}); fn = fieldnames(S); Yc = double(S.(fn{1})); Yc = Yc(:);
        [pc, tc] = estimate_timing(md, tmp, Yc, caps{c, 3}, caps{c, 4}, di, tp);
        Ync = resample_at_symbols(Yc, caps{c, 3}, pc, tc, 'method', 'fft', 'cut', caps{c, 4});
        for k = 1:3
            o = runscript(md, tmp, Ync, R(k).K, R(k).ts, false);
            addpath(di); addpath(tp); addpath(tmp);
            fprintf('RESULT %s table | %-32s | %-9s | EVM mean %.2f%% | BER %.2e (%d of %d bits)\n', md, caps{c, 1}, R(k).name, mean(o.evm), o.err / o.bits, o.err, o.bits);
        end
    end
end
diary off
close all force
end

% =====================================================================================================================
function save_image(f, file)
% Raster PDF at 400 dpi. In matlab -batch, exportgraphics with 'ContentType' 'image' clips the bottom and the right of
% the figure at this resolution, print does not.
u = f.Units; f.Units = 'centimeters'; p = f.Position; f.Units = u;
set(f, 'PaperUnits', 'centimeters', 'PaperPosition', [0 0 p(3) p(4)], 'PaperSize', [p(3) p(4)]);
print(f, file, '-dpdf', '-image', '-r400');
end

function tmp = make_receiver_copies(di)
% Copies of pd_copy / pd4096_copy that keep the equalized symbols of every block (allX) for the figures.
tmp = fullfile(tempdir, 'thesis_figs_v3c_rx'); if ~isfolder(tmp), mkdir(tmp); end
for f = {'pd_copy', 'pd4096_copy'}
    t = fileread(fullfile(di, [f{1} '.m']));
    t = strrep(t, 'hist_evm     = zeros(num_blocks, 1);', 'hist_evm     = zeros(num_blocks, 1); allX = cell(num_blocks, 1);');
    t = strrep(t, 'Xhat_b = Xhat_b / residualGain_b;', 'Xhat_b = Xhat_b / residualGain_b; allX{b} = Xhat_b;');
    assert(contains(t, 'allX{b} = Xhat_b;') && contains(t, 'allX = cell('), 'receiver copy: injection point not found');
    fid = fopen(fullfile(tmp, [f{1} '_f.m']), 'w'); fwrite(fid, t); fclose(fid);
end
addpath(tmp); rehash;
end

function [ppm, tau0, r1, rr] = estimate_timing(md, tmp, Y, fs, cut, di, tp)
% First timing estimate on the capture resampled to 153.6 MS/s, then the residual on the capture resampled with it
if abs(fs - 153.6e6) > 1, [a, b] = rat(153.6e6 / fs); Ya = resample(Y, a, b); else, Ya = Y; end
r1 = runscript(md, tmp, Ya, 7, [20 39], true);
addpath(di); addpath(tp); addpath(tmp);
Y1 = resample_at_symbols(Y, fs, r1.ppm, r1.tau0, 'method', 'fft', 'cut', cut);
rr = runscript(md, tmp, Y1, 7, [20 39], true, true);
addpath(di); addpath(tp); addpath(tmp);
ppm = r1.ppm + rr.ppm; tau0 = r1.tau0 + rr.tau0;
end

function out = runscript(md, tmp, Y, K_taps, two_sided_taps, apply_frac_delay_correction, drift_prior_zero) %#ok<INUSL,INUSD>
if nargin < 7, drift_prior_zero = false; end %#ok<NASGU>
pilot_gain = 16; %#ok<NASGU>
if strcmp(md, '4096'), scr = 'pd4096_copy_f'; else, scr = 'pd_copy_f'; end
setappdata(0, 'thesis_v3c_md', md);
set(0, 'DefaultFigureVisible', 'off');
evalc(scr);
nb = blocos_processados;
out.evm = hist_evm(1:nb); out.ber = hist_ber(1:nb); out.blk = hist_bloco(1:nb);
out.err = total_erros; out.bits = total_bits; out.ppm = frac_ppm; out.tau0 = frac_tau0;
out.cfo = true_cfo; out.pico = hist_pico; out.atraso = hist_atraso; out.lim = limiar_pico; out.frame_len = frame_len;
out.allX = allX(~cellfun(@isempty, allX));
out.snr = -10*log10(n0_real);
if exist('fd_info', 'var'), out.fd = fd_info; end
if strcmp(getappdata(0, 'thesis_v3c_md'), '4qam')
    out.rx = rxRaw_cfo; out.blocks_3d = blocks_3d; out.bits_ref = output_matrix_16bit; out.Pdd = Pdd; out.pilotBin = pilotBin;
end
close all force; drawnow;
end

% =====================================================================================================================
function ntn_injection(o, outDir)
% The 4-QAM capture (pass 2, already at the symbol instants and CFO-corrected) through the static 4-path LEO channel
% of the reference model, same noise level in the pilot and data frames, taps detected from the pilot above the noise.
M = 512; N = 32; padLen = 40; padType = 'ZP'; Meff = M + padLen; B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3; c_light = physconst('LightSpeed');
v_ms = sqrt((G_grav*M_e)/(RE+H_sat)); T_orbit = (2*pi*(RE+H_sat)) / v_ms;
theta_max = acos(RE*cos(deg2rad(5)) / (RE+H_sat)) - deg2rad(5);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
fd = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max * fc / c_light;
T_sym = (M+padLen)/(M*df); kd = round(fd*N*T_sym);
ch.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B); ch.pathGains = [1, 0.264, 0.16, 0.097];
ch.pathDopplers = kd*[1 1 1 1]; ch.pathDopplerFreqs = ch.pathDopplers/(N*T_sym); fsamp = M*df;
Es = 1; evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
valid = find(o.pico > o.lim); fl = o.frame_len;
valid = valid(o.atraso(valid) + 1 - fl >= 1 & o.atraso(valid) + fl <= numel(o.rx));
SNR_vec = [0 5 10 13 15 18 20 25 30 35 40]; nT = 31; ber = zeros(size(SNR_vec)); evm = ber; rng(1);
for i = 1:numel(SNR_vec)
    SNRdB = SNR_vec(i); n0 = Es/(10^(SNRdB/10)); te = 0; tb = 0; tv = 0;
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
        ri = custom_demapper(X); rb = zeros(M*N/8, 16);
        for c = 1:8, rb(:, 2*c-1) = floor(ri(:, c)/2); rb(:, 2*c) = mod(ri(:, c), 2); end
        r0 = (k-1)*(M*N/8) + 1; tx = o.bits_ref(r0 : r0 + M*N/8 - 1, :);
        te = te + biterr(tx, rb); tb = tb + numel(tx);
        if SNRdB == 18 && t == nT, X18 = X; end
    end
    ber(i) = te/tb; evm(i) = tv/nT;
    fprintf('RESULT NTN 4qam | SNR %2d dB | EVM %.2f%% | BER %.2e (%d errors in %d bits)\n', SNRdB, evm(i), ber(i), te, tb);
end
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 10]);
yyaxis left; bp = ber; bp(bp == 0) = NaN; semilogy(SNR_vec, bp, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)'); set(gca, 'YColor', [0 0.4470 0.7410]); grid on;
yyaxis right; plot(SNR_vec, evm, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'Color', [0.85 0.325 0.098]);
ylabel('EVM [%]'); set(gca, 'YColor', [0.85 0.325 0.098]); xlabel('SNR [dB]');
exportgraphics(f, fullfile(outDir, 'UXA_static_LEO_BER_EVM_v3c.pdf'), 'ContentType', 'vector'); close(f);
f = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 12 12]);
plot(real(X18(:)), imag(X18(:)), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
ip = exp(1i*(pi/4 + (0:3)*pi/2)); plot(real(ip), imag(ip), 'x', 'Color', [0.85 0 0], 'MarkerSize', 8, 'LineWidth', 1.5);
axis([-1.5 1.5 -1.5 1.5]); axis square; grid on; xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
save_image(f, fullfile(outDir, 'UXA_static_LEO_constellation_18dB_v3c.pdf')); close(f);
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
