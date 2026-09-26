function [y, fd_instantaneo, t] = apply_dynamic_doppler(x, fsamp, fc, H, t_offset)
%APPLY_DYNAMIC_DOPPLER Apply a continuously time-varying LEO Doppler shift
%   [Y, FD, T] = APPLY_DYNAMIC_DOPPLER(X, FSAMP, FC, H, T_OFFSET) shifts the
%   baseband signal X (a vector sampled at FSAMP Hz) by the instantaneous
%   Doppler frequency of a satellite pass (see leo_doppler_profile), at
%   carrier frequency FC (Hz) and satellite altitude H (m).
%
%   Unlike a static per-path Doppler (a single fixed frequency applied to
%   the whole signal, as used by the other Teo_Studies channel models),
%   this models the Doppler *drift* across the signal duration: it can
%   rise, cross zero at the point of closest approach (zenith), and fall,
%   depending on where X falls within the pass.
%
%   T_OFFSET (s) places the start of X relative to the zenith crossing
%   (t=0). Use T_OFFSET=0 to center X on the point of closest approach,
%   where the Doppler *rate* (and therefore the within-frame drift) is
%   largest; use a negative T_OFFSET to start earlier in the pass.
%
%   FD_INSTANTANEO is the instantaneous Doppler shift (Hz) applied, and T
%   is the matching time vector (s), both the same length as X.
%
%   See also leo_doppler_profile.

    x = x(:);
    t = t_offset + (0:numel(x)-1).' / fsamp;

    fd_instantaneo = leo_doppler_profile(fc, H, t);

    % Accumulate the instantaneous frequency into phase (discrete integral of
    % frequency over time) - a per-sample phase of just fd(t)*dt would not
    % represent an actual frequency shift, since dt is minuscule at RF sample rates.
    dt = 1 / fsamp;
    phase = 2*pi * cumsum(fd_instantaneo) * dt;

    y = x .* exp(1j*phase);
end
