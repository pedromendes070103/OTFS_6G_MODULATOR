% Simulates interp2x_tb.slx (Model Composer 2x interpolator) and compares its output, sample by sample, with the
% cycle-level MATLAB model (mc_test_vectors.mat, bit-exact with the RTL study). Writes run_sim_check.log.
% Can be run from any MATLAB: it sets up the Model Composer environment itself.
here = fileparts(mfilename('fullpath'));
diary(fullfile(here, 'run_sim_check.log')); diary on
mc_env;
V = load(fullfile(here, 'mc_test_vectors.mat'));
h_interp = V.h / 2^V.CF; Ts = 1/38.4e6; nW = 400; w0 = 2209; t = (0:nW-1).' * 2*Ts;   % w0: first word of data frame 1
stimI = [t real(V.W_in(w0:w0+nW-1, :))/32768]; stimQ = [t imag(V.W_in(w0:w0+nW-1, :))/32768];
assignin('base', 'h_interp', h_interp); assignin('base', 'stimI', stimI); assignin('base', 'stimQ', stimQ);
mdl = 'interp2x_tb'; load_system(fullfile(here, [mdl '.slx']));
so = sim(mdl, 'ReturnWorkspaceOutputs', 'on');
oI = squeeze(so.get('outI')); oQ = squeeze(so.get('outQ')); vI = squeeze(so.get('validI')); dI = squeeze(so.get('dbgI'));
if size(dI, 1) == 8 && size(dI, 2) ~= 8, dI = dI.'; end
fprintf('input gateways (I): min %g, max %g, negative values %d of %d (stimulus has %d)\n', min(dI(:))*32768, max(dI(:))*32768, nnz(dI < 0), numel(dI), nnz(stimI(:, 2:end) < 0));
if size(oI, 1) == 8 && size(oI, 2) ~= 8, oI = oI.'; oQ = oQ.'; end
Y = round((oI + 1i*oQ) * 32768);                         % one row per 38.4 MHz cycle, 8 lanes
fprintf('simulated %d cycles of 38.4 MHz, valid high in %d of them\n', size(Y, 1), nnz(vI));
ref = V.W_out(2*(w0-1)+1:end, :);                       % expected, one row per 38.4 MHz cycle, from the same word
y = reshape(Y.', [], 1); r = reshape(ref.', [], 1);
best = -1; bestErr = inf; nCmp = 8*(size(Y, 1) - 120);
for off = 0:8:8*100                                     % latency of the model in samples (multiple of 8 = whole cycles)
    if off + nCmp > numel(y), break; end
    e = nnz(y(off + (1:nCmp)) ~= r(1:nCmp));
    if e < bestErr, bestErr = e; best = off; end
end
fprintf('best alignment: latency %d cycles, mismatches %d of %d samples\n', best/8, bestErr, nCmp);
if bestErr > 0
    d = y(best + (1:nCmp)) - r(1:nCmp); k = find(d ~= 0, 6);
    fprintf('first mismatching samples: %s, max |diff| %g LSB\n', mat2str(k.'), max(abs(d)));
    % lane-swap diagnosis (halves of the word in the wrong order)
    Ys = Y(:, [5:8 1:4]); ys = reshape(Ys.', [], 1);
    fprintf('with the two halves swapped: mismatches %d\n', nnz(ys(best + (1:nCmp)) ~= r(1:nCmp)));
end
save(fullfile(here, 'run_sim_check_out.mat'), 'Y', 'vI', 'oI', 'oQ', 'dI', 'w0');
close_system(mdl, 0);
diary off
