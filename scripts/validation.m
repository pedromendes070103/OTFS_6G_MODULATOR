%DAC Verification - first frame
% Theory
% LFSR
seed_hex = 'ACE1';
seed = hex2dec(seed_hex);
mask = hex2dec('6804'); 

state = seed;
max_samples = 4096;
output_decimal = zeros(max_samples, 1);
output_decimal(1) = seed;

for i = 2:max_samples
    msb = bitget(state, 16);
    shifted_state = bitand(bitshift(state, 1), 65535);
    new_state = bitor(shifted_state, msb);
    
    if msb == 0
        new_state = bitxor(new_state, mask);
    end
    
    state = new_state;
    output_decimal(i) = state;
end

% Code for different MxN - guarantee LFSR sequence is appended if grid size
% is greater than LFSR sequence - 1 frame
tamanho_alvo = (M * N) / 8;

num_repeticoes = floor(tamanho_alvo / max_samples);
resto_amostras = mod(tamanho_alvo, max_samples);

output_decimal_expandido = [ ...
    repmat(output_decimal, num_repeticoes, 1); ...
    output_decimal(1:resto_amostras) ...
];
output_decimal = output_decimal_expandido;

output_matrix_16bit = dec2bin(output_decimal, 16) - '0';

% Join pair of bits
[Nsamples, ~] = size(output_matrix_16bit);

matrix_of_integers = zeros(Nsamples, 8);   

for new_col = 1:8
    idx_high = 2 * new_col - 1; 
    idx_low  = 2 * new_col;
    bit_high = output_matrix_16bit(:, idx_high);
    bit_low  = output_matrix_16bit(:, idx_low);
    matrix_of_integers(:, new_col) = (bit_high .* 2) + bit_low;
end

% QAM Mapping

val_pos = fi(0.7071, 1, 16, 15);
val_neg = fi(-0.7071, 1, 16, 15);

sym_00 = complex(val_pos, val_pos); % Bits: 00 -> I = +0.7071, Q = +0.7071
sym_01 = complex(val_neg, val_pos); % Bits: 01 -> I = -0.7071, Q = +0.7071
sym_10 = complex(val_pos, val_neg); % Bits: 10 -> I = +0.7071, Q = -0.7071
sym_11 = complex(val_neg, val_neg); % Bits: 11 -> I = -0.7071, Q = -0.7071

qam4_lut_teo = double([sym_00, sym_01, sym_10, sym_11]);

matrix_of_symbols = qam4_lut_teo(matrix_of_integers + 1);

% Now divide into MxN Xgrids
[Nsamples, ~] = size(matrix_of_symbols);
rows_per_block = M*N/8;

num_blocks = floor(Nsamples / rows_per_block);
blocks_3d = zeros(M, N, num_blocks, 'like', matrix_of_symbols);

flipped_symbols = matrix_of_symbols(:, 8:-1:1);

for b = 1:num_blocks
    start_row = (b - 1) * rows_per_block + 1;
    end_row   = b * rows_per_block;
    chunk = flipped_symbols(start_row:end_row, :);
    linear_data = chunk.';
    new_matrix = reshape(linear_data, M, N);
    
    blocks_3d(:, :, b) = new_matrix;
end

% Modulate theoretical matrices
rows_after_padding = M + padLen;
elements_per_block = rows_after_padding * N;

txOut_matrix = zeros(elements_per_block, num_blocks, 'like', blocks_3d);

for b = 1:num_blocks
    Xgrid = blocks_3d(:, :, b);
    y_s = ifft(Xgrid, [], 2);
    y_zp_s = [y_s; zeros(padLen, size(y_s, 2))];
    if b==1
    matrix1= y_zp_s;
    end
    txOut_s = y_zp_s(:);
    txOut_matrix(:, b) = txOut_s;
end
tx_stream_final = txOut_matrix(:);

% pdd
y_s_Pdd = ifft(Pdd, [], 2);
y_zp_s_Pdd = [y_s_Pdd; zeros(padLen, size(y_s_Pdd, 2))];
txOut_s_Pdd = y_zp_s_Pdd(:);

% Practice
tempo_reset = 40* T_sim;
tempo_proc = 2*(M*N/8)*T_sim;
tempo_3frames = (3*(M+padLen)*N/8)*T_sim;
tempo_t = tempo_reset+tempo_proc+tempo_3frames;

tempo_teste_str = num2str(tempo_t); 
set_param(novo_modelo, 'StopTime', tempo_teste_str);
out = sim(novo_modelo, 'SimulationMode', 'normal');

% Data Out Mounting
matrix=[out.data_out_f0(out.dac_valid == 1), out.data_out_f1(out.dac_valid == 1)...
    ,out.data_out_f2(out.dac_valid == 1), out.data_out_f3(out.dac_valid == 1)...
    ,out.data_out_f4(out.dac_valid == 1),out.data_out_f5(out.dac_valid == 1)...
    ,out.data_out_f6(out.dac_valid == 1),out.data_out_f7(out.dac_valid == 1)];

txOut_simul = reshape(matrix',[],1);

txOut_uint32 = uint32(txOut_simul);
txOut_imag_uint16 = bitshift(txOut_uint32, -16);
txOut_real_uint16 = bitand(txOut_uint32, 65535);
txOut_real_int = typecast(uint16(txOut_real_uint16), 'int16');
txOut_imag_int = typecast(uint16(txOut_imag_uint16), 'int16');

scaling_factor = 2^15 - 1;
txOut_combined = double(txOut_real_int)/scaling_factor + 1i * (double(txOut_imag_int)/scaling_factor);

txOut_valid = txOut_combined;

pilot_txOut = txOut_valid(1:(M+padLen)*N);
lfsr_txOut = txOut_valid((M+padLen)*N+1:2*((M+padLen)*N));
txOut_f = [pilot_txOut; lfsr_txOut];
lfsr_teo = tx_stream_final;
% lfsr_teo = tx_stream_final(1:(M+padLen)*N);
pdd_teo = txOut_s_Pdd;
teo_f = [pdd_teo; lfsr_teo];

erro=abs(teo_f - txOut_f);
erro_max = max(erro);
fprintf('Error Calculated: %e\n', erro_max);
limiar_tolerancia = 5e-5; 

if erro_max < limiar_tolerancia
    fprintf('Validated\n');
    set_param(novo_modelo, 'StopTime', '0');
else
    % Se o erro for grande, aborta o script antes de gastar tempo a gerar o IP
    FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
    set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
    figure;
    plot(abs(teo_f), 'b'); hold on;
    plot(abs(txOut_f), 'r--');
    legend('Teoria (MATLAB)', 'Hardware (Simulink)');
    grid on;

    close_system(novo_modelo, 0);
    
    error('VALIDATION FAILED: O sinal da DAC divergiu da teoria! Geração de IP cancelada.');
end