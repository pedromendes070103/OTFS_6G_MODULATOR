% hub = [novo_modelo, '/Vitis Model Composer Hub'];
% subsystems = {
%     [novo_modelo, '/LFSR_Tx'], ...
%     [novo_modelo, '/QAM_Mapper'], ...
%     [novo_modelo, '/OTFS_Tx']
% };
% nome_pastas_ips = {'IP_LFSR', 'IP_QAM', 'IP_OTFS'};
% 
% % Export destination: OTFS_Clean/IPS/QAM4/<IP_LFSR|IP_QAM|IP_OTFS>
% raiz_exportacao = strrep(fullfile(raiz_projeto, 'IPS', 'QAM4'), '\', '/');
% 
% fprintf('\n=== Starting the automatic IP export flow (isolated mode) ===\n');
% fprintf('DEBUG: raiz_projeto = "%s"\n', raiz_projeto);
% fprintf('DEBUG: raiz_exportacao = "%s"\n', raiz_exportacao);
% 
% % Clock periods the HDL Coder workflow config needs - previously only set by
% % vitis_update.m, which this pipeline no longer calls (SelectHardware itself
% % is assumed already configured on the model)
% T_fpga_str = sprintf('%.16e', T_fpga);
% T_Sim_str = sprintf('%.16e', T_sim);
% 
% stopTime_original = '0.0006';
% set_param(novo_modelo, 'StopTime', '0');

%% Comment out simulation-only validation taps before HDL generation (auto-restored after)
% Mem_DD has a few plain Simulink blocks (OR, Delay, a To Workspace sink) used
% only to inspect the pre-IFFT / post-Mem_DD signal during simulation - not
% synthesizable, so xmcGenerate needs them disabled. Best-guess default names
% below (Simulink's auto-naming when there's a single instance of each type) -
% if a name doesn't match what's actually in the model, this prints a warning
% naming the exact path it looked for, so it's easy to correct.
mem_dd_path = [novo_modelo, '/OTFS_Tx/Mem_DD'];
validation_block_names = {'OR', 'Delay', 'To Workspace15'};

validation_blocks = {};
for b = 1:numel(validation_block_names)
    candidate = [mem_dd_path, '/', validation_block_names{b}];
    if ~isempty(find_system(mem_dd_path, 'SearchDepth', 1, 'IncludeCommented', 'on', 'Name', validation_block_names{b}))
        validation_blocks{end+1} = candidate; %#ok<AGROW>
    else
        fprintf('   Warning: expected validation block "%s" not found - skipping it.\n', candidate);
    end
end

if isempty(validation_blocks)
    fprintf('No simulation-only validation blocks found under %s - nothing to comment out.\n', mem_dd_path);
else
    fprintf('Commenting out %d simulation-only validation block(s) under %s before HDL generation.\n', ...
        numel(validation_blocks), mem_dd_path);
    set_validation_blocks_commented(validation_blocks, 'on');
    restore_validation_blocks = onCleanup(@() set_validation_blocks_commented(validation_blocks, 'off')); %#ok<NASGU>
end

%% Master loop: process one block at a time, in isolation
try
    for i = 1:length(subsystems)
        sub_alvo = subsystems{i};
        [~, nome_limpo_sub] = fileparts(sub_alvo);

        fprintf('\n-> Focusing the pipeline on block: %s...\n', nome_limpo_sub);

        % Isolate this node: only the current subsystem is selected for generation
        for j = 1:length(subsystems)
            sub_aux = subsystems{j};
            if i == j
                vmchub_set_param(hub, sub_aux, 'SelectSubsystem', 1);
            else
                vmchub_set_param(hub, sub_aux, 'SelectSubsystem', 0);
            end
        end

        pasta_final_ip = sprintf('%s/%s', raiz_exportacao, nome_pastas_ips{i});
        fprintf('   DEBUG: pasta_final_ip = "%s" (isfolder: %d)\n', pasta_final_ip, isfolder(pasta_final_ip));
        vmchub_set_param(hub, sub_alvo, 'ExportDirectory', pasta_final_ip);
        vmchub_set_param(hub, sub_alvo, 'TargetDirectory', pasta_final_ip);
        vmchub_set_param(hub, sub_alvo, 'PerformAnalysis', 'None');
        vmchub_set_param(hub, sub_alvo, 'FPGAClockPeriod', T_fpga_str);
        vmchub_set_param(hub, sub_alvo, 'SimulinkSystemPeriod', T_Sim_str);

        fprintf('   Updating the diagram for block %s...\n', nome_limpo_sub);
        set_param(novo_modelo, 'SimulationCommand', 'update');
        pause(10);   % Give the diagram time to finish recompiling before xmcGenerate reads its state

        fprintf('   Invoking xmcGenerate for %s...\n', nome_limpo_sub);
        try
            xmcGenerate(novo_modelo);
            fprintf('   [OK] %s files exported successfully!\n', nome_limpo_sub);
        catch ME
            fprintf('   [ERROR] Critical failure generating %s:\n%% %s\n', nome_limpo_sub, ME.message);
        end
    end
catch ME_outer
    fprintf('   [ERROR] Unexpected failure during the IP export loop: %s\n', ME_outer.message);
end

% Restore the validation blocks now (don't wait for the workspace to clear)
if exist('restore_validation_blocks', 'var')
    clear restore_validation_blocks;
    fprintf('Restored the simulation-only validation block(s) under %s.\n', mem_dd_path);
end

% Restore the original simulation setting
set_param(novo_modelo, 'StopTime', stopTime_original);
set_param(novo_modelo, 'SimulationCommand', 'update');

fprintf('\n=== Done: all IPs generated independently! ===\n');

%% Helper Functions
function set_validation_blocks_commented(blocks, state)
    for b = 1:numel(blocks)
        try
            set_param(blocks{b}, 'Commented', state);
        catch ME
            fprintf('   Warning: could not set Commented=%s on %s (%s)\n', state, blocks{b}, ME.message);
        end
    end
end