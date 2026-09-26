function root = otfs_root()
%OTFS_ROOT  Repository root folder (set by setup_otfs).
root = getappdata(0, 'otfs_root');
if isempty(root)
    root = fileparts(fileparts(mfilename('fullpath')));   % common/ is one level below the root
    setappdata(0, 'otfs_root', root);
end
end
