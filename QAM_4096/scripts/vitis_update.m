% =========================================================================
% VITIS MODEL COMPOSER HUB AUTOMATION (4096-QAM)
% =========================================================================
% NOT called by main_OTFS_pipeline_4096.m - SelectHardware is already
% configured directly on Models/OTFS_4096.slx, and generate_IP.m sets
% PerformAnalysis/FPGAClockPeriod/SimulinkSystemPeriod itself (same
% approach used for the 4-QAM pipeline). Kept here, fixed and adapted, in
% case you want to (re)apply these settings by hand, e.g. after rebuilding
% the model from scratch.
%
% Fixed vs. the original: the export path used raiz_projeto's PARENT folder
% (pasta_pai_projeto) and a folder name keyed on an undefined B_int - now
% uses raiz_projeto directly and the same fixed 'IPS/QAM4096' folder
% generate_IP.m exports to, so the two scripts always agree on where the
% IPs end up.

T_fpga_str = sprintf('%.16e', T_fpga);
T_Sim_str = sprintf('%.16e', T_sim);

raiz_exportacao = strrep(fullfile(raiz_projeto, 'IPS', 'QAM4096'), '\', '/');

hub = [novo_modelo, '/Vitis Model Composer Hub'];
device_zcu208 = 'Zynq UltraScale+ RFSoC ZCU208 Evaluation Kit (xczu48dr-fsvg1517-2-e)';

fprintf('\nUpdating the Vitis Model Composer Hub...\n');

% Independent subsystems
subsystems = {
     [novo_modelo, '/LFSR_Tx'], ...
     [novo_modelo, '/QAM_Mapper'], ...
     [novo_modelo, '/OTFS_Tx']
};

nome_pastas_ips = {
    'IP_LFSR', ...
    'IP_QAM', ...
    'IP_OTFS'
};

% Set the target board globally via 'SelectHardware'
try
    vmchub_set_param(hub, novo_modelo, 'SelectHardware', device_zcu208);
    fprintf('Board changed to ZCU208.\n');
catch ME
    fprintf('Warning with the long name: %s\nTrying the short part number...\n', ME.message);
    try
        vmchub_set_param(hub, novo_modelo, 'SelectHardware', 'xczu48dr-fsvg1517-2-e');
        fprintf('Top-level part number changed to xczu48dr.\n');
    catch ME2
        fprintf('Error setting top-level hardware: %s\n', ME2.message);
    end
end

% Walk the subsystems and apply the clock periods and export folders
for i = 1:length(subsystems)
    sub = subsystems{i};
    fprintf('Configuring node: %s...\n', sub);

    try
        try vmchub_set_param(hub, sub, 'SelectHardware', 'xczu48dr-fsvg1517-2-e'); catch; end

        vmchub_set_param(hub, sub, 'PerformAnalysis', 'None');

        pasta_final_ip = sprintf('%s/%s', raiz_exportacao, nome_pastas_ips{i});

        if ~exist(pasta_final_ip, 'dir')
            mkdir(pasta_final_ip);
        end

        vmchub_set_param(hub, sub, 'ExportDirectory', pasta_final_ip);
        vmchub_set_param(hub, sub, 'TargetDirectory', pasta_final_ip);

        vmchub_set_param(hub, sub, 'FPGAClockPeriod', T_fpga_str);
        vmchub_set_param(hub, sub, 'SimulinkSystemPeriod', T_Sim_str);

        fprintf('Update applied.\n');
    catch ME
        fprintf('Failed to configure sub-node: %s\n', ME.message);
    end
end

% Force propagation and diagram refresh
fprintf('Propagating changes and refreshing diagrams...\n');
set_param(bdroot, 'SimulationCommand', 'update');

pause(5)
save_system(novo_modelo);
fprintf('Model %s saved.\n', novo_modelo);
