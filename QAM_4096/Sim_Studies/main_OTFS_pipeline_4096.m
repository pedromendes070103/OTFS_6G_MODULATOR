% =========================================================================
% OTFS 4096-QAM SIMULATION PIPELINE (Vitis Model Composer / OTFS_4096.slx)
% =========================================================================
% Computes the hardware configuration variables the OTFS_4096 Simulink
% model reads from the base workspace, opens it, and validates the
% hardware datapath (Simulink, fixed-point) against the theoretical
% (MATLAB, floating-point) reference at three points: pre-IFFT (the
% delay-Doppler memory), post-IFFT, and the final DAC output (see
% scripts/validation.m). IP export only runs if every validation step
% passes.
%
% Assumes MATLAB's current folder is OTFS_Clean - the project root SHARED
% with the 4-QAM pipeline (Models/ and IPS/ live there), not QAM_4096
% itself. QAM_4096-specific scripts/Teo_Studies resolve one level down.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here

%% User Variables
M = 512; N = 32; B_MHz = 153.6; padLen = 40;
padType = 'ZP';   % Matches the ZP framing generate_otfs_reference_signal.m and the model both use
novo_modelo = 'OTFS_4096';

% Clock properties - read directly by blocks inside OTFS_4096.slx, keep names/values in sync with the model
f_block = B_MHz/8;
T_fpga = 1000 / f_block;
T_sim = 1/(f_block*1e6);

raiz_projeto = otfs_root();   % repository root (set by setup_otfs above)

%% Load the Vitis Model Composer environment (OTFS_4096.slx uses Model Composer blocks)
model_composer;

%% Open the OTFS_4096 model
caminho_ficheiro_slx = fullfile(raiz_projeto, 'Models', [novo_modelo, '.slx']);
open_system(caminho_ficheiro_slx);

%% Compute the derived hardware/theory variables (4096-QAM LUT, pilot ROM, LFSR seeds)
main_calc;

%% Output Validation (Pre-IFFT, After-IFFT, DAC, spectrum/constellation - see scripts/validation.m)
validation;

%% Export IP (only reached if every validation step above passed)
generate_IP;

%% Close and clean
save_system(novo_modelo, caminho_ficheiro_slx);
close_system(novo_modelo, 0);
