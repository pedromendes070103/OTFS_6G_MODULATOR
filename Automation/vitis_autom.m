%% =====================================================================
%% AUTOMAÇÃO DINÂMICA DO VITIS CLASSIC VIA MATLAB (CLEAN BUILD)
%% =====================================================================
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
disp('A preparar automação dinâmica do Vitis...');

% --- 0. SEGURANÇA: FECHAR INSTÂNCIAS ANTERIORES ---
% Mata qualquer Vitis aberto para garantir que não há ficheiros bloqueados
system('taskkill /F /IM vitis.exe /T');
system('taskkill /F /IM xsct.exe /T');

% --- CONFIGURAÇÕES DE EXECUÇÃO ---
abrir_gui_vitis = true; 

% 1. Caminhos
% Folder that contains your Vivado projects (one sub-folder per model, plus 'vitis_sources'). Set the environment
% variable OTFS_VIVADO_PROJECTS or edit the default (a 'Vivado_Projects' folder next to the repository).
pasta_trabalho = pwd; 
pasta_raiz = getenv('OTFS_VIVADO_PROJECTS'); if isempty(pasta_raiz), pasta_raiz = fullfile(otfs_root(), '..', 'Vivado_Projects'); end
pasta_projeto_atual = fullfile(pasta_raiz, novo_modelo);
pasta_fontes_vitis = fullfile(pasta_raiz, 'vitis_sources'); 
nome_xsa = 'top_level.xsa'; 

% 2. Criar ficheiro Tcl
caminho_tcl = fullfile(pasta_projeto_atual, 'vitis_automation.tcl');
fid = fopen(caminho_tcl, 'w');
if fid == -1, error('Erro ao criar ficheiro Tcl.'); end

% 3. Escrever código Tcl (Gerador)
fprintf(fid, 'set workspace_dir "./sdk_vitis"\n'); 
fprintf(fid, 'set xsa_path "./%s"\n', nome_xsa);
fprintf(fid, 'set platform_name "otfs_hardware_platform"\n');
fprintf(fid, 'set app_name "otfs_control_app"\n');
fprintf(fid, 'set processor_core "psu_cortexa53_0"\n');
fprintf(fid, 'set os_type "standalone"\n');
fprintf(fid, 'set src_folder "%s"\n\n', strrep(pasta_fontes_vitis, '\', '/'));

% --- Bloco "Seguro" ---
fprintf(fid, 'setws $workspace_dir\n');

% 1. Criar plataforma SE NÃO EXISTIR
fprintf(fid, 'if {![file exists [file join $workspace_dir otfs_hardware_platform]]} {\n');
fprintf(fid, '    platform create -name "otfs_hardware_platform" -hw $xsa_path\n');
fprintf(fid, '    domain create -name standalone_domain -proc $processor_core -os $os_type\n');
fprintf(fid, '    bsp setlib -name libmetal\n');
fprintf(fid, '    platform generate\n');
fprintf(fid, '} else {\n');
fprintf(fid, '    puts "VITIS_INFO: Plataforma já existe, a saltar geração."\n');
fprintf(fid, '}\n');

% 2. Criar aplicação (se não existir)
fprintf(fid, 'if {![file exists [file join $workspace_dir otfs_control_app]]} {\n');
fprintf(fid, '    app create -name $app_name -platform otfs_hardware_platform -domain standalone_domain -lang C -template {Empty Application}\n');
fprintf(fid, '}\n');

% 3. Limpar e Importar (Sempre)
fprintf(fid, 'set src_path [file join $workspace_dir $app_name src]\n');
fprintf(fid, 'file delete -force [glob -nocomplain [file join $src_path *]]\n');
fprintf(fid, 'importsources -name $app_name -path $src_folder\n');

% 4. Build
fprintf(fid, 'app build -name $app_name\n');

fclose(fid);
disp('Script Tcl gerado com sucesso.');

% 4. Executar via XSCT
disp('A iniciar compilação no Vitis...');
cd(pasta_projeto_atual); 

% Executa o Tcl de compilação
vitis_root = getenv('OTFS_VITIS_ROOT'); if isempty(vitis_root), vitis_root = 'C:\Xilinx\Vitis\2024.2'; end
comando_xsct = fullfile(vitis_root, 'bin', 'xsct.bat');
[status, cmd_out] = system(sprintf('"%s" vitis_automation.tcl', comando_xsct), '-echo');

if status == 0
    disp('*** PROJETO VITIS COMPILADO COM SUCESSO! ***');
    if abrir_gui_vitis
        system(sprintf('start "" "%s" --classic -workspace ./sdk_vitis', fullfile(vitis_root, 'bin', 'vitis.bat')));
    end
else
    disp('*** ERRO NA COMPILAÇÃO ***');
end

cd(pasta_trabalho);