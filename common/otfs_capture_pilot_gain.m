function g = otfs_capture_pilot_gain(fname)
%OTFS_CAPTURE_PILOT_GAIN  Pilot amplitude of a capture: 16 for the design, 1 for the earlier build.
%   g = otfs_capture_pilot_gain('iq_pilot.mat')    -> 16 (otfs_pilot_gain)
%   g = otfs_capture_pilot_gain('iq_start.mat')    -> 1  (file kept in data/uxa_captures/legacy_unit_pilot)
%   FNAME is a file name looked up with otfs_datapath, or a full path. The captures of the earlier build,
%   whose pilot had unit amplitude, are recognized by the folder they are stored in.
if isfile(fname), p = fname; else, p = otfs_datapath(fname); end
if contains(strrep(p, '\', '/'), '/legacy_unit_pilot/'), g = 1; else, g = otfs_pilot_gain(); end
end
