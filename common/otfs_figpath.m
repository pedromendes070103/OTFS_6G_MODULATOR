function p = otfs_figpath(area, fname)
%OTFS_FIGPATH  Full path for an output figure/table, creating the folder.
%   p = otfs_figpath('reference_model', 'PSD_teo.pdf')
%   returns <root>/figures/<mode>/reference_model/PSD_teo.pdf
%
%   <mode> is the mode selected with setup_otfs ('qam4' or 'qam4096'). Areas used
%   in this repository: reference_model, simulink, uxa, uxa_thesis, uxa_diagnostics,
%   vivado, ila, tables.
mode = getappdata(0, 'otfs_mode');
if isempty(mode), mode = 'qam4'; end
folder = fullfile(otfs_root(), 'figures', mode, area);
if ~isfolder(folder), mkdir(folder); end
p = fullfile(folder, fname);
end
