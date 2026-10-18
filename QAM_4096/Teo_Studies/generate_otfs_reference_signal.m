function [blocks_3d, output_matrix_16bit, num_blocks, fator_escala, tx_stream_final, tx_stream_pdd, y_s_all, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen)
%GENERATE_OTFS_REFERENCE_SIGNAL Deterministic LFSR-based OTFS reference signal (4096-QAM)
%   [BLOCKS_3D, OUTPUT_MATRIX_16BIT, NUM_BLOCKS, FATOR_ESCALA] =
%   GENERATE_OTFS_REFERENCE_SIGNAL(M, N, PADLEN) regenerates the fixed
%   96-bit LFSR sequence (seed 'ACE1' tiled x6, feedback taps at bits
%   [2,43,45] - NOT a tiling of the 4-QAM 16-bit poly '002D') shared by the
%   QAM_4096 study scripts, maps it to 4096-QAM (12 bits/symbol) and
%   reshapes it into a set of M-by-N delay-Doppler reference grids
%   (BLOCKS_3D), plus the matching raw bit matrix (OUTPUT_MATRIX_16BIT -
%   name kept for parity with the 4-QAM version, but it is now 96 columns
%   wide, not 16) used as the BER ground truth.
%
%   FATOR_ESCALA is the peak-normalization factor applied to the ideal
%   4096-QAM constellation so it fits the Q1.15 fixed-point range (see
%   scripts/main_calc.m). BLOCKS_3D is already scaled by it, so any hard
%   decision against it (e.g. via qamdemod) must divide by FATOR_ESCALA
%   first to get back integer symbol indices.
%
%   [..., TX_STREAM_FINAL, TX_STREAM_PDD] = GENERATE_OTFS_REFERENCE_SIGNAL(...)
%   additionally returns the ZP-OTFS-modulated time-domain waveform of the
%   first reference frame (TX_STREAM_FINAL) and of a single-bin theoretical
%   pilot grid (TX_STREAM_PDD).
%
%   [..., Y_S_ALL, TXOUT_MATRIX] = GENERATE_OTFS_REFERENCE_SIGNAL(...)
%   additionally returns the pre-ZP IFFT output (Y_S_ALL, M-by-N-by-NUM_BLOCKS)
%   and the ZP-OTFS-modulated waveform ((M+PADLEN)*N-by-NUM_BLOCKS, TXOUT_MATRIX)
%   for EVERY reference frame, not just the first.
%
%   All outputs past NUM_BLOCKS are only computed when requested (via
%   nargout), since the BER/EVM sweep scripts only need the first four.
%
%   Used by (the QAM_4096 versions of) snr_sweep_study.m, nvalue_study.m,
%   doppler_frac_study.m, spectrum_plots.m and Sim_Studies/main_OTFS_pipeline_4096.m.

    max_samples = 63488;
    n_bits = 96;

    % 96-bit LFSR seed: the 16-bit 'ACE1' pattern tiled x6 to fill the wider
    % register (the 4096-QAM LFSR is 96 bits wide because it feeds 8 hardware
    % lanes x 12 bits/symbol per cycle, vs. 8 x 2 = 16 bits for 4-QAM). 96
    % bits exceeds a double's exact integer range (2^53), so - unlike the
    % 4-QAM lfsr_galois_xnor.m (decimal state) - this uses lfsr_galois_xnor_vector,
    % which keeps the LFSR state as a logical bit vector throughout.
    seed_ace1 = logical([1,0,1,0, 1,1,0,0, 1,1,1,0, 0,0,0,1]);
    seed_vec = repmat(seed_ace1, 1, 6);
    poly_vec = false(1, n_bits);
    poly_vec([2, 43, 45]) = true;

    % Size the LFSR run to cover a whole number of M x N reference frames.
    % rows_per_block = M*N/8 doesn't depend on the QAM order (always 8
    % hardware lanes), so this matches the 4-QAM version exactly.
    linhas_por_trama = (M * N) / 8;
    num_tramas_disponiveis = floor(max_samples / linhas_por_trama);
    if num_tramas_disponiveis < 1
        num_tramas_disponiveis = 1;
    end
    n_steps = num_tramas_disponiveis * linhas_por_trama;

    output_matrix_16bit = double(lfsr_galois_xnor_vector(seed_vec, poly_vec, n_steps));

    % Pack each row's 8 groups of 12 bits (MSB-first) into integer symbol indices (0..4095)
    [Nsamples, ~] = size(output_matrix_16bit);
    matrix_of_integers = zeros(Nsamples, 8);
    p2 = 2.^(11:-1:0);
    for col = 1:8
        start_bit = (col - 1) * 12 + 1;
        end_bit   = col * 12;
        matrix_of_integers(:, col) = output_matrix_16bit(:, start_bit:end_bit) * p2(:);
    end

    % Ideal 4096-QAM constellation with the normalization of qam4096_scale (modulus of the corner point by default,
    % as in scripts/main_calc.m; 'peak' for the captures of the earlier builds, see qam4096_set_norm)
    constelacao_ideal = qammod(0:4095, 4096, 'UnitAveragePower', false);
    fator_escala = qam4096_scale();
    qam4096_lut_teo = constelacao_ideal * fator_escala;

    matrix_of_symbols = qam4096_lut_teo(matrix_of_integers + 1);

    % Divide the serialized symbol stream into MxN grids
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
        blocks_3d(:, :, b) = reshape(linear_data, M, N);
    end

    tx_stream_final = [];
    tx_stream_pdd = [];
    y_s_all = [];
    txOut_matrix = [];

    if nargout >= 5
        % ZP-OTFS-modulate the first reference frame (manual IFFT + ZP, serialized)
        Xgrid = blocks_3d(:, :, 1);
        y_s = ifft(Xgrid, [], 2);
        y_zp_s = [y_s; zeros(padLen, size(y_s, 2))];
        tx_stream_final = y_zp_s(:);
    end

    if nargout >= 6
        % Single-bin theoretical pilot grid (delay-Doppler impulse) - same
        % fixed amplitude regardless of QAM order, since it's not a data symbol
        pilotBin = floor(N/2) + 1;
        Pdd = zeros(M, N);
        Pdd(1, pilotBin) = exp(1i*pi/4);
        y_s_pdd = ifft(Pdd, [], 2);
        % Pilot boost (x16), applied after the Zak transform as in the DAC Output Controller of the
        % modulator (a 4-bit shift of the pilot frame); the delay-Doppler grid itself keeps magnitude 1.
        y_s_pdd = y_s_pdd * otfs_pilot_gain();
        y_zp_s_pdd = [y_s_pdd; zeros(padLen, size(y_s_pdd, 2))];
        tx_stream_pdd = y_zp_s_pdd(:);
    end

    if nargout >= 7
        % Pre-ZP IFFT output for every reference frame
        y_s_all = zeros(M, N, num_blocks, 'like', blocks_3d);
        for b = 1:num_blocks
            y_s_all(:, :, b) = ifft(blocks_3d(:, :, b), [], 2);
        end
    end

    if nargout >= 8
        % ZP-OTFS-modulated waveform for every reference frame
        txOut_matrix = zeros((M+padLen)*N, num_blocks);
        for b = 1:num_blocks
            y_zp_s = [y_s_all(:, :, b); zeros(padLen, N)];
            txOut_matrix(:, b) = y_zp_s(:);
        end
    end
end
