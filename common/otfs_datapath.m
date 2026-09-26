function p = otfs_datapath(fname)
%OTFS_DATAPATH  Full path of a captured-data file in <root>/data/uxa_captures.
%   p = otfs_datapath('iq_start.mat')
p = fullfile(otfs_root(), 'data', 'uxa_captures', fname);
if ~isfile(p)
    error('otfs:data', ['Data file not found: %s\n' ...
        'The captures are listed in data/README.md. If you cloned the repository with Git LFS, run "git lfs pull".'], p);
end
end
