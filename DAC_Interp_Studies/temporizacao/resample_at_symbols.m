function Yn = resample_at_symbols(Y, fs, ppm, tau0, varargin)
%RESAMPLE_AT_SYMBOLS Resamples a capture at the OTFS symbol instants (153.6 MS/s) with the receiver timing model.
%   Yn = RESAMPLE_AT_SYMBOLS(Y, FS, PPM, TAU0) returns the samples at t_n = (n - tau(n)) / 153.6 MHz, with
%   tau(n) = PPM*1e-6*n + TAU0 (the model of pratic_demod, in samples of 153.6 MS/s). Y is the capture at FS.
%   Options (name/value):
%     'method' - 'fft' (default): exact band-limited interpolation (FFT zero padding x4, then spline);
%                'resample': MATLAB resample(Y, 4, 1) then spline (its anti-imaging filter attenuates the band
%                edge, kept only to reproduce the first test);
%                'edgefilter': only the filter of resample(Y,4,1), sampled back at the ORIGINAL instants (no timing
%                change; control);
%     'cut'    - true: keep only |f| < 76.8 MHz before sampling (default false).
p = inputParser; addParameter(p, 'method', 'fft'); addParameter(p, 'cut', false); parse(p, varargin{:});
fsym = 153.6e6; U = 4; Y = Y(:); L0 = numel(Y);
switch p.Results.method
    case 'fft'
        F = fft(Y); n0 = numel(F); f = [0:ceil(n0/2)-1, -floor(n0/2):-1].' / n0 * fs;
        if p.Results.cut, F(abs(f) >= fsym/2) = 0; end
        h = ceil(n0/2);                                   % zero padding in the middle of the spectrum
        Fu = [F(1:h); zeros((U-1)*n0, 1); F(h+1:end)];
        Yu = ifft(Fu) * U;
    case {'resample', 'edgefilter'}
        if p.Results.cut, error('cut only with method fft'); end
        Yu = resample(Y, U, 1);
end
fu = U*fs;
if strcmp(p.Results.method, 'edgefilter')
    Yn = Yu(1:U:end); Yn = Yn(1:L0); return
end
L = floor(L0 * fsym / fs) - 4; n = (0:L-1).';
tau = ppm*1e-6*n + tau0;
idx = (n - tau) / fsym * fu + 1;
ok = idx >= 1 & idx <= numel(Yu);
Yn = zeros(L, 1);
Yn(ok) = interp1((1:numel(Yu)).', Yu, idx(ok), 'spline');
end
