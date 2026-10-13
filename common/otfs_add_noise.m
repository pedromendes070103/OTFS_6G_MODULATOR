function [y, noisePower] = otfs_add_noise(x, snr_dB, refSignal)
%OTFS_ADD_NOISE Complex white Gaussian noise at a level set by a reference frame.
%   y = otfs_add_noise(x, snr_dB, refSignal) adds to x noise whose power is
%   mean(|refSignal|^2) / 10^(snr_dB/10).
%
%   With refSignal = x this is awgn(x, snr_dB, 'measured'). The difference
%   matters for the pilot frame: the receiver has one noise floor, set by
%   the link, so the pilot frame must receive the same noise power as the
%   data frame (refSignal = the data frame). Calling awgn(...,'measured') on
%   the pilot frame alone, as the reference OTFS example does, scales the
%   noise by the power of the pilot frame, which is M*N times lower than
%   that of a data frame for a pilot of unit amplitude (42 dB for the
%   512x32 grid): the pilot then enjoys an SNR that no link provides.
    if nargin < 3 || isempty(refSignal), refSignal = x; end
    noisePower = mean(abs(refSignal(:)).^2) / 10^(snr_dB/10);
    y = x + sqrt(noisePower/2) * (randn(size(x)) + 1i*randn(size(x)));
end
