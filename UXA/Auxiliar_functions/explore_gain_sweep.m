function T = explore_gain_sweep(variant)
%EXPLORE_GAIN_SWEEP EVM/BER/SNR of the 4-QAM loopback versus DIGITAL_GAIN.
%   T = explore_gain_sweep()          captures of the design with the pilot amplified by 16
%                                     (iq_pilot_gain*.mat), two-sided channel model of pratic_demod.m
%   T = explore_gain_sweep('unit')    captures of the earlier build with a pilot of unit amplitude
%                                     (iq_gain*.mat), four-tap one-sided model
%
%   If the residual EVM came from the RF-DAC (quantization at low gain, clipping near full scale) the
%   mean EVM would follow the gain; if it came from the chain response or the estimate it would not.
%   Each capture is processed with gen_thesis_figs (same pipeline as pratic_demod.m). The table also
%   gives the raw RMS amplitude of the capture, to check that it scales with the nominal gain.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1 || isempty(variant), variant = 'pilot'; end
gains = [0.2 0.5 0.7 1.0 1.2 1.6 1.8 2.0];
tags  = {'02', '05', '07', '10', '12', '16', '18', '20'};
switch variant
    case 'pilot', prefix = 'iq_pilot_gain'; pilotGain = otfs_pilot_gain(); K = 7; twoSided = [20 39];
    case 'unit',  prefix = 'iq_gain';       pilotGain = 1;                 K = 4; twoSided = [];
    otherwise, error('Unknown variant "%s".', variant);
end
outDir = fullfile(fileparts(otfs_figpath('uxa_diagnostics', 'x')), ['gain_sweep_' variant]);
nG = numel(gains);
[evmMean, evmMin, evmMax, evmK4, evmK7, errs, snrG, snrA, rmsRaw, cfo, ppm] = deal(nan(nG, 1));
nBlk = zeros(nG, 1);
for g = 1:nG
    try
        R = gen_thesis_figs(outDir, [prefix tags{g} '.mat'], pilotGain, K, twoSided);
        close all force;
        evmMean(g) = R.evm_mean; evmMin(g) = R.evm_min; evmMax(g) = R.evm_max; errs(g) = R.bitErrors;
        evmK4(g) = R.evm_K(R.Ks == 4); evmK7(g) = interp1(R.Ks, R.evm_K, 7);
        snrG(g) = R.snr_guard_dB; snrA(g) = R.snr_additive_dB; rmsRaw(g) = R.rms_raw;
        cfo(g) = R.cfo_Hz; ppm(g) = R.drift_ppm; nBlk(g) = R.nBlocks;
    catch ME
        fprintf('Gain %.1f (%s%s.mat): %s\n', gains(g), prefix, tags{g}, ME.message);
    end
end
T = table(gains(:), nBlk, evmMean, evmMin, evmMax, evmK4, errs, snrG, snrA, rmsRaw, rmsRaw./gains(:), cfo, ppm, ...
    'VariableNames', {'Gain', 'Blocks', 'EVM_mean', 'EVM_min', 'EVM_max', 'EVM_K4_onesided', 'BitErrors', ...
    'SNR_guard_dB', 'SNR_additive_dB', 'RMS_raw', 'RMS_over_gain', 'CFO_Hz', 'Drift_ppm'});
fprintf('\n==================== GAIN SWEEP (%s) ====================\n', variant);
disp(T);
end
