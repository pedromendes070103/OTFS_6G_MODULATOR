function spectrum_checks_768()
%SPECTRUM_CHECKS_768 Shape of the 768 MSps spectrum: PSD of the 4-QAM reference stream against iq_768.mat (960 MS/s, IF 768 MHz), same
%   method as spectrum_checks.m, with the frequency axis of the reference at 768 MSps.
repo = 'C:\OTFS_Repo'; addpath(repo);
diary(fullfile(fileparts(mfilename('fullpath')), 'spectrum_checks_768.log')); diary on
setup_otfs('qam4');
[~, ~, ~, tx4] = generate_otfs_reference_signal(512, 32, 40);
[pr, fr] = pwelch(tx4, hanning(8192), 4096, 8192, 768e6, 'centered');
L = load(fullfile(repo, 'captures_interp', 'V3C', 'SESSAO_2026-10-30', '4_QAM_MAX_FREQ', 'iq_768.mat'));
Y = double(L.Y(:));
[pc, fc] = pwelch(Y, hanning(10000), 5000, 10000, 960e6, 'centered');
sm = @(p, fx, f0) mean(p(abs(fx - f0) <= 10e6));
rel = @(p, fx, f0) 10*log10(sm(p, fx, f0) / mean(p(abs(fx) <= 225e6)));
pts = [-360 -300 -225 -150 -90 0 90 150 225 300 360] * 1e6;
fprintf('RESULT 768 MSps spectrum, dB relative to the mean over +-225 MHz (20 MHz averages)\n  f (MHz)   ');
fprintf('%7.0f', pts/1e6); fprintf('\n  reference '); fprintf('%7.1f', arrayfun(@(f0) rel(pr, fr, f0), pts));
fprintf('\n  capture   '); fprintf('%7.1f', arrayfun(@(f0) rel(pc, fc, f0), pts)); fprintf('\n');
g = (-360:5:360).' * 1e6;
er = arrayfun(@(f0) 10*log10(sm(pr, fr, f0)), g); ec = arrayfun(@(f0) 10*log10(sm(pc, fc, f0)), g);
cc = corrcoef(er - mean(er), ec - mean(ec));
fprintf('RESULT envelopes within +-360 MHz: correlation %.2f, rms difference %.1f dB\n', cc(1,2), rms((er - mean(er)) - (ec - mean(ec))));
diary off
end
