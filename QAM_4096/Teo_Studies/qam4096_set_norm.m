function norm = qam4096_set_norm(arg)
%QAM4096_SET_NORM Select the 4096-QAM normalization used by qam4096_scale (and so by the reference signal).
%   qam4096_set_norm('modulus') or qam4096_set_norm('peak') sets it explicitly.
%   qam4096_set_norm(captureFile) chooses it from the capture: the captures made up to 2026-10-16 come from the
%   builds with the peak normalization, any other capture from the build with the modulus normalization.
%   Call it before generate_otfs_reference_signal. setup_otfs('qam4096') resets it to 'modulus'.
legacy = {'iq_4096_pilot.mat', 'iq_4096_pilot_noinv.mat', 'iq_4096_10ms.mat', 'iq_4096_noinv.mat', ...
          'iq_4096qam_start.mat'};
if any(strcmpi(arg, {'modulus', 'peak'}))
    norm = lower(arg);
else
    [~, name, ext] = fileparts(arg); f = [name ext];
    isLegacy = any(strcmpi(f, legacy)) || ~isempty(regexp(f, '^iq_4096_pilot_gain\d+\.mat$', 'once')) ...
               || ~isempty(regexp(f, '^iq_gain4096_\d+\.mat$', 'once'));
    if isLegacy, norm = 'peak'; else, norm = 'modulus'; end
end
setappdata(0, 'qam4096_norm', norm);
fprintf('4096-QAM normalization: %s (scale %.6f)\n', norm, qam4096_scale(norm));
end
