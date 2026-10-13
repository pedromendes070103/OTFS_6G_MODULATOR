function check_raw_amplitude()
%CHECK_RAW_AMPLITUDE Sanity check: does the captured signal's raw amplitude
%   actually scale with the nominal digital gain, or does it plateau
%   (suggesting the overflow-protection ISR silently reverted DIGITAL_GAIN
%   to the 0x6000 fallback during one of the captures)?
%
%   The gain-sweep captures (iq_gain*.mat) are NOT included in this
%   repository's data/uxa_captures/ (see data/README.md) - add them there
%   yourself to run this diagnostic.
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here

files = { ...
    'iq_pilot_gain02.mat', 0.2; 'iq_pilot_gain05.mat', 0.5; 'iq_pilot_gain07.mat', 0.7; ...
    'iq_pilot_gain10.mat', 1.0; 'iq_pilot_gain12.mat', 1.2; 'iq_pilot_gain16.mat', 1.6; ...
    'iq_pilot_gain18.mat', 1.8; 'iq_pilot_gain20.mat', 2.0};
fprintf('%-8s %-14s %-14s %-14s\n', 'Gain', 'RMS(|Y|)', 'Max(|Y|)', 'RMS/gain');
rmsVals = zeros(size(files,1),1);
for i = 1:size(files,1)
    d = load(otfs_datapath(files{i,1}));
    Y = d.Y(:);
    rmsVals(i) = rms(abs(Y));
    fprintf('%-8.2f %-14.6g %-14.6g %-14.6g\n', files{i,2}, rmsVals(i), max(abs(Y)), rmsVals(i)/files{i,2});
end
end
