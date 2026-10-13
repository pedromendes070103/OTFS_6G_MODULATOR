% Requires the Hub configuration done in main_OTFS_pipeline_4096.m BEFORE the simulation (hub, subsystems,
% nome_pastas_ips, raiz_exportacao, T_fpga_str, T_Sim_str, stopTime_original); the clock periods and the export
% folders are already set on the Hub, so this script only isolates one block at a time and generates it.
fprintf('\n=== Starting the automatic IP export flow (isolated mode) ===\n');
fprintf('raiz_exportacao = "%s"\n', raiz_exportacao);

set_param(novo_modelo, 'StopTime', '0');

%% Comment out simulation-only validation taps before HDL generation (auto-restored after)
% Mem_DD has a few plain Simulink blocks (OR, Delay, a To Workspace sink) used
% only to inspect the pre-IFFT / post-Mem_DD signal during simulation - not
% synthesizable, so xmcGenerate needs them disabled. Best-guess default names
% below, carried over from the 4-QAM pipeline (OTFS_4.slx) - NOT YET
% CONFIRMED against OTFS_4096.slx's actual block names. If a name doesn't
% match what's actually in this model, this prints a warning naming the
% exact path it looked for, so it's easy to correct.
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
