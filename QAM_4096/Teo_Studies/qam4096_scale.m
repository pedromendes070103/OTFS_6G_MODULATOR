function s = qam4096_scale(norm)
%QAM4096_SCALE Scale factor applied to the 4096-QAM constellation (levels +-1, +-3, ..., +-63 per component).
%   s = qam4096_scale()          scale of the current normalization (set by qam4096_set_norm, 'modulus' by default)
%   s = qam4096_scale('modulus') normalization by the modulus of the corner point, 1/(63*sqrt(2)): every symbol has
%                                modulus <= 1 and components <= 0.7071, as in the 4-QAM mapper. The nodes of each
%                                stage of the 32-point IFFT then stay within the growth allowed by the scaling
%                                schedule for any data, as in 4-QAM, so the internal overflow cannot occur.
%   s = qam4096_scale('peak')    earlier normalization by the peak of each component, (1-2^-15)/63: corner components
%                                at the top of fix16_15, corner modulus 1.414. Used by the builds captured up to
%                                2026-10-16 (iq_4096_*.mat, iq_gain4096_*.mat), whose 4096-QAM IFFT could overflow.
%   The mapper ROM (scripts/main_calc.m), the reference signal (Teo_Studies/generate_otfs_reference_signal.m) and the
%   demodulation scripts all take the scale from here.
if nargin < 1 || isempty(norm)
    norm = getappdata(0, 'qam4096_norm');
    if isempty(norm), norm = 'modulus'; end
end
switch lower(norm)
    case 'modulus', s = 1 / (63 * sqrt(2));
    case 'peak',    s = (1 - 2^-15) / 63;
    otherwise, error('qam4096_scale:norm', 'Unknown normalization "%s". Use ''modulus'' or ''peak''.', norm);
end
end
