function R = tx_options()
% Study of the PL options between OTFS_TX (153.6 MSps) and the RF-DAC (6.144 GSPS).
% All responses are zero-phase magnitudes, input assumed white over +-76.8 MHz (OTFS is ~white).
fin = 153.6e6;
sym = @(h, c) [h, c, fliplr(h)];
fir1a = sym([5,0,-17,0,44,0,-96,0,187,0,-335,0,565,0,-906,0,1401,0,-2112,0,3145,0,-4723,0,7415,0,-13331,0,41526], 65536);
fir1b = sym([1,2,0,-6,-10,0,21,30,0,-54,-70,0,115,145,0,-221,-270,0,394,470,0,-659,-774,0,1053,1221,0,-1627,-1872,0, ...
             2467,2831,0,-3741,-4319,0,5862,6932,0,-10247,-13071,0,26857,54076], 65536);
fir1c = sym([3,0,-6,-12,-17,-13,0,22,44,54,41,0,-59,-113,-134,-97,0,132,248,285,202,0,-263,-483,-546,-380,0, ...
             479,866,965,664,0,-815,-1458,-1608,-1094,0,1320,2340,2561,1730,0,-2060,-3631,-3953,-2658,0,3142, ...
             5526,6005,4034,0,-4774,-8413,-9175,-6195,0,7445,13269,14678,10087,0,-12744,-23526,-27222,-19840,0, ...
             30254,65645,98873,122516], 131072);
fir2  = sym([-12,0,84,0,-337,0,1008,0,-2693,0,10142], 16384);
fir34 = sym([-6,0,54,0,-254,0,1230], 2048);
imr   = sym([10,0,-23,0,48,0,-89,0,154,0,-256,0,432,0,-813,0,2588], 4096);

% Nyquist check of the first stages: taps at multiples of L from the centre
nyq = @(h, L) max(abs(h((numel(h)+1)/2 + L*(1:floor((numel(h)-1)/2/L))))) / h((numel(h)+1)/2);
fprintf('Nyquist(L) check, max |h(c+kL)|/h(c): FIR1a %.2e, FIR1b %.2e, FIR1c %.2e, FIR2 %.2e, IMR %.2e\n', ...
    nyq(fir1a,2), nyq(fir1b,3), nyq(fir1c,5), nyq(fir2,2), nyq(imr,2));

% DAC configurations: {filter, output rate}
dac.x40   = struct('fin', 153.6e6, 'st', {{fir1c,5; fir2,10; fir34,20; fir34,40}});
dac.x20   = struct('fin', 307.2e6, 'st', {{fir1c,5; fir2,10; fir34,20}});
dac.x24   = struct('fin', 256e6,   'st', {{fir1b,3; fir2,6; fir34,12; fir34,24}});
dac.x16   = struct('fin', 384e6,   'st', {{fir1a,2; fir2,4; fir34,8; fir34,16}});
dac.x32imr= struct('fin', 192e6,   'st', {{fir1a,2; fir2,4; fir34,8; fir34,16; imr,32}});
dac.x10   = struct('fin', 614.4e6, 'st', {{fir1c,5; fir2,10}});

df = 25e3; fmax = 4*fin; f = (-fmax:df:fmax-df).';
zp = @(h, rate) real(exp(-1i*2*pi*(f/rate) * ((0:numel(h)-1) - (numel(h)-1)/2)) * h(:)) / sum(h);
dacH = @(d) prod(cell2mat(cellfun(@(h, r) zp(h, r*d.fin), d.st(:,1), d.st(:,2), 'UniformOutput', false).'), 2);

fq = [61.44 70 74 75 76 76.8 78 80 85 92.16]*1e6;
pick = @(H, x) arrayfun(@(v) 20*log10(abs(H(abs(f - v) < df/2)) + 1e-15), x);
fprintf('\nRF-DAC chains alone (dB at f, referred to the signal):\n%-8s', ''); fprintf('%8.2f', fq/1e6); fprintf('\n');
for k = fieldnames(dac).'
    H = dacH(dac.(k{1})); fprintf('%-8s', k{1}); fprintf('%8.2f', pick(H, fq)); fprintf('\n');
    R.dac.(k{1}) = H;
end

% ---------- PL 2x interpolators at 307.2 MSps (followed by RF-DAC 20x) ----------
fpl = 2*fin; Ast = 60; dp = 1e-3; ds = 10^(-Ast/20);
designs = {};
for d = [1 2 4 7.68]*1e6
    % half-band (Nyquist): transition 76.8 +- d
    h = firhalfband('minorder', (76.8e6 - d)/(fpl/2), ds); h = h/sum(h);
    designs(end+1, :) = {sprintf('HB +-%.2f', d/1e6), h, 'hb'}; %#ok<AGROW>
    % shifted out: pass to 76.8, stop at 76.8 + 2d
    [n, fo, ao, w] = firpmord([76.8e6, 76.8e6 + 2*d], [1 0], [dp ds], fpl); h = firpm(n + mod(n,2), fo, ao, w); h = h/sum(h);
    designs(end+1, :) = {sprintf('OUT +%.2f', 2*d/1e6), h, 'gen'}; %#ok<AGROW>
    % shifted in: pass to 76.8 - 2d, stop at 76.8
    [n, fo, ao, w] = firpmord([76.8e6 - 2*d, 76.8e6], [1 0], [dp ds], fpl); h = firpm(n + mod(n,2), fo, ao, w); h = h/sum(h);
    designs(end+1, :) = {sprintf('IN -%.2f', 2*d/1e6), h, 'gen'}; %#ok<AGROW>
end

cases = {'DAC 40x (now)', [], dac.x40, 'none'};
for i = 1:size(designs, 1), cases(end+1, :) = {designs{i,1}, designs{i,2}, dac.x20, designs{i,3}}; end %#ok<AGROW>
cases(end+1, :) = {'zero-stuff, no filter + 20x', [1 0], dac.x20, 'none'};

fb = f >= -fin/2 & f < fin/2; m = nnz(fb)/2 + 1;
fprintf('\n%-28s %5s %6s %6s | %6s %6s %6s %6s %6s | %6s %6s | %7s %7s %7s | %6s %6s | %6s\n', 'case', 'taps', 'DSPssr', 'DSP307', ...
    '70', '74', '76', '76.8', 'flat.1', 'out77', 'OBW99', 'ISI1', 'ISI+-3', 'ISIwin', 'NyqISI', 'Nyq+-3', 'img80+');
for i = 1:size(cases, 1)
    h = cases{i, 2}; d = cases{i, 3};
    H = dacH(d);
    if ~isempty(h), H = H .* zp(h, fpl) * 1; end
    P = abs(H).^2;
    % flatness edge
    bad = find(abs(20*log10(abs(H) + 1e-15)) > 0.1 & f >= 0, 1); flat = f(bad);
    out = 10*log10(sum(P(~fb)) / sum(P(fb)));
    cP = cumsum(P) / sum(P); obw = f(find(cP > 0.995, 1)) - f(find(cP > 0.005, 1));
    img = 10*log10(max(P(f >= 80e6 & f < 300e6)));
    % brickwall receiver +-76.8, ideal timing
    c = real(ifftshift(ifft(ifftshift(H(fb))))); c = c / c(m); E = sum(c.^2);
    isi = @(keep) 100*sqrt(max(E - sum(c(m + keep).^2), 0));
    % Nyquist receiver: no receive filter, sampling at the symbol instants -> folded response
    Hf = zeros(nnz(fb), 1); for k = -3:3, Hf = Hf + interp1(f, H, f(fb) + k*fin, 'linear', 0); end
    cn = real(ifftshift(ifft(ifftshift(Hf)))); cn = cn / cn(m); En = sum(cn.^2);
    isin = @(keep) 100*sqrt(max(En - sum(cn(m + keep).^2), 0));
    [dssr, d307] = dsp_cost(h, cases{i, 4});
    g = pick(H, [70 74 76 76.8]*1e6);
    fprintf('%-28s %5d %6s %6s | %6.2f %6.2f %6.2f %6.2f %6.1f | %6.1f %6.1f | %6.2f%% %6.2f%% %6.3f%% | %5.2f%% %5.2f%% | %6.1f\n', ...
        cases{i,1}, numel(h), dssr, d307, g, flat/1e6, out, obw/1e6, isi(0), isi(-3:3), isi(-20:39), isin(0), isin(-3:3), img);
    R.case(i) = struct('name', cases{i,1}, 'h', h, 'H', H);
end
R.f = f;
end

function [a, b] = dsp_cost(h, kind)
% real multipliers for complex data and real coefficients, symmetric pre-adder used
a = '-'; b = '-';
if isempty(h) || numel(h) < 3, return; end
N = numel(h);
switch kind
    case 'hb'   % branch 0 holds the non-zero odd taps, branch 1 only the centre
        c = (N+1)/2; nz = nnz(abs(h(mod((1:N) - c, 2) == 1)) > 1e-12);
        perOut = ceil(nz/2);           % per output of branch 0
        ssr = 8 * perOut * 2;          % 8 branch-0 outputs per 19.2 MHz clock, I and Q
        f307 = ceil(153.6/307.2 * perOut * 2);
    otherwise   % generic 2x polyphase, each output uses ~N/2 taps, symmetry halves them
        perOut = ceil(N/4);
        ssr = 16 * perOut * 2;
        f307 = ceil(307.2/307.2 * perOut * 2);
end
a = sprintf('%d', ssr); b = sprintf('%d', f307);
end
