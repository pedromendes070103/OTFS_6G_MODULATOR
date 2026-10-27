% Step 1 of the two-step chain check for 4096-QAM (as run_ctrl_check.m for 4-QAM): simulates the ORIGINAL 4096-QAM
% model (LFSR -> QAM -> OTFS_Tx, Models/OTFS_4096.slx) through a private copy (.\ctrl\OTFS_4096_ctrl.slx, created here
% if missing; the original is only read) and saves the OTFS_Tx output (8 lanes per 19.2 MHz word) and dac_valid to
% otfs_output_ctrl_4096.mat. Step 2 is thesis_figs_interp_4096.m.
% Same set-up as QAM_4096/Sim_Studies/run_sim_only_4096.m (variables, main_calc, Hub configured with the simulation
% taps of Mem_DD commented out). The Hub export folders are pointed to a folder next to this script, so nothing is
% generated into IPS/QAM4096. Writes run_ctrl_check_4096.log.
% Run with MATLAB started without NoDefaultCurrentDirectoryInExePath (see mc_env.m).
here = fileparts(mfilename('fullpath'));
ctrlf = fullfile(here, 'ctrl', 'OTFS_4096_ctrl.slx');
if ~isfile(ctrlf), if ~isfolder(fileparts(ctrlf)), mkdir(fileparts(ctrlf)); end, copyfile('C:\OTFS_Repo\Models\OTFS_4096.slx', ctrlf); end
diary(fullfile(here, 'run_ctrl_check_4096.log')); diary on
mc_env;
addpath('C:\OTFS_Repo'); setup_otfs('qam4096');
nFrames = 2;                                    % pilot+data pairs to simulate after the start-up

M = 512; N = 32; padLen = 40; padType = 'ZP'; %#ok<NASGU>
novo_modelo = 'OTFS_4096_ctrl';
B_MHz = 153.6; raiz_projeto = otfs_root(); %#ok<NASGU>
f_block = B_MHz/8; T_fpga = 1000 / f_block; T_sim = 1/(f_block*1e6);
load_system(ctrlf);
main_calc;

hub = [novo_modelo '/Vitis Model Composer Hub'];
subs = {[novo_modelo '/LFSR_Tx'], [novo_modelo '/QAM_Mapper'], [novo_modelo '/OTFS_Tx']};
expdir = strrep(fullfile(here, 'netlist_full_4096'), '\', '/');
% the Hub only accepts OTFS_Tx while the simulation-only taps of Mem_DD are commented out (as run_sim_only_4096.m)
mem_dd_path = [novo_modelo '/OTFS_Tx/Mem_DD']; taps = {};
for t = {'OR', 'Delay', 'To Workspace15'}
    if ~isempty(find_system(mem_dd_path, 'SearchDepth', 1, 'IncludeCommented', 'on', 'Name', t{1})), taps{end+1} = [mem_dd_path '/' t{1}]; end %#ok<AGROW>
end
for b = 1:numel(taps), set_param(taps{b}, 'Commented', 'on'); end
for i = 1:numel(subs)
    for j = 1:numel(subs), vmchub_set_param(hub, subs{j}, 'SelectSubsystem', double(i == j)); end
    vmchub_set_param(hub, subs{i}, 'ExportDirectory', expdir);
    vmchub_set_param(hub, subs{i}, 'TargetDirectory', expdir);
    vmchub_set_param(hub, subs{i}, 'PerformAnalysis', 'None');
    vmchub_set_param(hub, subs{i}, 'FPGAClockPeriod', sprintf('%.16e', T_fpga));
    vmchub_set_param(hub, subs{i}, 'SimulinkSystemPeriod', sprintf('%.16e', T_sim));
end
for b = 1:numel(taps), set_param(taps{b}, 'Commented', 'off'); end

tempo_t = 40*T_sim + 2*(M*N/8)*T_sim + (nFrames*2*(M+padLen)*N/8)*T_sim;
set_param(novo_modelo, 'StopTime', num2str(tempo_t, 17));
fprintf('simulating %.1f us (%d OTFS clock cycles)...\n', tempo_t*1e6, round(tempo_t/T_sim));
tic; out = sim(novo_modelo, 'SimulationMode', 'normal'); fprintf('simulation time %.0f s\n', toc);

L = [out.data_out_f0(:), out.data_out_f1(:), out.data_out_f2(:), out.data_out_f3(:), ...
     out.data_out_f4(:), out.data_out_f5(:), out.data_out_f6(:), out.data_out_f7(:)];
u = uint32(L); I = double(typecast(uint16(bitand(u(:), 65535)), 'int16')); Q = double(typecast(uint16(bitshift(u(:), -16)), 'int16'));
X_otfs = reshape(I + 1i*Q, size(L)); dac_valid = out.dac_valid(:);
save(fullfile(here, 'otfs_output_ctrl_4096.mat'), 'X_otfs', 'dac_valid', 'T_sim');
fprintf('CONTROL SIM OK: %d OTFS words logged, %d valid, %d nonzero samples; saved otfs_output_ctrl_4096.mat\n', size(X_otfs, 1), nnz(dac_valid), nnz(X_otfs));
close_system(novo_modelo, 0);
diary off
