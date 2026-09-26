function [Fs_opt, zona_nyquist, interp_opt, F_axi, F_fpga] = plan_freq(fc, BW)
    % Inputs:
    %   fc : Frequência da portadora pretendida (Hz) - ex: 3.5e9
    %   BW : Largura de banda do sinal OTFS (Hz) - ex: 400e6
    
    f_min = fc - (BW/2);
    f_max = fc + (BW/2);
    
    % Frequência de referência fixa imposta pela placa (LMK04828 no Vitis)
    F_ref_hardware = 245.76e6;
    
    % Possíveis Fs baseado no intervalo de multiplicadores (N)
    multiplicadores_validos = 5:28;
    Fs_pool = F_ref_hardware * multiplicadores_validos; 
    
    % Fatores de interpolação válidos e permitidos pelo IP Core da Xilinx RF-DAC
    interpolacoes_validas = [2, 3, 4, 5, 6, 8, 10, 12, 16, 20, 24, 40];
    
    % Estrutura para armazenar todos os candidatos válidos globalmente
    candidatos = [];
    
    % Percorre possíveis Fs
    for i = 1:length(Fs_pool)
        Fs_teste = Fs_pool(i);
        zona_teste = 0;
        
        % Testar a 1ª Zona de Nyquist (Janela plana segura: 5% a 45% de Fs)
        if (f_min >= 0.05 * Fs_teste) && (f_max <= 0.45 * Fs_teste)
            zona_teste = 1;
        % Testar a 2ª Zona de Nyquist (Janela plana segura: 55% a 95% de Fs)
        elseif (f_min >= 0.55 * Fs_teste) && (f_max <= 0.95 * Fs_teste)
            zona_teste = 2;
        end
        
        % Se for espectralmente compatível com o filtro analógico de reconstrução
        if zona_teste > 0
            % Percorre todas as interpolações para esta Fs específica
            for k = 1:length(interpolacoes_validas)
                int_teste = interpolacoes_validas(k);
                F_axi_teste = Fs_teste / int_teste;
                
                % Critério de Nyquist Digital: F_axi >= BW útil para evitar aliasing
                if F_axi_teste >= BW
                    % Registar este candidato viável
                    cand.Fs = Fs_teste;
                    cand.zona = zona_teste;
                    cand.interp = int_teste;
                    cand.F_axi = F_axi_teste;
                    cand.diff = F_axi_teste - BW; % Diferença residual
                    
                    candidatos = [candidatos; cand]; %#ok<AGROW>
                end
            end
        end
    end
    
    % Se nenhum candidato for viável em todo o espaço de busca, lança erro
    if isempty(candidatos)
        error('Erro: Não foi possível acomodar a BW nesta fc com as restrições de relógio e filtros da placa.');
    end
    
    % OTIMIZAÇÃO GLOBAL: Encontra a combinação (Fs, Interp) que minimiza a 
    % diferença absoluta (diff) através de todas as Fs e zonas testadas
    [~, idx_otimo] = min([candidatos.diff]);
    optimo = candidatos(idx_otimo);
    
    % Atribuir variáveis de saída baseadas no ótimo global absoluto
    Fs_opt = optimo.Fs;
    zona_nyquist = optimo.zona;
    interp_opt = optimo.interp;
    F_axi = optimo.F_axi;
    F_fpga = optimo.F_axi / 8; % Paralelização física de 8 canais
    
    % CÁLCULO DA BANDA ANALÓGICA MÁXIMA DISPONÍVEL NA ZONA ESCOLHIDA
    if zona_nyquist == 1
        f_util_min = 0.05 * Fs_opt;
        f_util_max = 0.45 * Fs_opt;
    else % zona_nyquist == 2
        f_util_min = 0.55 * Fs_opt;
        f_util_max = 0.95 * Fs_opt;
    end
    bw_analoga_disponivel = f_util_max - f_util_min; % Equivale a 0.40 * Fs_opt
    eficiencia_canal_analogo = (BW / bw_analoga_disponivel) * 100;
    
    % Displays
    fprintf('\n=======================================================\n');
    fprintf('          REAL HARDWARE FREQUENCY PLANNER\n');
    fprintf('=======================================================\n');
    fprintf('Frequência de Referência LMK (Vitis)  : %.2f MHz (LOCKED)\n', F_ref_hardware/1e6);
    fprintf('Frequência de Amostragem DAC recomendada: %.5f GHz\n', Fs_opt/1e9);
    fprintf('Zona de Nyquist selecionada             : %dª Zona\n', zona_nyquist);
    fprintf('Multiplicador do PLL interno RF-DAC (N) : x%d\n', round(Fs_opt/F_ref_hardware));
    fprintf('Fator de Interpolação DUC selecionado   : %d x\n', interp_opt);
    fprintf('-------------------------------------------------------\n');
    fprintf('OTIMIZAÇÃO DA LARGURA DE BANDA DIGITAL:\n');
    fprintf('  Largura de Banda Pedida (BW)          : %.2f MHz\n', BW/1e6);
    fprintf('  Taxa Digital Ótima Calculada (F_axi)  : %.2f MSPS\n', F_axi/1e6);
    fprintf('  Diferença Absoluta (F_axi - BW)       : %.2f MHz\n', (F_axi - BW)/1e6);
    fprintf('-------------------------------------------------------\n');
    fprintf('CAPACIDADE E LIMITES DA BANDA ANALÓGICA (RF Out):\n');
    fprintf('  Frequência Portadora Selecionada (fc) : %.2f MHz\n', fc/1e6);
    fprintf('  Gama de Transmissão Utilizada pelo Sinal: %.2f MHz a %.2f MHz\n', f_min/1e6, f_max/1e6);
    fprintf('  Banda Útil Analógica Total Disponível : %.2f MHz\n', bw_analoga_disponivel/1e6);
    fprintf('  Gama Plana Segura (Filtro Analógico)  : %.2f MHz a %.2f MHz\n', f_util_min/1e6, f_util_max/1e6);
    fprintf('  Eficiência de Ocupação da Banda Analóg.: %.1f %%\n', eficiencia_canal_analogo);
    fprintf('-------------------------------------------------------\n');
    fprintf('RELÓGIO DE PROCESSAMENTO EM HARDWARE:\n');
    fprintf('  Relógio de Processamento da FPGA (1/8)  : %.2f MHz\n', F_fpga/1e6);
    fprintf('=======================================================\n');
end
