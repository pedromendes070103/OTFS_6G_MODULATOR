% IFFT_HEADROOM_4096 Headroom of the 32-point IFFT with the 4096-QAM constellation normalized by the modulus of its
% corner point (qam4096_scale('modulus')), as in the 4-QAM mapper.
%   1. Statistics of both normalizations (component, modulus, power, spacing).
%   2. Worst node of the first radix-2^2 stage over the 31 reference blocks.
%   3. Worst node over every combination of corner symbols (the largest possible), and the row that reaches it.
%   4. Bit-accurate C model of the core (built by ifft_cmodel_overflow_4096.m in tempdir) on that worst-case row, on
%      every delay row of the 31 blocks and on 2 x 100000 random rows (corner symbols only, and any symbols).
% Result obtained: worst node 3.2628 over the test blocks and 3.99992 over all corner combinations (below the limit of
% 4 only by the rounding of 0.7071 in fix16_15, as in 4-QAM); no overflow flag in any of the C-model runs.
%% Repository bootstrap
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
q = @(x) round(x * 2^15) / 2^15;
for nm = {'peak', 'modulus'}
    s = qam4096_scale(nm{1}); c = qammod(0:4095, 4096, 'UnitAveragePower', false) * s; cq = q(real(c)) + 1i*q(imag(c));
    fprintf('%-8s scale %.6f | max component %.5f | max modulus %.5f | mean power %.4f | spacing %.4f (%d LSB)\n', ...
        nm{1}, s, max(abs(real(cq))), max(abs(cq)), mean(abs(cq).^2), 2*s, round(2*s*2^15));
end

% 1. Worst node of the first radix-2^2 stage over the 31 reference blocks
qam4096_set_norm('modulus');
[blocks_3d, ~, nb] = generate_otfs_reference_signal(512, 32, 40);
w4 = exp(1i*2*pi*(0:3).'*(0:3)/4); mx = 0;
for b = 1:nb
    X = blocks_3d(:,:,b);
    for c = 0:7
        T = (X(:, c+1+8*(0:3)) * w4) .* exp(1i*2*pi*c*(0:3)/32);
        mx = max(mx, max(max(abs(real(T(:))), abs(imag(T(:))))));
    end
end
fprintf('modulus  worst node of the 1st stage over the %d blocks: %.4f (limit 4)\n', nb, mx);

% 2. Worst case over the constellation: corner symbols chosen to maximize one node (exhaustive over the 4 corners)
s = qam4096_scale('modulus'); corners = q(63*s) * [1+1i, -1+1i, -1-1i, 1-1i];
best = 0; bestRow = [];
for c = 0:7
    for m = 0:3
        tw = exp(1i*2*pi*c*m/32);
        for k = 0:255
            idx = mod(floor(k ./ 4.^(0:3)), 4) + 1; xk = corners(idx);
            v = (xk * w4(:, m+1)) * tw;
            val = max(abs(real(v)), abs(imag(v)));
            if val > best
                best = val; row = zeros(1, 32); row(c+1+8*(0:3)) = xk; bestRow = row; bc = [c m];
            end
        end
    end
end
fprintf('modulus  worst node over all corner combinations: %.5f at column residue %d, node %d (limit 4)\n', best, bc(1), bc(2));

% 3. Bit-accurate C model of the IFFT (built by ifft_cmodel_overflow_4096.m in tempdir)
cdir = fullfile(tempdir, 'xfft_v9_1_cmodel'); addpath(cdir); setenv('PATH', [cdir pathsep getenv('PATH')]);
g.C_NFFT_MAX = 5; g.C_ARCH = 3; g.C_HAS_NFFT = 0; g.C_USE_FLT_PT = 0;
g.C_INPUT_WIDTH = 16; g.C_TWIDDLE_WIDTH = 16; g.C_HAS_SCALING = 1; g.C_HAS_BFP = 0; g.C_HAS_ROUNDING = 1;
sch = [2 2 1];
[y, ~, o] = xfft_v9_1_bitacc_mex(g, 5, bestRow, sch, 0);
fprintf('C model, worst-case row: overflow flag %d, max error vs ideal IFFT %.2g\n', o, max(abs(y(:).' - ifft(bestRow))));
% every delay row of the 31 blocks, and 200000 random rows of corner symbols and of any symbols
ov = 0; em = 0;
for b = 1:nb
    for r = 1:512
        x = q(real(blocks_3d(r,:,b))) + 1i*q(imag(blocks_3d(r,:,b)));
        [y, ~, o] = xfft_v9_1_bitacc_mex(g, 5, x, sch, 0); ov = ov + o; em = max(em, max(abs(y(:).' - ifft(x))));
    end
end
fprintf('C model, the %d x 512 reference rows: %d with overflow flag, max error %.2g\n', nb, ov, em);
rng(5); lv = q((-63:2:63) * s);
for mode = {'corners', 'any symbol'}
    ov = 0; em = 0;
    for t = 1:100000
        if strcmp(mode{1}, 'corners'), x = corners(randi(4, 1, 32));
        else, x = lv(randi(64, 1, 32)) + 1i*lv(randi(64, 1, 32)); end
        [y, ~, o] = xfft_v9_1_bitacc_mex(g, 5, x, sch, 0); ov = ov + o; em = max(em, max(abs(y(:).' - ifft(x))));
    end
    fprintf('C model, 100000 random rows (%s): %d with overflow flag, max error %.2g\n', mode{1}, ov, em);
end
