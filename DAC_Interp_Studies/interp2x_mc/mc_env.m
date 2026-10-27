% Model Composer environment for the scripts of this folder (runs C:\OTFS_Repo\common\model_composer.m without
% changing it). Three fixes needed to run Model Composer simulations from a MATLAB started from a VS Code terminal
% (or any shell other than the Model Composer launcher):
% 1. HDI_APPROOT: model_composer.m sets XILINX_VIVADO and RDI_APPROOT but not HDI_APPROOT, which
%    xlSysGenPreLoadCheck.m also requires (without it every session shows "The environment setup is not correct
%    for 'System Generator for DSP'").
% 2. NoDefaultCurrentDirectoryInExePath: set by the VS Code terminal environment. With it, Windows does not look
%    for programs in the current folder, so the Vivado spawned by Model Composer cannot start compile.bat
%    ("Spawn failed: Broken pipe"). Removed here, so every child process starts without it.
% 3. Vivado version: model_composer.m defaults XILINX_VIVADO to Vivado 2024.2, whose precompiled simulation libraries
%    do not match the IP versions of Model Composer 2025.1 (xsim: "'fir_compiler_v7_2_sim_pkg' is not compiled").
%    The Model Composer launcher uses Vivado 2025.1, so OTFS_VIVADO_ROOT points there (model_composer.m reads it).
root_mc = getenv('OTFS_MODEL_COMPOSER_ROOT'); if isempty(root_mc), root_mc = 'C:\Xilinx\2025.1\Model_Composer'; end
if isempty(getenv('HDI_APPROOT')), setenv('HDI_APPROOT', root_mc); end
setenv('NoDefaultCurrentDirectoryInExePath', '');
if isempty(getenv('OTFS_VIVADO_ROOT')) && isfolder('C:\Xilinx\2025.1\Vivado'), setenv('OTFS_VIVADO_ROOT', 'C:\Xilinx\2025.1\Vivado'); end
clear root_mc
run('C:\OTFS_Repo\common\model_composer.m');
