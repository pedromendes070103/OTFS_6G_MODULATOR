function out_matrix = lfsr_galois_xnor_vector(seed_vec, poly_vec, n_steps)
% LFSR alinhado com o Endianness do Simulink (Índice 1 = MSB)
    n_bits = length(seed_vec);
    s = logical(seed_vec);
    out_matrix = false(n_steps, n_bits);
    
    for k = 1:n_steps
        out_matrix(k, :) = s;
        msb = s(1); % O MSB está fisicamente à esquerda (índice 1)
        
        % 1. Shift para a esquerda (empurra tudo para o índice 1)
        s(1:end-1) = s(2:end);
        
        % 2. O LSB recebe o valor do MSB que caiu
        s(end) = msb; 
        
        % 3. Condição XNOR (Se MSB for 0, aplica XOR com o polinómio)
        if msb == 0
            s = xor(s, poly_vec);
        end
    end
end