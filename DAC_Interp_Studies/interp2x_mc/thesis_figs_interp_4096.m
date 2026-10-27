% Figures and numbers of the 2x interpolator for 4096-QAM, from Model Composer data (as thesis_figs_interp.m for 4-QAM):
%   1. Model Composer simulation of a pilot + data frame pair: real OTFS_Tx output of the 4096-QAM model
%      (otfs_output_ctrl_4096.mat, from run_ctrl_check_4096.m) -> interp2x_tb.slx (cached in mc_long_out_4096.mat),
%      checked bit by bit against the fixed-point model of the filter (upfirdn with the integer coefficients).
%   2. Floating-point theory vs Model Composer, at the OTFS_Tx output and at the interpolator output (307.2 MSps);
%      thesis-style PSD (as PSD_sim_4096.pdf of QAM_4096/scripts/validation.m).
%   3. Both waveforms through the simplified LEO channel of the 4096-QAM study (3 paths, integer Doppler, 48 dB) and the
%      LMMSE receiver of QAM_4096/Teo_Studies/baseline_performance_4096.m, after a receiver that keeps +-76.8 MHz.
% Output: .\figs_tese (PSD_sim_interp2x_4096.pdf/.png) and thesis_figs_interp_4096.log. Nothing in the repository is changed.
here = fileparts(mfilename('fullpath')); figdir = fullfile(here, 'figs_tese'); if ~isfolder(figdir), mkdir(figdir); end
diary(fullfile(here, 'thesis_figs_interp_4096.log')); diary on
V = load(fullfile(here, 'mc_test_vectors.mat')); h = V.h; CF = V.CF;
O = load(fullfile(here, 'otfs_output_ctrl_4096.mat'));
valid = double(O.dac_valid) ~= 0; Xv = O.X_otfs(valid(1:size(O.X_otfs, 1)), :);   % valid OTFS words (pilot 1, data 1, ...)
frame_len = 17664; wf = frame_len/8; nW = 2*wf + 200;                           % pilot + data frame, plus the filter tail
Xs = Xv(1:nW, :);
Ts = 1/38.4e6;

% ---------- 1. Model Composer simulation of the filter (cached) ----------
cache = fullfile(here, 'mc_long_out_4096.mat');
x = reshape(Xs.', [], 1); a = upfirdn(x, h, 2);
rq = @(v) max(min(floor((v + 2^(CF-1)) / 2^CF), 32767), -32768); r = rq(real(a)) + 1i*rq(imag(a));
if isfile(cache)
    C = load(cache); Ymc = C.Ymc;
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
    lat = 71; Ymc = y(8*lat + 1:end);                                           % aligned with upfirdn(x, h, 2)
    save(cache, 'Ymc', 'lat');
end
n = min(numel(Ymc), numel(r));
fprintf('Model Composer vs fixed-point model of the filter: %d mismatches in %d samples\n', nnz(Ymc(1:n) ~= r(1:n)), n);
fprintf('Saturated output samples: %d; peak at the filter input %.4f FS, at its output %.4f FS\n', ...
    nnz(abs(real(Ymc(1:n))) >= 32767 | abs(imag(Ymc(1:n))) >= 32767), ...
    max(abs([real(x); imag(x)]))/32768, max(abs([real(Ymc(1:n)); imag(Ymc(1:n))]))/32768);

% ---------- 2. theory (floating point) vs Model Composer ----------
addpath('C:\OTFS_Repo'); setup_otfs('qam4096');
M = 512; N = 32; padLen = 40;
[blocks_3d, out_bits, ~, fator_escala, ~, pdd, ~, txOut] = generate_otfs_reference_signal(M, N, padLen);
s_teo = [pdd; txOut(:, 1)] * 1.5;                                         % pdd already includes the x16 of the pilot; digital gain 1.5 of the model
x_mc = reshape(Xs(1:2*wf, :).', [], 1) / 32767;
e_otfs = norm(x_mc - s_teo) / norm(s_teo);
fprintf('OTFS_Tx (Model Composer) vs theory: normalized error %.4f%% (%.1f dB)\n', 100*e_otfs, 20*log10(e_otfs));
[nn, fo, ao, w] = firpmord([76.8e6, 80.8e6], [1 0], [1e-3 1e-3], 307.2e6); h_f = firpm(nn + mod(nn, 2), fo, ao, w); h_f = 2*h_f/sum(h_f);
y_teo = upfirdn(s_teo, h_f, 2);
y_mc = Ymc(1:numel(y_teo)) / 32767;
kk = 1:2*numel(s_teo) - 250;
e_int = norm(y_mc(kk) - y_teo(kk)) / norm(y_teo(kk));
fprintf('Interpolator output, Model Composer (fixed point) vs theory (floating point): normalized error %.4f%% (%.1f dB), MSE %.3e\n', ...
    100*e_int, 20*log10(e_int), mean(abs(y_mc(kk) - y_teo(kk)).^2));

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
exportgraphics(fig, fullfile(figdir, 'PSD_sim_interp2x_4096.pdf'), 'ContentType', 'vector');
exportgraphics(fig, fullfile(figdir, 'PSD_sim_interp2x_4096.png'), 'Resolution', 150); close(fig);

% ---------- 3. simplified LEO channel, integer Doppler, 48 dB (as baseline_performance_4096.m) ----------
w_teo = cut153(y_teo); w_mc = cut153(y_mc);
B = 153.6e6; df = B/M; fc = 3.5e9; fsamp = M*df; Meff = M + padLen; numSamps = Meff*N;
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H_sat = 700e3;
v_ms = sqrt((G_grav*M_e)/(RE+H_sat)); c_light = physconst('LightSpeed');
T_orbit = (2*pi*(RE+H_sat)) / v_ms; theta_max = acos(RE*cos(deg2rad(5)) / (RE+H_sat)) - deg2rad(5);
SU_max = sqrt(RE^2 + (RE+H_sat)^2 - 2*RE*(RE+H_sat)*cos(theta_max));
fd = (RE*(RE+H_sat)*sin(theta_max)*(2*pi/T_orbit)) / SU_max * fc / c_light;
T_sym = (M+padLen)/(M*df); kd = round(fd/(1/(N*T_sym)));
ch.pathDelays = round([0, 5, 10]*1e-9*B); ch.pathGains = [1, 0.5, 0.25];
ch.pathDopplers = kd*[1 1 1]; ch.pathDopplerFreqs = ch.pathDopplers/(N*T_sym);
pilotBin = floor(N/2) + 1; Pdd = zeros(M, N); Pdd(1, pilotBin) = otfs_pilot_gain()*exp(1i*pi/4);
Xgrid = blocks_3d(:, :, 1); Es = mean(abs(blocks_3d(:)).^2);
SNRdB = 48; n0 = Es/10^(SNRdB/10); reg = 1e-10;
evmMeas = comm.EVM('Normalization', 'Average constellation power', 'AverageConstellationPower', Es);
demap = @(Grid) fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false));
p2 = 2.^(11:-1:0); txBits = out_bits(1:M*N/8, :);
nTrials = 10; paths = {w_teo, w_mc}; evm = zeros(nTrials, 2); errs = [0 0]; nbits = 0;
for trial = 1:nTrials
    for p = 1:2
        rng(trial);                                 % same noise realization for theory and Model Composer
        st = paths{p} / 1.5;
        pil = st(1:frame_len); dat = st(frame_len + (1:frame_len));
        cleanD = dopplerChannel(dat, fsamp, ch); cleanP = dopplerChannel(pil, fsamp, ch);
        chP = otfs_add_noise(cleanP, SNRdB, cleanD);
        Hdd = helperOTFSdemod(chP(1:numSamps), M, padLen, 0, 'ZP') * conj(Pdd(1, pilotBin)) / (abs(Pdd(1, pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp)); est.pathDelays = lp - 1; est.pathDopplers = vp - pilotBin;
        chD = otfs_add_noise(cleanD, SNRdB, cleanD);
        G = sparse(getG(M, N, est, padLen));
        [yy, ~] = pcg((G'*G) + reg*speye(numSamps), G'*chD(1:numSamps), 1e-8, 800);
        Xhat = helperOTFSdemod(yy, M, padLen, 0, 'ZP');
        evm(trial, p) = evmMeas(Xgrid(:), Xhat(:));
        rx = demap(Xhat); rb = zeros(M*N/8, 96);
        for col = 1:8, for k = 1:12, rb(:, 12*(col-1) + k) = bitand(floor(rx(:, col) / p2(k)), 1); end, end
        errs(p) = errs(p) + biterr(txBits, rb);
    end
    nbits = nbits + numel(txBits);
end
fprintf('After the simplified LEO channel + LMMSE (48 dB, integer Doppler, %d trials, receiver cut at +-76.8 MHz): EVM theory %.3f%%, Model Composer %.3f%% | bit errors %d / %d of %d\n', ...
    nTrials, mean(evm(:, 1)), mean(evm(:, 2)), errs(1), errs(2), nbits);
fprintf('figure in %s\n', figdir);
diary off
close all force

function w = cut153(v)
% receiver at 153.6 MS/s: clean cut at +-76.8 MHz (half weight on the edge bin), symbol instants = odd outputs.
% The record (pilot + data frame) is zero-padded on both sides before the FFT, so that the tails of the cut do not
% wrap around the short record (without the padding the data frame, at the end of the record, gets 0.29 % of extra
% error instead of about 0.14 %).
P = 16384; v = [zeros(P, 1); v(:); zeros(P, 1)];
n = numel(v); fs = 307.2e6; f = mod((0:n-1).'/n*fs + fs/2, fs) - fs/2;
F = fft(v) .* ((abs(f) < 76.8e6) + 0.5*(abs(abs(f) - 76.8e6) < fs/n/2));
z = ifft(F); z = z(P+1:end-P); w = z(126:2:end);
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
