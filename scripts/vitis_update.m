% VITIS MODEL COMPOSER HUB AUTOMATION

T_fpga_str = sprintf('%.16e', T_fpga);
T_Sim_str = sprintf('%.16e', T_sim);

nome_pasta_config = sprintf('M%dN%dB%dP%d', M, N, B_int, padLen);

pasta_pai_projeto = fileparts(raiz_projeto);
raiz_exportacao = strrep(fullfile(pasta_pai_projeto, 'IPs', nome_pasta_config), '\', '/');

hub = [novo_modelo, '/Vitis Model Composer Hub'];
device_zcu208 = 'Zynq UltraScale+ RFSoC ZCU208 Evaluation Kit (xczu48dr-fsvg1517-2-e)';

fprintf('\nA alterar o Vitis Model Composer Hub...\n');

% Lista de nós independentes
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

% Alterar a Placa Global com 'SelectHardware'
try
    vmchub_set_param(hub,  novo_modelo, 'SelectHardware', device_zcu208);
    fprintf('Placa alterada para ZCU208.\n');
catch ME
    fprintf('Aviso no nome longo: %s\nA tentar com o Part Number curto...\n', ME.message);
    try
        vmchub_set_param(hub,  novo_modelo, 'SelectHardware', 'xczu48dr-fsvg1517-2-e');
        fprintf('Part Number alterado no topo para xczu48dr.\n');
    catch ME2
        fprintf('Erro ao definir hardware no topo: %s\n', ME2.message);
    end
end

% Percorrer subsistemas e aplicar os relógios e as pastas
for i = 1:length(subsystems)
    sub = subsystems{i};
    fprintf('A configurar o nó: %s...\n', sub);
    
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
        
        fprintf('Alteracao efetuada.\n');
    catch ME
        fprintf('Falha ao configurar sub-nó: %s\n', ME.message);
    end
end

% Forçar Propagação e Atualização Gráfica
fprintf('A propagar alterações e a atualizar diagramas...\n');
set_param(bdroot, 'SimulationCommand', 'update');

pause(5)
save_system(novo_modelo);
fprintf('Modelo %s guardado.\n', novo_modelo);