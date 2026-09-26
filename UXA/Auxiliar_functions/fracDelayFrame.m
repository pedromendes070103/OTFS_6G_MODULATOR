function y = fracDelayFrame(x, startIdx, L, tau)
%FRACDELAYFRAME L samples of X starting at STARTIDX, delayed by TAU samples (TAU may be fractional).
    if tau == 0
        y = x(startIdx : startIdx + L - 1);
        return;
    end
    m = 64;   % margin so the circular FFT shift does not wrap inside the frame
    lo = max(1, startIdx - m);
    hi = min(numel(x), startIdx + L - 1 + m);
    s = fracDelay(x(lo:hi), tau);
    off = startIdx - lo;
    y = s(off + 1 : off + L);
end
