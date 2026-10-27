function timing_iteration_test()
%TIMING_ITERATION_TEST Does a second timing iteration remove the growth of the EVM along the capture?
%   With one resampling at the symbol instants (drift and offset from pass 1), the EVM of the short channel models
%   (1 and 4 taps) grows along the 4-QAM capture at 192 MS/s, while the two-sided model stays flat: a residual delay
%   that grows with time. Here the delay model is estimated again on the resampled capture (pass 1 of the receiver
%   on it), the residual drift and offset are added to the first ones, and the ORIGINAL capture is resampled once
%   with the refined model. Prints the EVM per block (first, last, mean) for 1 tap, 4 taps and two-sided, before
%   and after the refinement. Same receiver copies as gen_thesis_figs_v3c.m.
here = fileparts(mfilename('fullpath')); di = fileparts(here); tp = fullfile(di, 'temporizacao');
addpath(di); addpath(tp); addpath(here);
diary(fullfile(here, 'timing_iteration_test.log')); diary on
caps = {'4qam', 'C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\4_QAM\iq_192.mat'; '4096', 'C:\OTFS_Repo\captures_interp\V3C\ATEN0DB\4096_QAM\iq_192.mat'};
for c = 1:size(caps, 1)
    md = caps{c, 1}; fs = 192e6;
    S = load(caps{c, 2}); fn = fieldnames(S); Y = double(S.(fn{1})); Y = Y(:);
    r1 = rx(md, resample(Y, 4, 5), 7, [20 39], true);
    ppm = r1.ppm; tau0 = r1.tau0;
    for it = 1:2
        addpath(di); addpath(tp); addpath(here);
        Yn = resample_at_symbols(Y, fs, ppm, tau0, 'method', 'fft', 'cut', true);
        for m = {'1 tap', 1, []; '4 taps', 4, []; 'two-sided', 7, [20 39]}.'
            o = rx(md, Yn, m{2}, m{3}, false);
            fprintf('RESULT %s iteration %d | %-9s | EVM mean %.2f%% | first 3 blocks %.2f%% | last 3 blocks %.2f%% | BER %.2e\n', ...
                md, it, m{1}, mean(o.evm), mean(o.evm(1:3)), mean(o.evm(end-2:end)), o.err/o.bits);
        end
        % residual delay model on the resampled capture (whose sample n is at the symbol instant n). The prior of the
        % drift is zero here: the CFO is still in the capture, but its drift has already been removed.
        rr = rx(md, Yn, 7, [20 39], true, '_r');
        fprintf('RESULT %s iteration %d | residual drift %+.4f ppm, residual offset %+.4f samples (rms %.4f)\n', md, it, rr.ppm, rr.tau0, rr.fd.rmsRes);
        ppm = ppm + rr.ppm; tau0 = tau0 + rr.tau0;
    end
end
diary off
close all force
end

function o = rx(md, Y, K, ts, frac, sfx)
if nargin < 6, sfx = '_f'; end
tmp = fullfile(tempdir, 'thesis_figs_v3c_rx'); addpath(tmp);
for f = {'pd_copy', 'pd4096_copy'}                         % copies with a zero prior for the residual drift
    dst = fullfile(tmp, [f{1} '_r.m']);
    if ~isfile(dst)
        t = fileread(fullfile(tmp, [f{1} '_f.m'])); t = strrep(t, 'cfo_to_ppm(true_cfo, fc_carrier)', '0');
        fid = fopen(dst, 'w'); fwrite(fid, t); fclose(fid); rehash;
    end
end
o = runscript_t(md, Y, K, ts, frac, sfx);
end

function out = runscript_t(md, Y, K_taps, two_sided_taps, apply_frac_delay_correction, sfx) %#ok<INUSD>
pilot_gain = 16; %#ok<NASGU>
if strcmp(md, '4096'), scr = ['pd4096_copy' sfx]; else, scr = ['pd_copy' sfx]; end
set(0, 'DefaultFigureVisible', 'off');
evalc(scr);
nb = blocos_processados;
out.evm = hist_evm(1:nb); out.err = total_erros; out.bits = total_bits; out.ppm = frac_ppm; out.tau0 = frac_tau0;
if exist('fd_info', 'var'), out.fd = fd_info; end
close all force; drawnow;
end
