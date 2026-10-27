function acp_oob_v3c()
%ACP_OOB_V3C Numbers for the spectrum section of the thesis (build with the interpolation filter, Interp2x v3c):
%   1. predicted ACP of the 4096-QAM test stream (LFSR, 31 pilot/data pairs) through the RF-DAC alone (40x) and
%      through the PL filter + RF-DAC 20x, in contiguous adjacent channels of 153.6 MHz and 4 MHz further out
%      (same method as interp2x_design_figs.m for 4-QAM: periodic PSD of the stream times |H|^2 of the chain);
%   2. power outside +-80.8 MHz in the IQ captures at 200 MS/s with the UXA attenuation at 0 dB
%      (C:\OTFS_Repo\captures_interp\V3C\ATEN0DB), relative to the power within +-76.8 MHz, and the level of the
%      floor of the capture, to show whether it is above the noise of the analyzer.
here = fileparts(mfilename('fullpath')); repo = 'C:\OTFS_Repo';
addpath(repo); setup_otfs('qam4096');
diary(fullfile(here, 'acp_oob_v3c.log')); diary on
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
H40 = chain({fir1c, 5; fir2, 10; fir34, 20; fir34, 40}, fin);
Hnew = zp(hpl, fpl) .* chain({fir1c, 5; fir2, 10; fir34, 20}, fpl);

% ---------- 1. 4096-QAM test stream ----------
[~, ~, num_blocks, ~, ~, pdd, ~, txOut] = generate_otfs_reference_signal(512, 32, 40);   % pdd already includes the x16
x = []; for b = 1:num_blocks, x = [x; pdd; txOut(:, b)]; end %#ok<AGROW>
[p, fp] = pwelch(x, hanning(4096), 2048, 16384, fin, 'centered');
S = interp1(fp, p, mod(f + fin/2, fin) - fin/2, 'linear', 'extrap');
P = @(q, m) sum(q(m)) * df;
for c = {'RF-DAC 40x', H40; 'PL 2x + RF-DAC 20x', Hnew}.'
    q = S .* abs(c{2}).^2; Pm = P(q, abs(f) <= fin/2);
    fprintf('RESULT predicted ACP 4096-QAM test stream | %-20s | contiguous %.1f / %.1f dBc | 4 MHz further out %.1f / %.1f dBc\n', c{1}, ...
        10*log10(P(q, f >= -3*fin/2 & f < -fin/2)/Pm), 10*log10(P(q, f > fin/2 & f <= 3*fin/2)/Pm), ...
        10*log10(P(q, f >= -3*fin/2 - 4e6 & f < -fin/2 - 4e6)/Pm), 10*log10(P(q, f > fin/2 + 4e6 & f <= 3*fin/2 + 4e6)/Pm));
end
fprintf('RESULT 4096-QAM test stream: power above 0.4 fs, lower edge %.2f%%, upper edge %.2f%% (white: 10%% each)\n', ...
    100*sum(p(fp < -0.4*fin))/sum(p), 100*sum(p(fp > 0.4*fin))/sum(p));

% ---------- 2. power outside +-80.8 MHz in the 200 MS/s captures (UXA 0 dB) ----------
d = fullfile(repo, 'captures_interp', 'V3C', 'ATEN0DB');
for c = {'4_QAM', '4096_QAM'}
    L = load(fullfile(d, c{1}, 'iq_200.mat')); fn = fieldnames(L); Y = double(L.(fn{1})); Y = Y(:);
    [q, fq] = pwelch(Y, hann(8192), 4096, 8192, 200e6, 'centered'); dq = fq(2) - fq(1);
    inb = abs(fq) <= 76.8e6; oob = abs(fq) >= 80.8e6 & abs(fq) <= 97e6;
    floor_dB = 10*log10(mean(q(abs(fq) >= 85e6 & abs(fq) <= 95e6)) / mean(q(abs(fq) < 50e6)));
    fprintf('RESULT capture %s 200 MS/s 0 dB | power in 80.8-97 MHz (both sides) %.1f dBc | PSD 85-95 MHz %.1f dB below the band | lower/upper %.1f / %.1f dBc\n', ...
        c{1}, 10*log10(sum(q(oob))*dq / (sum(q(inb))*dq)), -floor_dB, ...
        10*log10(sum(q(oob & fq < 0))/sum(q(inb))), 10*log10(sum(q(oob & fq > 0))/sum(q(inb))));
end
diary off
end
