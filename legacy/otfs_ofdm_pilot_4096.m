% =========================================================================
% SIMULADOR OTFS vs OFDM - ALTA PERFORMANCE (PCG & SPARSE)
% =========================================================================
clear; clc; close all;
t_total = tic;

%% General Parameters
M = 512;                % Subcarriers
N = 32;                 % Subsymbols/frame
B = 153.6e6;            % Bandwidth (256 MHz)
df = B/M;               % Frequency bin spacing
fc = 3.5e9;             % Carrier frequency
padLen = 40;            % ZP length
padType = 'ZP';         

% Pilot matrix definition
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = exp(1i*pi/4);
% %%
% clear txOut_matrix y_s_all y_zp_s_all;
% max_samples = 63488;
% 
% seed    = hex2dec('ACE1');
% poly    = hex2dec('002D');
% n_bits  = 16;
% 
% linhas_por_trama = (M * N) / 8; 
% num_tramas_disponiveis = floor(max_samples / linhas_por_trama);
% 
% if num_tramas_disponiveis < 1
%     num_tramas_disponiveis = 1;
% end
% 
% n_steps = num_tramas_disponiveis * linhas_por_trama; 
% 
% output_decimal = lfsr_galois_xnor(seed, poly, n_bits, n_steps);
% 
% % Code for different MxN - guarantee LFSR sequence is appended if grid size
% % is greater than LFSR sequence - 1 frame
% tamanho_alvo = (M * N) / 8;
% 
% num_repeticoes = floor(tamanho_alvo / max_samples);
% resto_amostras = mod(tamanho_alvo, max_samples);
% 
% output_decimal_expandido = [ ...
%     repmat(output_decimal, num_repeticoes, 1); ...
%     output_decimal(1:resto_amostras) ...
% ];
% 
% output_matrix_16bit = dec2bin(output_decimal, 16) - '0';
% 
% % Join pair of bits
% [Nsamples, ~] = size(output_matrix_16bit);
% 
% matrix_of_integers = zeros(Nsamples, 8);   
% 
% for new_col = 1:8
%     idx_high = 2 * new_col - 1; 
%     idx_low  = 2 * new_col;
%     bit_high = output_matrix_16bit(:, idx_high);
%     bit_low  = output_matrix_16bit(:, idx_low);
%     matrix_of_integers(:, new_col) = (bit_high .* 2) + bit_low;
% end
% 
% % QAM Mapping
% 
% val_pos = fi(0.7071, 1, 16, 15);
% val_neg = fi(-0.7071, 1, 16, 15);
% 
% sym_00 = complex(val_pos, val_pos); % Bits: 00 -> I = +0.7071, Q = +0.7071
% sym_01 = complex(val_neg, val_pos); % Bits: 01 -> I = -0.7071, Q = +0.7071
% sym_10 = complex(val_pos, val_neg); % Bits: 10 -> I = +0.7071, Q = -0.7071
% sym_11 = complex(val_neg, val_neg); % Bits: 11 -> I = -0.7071, Q = -0.7071
% 
% qam4_lut_teo = double([sym_00, sym_01, sym_10, sym_11]);
% 
% matrix_of_symbols = qam4_lut_teo(matrix_of_integers + 1);
% 
% % Now divide into MxN Xgrids
% [Nsamples, ~] = size(matrix_of_symbols);
% rows_per_block = M*N/8;
% 
% num_blocks = floor(Nsamples / rows_per_block);
% blocks_3d = zeros(M, N, num_blocks, 'like', matrix_of_symbols);
% 
% flipped_symbols = matrix_of_symbols(:, 8:-1:1);
% 
% for b = 1:num_blocks
%     start_row = (b - 1) * rows_per_block + 1;
%     end_row   = b * rows_per_block;
%     chunk = flipped_symbols(start_row:end_row, :);
%     linear_data = chunk.';
%     new_matrix = reshape(linear_data, M, N);
% 
%     blocks_3d(:, :, b) = new_matrix;
% end
% [num_rows, num_cols, ~] = size(blocks_3d);
% 
% % Pré-alocar matrizes 3D para guardar todas as iterações
% y_s_all = zeros(num_rows, num_cols, num_blocks);
% y_zp_s_all = zeros(num_rows + padLen, num_cols, num_blocks);
% 
% for b = 1:num_blocks
%     Xgrid = blocks_3d(:, :, b);
% 
%     % IFFT ao longo da dimensão 2
%     y_s = ifft(Xgrid, [], 2);
%     y_s_all(:, :, b) = y_s; % Guarda o resultado da IFFT para o bloco 'b'
% 
%     % Zero-Padding
%     y_zp_s = [y_s; zeros(padLen, size(y_s, 2))];
%     y_zp_s_all(:, :, b) = y_zp_s; % Guarda a grelha com ZP para o bloco 'b'
% 
%     % Serialização para a matriz final
%     txOut_s = y_zp_s(:);
%     txOut_matrix(:, b) = txOut_s;
% end
% tx_stream_final = txOut_matrix(:);

%%
% 1. Cria uma figura tradicional com o scatterplot
fig_export = scatterplot(Xhat_otfs(:));

% 2. Aplica as tuas formatações
axis([-1.5 1.5 -1.5 1.5]); % Força os limites de X e Y entre -2 e 2
grid on;

% 3. Exporta a figura usando a variável 'fig_export' em vez do 'gcf' instável
exportgraphics(fig_export, 'constelacao_otfs.pdf', 'ContentType', 'vector');
%%
% 1. Criar a figura explicitamente com fundo branco ('Color', 'w')
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig_export = figure('Color', 'w');

% 2. Desenhar os pontos usando a parte Real (I) e Imaginária (Q)
% Usamos um RGB Triplet [0, 0.2, 0.5] para obter um azul escuro/navy muito profissional
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);

% 3. Configurar as propriedades dos eixos (GCA - Get Current Axes)
ax = gca;
ax.Color = 'w';          % Garante que o fundo interno do gráfico é branco
ax.XColor = 'k';         % Eixo X em preto
ax.YColor = 'k';         % Eixo Y em preto
grid on;                 % Liga a grelha
ax.GridColor = [0.8, 0.8, 0.8]; % Grelha num cinzento muito suave para não sobrecarregar
ax.GridAlpha = 0.5;      % Opacidade da grelha

% 4. Alinhamento e Visibilidade dos 4 pontos
% Ajusta os limites se a tua constelação estiver normalizada com valores diferentes
axis([-1.5 1.5 -1.5 1.5]);       
axis square;             % CRÍTICO: Força o gráfico a ser um quadrado perfeito para a constelação não parecer distorcida

% 5. Adicionar as linhas de cruzamento no zero (Eixos I e Q clássicos)
hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha vertical tracejada cinzenta
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha horizontal tracejada cinzenta
hold off;

% 6. Labels profissionais
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

% 7. Exportar em vetor (PDF) com margens perfeitamente ajustadas
exportgraphics(fig_export, 'const_otfs.pdf', 'ContentType', 'vector');













%% Calculate Doppler index from velocity
G = 6.6743e-11;               
M_e = 5.9722e24;              
RE = 6371e3;                
H = 700e3; % sat altitude
v_kmh_target = sqrt((G * M_e) / (RE + H))*3.6; 

c = physconst('LightSpeed');
v_ms_target = v_kmh_target / 3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c (that assumes the
% full orbital velocity is radial, which a satellite passing overhead never
% achieves - see leo_doppler_profile.m/doppler_profile_plots.m). Use the
% radial-velocity component at the edge of the visible arc (min. elevation
% alpha_deg) instead - the true worst case for an observer directly below
% the orbital plane.
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c;

% Convert frequency to the OTFS grid index
T = ((M+padLen)/(M*df));
doppler_res = 1 / (N * T);
k_d = fd_target_Hz / doppler_res;

disp(['For v = ', num2str(v_kmh_target), ' km/h, use pathDopplers index: ', num2str(k_d)]);

k_d_integer = round(k_d);
disp(['Rounded to nearest integer grid bin: ', num2str(k_d_integer)]);
chanParams.pathDopplers = [k_d_integer,k_d_integer,k_d_integer,k_d_integer];
% chanParams.pathDopplers = [k_d,k_d,k_d,k_d];

%% Calculate delay index
% 1. Define the physical delays in nanoseconds (3GPP Dense Urban LOS 10 deg)
delays_ns = [0, 75.9, 151.8, 227.7];

% 2. Convert delays to seconds
delays_sec = delays_ns * 1e-9;

% 3. Calculate the delay grid resolution (seconds per bin)
delay_res = 1 / B; 

% 4. Convert physical time delays to fractional grid indices (vectorized)
l_d = delays_sec / delay_res; 

% 5. Round to the nearest integer bin (Hardware grid constraint)
chanParams.pathDelays = round(l_d);

% --- Display the mapping in the console for validation ---
fprintf('\n=== Channel Delay Mapping (Bandwidth = %.1f MHz) ===\n', B / 1e6);
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Exact Index: %6.2f -> Bin: %2d\n', ...
            i, delays_ns(i), l_d(i), chanParams.pathDelays(i));
end

%% Ganho Canal complexo
chanParams.pathGains    = [1,  0.264, 0.16, 0.097];

fsamp = M*df;            
Meff = M + padLen;       
numSamps = Meff * N;     
T = ((M+padLen)/(M*df)); 
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T); 
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

for k = 1:length(chanParams.pathDelays)
    fprintf('Scatterer %d\n',k);
    fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
    fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
        chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
end
% --- Custom Demapper para 4096-QAM ---


%% Canal simplificado:
G = 6.6743e-11;               
M_e = 5.9722e24;              
RE = 6371e3;                
H = 700e3; % sat altitude
v_kmh_target = sqrt((G * M_e) / (RE + H))*3.6; 

c = physconst('LightSpeed');
v_ms_target = v_kmh_target / 3.6;

% Worst-case physical Doppler (Hz): NOT v_ms_target*fc/c (that assumes the
% full orbital velocity is radial, which a satellite passing overhead never
% achieves - see leo_doppler_profile.m/doppler_profile_plots.m). Use the
% radial-velocity component at the edge of the visible arc (min. elevation
% alpha_deg) instead - the true worst case for an observer directly below
% the orbital plane.
alpha_deg = 5; % Minimum elevation angle (deg) defining the visible arc
T_orbit = (2*pi*(RE+H)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c;

% Convert frequency to the OTFS grid index
T = ((M+padLen)/(M*df));
doppler_res = 1 / (N * T);
k_d = fd_target_Hz / doppler_res;

disp(['For v = ', num2str(v_kmh_target), ' km/h, use pathDopplers index: ', num2str(k_d)]);

k_d_integer = round(k_d);
disp(['Rounded to nearest integer grid bin: ', num2str(k_d_integer)]);
chanParams.pathDopplers = [k_d_integer, k_d_integer, k_d_integer];


delays_ns = [0,5,10];

% 2. Convert delays to seconds
delays_sec = delays_ns * 1e-9;

% 3. Calculate the delay grid resolution (seconds per bin)
delay_res = 1 / B; 

% 4. Convert physical time delays to fractional grid indices (vectorized)
l_d = delays_sec / delay_res; 

% 5. Round to the nearest integer bin (Hardware grid constraint)
chanParams.pathDelays = round(l_d);

% --- Display the mapping in the console for validation ---
fprintf('\n=== Channel Delay Mapping (Bandwidth = %.1f MHz) ===\n', B / 1e6);
for i = 1:length(delays_ns)
    fprintf('Tap %d: %7.1f ns -> Exact Index: %6.2f -> Bin: %2d\n', ...
            i, delays_ns(i), l_d(i), chanParams.pathDelays(i));
end


chanParams.pathGains    = [1,0.5,0.25];

fsamp = M*df;            
Meff = M + padLen;       
numSamps = Meff * N;     
T = ((M+padLen)/(M*df)); 
chanParams.pathDopplerFreqs = chanParams.pathDopplers * 1/(N*T); 
Es = mean(abs(pskmod(0:3,4,pi/4).^ 2));

for k = 1:length(chanParams.pathDelays)
    fprintf('Scatterer %d\n',k);
    fprintf('\tDelay = %5.2f us\n', 1e6*chanParams.pathDelays(k)/(Meff*df));
    fprintf('\tRelative Doppler shift = %5.0f Hz (%5.0f km/h)\n', ...
        chanParams.pathDopplerFreqs(k), (physconst('LightSpeed')*chanParams.pathDopplerFreqs(k)/fc)*(3600/1000));
end

%% 4. INICIALIZAÇÃO DAS MÉTRICAS
% custom_demapper = @(Grid) my_4096_demapper(Grid);
% 1. Custom demapper para 4096-QAM (Devolve apenas matriz de inteiros M*N/8 x 8)
% Nota: Requer que a variável 'fator_escala' gerada na LUT esteja disponível aqui!
custom_demapper = @(Grid) ...
    reshape( ...
        qamdemod(reshape(Grid(:), 8, []).' / fator_escala, 4096, 'UnitAveragePower', false), ...
        [], 8 ...
    );
num_max_tramas_teste = 100;
% SNR_vec = [30, 35, 40, 45, 50];
% SNR_vec = 30:5:70;
SNR_vec = 40;

berOTFS_vec = zeros(length(SNR_vec), 1);
evmOTFS_vec = zeros(length(SNR_vec), 1);
evmMeas = comm.EVM('Normalization', 'Average constellation power');

for idx = 1:length(SNR_vec)
    SNRdB = SNR_vec(idx);
    n0 = Es / (10^(SNRdB/10));
    
    % Inicialização das métricas para a SNR atual
    total_evm = 0;
    total_erros = 0;
    total_bits = 0;
    
    for num_tramas = 1:num_max_tramas_teste
        % Garante que as tramas rodam ciclicamente (1 a 31)
        idx_trama_matriz = mod(num_tramas - 1, 31) + 1;
        Xgrid = blocks_3d(:, :, idx_trama_matriz);
        
        % --- FASE A: ESTIMAÇÃO DE CANAL (PILOTO TEÓRICO) ---
        txOut_pilot = helperOTFSmod(Pdd_pilot, padLen, padType);
        dopplerOut_pilot = dopplerChannel(txOut_pilot, fsamp, chanParams);
        chOut_pilot = awgn(dopplerOut_pilot, SNRdB, 'measured');
        Ydd_pilot = helperOTFSdemod(chOut_pilot(1:numSamps), M, padLen, 0, padType);
        
        Hdd = Ydd_pilot * conj(Pdd_pilot(1,pilotBin)) / (abs(Pdd_pilot(1,pilotBin))^2 + n0);
        limiar = 0.001 * max(abs(Hdd(:)));
        [lp,vp] = find(abs(Hdd) >= limiar);
        
        chanEst.pathGains = diag(Hdd(lp,vp));   
        chanEst.pathDelays = lp - 1;            
        chanEst.pathDopplers = vp - pilotBin; 
        
        % --- FASE B: DADOS E EQUALIZAÇÃO ---
        txOut_otfs_d = helperOTFSmod(Xgrid, padLen, padType);
        dopplerOut_otfs_d = dopplerChannel(txOut_otfs_d, fsamp, chanParams);
        chOut_otfs_d = awgn(dopplerOut_otfs_d, SNRdB, 'measured'); 
        
        % =========================================================
        % [MODO DE VALIDAÇÃO BIT-TRUE] - Bypass direto sem canal
        % rxWindow = txOut_otfs_d(1:numSamps);
        % Xhat_otfs = helperOTFSdemod(rxWindow, M, padLen, 0, padType);
        % =========================================================
        
        % =========================================================
        % [MODO REAL LMMSE] - Para curvas de BER na Tese, descomentar:
        % rxWindow = chOut_otfs_d(1:numSamps);
        % G = sparse(getG(M, N, chanEst, padLen, padType));
        % [y_otfs, ~] = pcg((G'*G) + n0*speye(Meff*N), G'*rxWindow, 1e-6, 200);
        % Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
        % =========================================================

        % =========================================================
        % [MODO REAL LMMSE - ALTA PRECISÃO 4096-QAM]
        rxWindow = chOut_otfs_d(1:numSamps);
        G = sparse(getG(M, N, chanEst, padLen, padType));
        
        % Forçar uma matriz pura (sem Viés LMMSE) a altas SNRs (>40dB)
        if SNRdB > 45
            regularizacao = 1e-10 * speye(Meff*N); % Pseudo Zero-Forcing puro
        else
            regularizacao = n0 * speye(Meff*N);    % LMMSE normal
        end
        
        % Aumentar iterações para 800 e recolher a 'flag' do MATLAB
        [y_otfs, flag_pcg, relres_pcg, iter_pcg] = pcg((G'*G) + regularizacao, G'*rxWindow, 1e-8, 800);
        
        if flag_pcg ~= 0
            fprintf('    [!] AVISO: O PCG desistiu na iter %d. Erro matemático residual: %.2e\n', iter_pcg, relres_pcg);
        end
        
        Xhat_otfs = helperOTFSdemod(y_otfs, M, padLen, 0, padType);
        % =========================================================
        
        Xhat_otfs_teo = Xhat_otfs;
        
        % --- 1. DESFAZER O RESHAPE (M x N) E A TRANSPOSIÇÃO DO TX ---
        % linear_data era [8 x (M*N/8)]. O reshape reconstrói linear_data:
        linear_data_rx = reshape(Xhat_otfs_teo, 8, M*N/8);
        
        % Desfazer a transposta para recuperar a matriz original [(M*N/8) x 8]:
        chunk_rx_flipped = linear_data_rx.';
        
        % --- 2. DESFAZER O FLIP DE COLUNAS (8:-1:1) ---
        chunk_rx = chunk_rx_flipped(:, 8:-1:1);
        
        % --- 3. DESFAZER ESCALA E QAM DEMOD ---
        syms_rx = chunk_rx / fator_escala;
        rx_integers = qamdemod(syms_rx, 4096, ...
                               'UnitAveragePower', false, ...
                               'OutputType',       'integer');
        % rx_integers tem dimensão [(M*N/8) x 8]
        
        % --- 4. INTEIROS (0..4095) -> 96 BITS POR LINHA (MSB-FIRSTs) ---
        p2 = 2.^(11:-1:0);   % [2048, 1024, ..., 1]
        rx_bits_reshaped = zeros(M*N/8, 96);
        for col = 1:8
            sym_col = rx_integers(:, col);
            for b = 1:12
                % Extrai o bit 'b' (b=1 é MSB/2048, b=12 é LSB/1)
                rx_bits_reshaped(:, 12*(col-1) + b) = bitand(floor(sym_col / p2(b)), 1);
            end
        end
        
        % --- 5. EXTRAÇÃO DOS BITS REAIS DO LFSR (CORREÇÃO DE SINCRONIA) ---
        rows_per_frame = M * N / 8;
        
        % CRÍTICO: idx_start usa idx_trama_matriz para garantir alinhamento absoluto!
        idx_start = (idx_trama_matriz - 1) * rows_per_frame + 1;
        idx_end   = idx_start + rows_per_frame - 1;
        
        tx_bits_reais = bits_gerados(idx_start:idx_end, :);
        
        % --- 6. CÁLCULO DA BER E EVM ---
        erros_locais = biterr(tx_bits_reais(:), rx_bits_reshaped(:));
        total_erros  = total_erros + erros_locais;
        total_bits   = total_bits  + numel(tx_bits_reais);
        
        total_evm = total_evm + evmMeas(Xgrid(:), Xhat_otfs_teo(:));
    end
    
    berOTFS_vec(idx) = total_erros / total_bits;
    evmOTFS_vec(idx) = total_evm  / num_max_tramas_teste;
    
    fprintf('SNR %2d dB | BER: %.2e | EVM: %.2f%%\n', ...
            SNRdB, berOTFS_vec(idx), evmOTFS_vec(idx));
end

%% TRANSMITTED
% 1. Criar a figura explicitamente com fundo branco ('Color', 'w')
fig_export = figure('Color', 'w');

% 2. Desenhar os pontos usando a parte Real (I) e Imaginária (Q)
% Usamos um RGB Triplet [0, 0.2, 0.5] para obter um azul escuro/navy muito profissional
plot(real(Xgrid(:)), imag(Xgrid(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);

% 3. Configurar as propriedades dos eixos (GCA - Get Current Axes)
ax = gca;
ax.Color = 'w';          % Garante que o fundo interno do gráfico é branco
ax.XColor = 'k';         % Eixo X em preto
ax.YColor = 'k';         % Eixo Y em preto
grid on;                 % Liga a grelha
ax.GridColor = [0.8, 0.8, 0.8]; % Grelha num cinzento muito suave para não sobrecarregar
ax.GridAlpha = 0.5;      % Opacidade da grelha

% 4. Alinhamento e Visibilidade dos 4 pontos
% Ajusta os limites se a tua constelação estiver normalizada com valores diferentes
axis([-1.5 1.5 -1.5 1.5]);       
axis square;             % CRÍTICO: Força o gráfico a ser um quadrado perfeito para a constelação não parecer distorcida

% 5. Adicionar as linhas de cruzamento no zero (Eixos I e Q clássicos)
hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha vertical tracejada cinzenta
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha horizontal tracejada cinzenta
hold off;

% 6. Labels profissionais
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

% 7. Exportar em vetor (PDF) com margens perfeitamente ajustadas
exportgraphics(fig_export, 'const_otfs_4096.pdf', 'ContentType', 'vector');


%% RECEIVED
% 1. Criar a figura explicitamente com fundo branco ('Color', 'w')
fig_export = figure('Color', 'w');

% 2. Desenhar os pontos usando a parte Real (I) e Imaginária (Q)
% Usamos um RGB Triplet [0, 0.2, 0.5] para obter um azul escuro/navy muito profissional
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', 'Color', [0, 0.2, 0.5], 'MarkerSize', 6);

% 3. Configurar as propriedades dos eixos (GCA - Get Current Axes)
ax = gca;
ax.Color = 'w';          % Garante que o fundo interno do gráfico é branco
ax.XColor = 'k';         % Eixo X em preto
ax.YColor = 'k';         % Eixo Y em preto
grid on;                 % Liga a grelha
ax.GridColor = [0.8, 0.8, 0.8]; % Grelha num cinzento muito suave para não sobrecarregar
ax.GridAlpha = 0.5;      % Opacidade da grelha

% 4. Alinhamento e Visibilidade dos 4 pontos
% Ajusta os limites se a tua constelação estiver normalizada com valores diferentes
axis([-1.5 1.5 -1.5 1.5]);       
axis square;             % CRÍTICO: Força o gráfico a ser um quadrado perfeito para a constelação não parecer distorcida

% 5. Adicionar as linhas de cruzamento no zero (Eixos I e Q clássicos)
hold on;
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha vertical tracejada cinzenta
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5); % Linha horizontal tracejada cinzenta
hold off;

% 6. Labels profissionais
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

% 7. Exportar em vetor (PDF) com margens perfeitamente ajustadas
exportgraphics(fig_export, 'const_otfs.pdf', 'ContentType', 'vector');


%% sobrepos - diagrama constelacao:
%
% 1. Criar a figura explicitamente com fundo branco e tamanho quadrado
fig_export = figure('Color', 'w', 'Position', [100, 100, 550, 550]);

hold on; % Fundamental para desenhar um por cima do outro

% 2. Desenhar a Constelação Teórica (Fundo)
% Usamos um azul claro (cyan suave) e um ponto ligeiramente maior
plot(real(Xgrid(:)), imag(Xgrid(:)), '.', ...
    'Color', [0.3010 0.7450 0.9330], 'MarkerSize', 8, ...
    'DisplayName', 'Tx');

% 3. Desenhar a Constelação do Simulink (Frente)
% Usamos o teu azul navy profissional, ligeiramente mais pequeno para ver o contraste
plot(real(Xhat_otfs(:)), imag(Xhat_otfs(:)), '.', ...
    'Color', [0, 0.2, 0.5], 'MarkerSize', 6, ...
    'DisplayName', 'Rx');

% 4. Adicionar as linhas de cruzamento no zero
% O 'HandleVisibility', 'off' impede que estas linhas apareçam na legenda!
xline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off'); 
yline(0, '--', 'Color', [0.6 0.6 0.6], 'LineWidth', 0.5, 'HandleVisibility', 'off'); 

hold off;

% 5. Configurar as propriedades dos eixos
ax = gca;
ax.Color = 'w';
ax.XColor = 'k';
ax.YColor = 'k';
grid on;
ax.GridColor = [0.8, 0.8, 0.8];
ax.GridAlpha = 0.5;

% 6. Alinhamento, Visibilidade e Legenda
axis([-1.5 1.5 -1.5 1.5]);       
axis square; % CRÍTICO: Força o quadrado perfeito
legend('Location', 'northeast', 'FontName', 'Arial');

% 7. Labels profissionais
xlabel('In-Phase (I)', 'FontName', 'Arial');
ylabel('Quadrature (Q)', 'FontName', 'Arial');

% 8. Exportar em vetor (PDF)
exportgraphics(fig_export, 'const_otfs_4096.pdf', 'ContentType', 'vector');
disp('Constelação comparativa guardada como "const_otfs_4096.pdf"');

%% =========================================================================
%  6. GERAÇÃO AUTOMÁTICA DO GRÁFICO (DUAL Y-AXIS)
% =========================================================================
figure('Name', 'OTFS Performance Metrics', 'Color', [1 1 1]);
set(gcf, 'Position', [100, 100, 750, 400]); % Tamanho ideal para embutir no Word/LaTeX

% --- Configuração do Eixo Esquerdo (BER) ---
yyaxis left
semilogy(SNR_vec, berOTFS_vec, '-o', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0 0.4470 0.7410]);
ylabel('Bit Error Rate (BER)', 'FontWeight', 'normal', 'Color', [0 0.4470 0.7410]);
set(gca, 'YColor', [0 0.4470 0.7410]);
grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');

% --- Configuração do Eixo Direito (EVM) ---
yyaxis right
plot(SNR_vec, evmOTFS_vec, '-s', 'LineWidth', 2, 'MarkerSize', 4, 'Color', [0.8500 0.3250 0.0980]);
ylabel('Error Vector Magnitude (EVM) [%]', 'FontWeight', 'normal', 'Color', [0.8500 0.3250 0.0980]);
set(gca, 'YColor', [0.8500 0.3250 0.0980]);

% --- Customização Geral do Gráfico ---
xlabel('Signal-to-Noise Ratio (SNR) [dB]', 'FontWeight', 'normal');

% Adicionar legenda unificada
lines = findobj(gcf, 'Type', 'Line');
legend(lines(2:-1:1), {'Uncoded BER', 'RMS EVM'}, 'Location', 'SouthWest');

% Exportação automatizada em formato vetorial PDF (perfeito para a Dissertação)
exportgraphics(gcf, 'OTFS_BER_EVM_Performance_4096.pdf', 'ContentType', 'vector');
disp('Gráfico final vetorial guardado com sucesso como "OTFS_BER_EVM_Performance.pdf"!');


%% COMPARISON Spectrum
% 1. PROCESSAR SINAL TRANSMITIDO (Tx - Baseband/Theoretical)
tx_stream_pdd=txOut_pilot;
tx_stream_final=txOut_otfs_d;
tx_stream_combined = [tx_stream_pdd; tx_stream_final(1:(M+padLen)*N)]; 
fsamp = 153.6e6;
L = 2; 
txOut_oversampled = resample(tx_stream_combined, L, 1);
fsamp_new = fsamp * L;

[pxx_tx, f] = pwelch(txOut_oversampled, hanning(2048), 1024, 4096, fsamp_new, 'centered');
% Importante: Normalizamos o Tx pelo seu próprio máximo
mag_dB_tx = 10*log10(pxx_tx / max(pxx_tx)); 

% 2. PROCESSAR SINAL RECEBIDO (Rx - Após Canal LEO)
tx_stream_combined_rec = [chOut_pilot(1:numSamps); chOut_otfs_d(1:numSamps)];
txOut_oversampled_rec = resample(tx_stream_combined_rec, L, 1);

[pxx_rx, ~] = pwelch(txOut_oversampled_rec, hanning(2048), 1024, 4096, fsamp_new, 'centered');
% CRÍTICO: O Rx é normalizado pelo máximo do TX para manter a proporção real ganho/atenuacao!
mag_dB_rx = 10*log10(pxx_rx / max(pxx_tx)); 

% 3. CÁLCULO DO SNR DIRETAMENTE DO ESPETRO (Algoritmo Técnico)
% Vamos definir a banda útil (ex: centro do espetro, perto de 0 MHz)
% E as guard bands (ex: extremidades do gráfico onde só há ruído)
idx_banda_util = (f > -40e6 & f < 40e6);   % Ajusta estes valores à largura real do teu sinal
idx_guard_band = (f < -100e6 | f > 100e6); % Zona onde o sinal já morreu e só há tapete de ruído

potencia_sinal_ruido = mean(pxx_rx(idx_banda_util));
potencia_ruido_puro = mean(pxx_rx(idx_guard_band));

% SNR linear = (S+N - N) / N = S/N
snr_estimado_linear = (potencia_sinal_ruido - potencia_ruido_puro) / potencia_ruido_puro;
SNR_estimado_dB = 10*log10(max(snr_estimado_linear, 1e-3)); % Evita log10(0)

fprintf('\n=== Análise Espetral ===\n');
fprintf('SNR Estimado através do Espetro do Recetor: %.2f dB\n', SNR_estimado_dB);

% 4. PLOT COMPARATIVO PROFISSIONAL
figure('Color', 'w', 'Position', [100, 100, 650, 450]);
hold on;

% Espectro de Transmissão (Azul Navy, linha mais grossa por baixo)
plot(f/1e6, mag_dB_tx, 'Color', [0, 0.2, 0.5], 'LineWidth', 2, 'DisplayName', 'Transmitted Signal (Tx_{BB})');

% Espectro de Receção (Laranja Alerta, linha mais fina por cima)
plot(f/1e6, mag_dB_rx, 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 1, 'DisplayName', 'Received Signal (Rx_{BB})');

grid on;
set(gca, 'XMinorGrid', 'on', 'YMinorGrid', 'on', 'GridLineStyle', ':');
xlim([-fsamp_new/2e6, fsamp_new/2e6]);
ylim([-120 5]);

xlabel('Frequency (MHz)', 'FontWeight', 'normal');
ylabel('Normalized PSD (dB)', 'FontWeight', 'normal');
legend('Location', 'best');

hold off;

% Exportar a figura final combinada
exportgraphics(gcf, 'PSD_tx_rx_comparison_4096.pdf', 'ContentType', 'vector');



%% Funções Auxiliares
function y = dopplerChannel(x,fs,chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize+maxPathDelay,1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize+maxPathDelay,1);
        pathShift = frequencyOffset(x,fs,chanParams.pathDopplerFreqs(k));
        pathOut(1+chanParams.pathDelays(k):chanParams.pathDelays(k)+txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M,N,chanParams,padLen,padType)
    if strcmp(padType,'ZP') || strcmp(padType,'CP')
        Meff = M + padLen;  
        % Correção de segurança: garante que atrasos maiores não rebentam a matriz
        lmax = max(padLen, max(chanParams.pathDelays)); 
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);  
    end
    MN = Meff*N;
    P = length(chanParams.pathDelays);  
    
    g = zeros(lmax+1,MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p); 
        g(lp+1,:) = g(lp+1,:) + gp*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end    
    
    G = sparse(MN,MN);
    % OTIMIZAÇÃO 4: spdiags em vez de diag. Evita criação de sub-matrizes densas!
    for l = unique(chanParams.pathDelays).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN); 
    end
end


