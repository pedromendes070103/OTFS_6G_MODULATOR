% Chain check in two steps (a single simulation of the modulator and the filter in one model does not run, since the
% filter needs its own clock period):
%   1. run_ctrl_check.m simulates the original OTFS model (LFSR -> QAM -> OTFS_Tx) and saves its output
%      (otfs_output_ctrl.mat, 8 lanes per 19.2 MHz word, as OTFS_Tx/data_out);
%   2. this script feeds that output to the Model Composer interpolator (interp2x_tb.slx) and compares the result,
%      sample by sample, with the reference model applied to the same OTFS output.
% Run with MATLAB started without NoDefaultCurrentDirectoryInExePath (see mc_env.m). Writes run_chain_check.log.
here = fileparts(mfilename('fullpath'));
diary(fullfile(here, 'run_chain_check.log')); diary on
mc_env;
O = load(fullfile(here, 'otfs_output_ctrl.mat')); X = O.X_otfs;
V = load(fullfile(here, 'mc_test_vectors.mat')); CF = V.CF;
v0 = find(double(O.dac_valid) ~= 0, 1);                                     % first valid OTFS output word
w0 = v0 + 2208 - 100; nW = 2400;                               % from the end of the first pilot frame into the data frame
Xs = X(w0:w0+nW-1, :);
fprintf('OTFS output: %d words, first valid word %d; stimulus words %d..%d (%d nonzero samples)\n', size(X, 1), v0, w0, w0+nW-1, nnz(Xs));
Ts = 1/38.4e6; t = (0:nW-1).' * 2*Ts;
assignin('base', 'h_interp', V.h / 2^CF);
assignin('base', 'stimI', [t real(Xs)/32768]); assignin('base', 'stimQ', [t imag(Xs)/32768]);
mdl = 'interp2x_tb'; load_system(fullfile(here, [mdl '.slx']));
set_param(mdl, 'StopTime', num2str(nW*2*Ts, 17));              % this run only (not saved)
tic; so = sim(mdl, 'ReturnWorkspaceOutputs', 'on'); fprintf('simulation time %.0f s\n', toc);
oI = squeeze(so.get('outI')); oQ = squeeze(so.get('outQ'));
if size(oI, 1) == 8 && size(oI, 2) ~= 8, oI = oI.'; oQ = oQ.'; end
Y = round((oI + 1i*oQ) * 32768); y = reshape(Y.', [], 1);
x = reshape(Xs.', [], 1);
rq = @(a) max(min(floor((a + 2^(CF-1)) / 2^CF), 32767), -32768);
a = upfirdn(x, V.h, 2); r = rq(real(a)) + 1i*rq(imag(a)); r = r(1:2*numel(x));
best = -1; bestErr = inf; nCmp = numel(y) - 8*120;
for off = 0:8:8*100
    e = nnz(y(off + (1:nCmp)) ~= r(1:nCmp));
    if e < bestErr, bestErr = e; best = off; end
    if e == 0, break; end
end
fprintf('OTFS_Tx (Model Composer) -> Interp2x (Model Composer) vs reference model: latency %d cycles, mismatches %d of %d samples (%d nonzero)\n', ...
    best/8, bestErr, nCmp, nnz(r(1:nCmp)));
save(fullfile(here, 'run_chain_check_out.mat'), 'Xs', 'Y', 'best', 'w0');
close_system(mdl, 0);
diary off
