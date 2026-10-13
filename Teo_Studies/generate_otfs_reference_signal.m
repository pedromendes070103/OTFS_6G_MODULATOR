function [blocks_3d, output_matrix_16bit, num_blocks, tx_stream_final, tx_stream_pdd, y_s_all, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen)
%GENERATE_OTFS_REFERENCE_SIGNAL Deterministic LFSR-based OTFS reference signal
%   [BLOCKS_3D, OUTPUT_MATRIX_16BIT, NUM_BLOCKS] = GENERATE_OTFS_REFERENCE_SIGNAL(M, N, PADLEN)
%   regenerates the fixed LFSR sequence (seed 'ACE1', poly '002D') shared by
%   the Teo_Studies scripts, maps it to QPSK and reshapes it into a set of
%   M-by-N delay-Doppler reference grids (BLOCKS_3D), plus the matching raw
%   bit matrix (OUTPUT_MATRIX_16BIT) used as the BER ground truth.
%
%   [..., TX_STREAM_FINAL, TX_STREAM_PDD] = GENERATE_OTFS_REFERENCE_SIGNAL(...)
%   additionally returns the ZP-OTFS-modulated time-domain waveform of the
%   first reference frame (TX_STREAM_FINAL) and of a single-bin theoretical
%   pilot grid (TX_STREAM_PDD).
%
%   [..., Y_S_ALL, TXOUT_MATRIX] = GENERATE_OTFS_REFERENCE_SIGNAL(...)
%   additionally returns the pre-ZP IFFT output (Y_S_ALL, M-by-N-by-NUM_BLOCKS)
%   and the ZP-OTFS-modulated waveform ((M+PADLEN)*N-by-NUM_BLOCKS, TXOUT_MATRIX)
%   for EVERY reference frame, not just the first - needed to validate
%   hardware output against theory across multiple frames.
%
%   All of the above are only computed when requested (via nargout), since
%   the BER/EVM sweep scripts only need the first three outputs.
%
%   Used by nvalue_study.m, doppler_frac_study.m, snr_sweep_study.m,
%   spectrum_plots.m and Sim_Studies/main_OTFS_pipeline.m.

    max_samples = 63488;
    seed   = hex2dec('ACE1');
    poly   = hex2dec('002D');
    n_bits = 16;

    % Size the LFSR run to cover a whole number of M x N reference frames
    linhas_por_trama = (M * N) / 8;
    num_tramas_disponiveis = floor(max_samples / linhas_por_trama);
    if num_tramas_disponiveis < 1
        num_tramas_disponiveis = 1;
    end
    n_steps = num_tramas_disponiveis * linhas_por_trama;

    output_decimal = lfsr_galois_xnor(seed, poly, n_bits, n_steps);
    output_matrix_16bit = dec2bin(output_decimal, 16) - '0';

    % Pack bit pairs into 2-bit symbols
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

    if nargout >= 4
        % ZP-OTFS-modulate the first reference frame (manual IFFT + ZP, serialized)
        Xgrid = blocks_3d(:, :, 1);
        y_s = ifft(Xgrid, [], 2);
        y_zp_s = [y_s; zeros(padLen, size(y_s, 2))];
        tx_stream_final = y_zp_s(:);
    end

    if nargout >= 5
        % Single-bin theoretical pilot grid (delay-Doppler impulse)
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

    if nargout >= 6
        % Pre-ZP IFFT output for every reference frame
        y_s_all = zeros(M, N, num_blocks, 'like', blocks_3d);
        for b = 1:num_blocks
            y_s_all(:, :, b) = ifft(blocks_3d(:, :, b), [], 2);
        end
    end

    if nargout >= 7
        % ZP-OTFS-modulated waveform for every reference frame
        txOut_matrix = zeros((M+padLen)*N, num_blocks);
        for b = 1:num_blocks
            y_zp_s = [y_s_all(:, :, b); zeros(padLen, N)];
            txOut_matrix(:, b) = y_zp_s(:);
        end
    end
end
