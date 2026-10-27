% =========================================================================
% OTFS 4-QAM - VALIDATION BEYOND THE 31 BLOCKS OF THE TEST SEQUENCE
% =========================================================================
% The LFSR test sequence fills 31 blocks (pilot frame + data frame). This
% script simulates the Model Composer model (OTFS_4_Pilot.slx) for 36 blocks
% and checks that, after block 31, the transmission restarts at block 1:
%   1. the LFSR restarts at its seed and repeats the 63488 words;
%   2. the output valid of the modulator never drops once it rises;
%   3. every block at the DAC output matches the reference block
%      mod(b-1,31)+1, and blocks 32 to 35 are bit-identical to blocks 1 to 4.
% Same setup as main_OTFS_pipeline.m, but it works on a temporary copy of the
% model: the Hub is not configured, no IP is generated and the model in
% Models/ is never saved. Takes about 7 minutes.
% =========================================================================

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4');
raiz_projeto = otfs_here;   % repository root
clear otfs_here

%% User Variables (same as main_OTFS_pipeline.m)
M = 512; N = 32; padLen = 40;
padType = 'ZP';
B_MHz = 153.6;
PILOT_GAIN_BOOST = otfs_pilot_gain();
f_block = B_MHz/8;
T_fpga = 1000 / f_block;
T_sim = 1/(f_block*1e6);
f_ifft = round(f_block);
num_blocks_seq = 31;   % blocks of the test sequence
num_blocks_sim = 36;   % blocks simulated: the 31 of the sequence and 5 of the next cycle

%% Load the Vitis Model Composer environment
model_composer;

%% Temporary copy of OTFS_4_Pilot (the original model is never modified)
novo_modelo = 'OTFS_4_Pilot_moredata';
pasta_copia = fullfile(tempdir, 'otfs_valid_moredata');
if ~isfolder(pasta_copia), mkdir(pasta_copia); end
copia_slx = fullfile(pasta_copia, [novo_modelo, '.slx']);
copyfile(fullfile(raiz_projeto, 'Models', 'OTFS_4_Pilot.slx'), copia_slx, 'f');
addpath(pasta_copia);
load_system(copia_slx);

%% Derived hardware/theory variables (4-QAM LUT, pilot ROM, LFSR seeds)
main_calc;

% Simulation-only taps of Mem_DD, active for the validation as in main_OTFS_pipeline.m
mem_dd_path = [novo_modelo, '/OTFS_Tx/Mem_DD'];
tap_names = {'OR', 'Delay', 'To Workspace15'};
for b = 1:numel(tap_names)
    if ~isempty(find_system(mem_dd_path, 'SearchDepth', 1, 'IncludeCommented', 'on', 'Name', tap_names{b}))
        set_param([mem_dd_path, '/', tap_names{b}], 'Commented', 'off');
    end
end

%% Theoretical reference (see Teo_Studies/generate_otfs_reference_signal.m)
[~, ~, ~, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
y_zp_s_Pdd = [ifft(Pdd, [], 2); zeros(padLen, N)];
txOut_s_Pdd = y_zp_s_Pdd(:);

%% Hardware simulation
tempo_t = 40*T_sim + 2*(M*N/8)*T_sim + (num_blocks_sim*2*(M+padLen)*N/8)*T_sim;
set_param(novo_modelo, 'StopTime', num2str(tempo_t));
fprintf('Simulating %.3f ms (%d blocks)...\n', tempo_t*1e3, num_blocks_sim);
tic; out = sim(novo_modelo, 'SimulationMode', 'normal'); fprintf('Simulation took %.1f min\n', toc/60);
close_system(novo_modelo, 0);
rmpath(pasta_copia);

%% 1. LFSR: the 63488 words must restart at the seed
words = double(out.lfsr_data(out.en_lfsr ~= 0));
period = 63488;
ref_lfsr = lfsr_galois_xnor(hex2dec('ACE1'), hex2dec('002D'), 16, period);
n2 = numel(words) - period;
fprintf('\nLFSR: %d words generated (%d after the first period)\n', numel(words), max(n2, 0));
fprintf('LFSR first period vs reference: %d mismatches\n', nnz(words(1:period) ~= ref_lfsr(:)));
if n2 > 0
    fprintf('LFSR second period vs first:    %d mismatches in %d words (word %d = 0x%s, word 1 = 0x%s)\n', ...
        nnz(words(period+1:end) ~= ref_lfsr(1:n2)), n2, period+1, dec2hex(words(period+1)), dec2hex(words(1)));
end

%% 2. Output valid of the modulator
v = out.dac_valid(:) == 1;
first = find(v, 1); last = find(v, 1, 'last');
fprintf('\nDAC valid: first cycle %d, last %d, %d cycles without valid in between\n', first, last, nnz(~v(first:last)));

%% 3. DAC output, block by block
lanes = [out.data_out_f0(v), out.data_out_f1(v), out.data_out_f2(v), out.data_out_f3(v), ...
         out.data_out_f4(v), out.data_out_f5(v), out.data_out_f6(v), out.data_out_f7(v)].';
w = uint32(lanes(:));
re = typecast(uint16(bitand(w, 65535)), 'int16');
im = typecast(uint16(bitshift(w, -16)), 'int16');
hw_stream = (double(re) + 1i*double(im)) / (2^15 - 1);

L = (M+padLen)*N;   % samples per frame
num_full = floor(numel(hw_stream) / (2*L));
fprintf('Complete blocks at the DAC output: %d\n\n', num_full);
fprintf(' block  ref.block   pilot: max err / norm. err     data: max err / norm. err\n');
worst = 0;
for b = 1:num_full
    r = mod(b-1, num_blocks_seq) + 1;
    seg = hw_stream((b-1)*2*L + (1:2*L));
    ref = 1.5 * [txOut_s_Pdd * PILOT_GAIN_BOOST; txOut_matrix(:, r)];   % digital gain of 1.5 in the testbench
    ep = seg(1:L) - ref(1:L);
    ed = seg(L+1:end) - ref(L+1:end);
    worst = max([worst, max(abs(ep)), max(abs(ed))]);
    if b <= 2 || b >= num_blocks_seq - 2
        fprintf('  %3d     %3d       %.2e / %.4f%%            %.2e / %.4f%%\n', b, r, ...
            max(abs(ep)), 100*norm(ep)/norm(ref(1:L)), max(abs(ed)), 100*norm(ed)/norm(ref(L+1:end)));
    end
    if b > num_blocks_seq   % the same block one cycle later must be bit-identical to the first time
        seg1 = hw_stream((r-1)*2*L + (1:2*L));
        fprintf('        block %d vs block %d (same reference): %d different samples\n', b, r, nnz(seg ~= seg1));
    end
end
fprintf('\nWorst sample error over all %d blocks: %.2e (1 LSB = %.2e)\n', num_full, worst, 2^-15);

% Which reference data frame does the data frame of block 32 match?
seg = hw_stream(num_blocks_seq*2*L + L + (1:L));
c = zeros(1, num_blocks_seq);
for r = 1:num_blocks_seq
    c(r) = abs(seg' * txOut_matrix(:, r)) / (norm(seg)*norm(txOut_matrix(:, r)));
end
[cm, im_best] = max(c);
fprintf('Data frame of block %d: best match = reference block %d (correlation %.4f; next best %.4f)\n', ...
    num_blocks_seq+1, im_best, cm, max(c(setdiff(1:num_blocks_seq, im_best))));
