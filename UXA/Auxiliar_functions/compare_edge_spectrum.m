% COMPARE_EDGE_SPECTRUM Captured spectrum near the band edges vs the reference spectrum shaped by the RF-DAC filters.
%   Predicted spectrum = PSD of the reference waveform (pilot and data frames of the LFSR test sequence) x |H|^2 of the
%   40x interpolation chain of the RF Data Converter (coefficients of PG269, sim_interp_filter_tail_pg269.m). It is
%   compared with the PSD of the 4-QAM capture iq_pilot.mat, both normalized to their mean within +-50 MHz.
%   Result: the capture matches the prediction within 0.1 dB up to +-74 MHz (0.7-1.2 dB at +-76 MHz), so the fall of the
%   captured spectrum towards the edges comes from these filters and from the spectrum of the test sequence, which is
%   not flat (it is -1.1 dB at -74 MHz and -9.0 dB at +74 MHz before any filter).
%% Repository bootstrap
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
[~, ~, ~, ~, tx_pdd, ~, txOut_matrix] = generate_otfs_reference_signal(512, 32, 40);
fs = 153.6e6; nfft = 4096;
ref = []; for b = 1:size(txOut_matrix, 2), ref = [ref; tx_pdd(:); txOut_matrix(:, b)]; end %#ok<AGROW>
d = load(otfs_datapath('iq_pilot.mat')); y = double(d.Y(:));
[pr, f] = pwelch(ref, hanning(nfft), nfft/2, nfft, fs, 'centered');
py = pwelch(y, hanning(nfft), nfft/2, nfft, fs, 'centered');
R = sim_interp_filter_tail_pg269(); A2 = interp1(R.f, R.A.^2, f, 'linear', 'extrap');
pp = pr .* A2;                                           % predicted captured PSD
nrm = @(p) p / mean(p(abs(f) < 50e6));
pr = nrm(pr); py = nrm(py); pp = nrm(pp);
fprintf('\nLevel re in-band mean (+-1 MHz windows):\n%10s %10s %10s %10s %10s\n', 'f (MHz)', 'reference', 'predicted', 'captured', 'capt-pred');
for f0 = [-76 -74 -72 -70 -65 65 70 72 74 76] * 1e6
    m = abs(f - f0) <= 1e6;
    a = 10*log10(mean(pr(m))); b = 10*log10(mean(pp(m))); c = 10*log10(mean(py(m)));
    fprintf('%10.0f %+10.1f %+10.1f %+10.1f %+10.1f\n', f0/1e6, a, b, c, c - b);
end
