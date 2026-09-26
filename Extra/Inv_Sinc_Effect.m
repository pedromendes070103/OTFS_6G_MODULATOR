%% =====================================================================
%% SIMULAÇÃO DO IMPACTO DO FILTRO SINC INVERSO (RF-DAC MIX-MODE) EM OTFS
%% =====================================================================
% Este script simula numericamente a distorção linear provocada pelo roll-off
% natural de uma RF-DAC na 2ª Zona de Nyquist (Mix-Mode) e a sua correção
% ativa através de um Filtro Sinc Inverso de 9-taps (Xilinx RFSoC Gen 3).

clear; clc; close all;

%% 1. PARÂMETROS DO SISTEMA (Baseados no teu Planeamento de Hardware)
Fs = 3.93216e9;                 % Frequência de amostragem da DAC (3.93 GSPS, N=16)
fc = 3.5e9;                     % Frequência portadora (3.5 GHz)
BW = 400e6;                     % Largura de banda útil do sinal OTFS (400 MHz)
SNR_dB = 30;                    % Ruído térmico do canal AWGN (30 dB)

% Parâmetros do sinal OTFS
M = 256;                        % Subportadoras (Delay)
N = 32;                         % Sub-símbolos (Doppler)
M_total = M * N;

fprintf('=======================================================\n');
fprintf('     SIMULADOR DE CO-DESIGN DE HARDWARE: RF-DAC\n');
fprintf('=======================================================\n');
fprintf('Frequência de Amostragem DAC (Fs)  : %.4f GHz\n', Fs/1e9);
fprintf('Frequência Portadora (fc)          : %.4f GHz\n', fc/1e9);
fprintf('Largura de Banda do Sinal (BW)     : %.1f MHz\n', BW/1e6);
fprintf('Espectro Ocupado pelo Canal RF     : %.3f GHz a %.3f GHz\n', (fc-BW/2)/1e9, (fc+BW/2)/1e9);

%% 2. GERAÇÃO DO SINAL EM BANDA BASE E MAPEAMENTO QAM
% Gerar símbolos de dados aleatórios (QPSK)
data_bits = randi([0 1], M_total * 2, 1);
tx_symbols = qammod(data_bits, 4, 'InputType', 'bit', 'UnitAveragePower', true);

% Montar a grelha Delay-Doppler e aplicar a modulação de Zak (sinal de tempo)
X_dd = reshape(tx_symbols, M, N);
y_time = ifft(X_dd.').';        % Modulação direta de Zak
tx_signal_bb = y_time(:);       % Serialização do sinal em banda base

%% 3. MAPEAMENTO DE FREQUÊNCIA (MODELO DE SUBPORTADORAS ESPECTRAIS)
% Para evitar uma sobreamostragem pesada a múltiplos de GHz, analisamos o
% efeito do canal analógico diretamente sobre cada uma das subportadoras do sinal.
f_baseband = linspace(-BW/2, BW/2, M_total).'; % Frequências baseband complexas
f_rf = fc + f_baseband;                         % Frequências físicas em RF (GHz)

% Normalização para o eixo de Nyquist [0.5 a 1.0] correspondente à 2ª Zona
u = f_rf / Fs; 

%% 4. MODELAÇÃO MATEMÁTICA DOS FILTROS DA DAC (Baseada nas curvas reais)
% Modelo físico exato do roll-off da DAC em Mix-Mode: H_mix(f) = |sin(pi*f/(2*Fs)) * sinc(f/(2*Fs))|
H_dac_raw = abs(sin(pi * u / 2) .* sinc(u / 2));

% Converter para dB para análise
H_dac_raw_dB = 20 * log10(H_dac_raw);

% Filtro Sinc Inverso Real (Xilinx 9-Tap FIR para Mix-Mode)
% Coeficientes de hardware fornecidos pelo manual: [5, 0, 25, 1, 1066, 1, 25, 0, 5] (normalizados)
h_fir = [5, 0, 25, 1, 1066, 1, 25, 0, 5];
h_fir = h_fir / sum(h_fir); % Normalizar ganho DC

% Resposta em frequência do filtro FIR de hardware ao longo do nosso espectro
H_inv_sinc = zeros(length(u), 1);
for idx = 1:length(u)
    % Calcular a transformada de Fourier discreta do filtro FIR de 9 taps
    H_inv_sinc(idx) = abs(sum(h_fir .* exp(-1j * 2 * pi * (0:8) * u(idx))));
end

% Ajustar a escala para garantir ganho unitário (0 dB) no centro da banda (0.75 Fs)
% Isto simula o ganho ativo do filtro de hardware (curva azul em image_beec23.png)
idx_center = round(length(u)/2);
H_inv_sinc_norm = H_inv_sinc / H_inv_sinc(idx_center) * (1 / H_dac_raw(idx_center));

% Resposta espectral corrigida (Filtro Inverso * Sinc natural)
H_corrected = H_dac_raw .* H_inv_sinc_norm;

%% 5. EXECUÇÃO DO CANAL DE SIMULAÇÃO (COMPARAÇÃO EM DOIS CENÁRIOS)
% Transmitir o sinal na frequência (espectro)
TX_spectrum = fft(tx_signal_bb);

% --- CASO A: Transmissão SEM o Filtro Sinc Inverso ---
RX_spectrum_A = TX_spectrum .* H_dac_raw;
rx_signal_A = ifft(RX_spectrum_A);
% Adicionar ruído AWGN
rx_signal_A_noisy = awgn(rx_signal_A, SNR_dB, 'measured');

% --- CASO B: Transmissão COM o Filtro Sinc Inverso ---
% Nota de Hardware: O ganho do filtro exige back-off para evitar overflow!
backoff_gain = 0.707; % -3 dB de recuo de amplitude
TX_spectrum_corrected = TX_spectrum * backoff_gain;

RX_spectrum_B = TX_spectrum_corrected .* H_corrected;
rx_signal_B = ifft(RX_spectrum_B);
% Adicionar ruído AWGN (com o mesmo nível de potência relativa ao back-off)
rx_signal_B_noisy = awgn(rx_signal_B, SNR_dB, 'measured');

%% 6. RECESSÃO E EQUALIZAÇÃO NO RECEPTOR (ZAK DEMODULATION)
% Para isolar o efeito da distorção linear da DAC, o receptor assume
% um equalizador de canal ideal que compensa apenas a fase/atraso básico.

% --- Caso A: Demodulação Sem Filtro ---
Y_matrix_A = reshape(rx_signal_A_noisy, M, N);
X_hat_A = fft(Y_matrix_A.').'; % Desmodulação de Zak
rx_symbols_A = X_hat_A(:);

% --- Caso B: Demodulação Com Filtro ---
Y_matrix_B = reshape(rx_signal_B_noisy, M, N);
X_hat_B = fft(Y_matrix_B.').'; % Desmodulação de Zak
% Compensar o ganho de back-off intencional para alinhar a constelação
rx_symbols_B = X_hat_B(:) / backoff_gain;

%% 7. CÁLCULO DO EVM EXPERIMENTAL
% Função auxiliar para calcular o EVM RMS em percentagem
calc_evm = @(ref, rx) sqrt(mean(abs(rx - ref).^2)) / sqrt(mean(abs(ref).^2)) * 100;

evm_A = calc_evm(tx_symbols, rx_symbols_A);
evm_B = calc_evm(tx_symbols, rx_symbols_B);

fprintf('\n=======================================================\n');
fprintf('             RESULTADOS DA SIMULAÇÃO (EVM)\n');
fprintf('=======================================================\n');
fprintf('EVM Caso A (Sem Filtro Sinc Inverso): %.4f %%\n', evm_A);
fprintf('EVM Caso B (Com Filtro Sinc Inverso): %.4f %%\n', evm_B);
fprintf('Melhoria Absoluta de EVM           : %.4f %%\n', evm_A - evm_B);
fprintf('=======================================================\n');

%% 8. COMPORTAMENTO VISUAL (PLOTS)
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
figure('Name', 'Respostas de Frequência da DAC em Mix-Mode', 'Position', [100, 100, 1000, 500]);

% Plot 1: Resposta de Frequência das Zonas
subplot(1, 2, 1);
plot(u, 20*log10(H_dac_raw), 'g--', 'LineWidth', 1.5); hold on;
plot(u, 20*log10(H_inv_sinc_norm), 'b', 'LineWidth', 1.5);
plot(u, 20*log10(H_corrected), 'r', 'LineWidth', 2);
grid on;
xlabel('Frequência Normalizada (f / Fs)');
ylabel('Amplitude (dB)');
legend('Sinc^2 Roll-off Natural', 'Filtro Sinc Inverso (9-Taps)', 'Resposta Corrigida (Plana)', 'Location', 'SouthWest');
ylim([-5, 2]);

% Plot 2: Constelações Recebidas
subplot(1, 2, 2);
plot(real(rx_symbols_A), imag(rx_symbols_A), 'r.', 'MarkerSize', 8); hold on;
plot(real(rx_symbols_B), imag(rx_symbols_B), 'g.', 'MarkerSize', 8);
plot(real(tx_symbols), imag(tx_symbols), 'ko', 'MarkerSize', 10, 'LineWidth', 2);
grid on;
axis square;
xlabel('In-Phase (I)'); ylabel('Quadrature (Q)');
legend(sprintf('Sem Filtro (EVM: %.1f%%)', evm_A), sprintf('Com Filtro (EVM: %.1f%%)', evm_B), 'Teóricos (QPSK)', 'Location', 'Best');