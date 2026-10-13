function [lp, vp, thr] = otfs_detect_taps(Hdd)
%OTFS_DETECT_TAPS Delay-Doppler bins of the pilot response kept as channel taps.
%   [lp, vp] = otfs_detect_taps(Hdd) returns the row/column indices of the
%   bins of Hdd above a threshold that is the larger of
%     - 5% of the strongest bin (the criterion of the reference example), and
%     - 4 standard deviations of the noise in the grid.
%   The noise level is estimated from the median of |Hdd|^2, which the few
%   channel taps do not affect (for complex Gaussian noise of power s2 the
%   median of |.|^2 is s2*ln 2). At high SNR the 5% rule is the active one;
%   at low SNR the noise term prevents noise bins from being taken as paths
%   (4 sigma leaves about 0.002 false taps per 512x32 grid). The strongest
%   bin is always kept.
    mag = abs(Hdd);
    sigma = sqrt(median(mag(:).^2) / log(2));
    thr = max(0.05 * max(mag(:)), 4 * sigma);
    [lp, vp] = find(mag >= thr);
    if isempty(lp)
        [~, i] = max(mag(:)); [lp, vp] = ind2sub(size(Hdd), i);
    end
end
