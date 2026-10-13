function sim_interp_filter_tail()
%SIM_INTERP_FILTER_TAIL Tail expected from an interpolation filter flat over 80% of the input band.
%   The OTFS waveform fills the whole input band of the DAC (153.6 MHz at
%   153.6 MSps), while the interpolation filters of the RF Data Converter
%   are flat over 80% of it (PG269). This models one such 2x stage with a
%   generic equiripple design (not the actual coefficients of the device),
%   followed by a receiver that keeps only +-fs/2 and samples at the input
%   rate again, and prints the equivalent channel at that rate: a symmetric
%   tail of alternating sign at about -30 dB, decaying by ~1 dB per tap,
%   which is what explore_channel_tail.m measures on the captures.
for As = [60 89]
    f = [0 0.4 0.6 1]; a = [1 1 0 0];                        % passband edge 0.8*(fs_in/2) at the 2x rate
    dev = [10^(-0.001/20) 10^(-As/20)];
    [n, fo, ao, w] = firpmord([0.4 0.6], [1 0], [1-dev(1) dev(2)]);
    n = n + mod(n,2); h = firpm(n, fo, ao, w); h = h / sum(h);
    Nf = 2^16; H = fft(h, Nf); fr = (0:Nf-1)/Nf;              % normalized to the 2x rate
    Hb = H; Hb(fr > 0.25 & fr < 0.75) = 0;                    % receiver keeps only +-fs_in/2
    c = ifft(Hb) ; c = circshift(c, -n/2);                    % centre on the main tap
    ceq = c(1:2:end);                                          % back to the input rate
    idx = @(k) mod(k, Nf/2) + 1; k = -8:8; v = ceq(idx(k)) / ceq(1);
    fprintf('Stopband %d dB, %d taps: equivalent taps (dB rel. peak) at delays -8..8:\n', As, n+1);
    fprintf('%7.1f', 20*log10(abs(v) + 1e-12)); fprintf('\n signs: '); fprintf('%s ', char(43 + 2*(real(v) < 0)));
    fprintf('\n energy outside the main tap: %.3f%% (-> EVM %.2f%% with a 1-tap equalizer); outside delays 0..3: %.3f%%\n', ...
        100*(sum(abs(ceq).^2)/abs(ceq(1))^2 - 1), 100*sqrt(sum(abs(ceq).^2)/abs(ceq(1))^2 - 1), ...
        100*(sum(abs(ceq).^2) - sum(abs(ceq(idx(0:3))).^2))/abs(ceq(1))^2);
    fprintf(' response at the band edge: %.1f dB at 0.9*fs/2, %.1f dB at 0.96*fs/2, %.1f dB at fs/2\n', ...
        20*log10(abs(H(round(0.225*Nf)+1))), 20*log10(abs(H(round(0.24*Nf)+1))), 20*log10(abs(H(round(0.25*Nf)+1))));
end
end
