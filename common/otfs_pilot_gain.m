function g = otfs_pilot_gain()
%OTFS_PILOT_GAIN Amplitude of the pilot symbol relative to a data symbol.
%   The pilot frame is a single delay-Doppler impulse. With the amplitude of
%   a data symbol it has the SNR of one data symbol, which is not enough to
%   estimate a multipath channel at the operating SNR (18 dB): the weaker
%   paths fall below the noise. The modulator therefore shifts the pilot
%   frame left by 4 bits at the DAC output stage (x16, +24.1 dB), the
%   largest power of two that fits the fixed-point range with the digital
%   gain of 1.5 (pilot peak about 0.53).
    g = 16;
end
