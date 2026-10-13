function p = otfs_datapath(fname)
%OTFS_DATAPATH  Full path of a captured-data file in <root>/data/uxa_captures.
%   p = otfs_datapath('iq_pilot.mat')
%   The captures of the earlier build of the design (pilot of unit amplitude) are kept in the
%   subfolder legacy_unit_pilot and are found by name as well, e.g. otfs_datapath('iq_start.mat').
base = fullfile(otfs_root(), 'data', 'uxa_captures');
p = fullfile(base, fname);
if ~isfile(p)
    q = fullfile(base, 'legacy_unit_pilot', fname);
    if isfile(q), p = q; return; end
    error('otfs:data', ['Data file not found: %s\n' ...
        'The captures are listed in data/README.md. If you cloned the repository with Git LFS, run "git lfs pull".'], p);
end
end
