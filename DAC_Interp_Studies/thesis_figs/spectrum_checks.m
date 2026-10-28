function spectrum_checks()
%SPECTRUM_CHECKS Two checks on the spectra of the final build (Interp2x v3c), quoted in chapter 5 of the thesis:
%   1. predicted ACP of the 4096-QAM stream with the PL filter + RF-DAC 20x, for the test sequence and for the same
%      frames with independent random 4096-QAM symbols, and the PSD of each stream in the last 4 MHz of each edge of
%      the band (same method as acp_oob_v3c.m: periodic PSD of the stream times |H|^2 of the chain);
%   2. shape of the 1024 MSps spectrum: PSD of the 4-QAM reference stream against the capture iq_1250newg15.mat
%      (C:\OTFS_Repo\captures_interp\V3C\4_QAM_MAX_FREQ), both on a frequency axis scaled to 1024 MSps and relative to
%      their mean over the central +-300 MHz, with the correlation of the two envelopes smoothed over 20 MHz.
here = fileparts(mfilename('fullpath')); repo = 'C:\OTFS_Repo';
addpath(repo);
diary(fullfile(here, 'spectrum_checks.log')); diary on
fin = 153.6e6; fpl = 2*fin; df = 10e3; f = (-3*fin:df:3*fin).';
sym = @(h, c) [h, c, fliplr(h)];
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2 = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384); fir34 = sym([-6,0,54,0,-254,0,1230], 2048);
zp = @(h, rate) real(exp(-1i*2*pi*(f/rate) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / sum(h);
chain = @(st, f0) prod(cell2mat(cellfun(@(h, r) zp(h, r*f0), st(:,1), st(:,2), 'UniformOutput', false).'), 2);
txt = fileread(fullfile(repo, 'DAC_Interp_Studies', 'pl_interp2x', 'pl_interp2x_251.coe'));
hpl = str2double(regexp(txt(strfind(txt, 'coefdata=') + 9:end), '-?\d+', 'match')); hpl = hpl / sum(hpl);
Hnew = zp(hpl, fpl) .* chain({fir1c, 5; fir2, 10; fir34, 20}, fpl);
P = @(q, m) sum(q(m)) * df;

% ---------- 1. 4096-QAM: test stream vs independent random symbols ----------
setup_otfs('qam4096');
[blocks, ~, nb, ~, ~, pdd, ~, txOut] = generate_otfs_reference_signal(512, 32, 40);   % pdd already includes the x16
alphabet = unique(blocks(:));
rng(1);
xt = []; xr = [];
for b = 1:nb
    X = reshape(alphabet(randi(numel(alphabet), 512*32, 1)), 512, 32);
    y = [ifft(X, [], 2); zeros(40, 32)];
    xt = [xt; pdd; txOut(:, b)]; xr = [xr; pdd; y(:)]; %#ok<AGROW>
end
for c = {'test stream', xt; 'random symbols', xr}.'
    [p, fp] = pwelch(c{2}, hanning(4096), 2048, 16384, fin, 'centered');
    q = interp1(fp, p, mod(f + fin/2, fin) - fin/2, 'linear', 'extrap') .* abs(Hnew).^2;
    Pm = P(q, abs(f) <= fin/2);
    band = mean(p(abs(fp) < 0.4*fin));
    fprintf('RESULT 4096-QAM %-15s | predicted ACP (PL 2x + RF-DAC 20x) %.1f / %.1f dBc | PSD in the last 4 MHz of each edge %.1f / %.1f dB (vs |f| < 0.4 fs)\n', ...
        c{1}, 10*log10(P(q, f >= -3*fin/2 & f < -fin/2)/Pm), 10*log10(P(q, f > fin/2 & f <= 3*fin/2)/Pm), ...
        10*log10(mean(p(fp >= -fin/2 & fp < -fin/2 + 4e6))/band), 10*log10(mean(p(fp <= fin/2 & fp > fin/2 - 4e6))/band));
end

% ---------- 2. 1024 MSps: 4-QAM reference stream vs capture ----------
setup_otfs('qam4');
[~, ~, ~, tx4] = generate_otfs_reference_signal(512, 32, 40);   % complete stream (pilot and data frames)
[pr, fr] = pwelch(tx4, hanning(8192), 4096, 8192, 1024e6, 'centered');
L = load(fullfile(repo, 'captures_interp', 'V3C', '4_QAM_MAX_FREQ', 'iq_1250newg15.mat'));
fn = fieldnames(L); Y = double(L.(fn{1})); Y = Y(:);
[pc, fc] = pwelch(Y, hanning(10000), 5000, 10000, 1.25e9, 'centered');
sm = @(p, fx, f0) mean(p(abs(fx - f0) <= 10e6));                        % 20 MHz average around f0
rel = @(p, fx, f0) 10*log10(sm(p, fx, f0) / mean(p(abs(fx) <= 300e6)));  % relative to the central +-300 MHz
pts = [-480 -400 -300 -200 -120 0 120 200 300 400 480] * 1e6;
fprintf('\nRESULT 1024 MSps spectrum, dB relative to the mean over +-300 MHz (20 MHz averages)\n');
fprintf('  f (MHz)   '); fprintf('%7.0f', pts/1e6); fprintf('\n');
fprintf('  reference '); fprintf('%7.1f', arrayfun(@(f0) rel(pr, fr, f0), pts)); fprintf('\n');
fprintf('  capture   '); fprintf('%7.1f', arrayfun(@(f0) rel(pc, fc, f0), pts)); fprintf('\n');
g = (-490:5:490).' * 1e6;
er = arrayfun(@(f0) 10*log10(sm(pr, fr, f0)), g); ec = arrayfun(@(f0) 10*log10(sm(pc, fc, f0)), g);
cc = corrcoef(er - mean(er), ec - mean(ec));
fprintf('RESULT 1024 MSps envelopes within +-490 MHz: correlation %.2f, rms difference %.1f dB\n', cc(1,2), rms((er - mean(er)) - (ec - mean(ec))));
diary off
end
