function maxfreq_check7()
%MAXFREQ_CHECK7 Captures of the 1024 MSps build (modulator 128 MHz, Interp2x v3c to 2048 MSps, RF-DAC 3x, NCO 1.72 GHz),
%   final captures iq_1250new*.mat in C:\OTFS_Repo\captures_interp\V3C\4_QAM_MAX_FREQ (UXA at 1.25 GS/s, IF bandwidth
%   1000 MHz, attenuation 0 dB),
%   with the receiver of the thesis (as gen_thesis_figs_v3c.m): timing estimated from the pilots, refined once on the
%   resampled capture, one resampling at the symbol instants with the cut at +-512 MHz, then 1 tap, 4 taps, the
%   two-sided model -20..39 and a wider one -40..80. Reports the in-situ SNR (guard samples). Temporary copies of
%   pd_copy.m and resample_at_symbols.m with the symbol rate 1024 MSps and the carrier 1.72 GHz (the repository files
%   are not changed). Log: maxfreq_check7.log.
here = fileparts(mfilename('fullpath')); rep = fileparts(here);
diary(fullfile(here, 'maxfreq_check7.log')); diary on
tmp = fullfile(tempdir, 'maxfreq_rx7'); if ~isfolder(tmp), mkdir(tmp); end
t = fileread(fullfile(rep, 'pd_copy.m'));
rp = {'blockToAnalyze = 1;', 'if ~exist(''blockToAnalyze'', ''var''), blockToAnalyze = 1; end';
      'num_max_tramas_teste RUNS drift_prior_zero;', 'num_max_tramas_teste RUNS drift_prior_zero blockToAnalyze;';
      'Fs = 153.6e6;', 'Fs = 1024e6;'; 'limiar_pico = 0.4;', 'limiar_pico = 0.25;';
      'cfo_test = -3500:1:-1000;', 'cfo_test = -6000:2:6000;'; 'fc_carrier = 3.5e9;', 'fc_carrier = 1.72e9;'};
for k = 1:size(rp, 1)
    assert(contains(t, rp{k, 1}), 'pd_copy.m: "%s" not found', rp{k, 1}); t = strrep(t, rp{k, 1}, rp{k, 2});
end
fid = fopen(fullfile(tmp, 'pd_copy_mf7.m'), 'w'); fwrite(fid, t); fclose(fid);
t = fileread(fullfile(here, 'resample_at_symbols.m'));
t = strrep(t, 'function Yn = resample_at_symbols(', 'function Yn = resample_at_symbols_mf(');
assert(contains(t, 'fsym = 153.6e6;')); t = strrep(t, 'fsym = 153.6e6;', 'fsym = 1024e6;');
fid = fopen(fullfile(tmp, 'resample_at_symbols_mf.m'), 'w'); fwrite(fid, t); fclose(fid);
addpath(tmp); rehash;
d = 'C:\OTFS_Repo\captures_interp\V3C\4_QAM_MAX_FREQ\';
caps = {'iq_1250newg15.mat', 'g1.5'; 'iq_1250newg2.mat', 'g2'};
fs = 1250e6; fsym = 1024e6; ncyc = 2.2 * 2 * 17664 * 31;   % about 2.2 cycles of the 31 blocks, in symbols
for k = 1:size(caps, 1)
    S = load([d caps{k, 1}]); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
    Y = Y(1:min(end, round(ncyc * fs / fsym))); tag = sprintf('%s (%s)', caps{k, 1}, caps{k, 2});
    [a, b] = rat(fsym / fs); Ya = resample(Y, a, b);
    blk = 1;
    try, r1 = rx(Ya, 7, [20 39], true, blk, false); catch, blk = 2; r1 = rx(Ya, 7, [20 39], true, blk, false); end
    Y1 = resample_at_symbols_mf(Y, fs, r1.ppm, r1.tau0, 'method', 'fft', 'cut', true);
    rr = rx(Y1, 7, [20 39], true, blk, true);
    ppm = r1.ppm + rr.ppm; tau0 = r1.tau0 + rr.tau0;
    fprintf('RESULT %s | timing: first %+.4f ppm, refinement %+.4f ppm %+.4f samples, final %+.4f ppm\n', tag, r1.ppm, rr.ppm, rr.tau0, ppm);
    Yn = resample_at_symbols_mf(Y, fs, ppm, tau0, 'method', 'fft', 'cut', true);
    M = {'1 tap', 1, []; '4 taps', 4, []; 'two-sided', 7, [20 39]; 'wide', 7, [40 80]};
    for m = 1:size(M, 1)
        o = rx(Yn, M{m, 2}, M{m, 3}, false, blk, false);
        fprintf('RESULT %s | %-9s | EVM %.2f%% (min %.2f, max %.2f) | BER %.2e (%d of %d) | blocks %d | in-situ SNR %.1f dB (%.2f%%)\n', ...
            tag, M{m, 1}, mean(o.evm), min(o.evm), max(o.evm), o.err / o.bits, o.err, o.bits, numel(o.evm), o.snr, 100 * 10^(-o.snr/20));
    end
end
diary off
    function o = rx(Y, K_taps, two_sided_taps, apply_frac_delay_correction, blockToAnalyze, drift_prior_zero)
        addpath(rep); addpath(here); addpath(tmp);
        o = runscript(Y, K_taps, two_sided_taps, apply_frac_delay_correction, blockToAnalyze, drift_prior_zero);
    end
end
function out = runscript(Y, K_taps, two_sided_taps, apply_frac_delay_correction, blockToAnalyze, drift_prior_zero) %#ok<INUSD>
pilot_gain = 16; %#ok<NASGU>
set(0, 'DefaultFigureVisible', 'off');
evalc('pd_copy_mf7');
out.evm = hist_evm(1:blocos_processados); out.err = total_erros; out.bits = total_bits;
out.ppm = frac_ppm; out.tau0 = frac_tau0; out.cfo = true_cfo; out.snr = -10*log10(n0_real);
close all force; drawnow;
end
