% 1. Importar o ficheiro CSV do ILA
% ILA capture (CSV export from Vivado). Set  ila_file = '<path>.csv'  before running to use another capture.
% Needs txOut_f and txOut_complex_DAC in the workspace: run Sim_Studies/main_OTFS_pipeline.m first (Simulink + Model Composer).
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if ~exist('ila_file', 'var'), ila_file = fullfile(otfs_root(), 'ILA', '03092026', 'iladata_begin.csv'); end
filename = ila_file;
opts = detectImportOptions(filename);
opts.DataLines = [3 Inf]; % Ignorar as duas primeiras linhas (nomes e Radix)
opts.VariableTypes(:) = {'char'}; % Ler tudo como texto para podermos processar o HEX
ila_table = readtable(filename, opts);

% 2. Mapear as colunas do CSV
% Baseado na tua lista, as colunas são:
% 1:Buffer, 2:Window, 3:Trigger, 4:probe0, ..., 10:probe6(valid), 12:probe8(Re0), 13:probe9(Im0)
valid_str = ila_table{:, 10}; % Probe 6: m_valid
re_str    = ila_table{:, 12}; % Probe 8: dac_re_out0
im_str    = ila_table{:, 13}; % Probe 9: dac_im_out0

% 3. Filtrar apenas as amostras onde o valid está a '1'
% O Vivado exporta em HEX, por isso procuramos a string '1' (ou ignoramos zeros)
valid_idx = contains(valid_str, '1');

re_hex_valid = re_str(valid_idx);
im_hex_valid = im_str(valid_idx);

% 4. Converter de HEX para Inteiro com sinal de 16 bits (Complemento para 2)
% hex2dec devolve um double. O typecast força a interpretação correta do sinal.
re_uint16 = uint16(hex2dec(re_hex_valid));
im_uint16 = uint16(hex2dec(im_hex_valid));

re_int16 = typecast(re_uint16, 'int16');
im_int16 = typecast(im_uint16, 'int16');

% 5. Converter para double complexo e aplicar o formato Q1.15
scaling_factor = 2^15 - 1;
ila_complex_out0 = double(re_int16)/scaling_factor + 1i * (double(im_int16)/scaling_factor);

% 6. Validar a primeira amostra do Hardware vs Teoria
ila_first_sample    = ila_complex_out0(1);
matlab_first_sample = txOut_f(1); % O teu vetor serializado

% Mostrar os resultados na Command Window
fprintf('\n--- RESULTADOS DA COMPARAÇÃO (Amostra 1) ---\n');
fprintf('Hardware ILA : %12.8f + %12.8fi\n', real(ila_first_sample), imag(ila_first_sample));
fprintf('Teoria MATLAB: %12.8f + %12.8fi\n', real(matlab_first_sample), imag(matlab_first_sample));

erro_absoluto = abs(ila_first_sample - matlab_first_sample);
fprintf('Erro Absoluto: %e\n\n', erro_absoluto);

%%
% 1. Determinar o número de amostras válidas capturadas pelo ILA
num_samples = length(ila_complex_out0);

% 2. Extrair as amostras teóricas equivalentes do vetor serializado (txOut_f)
% Como o teu vetor junta f0, f1, ..., f7, as amostras do f0 estão de 8 em 8
idx_f0 = 1:8:(num_samples * 8); 
matlab_out0_samples = txOut_f(idx_f0);

% 3. Calcular o erro absoluto (magnitude da diferença complexa)
% Usamos (:) para garantir que ambos são vetores coluna e a subtração é direta
error_magnitude = abs(ila_complex_out0(:) - matlab_out0_samples(:));

% 4. --- Geração do Gráfico Bonito (Academic Style) ---
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
fig = figure('Name', 'Hardware Verification Error', 'Position', [100, 100, 850, 400], 'Color', 'w');

% Plot principal da linha de erro (Laranja escuro para contraste profissional)
plot(1:num_samples, error_magnitude, 'LineWidth', 1.2, 'Color', [0.8500 0.3250 0.0980]); 

% Configurações dos Eixos e Grelha
grid on;
grid minor;
ax = gca;
ax.FontName = 'Times New Roman';
ax.XColor = [0.15 0.15 0.15];
ax.YColor = [0.15 0.15 0.15];
ax.Box = 'on';

% Títulos e Rótulos em Inglês (Pronto para a Tese)
xlabel('Sample Index', 'FontWeight', 'normal', 'FontName', 'Times New Roman');
ylabel('Absolute Error Magnitude', 'FontWeight', 'normal', 'FontName', 'Times New Roman');

% 5. Adicionar a Linha de Erro Médio (O "Flex" Técnico)
mean_err = mean(error_magnitude);
hold on;
yline(mean_err, '--k', 'LineWidth', 1.5, ...
    'Label', sprintf(' Mean Error: %.2e', mean_err), ...
    'LabelHorizontalAlignment', 'left', ...
    'LabelVerticalAlignment', 'bottom', ...
    'FontName', 'Times New Roman', 'FontSize', FS, 'FontWeight', 'normal');
hold off;

% 6. Ajustar Limites para não haver espaço morto
xlim([1 num_samples]);
max_err = max(error_magnitude);
if max_err > 0
    ylim([0 max_err * 1.2]); % Dá uma margem de respiração de 20% no topo
else
    ylim([0 1e-4]); % Fallback caso o erro seja exatamente zero
end

% 7. (Opcional) Exportar a imagem automaticamente com alta resolução (300 dpi)
% Descomenta a linha abaixo para gerar a imagem diretamente para a tua pasta
exportgraphics(fig, otfs_figpath('ila', 'ILA_error.png'), 'Resolution', 300);

%%
% 1. Importar o ficheiro CSV do ILA
filename = ila_file;
opts = detectImportOptions(filename);
opts.DataLines = [3 Inf]; % Ignorar cabeçalhos
opts.VariableTypes(:) = {'char'}; % Ler tudo como texto
ila_table = readtable(filename, opts);

% 2. Mapear as colunas do CSV
% NOTA: Pela tua string "0,0,0,1,1,0000,0,00000000...0000", o barramento de 
% 256 bits (64 carateres HEX) está na coluna 8. 
% Ajusta o número da coluna do "valid" conforme o teu ILA (ex: 4, 5 ou 7).
valid_str    = ila_table{:, 10}; % <--- AJUSTA AQUI: Coluna do sinal valid
data_256_str = ila_table{:, 8}; % <--- AJUSTA AQUI: Coluna dos 256 bits

% 3. Filtrar apenas as amostras onde o valid está a '1'
valid_idx = contains(valid_str, '1');
data_hex_valid = data_256_str(valid_idx);

% 4. Converter as strings de 256 bits em matrizes numéricas
% Converte para uma matriz N x 64 carateres
hex_mat = char(data_hex_valid); 
num_samples = size(hex_mat, 1);
ila_complex_matrix = zeros(num_samples, 8); % N linhas, 8 vias

scaling_factor = 2^15 - 1;

% O barramento tem 64 carateres HEX (esquerda=MSB, direita=LSB).
% Vamos "fatiar" a string da direita (S0) para a esquerda (S7).
for k = 0:7
    % Calcular os índices da fatia de 8 carateres (32 bits) de cada amostra
    % k=0 (S0) -> colunas 57 a 64
    % k=7 (S7) -> colunas 1 a 8
    start_col = 64 - (k * 8) - 7;
    
    % Dividir em Imaginário (primeiros 4 chars) e Real (últimos 4 chars)
    im_hex = hex_mat(:, start_col : start_col+3); 
    re_hex = hex_mat(:, start_col+4 : start_col+7);
    
    % Converter HEX -> uint16 -> int16
    re_int16 = typecast(uint16(hex2dec(re_hex)), 'int16');
    im_int16 = typecast(uint16(hex2dec(im_hex)), 'int16');
    
    % Aplicar formato Q1.15 e criar o número complexo na coluna correspondente
    ila_complex_matrix(:, k+1) = double(re_int16)/scaling_factor + 1i * (double(im_int16)/scaling_factor);
end

% 5. Serializar os 8 canais para comparar com o teu vetor de MATLAB
% Transpomos a matriz [N x 8] para [8 x N] e esticamos com (:)
% Assim o fluxo fica: S0(t1), S1(t1)... S7(t1), S0(t2), S1(t2)...
ila_complex_serial = ila_complex_matrix.';
ila_complex_serial = ila_complex_serial(:);

% 6. Alinhar e Comparar com o Vitis Model Composer (Teoria)
total_valid_samples = length(ila_complex_serial);
% O teu txOut_f já é um vetor serializado longo
matlab_samples = txOut_complex_DAC(1:total_valid_samples);
% 7. Mostrar Resultados do Primeiro Ciclo (8 Amostras)
fprintf('\n--- RESULTADOS DA COMPARAÇÃO (Primeiro Ciclo de Clock - 8 Vias) ---\n');
for i = 1:8
    fprintf('Via %d | ILA: %10.6f + %10.6fi  |  MATLAB: %10.6f + %10.6fi\n', ...
        i-1, real(ila_complex_serial(i)), imag(ila_complex_serial(i)), ...
        real(matlab_samples(i)), imag(matlab_samples(i)));
end

% 8. Erro Global
error_magnitude = abs(ila_complex_serial - matlab_samples(:));
fprintf('\nErro Absoluto Máximo em %d amostras: %e\n\n', total_valid_samples, max(error_magnitude));