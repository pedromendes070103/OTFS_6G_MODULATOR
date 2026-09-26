function y = fracDelay(x, tau)
%FRACDELAY Delays X by TAU samples (tau>0 delays) with an FFT phase ramp (Fourier shift theorem).
    n = numel(x);
    f = [0:ceil(n/2)-1, -floor(n/2):-1].' / n;      % cycles/sample
    y = ifft(fft(x(:)) .* exp(-1i*2*pi*f*tau));
end
