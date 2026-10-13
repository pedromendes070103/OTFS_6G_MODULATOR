function ppm = cfo_to_ppm(cfo_hz, fc)
%CFO_TO_PPM  Express a measured carrier frequency offset as parts-per-million of the carrier.
%   ppm = cfo_to_ppm(cfo_hz, fc) returns cfo_hz/fc*1e6, i.e. the relative
%   clock error between the DAC and the analyzer implied by a blind CFO
%   estimate CFO_HZ (Hz) at carrier frequency FC (Hz). Called right after
%   the CFO grid search (true_cfo = cfo_test(idx_max), see pratic_demod.m),
%   since this ppm value is what the fractional-delay drift fit uses as its
%   prior (both impairments share the same relative oscillator error).
%
%   fc defaults to 3.5e9 (the carrier frequency used throughout this work)
%   when omitted.
    if nargin < 2 || isempty(fc), fc = 3.5e9; end
    ppm = cfo_hz / fc * 1e6;
end
