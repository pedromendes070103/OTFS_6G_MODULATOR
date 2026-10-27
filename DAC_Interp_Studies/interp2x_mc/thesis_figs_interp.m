% Figures of the 2x interpolator from Model Composer data (4-QAM):
%   1. Model Composer simulation of a full pilot + data frame pair: real OTFS_Tx output (otfs_output_ctrl.mat, from
%      run_ctrl_check.m) -> interp2x_tb.slx (cached in mc_long_out.mat).
%   2. The figures of .\figs, now from the Model Composer output (suffix _mc).
%   3. Figures in the style of the thesis (Sim_Studies/main_OTFS_pipeline.m PSD_sim.pdf and
%      Sim_Studies/BER_SNR_Simulink.m const_sim_overlay.pdf): floating-point theory vs Model Composer fixed point,
%      at the interpolator output (307.2 MSps) and after the LEO channel + LMMSE (18 dB, eps = +4.79%).
% Output: .\figs_tese (PDF + PNG). Nothing in the repository is changed.
here = fileparts(mfilename('fullpath')); figdir = fullfile(here, 'figs_tese'); if ~isfolder(figdir), mkdir(figdir); end
diary(fullfile(here, 'thesis_figs_interp.log')); diary on
V = load(fullfile(here, 'mc_test_vectors.mat')); h = V.h; CF = V.CF;
O = load(fullfile(here, 'otfs_output_ctrl.mat'));
valid = double(O.dac_valid) ~= 0; Xv = O.X_otfs(valid(1:size(O.X_otfs, 1)), :);   % valid OTFS words (pilot 1, data 1, ...)
frame_len = 17664; wf = frame_len/8; nW = 2*wf + 200;                           % pilot + data frame, plus the filter tail
Xs = Xv(1:nW, :);
Ts = 1/38.4e6;

% ---------- 1. Model Composer simulation (cached) ----------
cache = fullfile(here, 'mc_long_out.mat');
if isfile(cache)
    C = load(cache); Ymc = C.Ymc; lat = C.lat;
else
    mc_env;
    t = (0:nW-1).' * 2*Ts;
    assignin('base', 'h_interp', h / 2^CF);
    assignin('base', 'stimI', [t real(Xs)/32768]); assignin('base', 'stimQ', [t imag(Xs)/32768]);
    mdl = 'interp2x_tb'; load_system(fullfile(here, [mdl '.slx']));
    set_param(mdl, 'StopTime', num2str(nW*2*Ts, 17));
    tic; so = sim(mdl, 'ReturnWorkspaceOutputs', 'on'); fprintf('Model Composer simulation: %.0f s\n', toc);
    oI = squeeze(so.get('outI')); oQ = squeeze(so.get('outQ')); if size(oI, 1) == 8 && size(oI, 2) ~= 8, oI = oI.'; oQ = oQ.'; end
    close_system(mdl, 0);
    Y = round((oI + 1i*oQ) * 32768); y = reshape(Y.', [], 1);
    x = reshape(Xs.', [], 1); a = upfirdn(x, h, 2);
    rq = @(v) max(min(floor((v + 2^(CF-1)) / 2^CF), 32767), -32768); r = rq(real(a)) + 1i*rq(imag(a));
    lat = 71; Ymc = y(8*lat + 1:end);                                           % aligned with upfirdn(x, h, 2)
    n = min(numel(Ymc), numel(r)); fprintf('Model Composer vs fixed-point model: %d mismatches in %d samples\n', nnz(Ymc(1:n) ~= r(1:n)), n);
    save(cache, 'Ymc', 'lat');
end
addpath('C:\OTFS_Repo'); setup_otfs('qam4');

% theory: floating-point stream (pilot frame, data frame 1) x 1.5 (digital gain of the model), ideal float filter.
% The pilot stream of generate_otfs_reference_signal already includes the x16 boost.
[~, ~, ~, ~, pdd, ~, txOut] = generate_otfs_reference_signal(512, 32, 40);
s_teo = [pdd; txOut(:, 1)] * 1.5;
x_mc = reshape(Xs(1:2*wf, :).', [], 1) / 32767;                               % Model Composer OTFS_Tx output, same frames
e_otfs = norm(x_mc - s_teo) / norm(s_teo);
fprintf('OTFS_Tx (Model Composer) vs theory: normalized error %.4f%% (%.1f dB)\n', 100*e_otfs, 20*log10(e_otfs));
[nn, fo, ao, w] = firpmord([76.8e6, 80.8e6], [1 0], [1e-3 1e-3], 307.2e6); h_f = firpm(nn + mod(nn, 2), fo, ao, w); h_f = 2*h_f/sum(h_f);
y_teo = upfirdn(s_teo, h_f, 2);                                               % full output, with the filter tail
y_mc = Ymc(1:numel(y_teo)) / 32767;
kk = 1:2*numel(s_teo) - 250;                                                   % the two frames (after them the MC output continues with the next frame)
e_int = norm(y_mc(kk) - y_teo(kk)) / norm(y_teo(kk));
fprintf('Interpolator output, Model Composer (fixed point) vs theory (floating point): normalized error %.4f%% (%.1f dB), MSE %.3e\n', ...
    100*e_int, 20*log10(e_int), mean(abs(y_mc(kk) - y_teo(kk)).^2));

% ---------- 2. figures of .\figs from the Model Composer output ----------
R = load(fullfile(here, '..', 'tx_options_R.mat')); fr = R.R.f; fs4 = 4*153.6e6;
fg = @(n) mod((0:n-1).'/n*fs4 + fs4/2, fs4) - fs4/2;
xd = reshape(Xs(wf+1:2*wf, :).', [], 1) / 32767;                              % data frame only (spectra)
yd = y_mc(2*frame_len + 1 : 4*frame_len);
sA = ifft(fft(upsample(xd, 4)) .* interp1(fr, R.R.dac.x40, fg(4*numel(xd)), 'linear', 0)) * 4;
sB = ifft(fft(upsample(yd, 2)) .* interp1(fr, R.R.dac.x20, fg(2*numel(yd)), 'linear', 0)) * 2;
nw = 8192; [PA, f] = pwelch(sA, hann(nw), nw/2, nw, fs4, 'centered'); PB = pwelch(sB, hann(nw), nw/2, nw, fs4, 'centered');
r0 = mean(PA(abs(f) < 50e6)); PA = 10*log10(PA/r0); PB = 10*log10(PB/r0);
C1 = [0.165 0.471 0.839]; C2 = [0.922 0.408 0.204]; TXT = [0.043 0.043 0.043]; TXT2 = [0.322 0.318 0.306]; GRID = [0.85 0.85 0.84]; SURF = [0.988 0.988 0.984];
leg = {'RF-DAC 40x', 'Interp2x + RF-DAC 20x'};
[fig, ax] = newfig(SURF, TXT2, GRID);
plot(ax, f/1e6, PA, 'Color', C1, 'LineWidth', 2); plot(ax, f/1e6, PB, 'Color', C2, 'LineWidth', 2);
xline(ax, [-76.8 76.8], ':', 'Color', TXT2); xlim(ax, [-200 200]); ylim(ax, [-90 8]);
xlabel(ax, 'Frequency relative to the carrier (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB, relative to \pm50 MHz)', 'Color', TXT);
title(ax, 'Emitted spectrum, Model Composer data (4-QAM, LFSR data frame)', 'Color', TXT, 'FontWeight', 'normal');
lg = legend(ax, leg, 'Box', 'off', 'TextColor', TXT); lg.Position = [0.40 0.42 0.25 0.1];
save_fig(fig, figdir, 'espetro_emitido_mc');
[fig, ax] = newfig(SURF, TXT2, GRID);
plot(ax, f/1e6, PA, 'Color', C1, 'LineWidth', 2); plot(ax, f/1e6, PB, 'Color', C2, 'LineWidth', 2);
xline(ax, [76.8 80.8], ':', 'Color', TXT2); xlim(ax, [55 95]); ylim(ax, [-70 8]);
xlabel(ax, 'Frequency (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB)', 'Color', TXT);
title(ax, 'Ponta da banda (lado positivo), dados do Model Composer', 'Color', TXT, 'FontWeight', 'normal');
legend(ax, leg, 'Location', 'southwest', 'Box', 'off', 'TextColor', TXT);
save_fig(fig, figdir, 'espetro_ponta_banda_mc');
% what a receiver at 153.6 MS/s with a clean cut sees
cut = @(s) ifft(fft(s) .* (abs(fg(numel(s))) < 76.8e6)); rA = cut(sA); rB = cut(sB); rA = rA(1:4:end); rB = rB(1:4:end);
nw2 = 2048; [QA, f2] = pwelch(rA, hann(nw2), nw2/2, nw2, 153.6e6, 'centered'); QB = pwelch(rB, hann(nw2), nw2/2, nw2, 153.6e6, 'centered');
q0 = mean(QA(abs(f2) < 50e6)); QA = 10*log10(QA/q0); QB = 10*log10(QB/q0);
[fig, ax] = newfig(SURF, TXT2, GRID);
plot(ax, f2/1e6, QA, 'Color', C1, 'LineWidth', 2); plot(ax, f2/1e6, QB, 'Color', C2, 'LineWidth', 2);
xlim(ax, [-76.8 76.8]); ylim(ax, [-20 10]);
xlabel(ax, 'Frequency (MHz)', 'Color', TXT); ylabel(ax, 'PSD (dB)', 'Color', TXT);
title(ax, 'Seen by a receiver at 153.6 MS/s (clean cut), Model Composer data', 'Color', TXT, 'FontWeight', 'normal');
legend(ax, leg, 'Location', 'south', 'Box', 'off', 'TextColor', TXT);
save_fig(fig, figdir, 'espetro_no_recetor_mc');

% ---------- 3a. thesis style: PSD at the interpolator output, theory vs Model Composer ----------
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fsn = 307.2e6;
[pf, fp] = pwelch(y_teo(kk), hanning(2048), 1024, 4096, fsn, 'centered'); px = pwelch(y_mc(kk), hanning(2048), 1024, 4096, fsn, 'centered');
fig = figure('Color', 'w', 'Position', [100, 100, 450, 400], 'Visible', 'off');
plot(fp/1e6, 10*log10(pf/max(pf)), 'Color', [0 0.4470 0.7410], 'LineWidth', 2, 'DisplayName', 'Theoretical (Floating-Point 64-bit)'); hold on;
plot(fp/1e6, 10*log10(px/max(pf)), 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'MC Implementation (Fixed-Point 16-bit)');
grid on; set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xline([-76.8, 76.8], '--', 'Color', [0.3 0.3 0.3], 'LineWidth', 0.75, 'HandleVisibility', 'off');
xlim([-fsn/2e6, fsn/2e6]); ylim([-120 10]);
xlabel('Frequency [MHz]', 'FontWeight', 'normal'); ylabel('Normalized PSD [dB]', 'FontWeight', 'normal');
legend('Location', 'southoutside');
save_fig(fig, figdir, 'PSD_sim_interp2x');

% ---------- 3b. thesis style: after the LEO channel + LMMSE (as Sim_Studies/BER_SNR_Simulink.m) ----------
% both 307.2 MSps waveforms are brought back to 153.6 MS/s by a receiver with a clean cut at +-76.8 MHz, sampling at
% the symbol instants (the filter delay is 125 samples at 307.2 MSps, so the symbol instants are the odd outputs)
back = @(v) cut153(v);
w_teo = back(y_teo); w_mc = back(y_mc);
M = 512; N = 32; padLen = 40; B = 153.6e6; df = B/M; fc = 3.5e9;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3;
v_ms = sqrt((G_grav*M_e)/(RE+H_sat)); c_light = physconst('LightSpeed');
alpha_deg = 5; T_orbit = (2*pi*(RE+H_sat)) / v_ms;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H_sat)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
fd = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max * fc / c_light;
T_sym = (M+padLen)/(M*df); kd = fd/(1/(N*T_sym));
chanParams.pathDelays = round([0, 75.9, 151.8, 227.7]*1e-9*B); chanParams.pathGains = [1, 0.264, 0.16, 0.097];
chanParams.pathDopplers = [kd kd kd kd]; chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T_sym);
fsamp = M*df; Meff = M+padLen; numSamps = Meff*N; Es = 1; pilotBin = floor(N/2) + 1; pilotGain = otfs_pilot_gain();
Pdd = zeros(M, N); Pdd(1, pilotBin) = exp(1i*pi/4);
[blocks_3d, out16] = generate_otfs_reference_signal(M, N, padLen); Xgrid = blocks_3d(:, :, 1);
demodNoM = @(v) helperOTFSdemod(v, M, padLen, 0, 'ZP') / M;
evmMeas = comm.EVM('Normalization', 'Average constellation power');
custom_demapper = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');
tx_bits = out16(1:M*N/8, :);
SNRdB = 18; n0 = Es/(10^(SNRdB/10)); nTrials = 30; rng(1);
paths = {w_teo, w_mc}; res = struct('evm', [0 0], 'err', [0 0], 'bits', [0 0]); Xh = cell(1, 2);
for trial = 1:nTrials
    for p = 1:2
        rng(trial);                                % same noise realization for theory and Model Composer
        st = paths{p} / 1.5;
        pil = st(1:frame_len); dat = st(frame_len + (1:frame_len));
        cleanData = dopplerChannel(dat, fsamp, chanParams);
        chP = otfs_add_noise(dopplerChannel(pil, fsamp, chanParams), SNRdB, cleanData);
        Hdd = demodNoM(chP(1:numSamps)) * conj(pilotGain*Pdd(1, pilotBin)) / (abs(pilotGain*Pdd(1, pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        ce.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); ce.pathDelays = lp - 1; ce.pathDopplers = vp - pilotBin;
        chD = otfs_add_noise(cleanData, SNRdB, cleanData);
        G = sparse(getG(M, N, ce, padLen)); [yy, ~] = pcg((G'*G) + n0*speye(Meff*N), G'*chD(1:numSamps), 1e-3, 100);
        Xhat = demodNoM(yy); Xh{p} = Xhat;
        res.evm(p) = res.evm(p) + evmMeas(Xgrid(:), Xhat(:)) / nTrials;
        rb = demap_to_bits(custom_demapper(Xhat), M, N); res.err(p) = res.err(p) + biterr(tx_bits, rb); res.bits(p) = res.bits(p) + numel(tx_bits);
    end
end
fprintf('After LEO channel + LMMSE (18 dB, eps %+.2f%%, %d trials): EVM theory %.2f%%, Model Composer %.2f%% | bit errors %d / %d of %d\n', ...
    100*(kd - round(kd)), nTrials, res.evm(1), res.evm(2), res.err(1), res.err(2), res.bits(1));
fig = figure('Color', 'w', 'Position', [100, 100, 550, 550], 'Visible', 'off'); hold on;
plot(real(Xh{1}(:)), imag(Xh{1}(:)), '.', 'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 4, 'DisplayName', 'Theoretical (Floating-Point)');
plot(real(Xh{2}(:)), imag(Xh{2}(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 2, 'DisplayName', 'MC + Interp2x (Fixed-Point)');
tp = unique(round(Xgrid(:), 6)); plot(real(tp), imag(tp), 'x', 'Color', [0.85, 0, 0], 'MarkerSize', 7, 'LineWidth', 1.5, 'DisplayName', 'Ideal (Transmitted)');
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off'); yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off');
ax = gca; ax.Color = 'w'; grid on; ax.GridColor = [0.8, 0.8, 0.8]; ax.GridAlpha = 0.5; axis([-1.5 1.5 -1.5 1.5]); axis square;
legend('Location', 'best', 'FontName', 'Arial'); xlabel('In-Phase (I)', 'FontName', 'Arial'); ylabel('Quadrature (Q)', 'FontName', 'Arial');
save_fig(fig, figdir, 'const_sim_overlay_interp2x');
fprintf('figures in %s\n', figdir);
diary off
close all force

function w = cut153(v)
% receiver at 153.6 MS/s: clean cut at +-76.8 MHz (half weight on the edge bin), symbol instants = odd outputs
n = numel(v); fs = 307.2e6; f = mod((0:n-1).'/n*fs + fs/2, fs) - fs/2;
F = fft(v) .* ((abs(f) < 76.8e6) + 0.5*(abs(abs(f) - 76.8e6) < fs/n/2));
z = ifft(F); w = z(126:2:end);
end
function [fig, ax] = newfig(SURF, TXT2, GRID)
fig = figure('Visible', 'off', 'Color', SURF, 'Position', [100 100 900 480]);
ax = axes(fig, 'Color', SURF, 'XColor', TXT2, 'YColor', TXT2, 'GridColor', GRID, 'GridAlpha', 1, 'FontSize', 11, 'Box', 'off'); grid(ax, 'on'); hold(ax, 'on');
end
function save_fig(fig, d, name)
exportgraphics(fig, fullfile(d, [name '.pdf']), 'ContentType', 'vector'); exportgraphics(fig, fullfile(d, [name '.png']), 'Resolution', 150); close(fig);
end
function rx_bits = demap_to_bits(rx_integers, M, N)
rx_bits = zeros(M*N/8, 16);
for col = 1:8, rx_bits(:, 2*col - 1) = floor(rx_integers(:, col) / 2); rx_bits(:, 2*col) = mod(rx_integers(:, col), 2); end
end
function y = dopplerChannel(x, fs, chanParams)
maxD = max(chanParams.pathDelays); n = length(x); y = zeros(n + maxD, 1);
for k = 1:length(chanParams.pathDelays)
    po = zeros(n + maxD, 1); ps = frequencyOffset(x, fs, chanParams.pathDopplerFreqs(k));
    po(1 + chanParams.pathDelays(k) : chanParams.pathDelays(k) + n) = ps * chanParams.pathGains(k); y = y + po;
end
end
function G = getG(M, N, chanParams, padLen)
Meff = M + padLen; lmax = max(padLen, max(chanParams.pathDelays)); MN = Meff*N; g = zeros(lmax+1, MN);
for p = 1:length(chanParams.pathDelays)
    lp = round(chanParams.pathDelays(p)); g(lp+1, :) = g(lp+1, :) + chanParams.pathGains(p)*exp(1i*2*pi/MN * chanParams.pathDopplers(p)*((0:MN-1) - lp));
end
G = sparse(MN, MN); for l = unique(chanParams.pathDelays).', G = G + spdiags(g(l+1, :).', -l, MN, MN); end
end
