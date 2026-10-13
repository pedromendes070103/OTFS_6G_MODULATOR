function check_rotation_4096()

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
capture_file = 'iq_4096_pilot.mat';   % capture of the design with the pilot amplified by 16 (pratic_demod.m loads it)
pratic_demod;  % builds Xhat_otfs, blocks_3d, evmMeas, etc. up through the end

ref = reshape(blocks_3d(:,:,blockToAnalyze), [], 1);
X = Xhat_otfs(:);

fprintf('\n=== Rotation / mirror search (Block %d) ===\n', blockToAnalyze);
rotacoes = [0, pi/2, pi, 3*pi/2];
for r = 1:4
    test_normal = X .* exp(1i*rotacoes(r));
    e1 = evmMeas(ref, test_normal);
    test_mirror = conj(X) .* exp(1i*rotacoes(r));
    e2 = evmMeas(ref, test_mirror);
    fprintf('  rot=%3d deg | normal EVM=%.2f%% | conj EVM=%.2f%%\n', rad2deg(rotacoes(r)), e1, e2);
end

% Also try arbitrary fine rotation search (not just 90deg steps)
fprintf('\n--- Fine rotation search (1 deg steps) ---\n');
best_evm = inf; best_deg = 0;
for deg = 0:1:359
    test = X .* exp(1i*deg2rad(deg));
    e = evmMeas(ref, test);
    if e < best_evm
        best_evm = e; best_deg = deg;
    end
end
fprintf('  Best fine rotation: %d deg -> EVM=%.2f%%\n', best_deg, best_evm);

% Check scale too - maybe fator_escala mismatch
fprintf('\n--- Scale check ---\n');
for scale_test = [0.5 0.8 0.9 1.0 1.1 1.2 1.5 2.0]
    test = X * scale_test .* exp(1i*deg2rad(best_deg));
    e = evmMeas(ref, test);
    fprintf('  scale=%.2f -> EVM=%.2f%%\n', scale_test, e);
end
end
