function [fd, T_orbit] = leo_doppler_profile(fc, H, t)
%LEO_DOPPLER_PROFILE Instantaneous LEO Doppler shift over a satellite pass
%   [FD, T_ORBIT] = LEO_DOPPLER_PROFILE(FC, H, T) returns the instantaneous
%   Doppler shift FD (Hz) at carrier frequency FC (Hz), for a satellite in
%   a circular orbit at altitude H (m) above the Earth, as seen by a
%   ground station directly below the orbital plane. T is a vector of
%   time instants (s), with T=0 at the point of closest approach
%   (zenith crossing, where the Doppler shift crosses zero).
%
%   T_ORBIT is the orbital period (s), returned for convenience (e.g. to
%   size a visualization window around the pass).
%
%   This is the same astrodynamic slant-range model used (and previously
%   duplicated) across several Teo_Studies scripts: circular orbital
%   velocity from Earth's standard gravitational parameter, slant range
%   via the law of cosines, and Doppler from the radial-velocity
%   component of that range.
%
%   See also apply_dynamic_doppler.

    GM_earth = 3.986004418e14; % Earth standard gravitational parameter (m^3/s^2)
    RE = 6371e3;               % Earth radius (m)
    c  = 299792458;            % Speed of light (m/s)

    R = RE; % Ground station at sea level
    v_sat = sqrt(GM_earth / (R + H));  % Circular orbital velocity (m/s)
    T_orbit = (2*pi*(R + H)) / v_sat;  % Orbital period (s)

    t = t(:);
    theta_t = (2*pi/T_orbit) * t;
    SU = sqrt(R^2 + (R+H)^2 - 2*R*(R+H) .* cos(theta_t)); % Slant range (m)

    omega = 2*pi / T_orbit;
    v_radial = (R * (R+H) * sin(theta_t) * omega) ./ SU;  % Radial velocity (m/s)

    fd = -(fc/c) * v_radial; % Instantaneous Doppler shift (Hz)
end
