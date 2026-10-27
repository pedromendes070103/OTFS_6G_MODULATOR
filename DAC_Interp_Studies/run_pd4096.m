function out = run_pd4096(Y, K_taps, two_sided_taps, apply_frac_delay_correction, drift_prior_zero) %#ok<INUSD>
% DRIFT_PRIOR_ZERO (optional, default false): start the drift fit from 0 instead of CFO/fc, for a capture whose
% drift has already been removed by a first resampling (residual estimate, see temporizacao/recetor_temporizacao.m).
if nargin < 5, drift_prior_zero = false; end %#ok<NASGU>
% Runs the receiver copy (pd4096_copy.m) on Y in this function's workspace and returns the key results.
pilot_gain = 16; %#ok<NASGU>
set(0, 'DefaultFigureVisible', 'off');
evalc('pd4096_copy');
out.evm = hist_evm(1:blocos_processados); out.err = total_erros; out.bits = total_bits;
out.ppm = frac_ppm; out.tau0 = frac_tau0;
if exist('fd_info', 'var'), out.fd = fd_info; end
close all force; drawnow;   % figures left open by the receiver keep orphan MATLABWindow.exe processes alive after -batch exits
end
