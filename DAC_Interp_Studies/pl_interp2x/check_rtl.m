function check_rtl()
%CHECK_RTL Compares tb_rtl_out.hex (simulation of pl_interp2x) with tb_golden.hex (MATLAB model), sample by sample.
here = fileparts(mfilename('fullpath'));
g = read_words(fullfile(here, 'tb_golden.hex'));
r = read_words(fullfile(here, 'tb_rtl_out.hex'));
% the RTL output starts with zeros (filter latency): find the offset that aligns it with the golden stream
best = -1; bestErr = inf;
for off = 0:numel(r) - numel(g)
    e = nnz(r(off + (1:numel(g))) ~= g);
    if e < bestErr, bestErr = e; best = off; end
    if e == 0, break; end
end
fprintf('golden samples %d, RTL samples %d, offset %d samples, mismatches %d\n', numel(g), numel(r), best, bestErr);
if bestErr > 0
    d = r(best + (1:numel(g))) - g; k = find(d ~= 0, 5);
    fprintf('first mismatches at %s, max |diff| %g\n', mat2str(k.'), max(abs(d)));
end
end

function z = read_words(fname)
t = strtrim(readlines(fname)); t = t(t ~= "");
z = zeros(8*numel(t), 1);
for k = 1:numel(t)
    s = char(t(k));
    for l = 0:7
        c0 = (7 - l)*8 + 1;
        q = double(typecast(uint16(hex2dec(s(c0:c0+3))), 'int16'));
        i = double(typecast(uint16(hex2dec(s(c0+4:c0+7))), 'int16'));
        z(8*(k-1) + l + 1) = i + 1i*q;
    end
end
end
