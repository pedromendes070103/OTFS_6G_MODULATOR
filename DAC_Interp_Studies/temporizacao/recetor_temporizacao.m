function out = recetor_temporizacao(Y, fs, varargin)
%RECETOR_TEMPORIZACAO OTFS receiver with the timing corrected by resampling the whole capture at the symbol instants.
%   OUT = RECETOR_TEMPORIZACAO(Y, FS) demodulates the UXA capture Y (complex baseband, sample rate FS in Hz,
%   153.6e6 or higher, for example 192e6 or 200e6) with the receiver of the thesis (pd_copy.m, a copy of
%   pratic_demod.m that does not export figures):
%     1. timing estimate: the capture (resampled to 153.6 MS/s if FS is different) goes through the receiver as it
%        is, which estimates the clock drift (ppm) and the initial delay (tau0) from the pilot frames only;
%     2. refinement ('refine', default true): the capture is resampled at the symbol instants with that model, the
%        residual drift and offset are estimated again from the pilots of the resampled capture (fit started from a
%        drift of 0, since the drift has already been removed) and added to the first estimate;
%     3. the ORIGINAL capture is resampled ONCE, at the symbol instants t_n = (n - tau(n)) / 153.6 MHz, with
%        tau(n) = ppm*1e-6*n + tau0 and an exact band-limited interpolator (FFT), and demodulated with the per-block
%        fractional-delay correction OFF.
%   Without the refinement, the small error of the first drift estimate (about 0.01 ppm) makes the delay drift by a
%   fraction of a sample along a 10 ms capture, and the EVM of the short channel models (1 and 4 taps) grows along
%   the capture; the two-sided model absorbs it. One refinement is enough: a second one estimates 0.000 ppm.
%   Options (name/value):
%     'model'  - 'bilateral' (default): taps -20..39 around the pilot; '4taps': taps 0..3; '1tap': main tap only.
%     'cut'    - true: keep only |f| < 76.8 MHz in the resampling (for captures wider than 153.6 MS/s). Default false.
%     'refine' - true (default) / false: second timing estimate on the resampled capture.
%     'mod'    - '4qam' (default, pd_copy.m) or '4096' (pd4096_copy.m, copy of QAM_4096/UXA/pratic_demod.m).
%   OUT has the per-block EVM (out.evm), bit errors (out.err, out.bits) and the timing estimate (out.ppm, out.tau0,
%   out.ppm1/out.tau01 of the first estimate).
%
%   Results (October 2026, captures with the PL interpolation filter, UXA attenuation 0 dB, 192 MS/s with an IF
%   bandwidth of 153.6 MHz, 'cut' true): see DAC_Interp_Studies/thesis_figs/gen_thesis_figs_v3c.log.
p = inputParser; addParameter(p, 'model', 'bilateral'); addParameter(p, 'cut', false); addParameter(p, 'mod', '4qam');
addParameter(p, 'refine', true);
parse(p, varargin{:});
if strcmp(p.Results.mod, '4096'), rp = @run_pd4096; else, rp = @run_pd; end
fsym = 153.6e6; Y = double(Y(:));
here = fileparts(mfilename('fullpath')); addpath(fileparts(here));   % run_pd.m and pd_copy.m are in the parent folder

% 1. timing estimate with the receiver as it is
if abs(fs - fsym) > 1
    [a, b] = rat(fsym / fs); Ya = resample(Y, a, b);
else
    Ya = Y;
end
r1 = rp(Ya, 7, [20 39], true);
ppm = r1.ppm; tau0 = r1.tau0;

% 2. refinement on the resampled capture (its sample n is already at the symbol instant n)
if p.Results.refine
    addpath(here); addpath(fileparts(here));                      % the receiver (setup_otfs) resets the path
    Y1 = resample_at_symbols(Y, fs, ppm, tau0, 'method', 'fft', 'cut', p.Results.cut);
    rr = rp(Y1, 7, [20 39], true, true);
    ppm = ppm + rr.ppm; tau0 = tau0 + rr.tau0;
end

% 3. one resampling of the original capture at the symbol instants, then demodulation without per-block correction
addpath(here); addpath(fileparts(here));
Yn = resample_at_symbols(Y, fs, ppm, tau0, 'method', 'fft', 'cut', p.Results.cut);
switch p.Results.model
    case 'bilateral', out = rp(Yn, 7, [20 39], false);
    case '4taps',     out = rp(Yn, 4, [], false);
    case '1tap',      out = rp(Yn, 1, [], false);
    otherwise, error('model must be ''bilateral'', ''4taps'' or ''1tap''');
end
out.ppm = ppm; out.tau0 = tau0; out.ppm1 = r1.ppm; out.tau01 = r1.tau0;
out.pass1 = r1;
fprintf('recetor_temporizacao (%s): EVM %.2f%% (worst block %.2f%%), %d errors in %d bits, drift %+.4f ppm (first estimate %+.4f)\n', ...
    p.Results.model, mean(out.evm), max(out.evm), out.err, out.bits, out.ppm, r1.ppm);
end
