function root = setup_otfs(mode)
%SETUP_OTFS  Prepare the MATLAB path for this repository.
%
%   setup_otfs            % keeps the current mode ('qam4' the first time)
%   setup_otfs('qam4')    % 4-QAM code base   (Teo_Studies, Sim_Studies, UXA, scripts, ...)
%   setup_otfs('qam4096') % 4096-QAM code base (QAM_4096/...)
%   root = setup_otfs(...) returns the repository root folder.
%
%   The 4-QAM and the 4096-QAM folders contain functions with the same name but
%   different behaviour (for example generate_otfs_reference_signal), so only
%   one of them is on the path at a time. Every entry-point script in this
%   repository calls this function on its own (see the bootstrap block at its
%   top), so you normally never need to call it yourself: just run the script
%   you want, from any folder.
%
%   Generated figures go to  <root>/figures/<mode>/<area>/  and captured data
%   is read from  <root>/data/  (see README.md).

here = fileparts(mfilename('fullpath'));
if nargin < 1 || isempty(mode)
    mode = getappdata(0, 'otfs_mode');
    if isempty(mode), mode = 'qam4'; end
end
mode = lower(strrep(mode, '-', ''));
if ~ismember(mode, {'qam4', 'qam4096'})
    error('setup_otfs:mode', 'Unknown mode "%s". Use ''qam4'' or ''qam4096''.', mode);
end

% Drop every repository folder from the path (both code bases) ...
parts = strsplit(path, pathsep);
inRepo = startsWith(parts, here) & ~strcmp(parts, here);
if any(inRepo), rmpath(strjoin(parts(inRepo), pathsep)); end

% ... and add the ones of the selected mode.
common = {'common'};
switch mode
    case 'qam4'
        dirs = {'Teo_Studies', 'Sim_Studies', 'scripts', 'UXA', fullfile('UXA', 'Auxiliar_functions'), ...
                'Viv_Studies', 'Extra', 'Automation', 'ILA'};
    case 'qam4096'
        dirs = {fullfile('QAM_4096', 'Teo_Studies'), fullfile('QAM_4096', 'Sim_Studies'), ...
                fullfile('QAM_4096', 'scripts'), fullfile('QAM_4096', 'UXA'), 'ILA', ...
                fullfile('QAM_4096', 'UXA', 'Auxiliar_functions'), fullfile('UXA', 'Auxiliar_functions')};
end
for k = [common, dirs]
    if isfolder(fullfile(here, k{1})), addpath(fullfile(here, k{1})); end   % some folders are not part of the public repository
end
setappdata(0, 'otfs_root', here);
setappdata(0, 'otfs_mode', mode);
if strcmp(mode, 'qam4096'), setappdata(0, 'qam4096_norm', 'modulus'); end   % see QAM_4096/Teo_Studies/qam4096_scale.m
if nargout > 0, root = here; end
end
