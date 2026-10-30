function maxfreq_768()
%MAXFREQ_768 Capture of the 768 MSps build (modulator 96 MHz, Interp2x v3c to 1536 MSps, RF-DAC 4x, NCO 1.72 GHz), UXA at
%   960 MS/s with the IF bandwidth at 768 MHz, attenuation 0 dB, with the receiver of the thesis: timing estimated from
%   the pilots, refined once, one resampling at the symbol instants with the cut at +-384 MHz, then 1 tap, 4 taps, the
%   two-sided model -20..39 and a wider one -40..80. Reports the in-situ SNR (guard samples). Temporary copies of
%   pd_copy.m and resample_at_symbols.m with the symbol rate 768 MSps and the carrier 1.72 GHz (the repository files
%   are not changed). Log: maxfreq_768.log.
here = fileparts(mfilename('fullpath')); rep = fileparts(here);
diary(fullfile(here, 'maxfreq_768.log')); diary on
tmp = fullfile(tempdir, 'maxfreq_rx768'); if ~isfolder(tmp), mkdir(tmp); end
t = fileread(fullfile(rep, 'pd_copy.m'));
rp = {'blockToAnalyze = 1;', 'if ~exist(''blockToAnalyze'', ''var''), blockToAnalyze = 1; end';
      'num_max_tramas_teste RUNS drift_prior_zero;', 'num_max_tramas_teste RUNS drift_prior_zero blockToAnalyze;';
      'Fs = 153.6e6;', 'Fs = 768e6;'; 'limiar_pico = 0.4;', 'limiar_pico = 0.25;';
      'cfo_test = -3500:1:-1000;', 'cfo_test = -6000:2:6000;'; 'fc_carrier = 3.5e9;', 'fc_carrier = 1.72e9;'};
for k = 1:size(rp, 1)
    assert(contains(t, rp{k, 1}), 'pd_copy.m: "%s" not found', rp{k, 1}); t = strrep(t, rp{k, 1}, rp{k, 2});
end
fid = fopen(fullfile(tmp, 'pd_copy_mf768.m'), 'w'); fwrite(fid, t); fclose(fid);
t = fileread(fullfile(here, 'resample_at_symbols.m'));
t = strrep(t, 'function Yn = resample_at_symbols(', 'function Yn = resample_at_symbols_mf768(');
assert(contains(t, 'fsym = 153.6e6;')); t = strrep(t, 'fsym = 153.6e6;', 'fsym = 768e6;');
fid = fopen(fullfile(tmp, 'resample_at_symbols_mf768.m'), 'w'); fwrite(fid, t); fclose(fid);
addpath(tmp); rehash;
f = 'C:\OTFS_Repo\captures_interp\V3C\SESSAO_2026-10-30\4_QAM_MAX_FREQ\iq_768.mat';
fs = 960e6; fsym = 768e6; ncyc = 2.2 * 2 * 17664 * 31;   % about 2.2 cycles of the 31 blocks, in symbols
S = load(f); Y = double(S.Y); Y = Y(:);
Y = Y(1:min(end, round(ncyc * fs / fsym)));
[a, b] = rat(fsym / fs); Ya = resample(Y, a, b);
blk = 1;
try, r1 = rx(Ya, 7, [20 39], true, blk, false); catch, blk = 2; r1 = rx(Ya, 7, [20 39], true, blk, false); end
Y1 = resample_at_symbols_mf768(Y, fs, r1.ppm, r1.tau0, 'method', 'fft', 'cut', true);
rr = rx(Y1, 7, [20 39], true, blk, true);
ppm = r1.ppm + rr.ppm; tau0 = r1.tau0 + rr.tau0;
fprintf('RESULT timing: first %+.4f ppm, refinement %+.4f ppm %+.4f samples, final %+.4f ppm, CFO %.1f Hz\n', r1.ppm, rr.ppm, rr.tau0, ppm, r1.cfo);
Yn = resample_at_symbols_mf768(Y, fs, ppm, tau0, 'method', 'fft', 'cut', true);
M = {'1 tap', 1, []; '4 taps', 4, []; 'two-sided', 7, [20 39]; 'wide', 7, [40 80]};
for m = 1:size(M, 1)
    o = rx(Yn, M{m, 2}, M{m, 3}, false, blk, false);
    fprintf('RESULT %-9s | EVM %.2f%% (min %.2f, max %.2f) | BER %.2e (%d of %d) | blocks %d | in-situ SNR %.1f dB (%.2f%%)\n', ...
        M{m, 1}, mean(o.evm), min(o.evm), max(o.evm), o.err / o.bits, o.err, o.bits, numel(o.evm), o.snr, 100 * 10^(-o.snr/20));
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
evalc('pd_copy_mf768');
out.evm = hist_evm(1:blocos_processados); out.err = total_erros; out.bits = total_bits;
out.ppm = frac_ppm; out.tau0 = frac_tau0; out.cfo = true_cfo; out.snr = -10*log10(n0_real);
close all force; drawnow;
end
