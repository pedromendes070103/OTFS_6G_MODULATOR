function uxa_require_workspace()
%UXA_REQUIRE_WORKSPACE  Make sure the variables produced by pratic_demod.m exist in the caller's workspace.
%   channel_leo_static.m and channel_dynamic_doppler.m reuse the blocks that
%   pratic_demod.m located in the capture. If they are not in the workspace
%   yet, pratic_demod.m is run first (with the default capture, or with the
%   capture_file / Y that you defined before), in the caller's workspace.
required = {'rxRaw_cfo', 'hist_atraso', 'hist_pico', 'limiar_pico', 'frame_len', ...
    'blocks_3d', 'output_matrix_16bit', 'Pdd', 'pilotBin', 'num_blocks', ...
    'custom_demapper', 'evmMeas', 'Meff', 'M', 'N', 'padLen', 'padType', 'fator_escala'};
if ~all(ismember(required, evalin('caller', 'who')))
    fprintf('The pratic_demod workspace is not available: running pratic_demod first.\n');
    evalin('caller', 'pratic_demod');
end
missing = required(~ismember(required, evalin('caller', 'who')));
if ~isempty(missing)
    error('uxa:workspace', 'Missing variable(s) after running pratic_demod: %s', strjoin(missing, ', '));
end
end
