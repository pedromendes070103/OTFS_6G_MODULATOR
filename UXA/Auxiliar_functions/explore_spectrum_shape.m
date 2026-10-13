function explore_spectrum_shape()
%EXPLORE_SPECTRUM_SHAPE Why the 4-QAM spectrum is comb-like and the 4096-QAM one looks flat.
%   Both waveforms have the same zero-padding and the same pilot frames, so the frame structure cannot be the
%   reason. For each modulation this script computes, from the reference waveform alone:
%     - the ripple of the in-band PSD of the transmitted sequence (pilot and data frames);
%     - the same ripple when the data symbols are replaced by independent random symbols of the same alphabet,
%       keeping the zero-padding and the pilot frames;
%     - the correlation between symbols along the delay axis (the direction in which the 8 lanes are filled).
%   Result: with random symbols the PSD is flat within about 2 dB in both cases. The comb of 4-QAM comes from
%   the test data: consecutive 16-bit words of its LFSR differ by a one-bit shift, so each symbol is correlated
%   with those 8 and 9 positions later (about 0.4), which shapes the spectrum with a period of about Fs/8.5.
%   The 96-bit LFSR of 4096-QAM gives uncorrelated symbols; its PSD only has a fine structure of a few dB,
%   narrower than the resolution bandwidth of the analyzer (3 MHz), so the trace looks flat.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here);
M = 512; N = 32; padLen = 40; Fs = 153.6e6; L = (M+padLen)*N; rbw = 3e6;
modes = {'qam4', 'qam4096'};
FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig = figure('Color', 'w', 'Position', [100, 100, 900, 380]); tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
for im = 1:2
    setup_otfs(modes{im});
    if im == 1, [B, ~, nb, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen);
    else, [B, ~, nb, ~, ~, pil, ~, tx] = generate_otfs_reference_signal(M, N, padLen); end
    s = zeros(2*L*nb, 1); sr = s; A = unique(B(:));
    for b = 1:nb
        s((2*b-2)*L+(1:L)) = pil; s((2*b-1)*L+(1:L)) = tx(:, b);
        y = [ifft(A(randi(numel(A), M, N)), [], 2); zeros(padLen, N)];
        sr((2*b-2)*L+(1:L)) = pil; sr((2*b-1)*L+(1:L)) = y(:);
    end
    nw = 2^nextpow2(round(1.5*Fs/rbw));                     % window whose resolution is close to the analyzer RBW
    [P, f]  = pwelch(s,  hann(nw), nw/2, 4096, Fs, 'centered');
    [Pr, ~] = pwelch(sr, hann(nw), nw/2, 4096, Fs, 'centered');
    [Pf, ff] = pwelch(s, hann(8192), 4096, 8192, Fs, 'centered');   % fine resolution, to see the line structure
    in = abs(f) < 60e6; rip = @(p) max(10*log10(p(in))) - min(10*log10(p(in)));
    c = zeros(1, 17);
    for lag = 0:16, a = B(1:M-lag, :, :); bb = B(1+lag:M, :, :); c(lag+1) = abs(mean(a(:).*conj(bb(:)))) / mean(abs(B(:)).^2); end
    [~, loc] = findpeaks(10*log10(Pf(abs(ff) < 60e6)), 'MinPeakProminence', 3); fin = ff(abs(ff) < 60e6);
    fprintf('\n=== %s ===\n', modes{im});
    fprintf('In-band PSD ripple at a resolution of about %.1f MHz: reference data %.1f dB | random data, same ZP and pilot %.1f dB\n', 1.5*Fs/nw/1e6, rip(P), rip(Pr));
    fprintf('Symbol correlation along the delay axis, lags 1 to 16: %s\n', num2str(c(2:end), '%.2f '));
    fprintf('Fine structure (resolution %.0f kHz): %d lines in 120 MHz, mean spacing %.2f MHz\n', 1.5*Fs/8192/1e3, numel(loc), mean(diff(fin(loc)))/1e6);
    nexttile; plot(f/1e6, 10*log10(P/max(P)), 'Color', [0 0.2 0.5], 'LineWidth', 1.5); hold on;
    plot(f/1e6, 10*log10(Pr/max(P)), 'Color', [0.85 0.33 0.1], 'LineWidth', 1); grid on; xlim([-90 90]); ylim([-40 5]);
    xlabel('Frequency [MHz]'); if im == 1, ylabel('Normalized PSD [dB]'); end
    title(strrep(modes{im}, 'qam', '') + "-QAM", 'FontWeight', 'normal');
    if im == 2, legend('LFSR data (reference)', 'Random data', 'Location', 'south'); end
end
setup_otfs('qam4');
exportgraphics(fig, otfs_figpath('uxa_diagnostics', 'spectrum_shape_lfsr_vs_random.pdf'), 'ContentType', 'vector');
end
