% SIMULATION-ONLY RUN (no IP export, the .slx is NOT saved).
% Same steps as the main pipeline of this folder, followed by the theory-vs-fixed-point comparison through
% the LEO channel (BER_SNR_Simulink*). Everything printed is also written to C:/OTFS_Repo/mc_log_4096.txt.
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
% Runs from any folder: the bootstrap below locates the repository root,
% so that Models/ and IPS/ (shared with the 4-QAM pipeline) and the
% QAM_4096-specific scripts/Teo_Studies all resolve correctly.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if isfile(fullfile(otfs_root(), 'mc_log_4096.txt')), delete(fullfile(otfs_root(), 'mc_log_4096.txt')); end
diary(fullfile(otfs_root(), 'mc_log_4096.txt'));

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
load_system(caminho_ficheiro_slx);

%% Compute the derived hardware/theory variables (4096-QAM LUT, pilot ROM, LFSR seeds)
main_calc;

%% Configure the Model Composer Hub, one block at a time, in isolation
% This has to run BEFORE the simulation: it sets the FPGA clock period and the Simulink system
% period of the Hub (from f_block / T_fpga / T_sim above) so that they match the blocks of the
% model. It also chooses the export folder from B_MHz and defines hub, subsystems, nome_pastas_ips,
% raiz_exportacao, T_fpga_str, T_Sim_str and stopTime_original, which scripts/generate_IP.m uses
% when the IPs are exported at the end.
hub = [novo_modelo, '/Vitis Model Composer Hub'];
subsystems = {
    [novo_modelo, '/LFSR_Tx'], ...
    [novo_modelo, '/QAM_Mapper'], ...
    [novo_modelo, '/OTFS_Tx']
};
nome_pastas_ips = {'IP_LFSR', 'IP_QAM', 'IP_OTFS'};

% Export folder by bandwidth: IPS/QAM4096 for the base 153.6 MHz build, IPS/QAM4096/B<MHz> for any other
% bandwidth. Kept deliberately simple; it can be made more general later.
if abs(B_MHz - 153.6) < 1e-6
    raiz_exportacao = strrep(fullfile(raiz_projeto, 'IPS', 'QAM4096'), '\', '/');
else
    raiz_exportacao = strrep(fullfile(raiz_projeto, 'IPS', 'QAM4096', sprintf('B%d', round(B_MHz))), '\', '/');
end

T_fpga_str = sprintf('%.16e', T_fpga);
T_Sim_str = sprintf('%.16e', T_sim);
stopTime_original = '0.0006';

% The Hub only accepts OTFS_Tx as a valid subsystem while the simulation-only taps of Mem_DD (OR, Delay, a
% To Workspace sink; not synthesizable) are commented out. They are commented out for the configuration and
% restored right after it (the Hub settings stay), because the validation simulation below needs them.
mem_dd_path = [novo_modelo, '/OTFS_Tx/Mem_DD'];
tap_names = {'OR', 'Delay', 'To Workspace15'};
tap_blocks = {};
for b = 1:numel(tap_names)
    if ~isempty(find_system(mem_dd_path, 'SearchDepth', 1, 'IncludeCommented', 'on', 'Name', tap_names{b}))
        tap_blocks{end+1} = [mem_dd_path, '/', tap_names{b}]; %#ok<SAGROW>
    else
        fprintf('   Warning: simulation tap "%s/%s" not found - skipping it.\n', mem_dd_path, tap_names{b});
    end
end
for b = 1:numel(tap_blocks), set_param(tap_blocks{b}, 'Commented', 'on'); end

for i = 1:length(subsystems)
    sub_alvo = subsystems{i};
    [~, nome_limpo_sub] = fileparts(sub_alvo);
    fprintf('\n-> Configuring the Hub for block: %s...\n', nome_limpo_sub);

    % Isolate this node: only the current subsystem is selected for generation
    for j = 1:length(subsystems)
        vmchub_set_param(hub, subsystems{j}, 'SelectSubsystem', double(i == j));
    end

    pasta_final_ip = sprintf('%s/%s', raiz_exportacao, nome_pastas_ips{i});
    fprintf('   pasta_final_ip = "%s"\n', pasta_final_ip);
    vmchub_set_param(hub, sub_alvo, 'ExportDirectory', pasta_final_ip);
    vmchub_set_param(hub, sub_alvo, 'TargetDirectory', pasta_final_ip);
    vmchub_set_param(hub, sub_alvo, 'PerformAnalysis', 'None');
    vmchub_set_param(hub, sub_alvo, 'FPGAClockPeriod', T_fpga_str);
    vmchub_set_param(hub, sub_alvo, 'SimulinkSystemPeriod', T_Sim_str);
end

for b = 1:numel(tap_blocks), set_param(tap_blocks{b}, 'Commented', 'off'); end   % taps back on for the simulation

%% Output Validation (Pre-IFFT, After-IFFT, DAC, spectrum/constellation - see scripts/validation.m)
validation;

%% Export IP (only reached if every validation step above passed)
close_system(novo_modelo, 0);   % scratch run: no IP export, model closed WITHOUT saving
run(fullfile(raiz_projeto, 'QAM_4096', 'Sim_Studies', 'BER_SNR_Simulink_4096.m'));
diary off;
