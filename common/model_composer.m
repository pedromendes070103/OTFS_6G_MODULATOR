%% Load XILINX MODEL COMPOSER
% Load Vitis Model Composer libraries (only if not already active)
if isempty(getenv('XMC_PRODUCT_ROOT'))
    disp('Loading Vitis Model Composer libraries...');
    % Install folders of your machine: set the environment variables OTFS_MODEL_COMPOSER_ROOT and OTFS_VIVADO_ROOT,
    % or edit the defaults below.
    root_mc  = getenv('OTFS_MODEL_COMPOSER_ROOT'); if isempty(root_mc), root_mc = 'C:\Xilinx\2025.1\Model_Composer'; end
    root_viv = getenv('OTFS_VIVADO_ROOT');         if isempty(root_viv), root_viv = 'C:\Xilinx\Vivado\2024.2'; end

    % Environment variables required by the sysgen S-function
    setenv('XILINX_VIVADO',    root_viv);
    setenv('XMC_PRODUCT_ROOT', root_mc);
    setenv('RDI_APPROOT',      root_mc);
    setenv('RDI_PATCHROOT',    '');

    % Add Model Composer and Vivado DLL directories to system PATH
    setenv('PATH', [root_mc '/bin;'        ...
                    root_mc '/lib/win64.o;' ...
                    root_viv '/bin;'        ...
                    root_viv '/lib/win64.o;'...
                    getenv('PATH')]);

    % Add Model Composer MATLAB search paths
    addpath([root_mc '/lib/win64.o']);
    addpath([root_mc '/lib/win64.o/matlab']);
    addpath([root_mc '/simulink']);
    addpath([root_mc '/simulink/hls']);
    addpath([root_mc '/scripts/sysgen/matlab']);
    addpath([root_mc '/scripts/sysgen/matlab/plugins/compilation']);
    addpath([root_mc '/simulink/hdl']);  
    % addpath([root_mc '/simulink/hdl']); MUST be added last. addpath prepends, and 'simulink/hdl' must end up ahead of 'scripts/sysgen/matlab' on the path (matches the real Model Composer launcher, modelcomposerArgs.bat) so that the compiled 'spramaction.p' (2 args) shadows a stray 5-arg 'spramaction.m' under scripts/sysgen/matlab. Getting this order wrong makes any set_param that changes a RAM/ROM block's 'distributed_mem' fail with "Error evaluating 'MaskParameterCallback' ... Not enough input arguments" confirmed 2026-08-14, see feedback memory 'feedback_model_composer_spramaction_path_shadowing'.
    javaaddpath([root_mc '/lib/classes/sysgen.jar']);

    xmcStart;
    clear root_mc root_viv
else
    disp('Vitis Model Composer already active, skipping initialization.');
end
disp('<--------------------------------------------------------------------------------');