% Step 1 of the two-step chain check: simulates the ORIGINAL OTFS model (LFSR -> QAM -> OTFS_Tx, Models/OTFS_4_Pilot.slx)
% through a private copy (.\ctrl\OTFS_4_Pilot_ctrl.slx, created here if missing; the original is only read) and saves
% the OTFS_Tx output (8 lanes per 19.2 MHz word) and dac_valid to otfs_output_ctrl.mat. Step 2 is run_chain_check.m.
% Same set-up as Sim_Studies/run_sim_only_4qam.m (variables, main_calc). The Hub export folders are pointed to a folder
% next to this script, so nothing is generated into Pilot_Max/IPS. Writes run_ctrl_check.log.
% Run with MATLAB started without NoDefaultCurrentDirectoryInExePath (see mc_env.m).
here = fileparts(mfilename('fullpath'));
ctrlf = fullfile(here, 'ctrl', 'OTFS_4_Pilot_ctrl.slx');
if ~isfile(ctrlf), if ~isfolder(fileparts(ctrlf)), mkdir(fileparts(ctrlf)); end, copyfile('C:\OTFS_Repo\Models\OTFS_4_Pilot.slx', ctrlf); end
diary(fullfile(here, 'run_ctrl_check.log')); diary on
mc_env;
addpath('C:\OTFS_Repo'); setup_otfs('qam4');
nFrames = 2;                                    % pilot+data pairs to simulate after the start-up (4 -> 8 frames)

M = 512; N = 32; padLen = 40; padType = 'ZP'; %#ok<NASGU>
novo_modelo = 'OTFS_4_Pilot_ctrl';
B_MHz = 153.6; PILOT_GAIN_BOOST = otfs_pilot_gain();
f_block = B_MHz/8; T_fpga = 1000 / f_block; T_sim = 1/(f_block*1e6); f_ifft = round(f_block); %#ok<NASGU>
load_system(fullfile(here, 'ctrl', [novo_modelo '.slx']));
main_calc;
V = load(fullfile(here, 'mc_test_vectors.mat')); h_interp = V.h / 2^V.CF; CF = V.CF;

hub = [novo_modelo '/Vitis Model Composer Hub'];
subs = {[novo_modelo '/LFSR_Tx'], [novo_modelo '/QAM_Mapper'], [novo_modelo '/OTFS_Tx']};
expdir = strrep(fullfile(here, 'netlist_full'), '\', '/');
for i = 1:numel(subs)
    vmchub_set_param(hub, subs{i}, 'SelectSubsystem', double(i == numel(subs)));
    vmchub_set_param(hub, subs{i}, 'ExportDirectory', expdir);
    vmchub_set_param(hub, subs{i}, 'TargetDirectory', expdir);
    vmchub_set_param(hub, subs{i}, 'PerformAnalysis', 'None');
    k = 1;
    vmchub_set_param(hub, subs{i}, 'FPGAClockPeriod', sprintf('%.16e', T_fpga/k));
    vmchub_set_param(hub, subs{i}, 'SimulinkSystemPeriod', sprintf('%.16e', T_sim/k));
end

tempo_t = 40*T_sim + 2*(M*N/8)*T_sim + (nFrames*2*(M+padLen)*N/8)*T_sim;
set_param(novo_modelo, 'StopTime', num2str(tempo_t, 17));
fprintf('simulating %.1f us (%d OTFS clock cycles)...\n', tempo_t*1e6, round(tempo_t/T_sim));
tic; out = sim(novo_modelo, 'SimulationMode', 'normal'); fprintf('simulation time %.0f s\n', toc);

L = [out.data_out_f0(:), out.data_out_f1(:), out.data_out_f2(:), out.data_out_f3(:), ...
     out.data_out_f4(:), out.data_out_f5(:), out.data_out_f6(:), out.data_out_f7(:)];
u = uint32(L); I = double(typecast(uint16(bitand(u(:), 65535)), 'int16')); Q = double(typecast(uint16(bitshift(u(:), -16)), 'int16'));
X_otfs = reshape(I + 1i*Q, size(L)); dac_valid = out.dac_valid(:);
save(fullfile(here, 'otfs_output_ctrl.mat'), 'X_otfs', 'dac_valid', 'T_sim');
fprintf('CONTROL SIM OK: %d OTFS words logged, %d valid, %d nonzero samples; saved otfs_output_ctrl.mat\n', size(X_otfs, 1), nnz(dac_valid), nnz(X_otfs));
close_system(novo_modelo, 0);
diary off
