% Calculations needed - lfsr sequence 16

% LUT 4-QAM
val_pos = fi(0.7071, 1, 16, 15);
val_neg = fi(-0.7071, 1, 16, 15);

% Bits: 00 -> I = +0.7071, Q = +0.7071
sym_00 = bitconcat(val_pos, val_pos);
% Bits: 01 -> I = -0.7071, Q = +0.7071
sym_01 = bitconcat(val_pos, val_neg);
% Bits: 10 -> I = +0.7071, Q = -0.7071
sym_10 = bitconcat(val_neg, val_pos);
% Bits: 11 -> I = -0.7071, Q = -0.7071
sym_11 = bitconcat(val_neg, val_neg);
qam4_lut = double([sym_00.int, sym_01.int, sym_10.int, sym_11.int]);

% Pilot Matrix
pilotBin = floor(N/2)+1;
Pdd = zeros(M,N);
Pdd(1,pilotBin) = exp(1i*pi/4);
Pdd_linear =  reshape(Pdd, [], 1);
pdd_256bit_fi = packTo256Bit(Pdd_linear);

rem_len = mod(length(Pdd_linear), 8);
if rem_len ~= 0
    Pdd_linear = [Pdd_linear; zeros(8 - rem_len, 1)];
end

num_words = length(Pdd_linear) / 8;
rom_data_double = zeros(num_words, 8);

for k = 1:num_words
    idx = (k-1)*8 + 1 : k*8;

    for j = 1:8
        sample = Pdd_linear(idx(j));

        I_fi = fi(real(sample), 1, 16, 15);
        Q_fi = fi(imag(sample), 1, 16, 15);

        % Concat in Hex (Q in MSB, I in LSB)
        hex_32bit = [hex(Q_fi), hex(I_fi)];

        % Hex to Double
        rom_data_double(k, j) = hex2dec(hex_32bit);
    end
end

rom_0 = rom_data_double(:, 1);
rom_1 = rom_data_double(:, 2);
rom_2 = rom_data_double(:, 3);
rom_3 = rom_data_double(:, 4);
rom_4 = rom_data_double(:, 5);
rom_5 = rom_data_double(:, 6);
rom_6 = rom_data_double(:, 7);
rom_7 = rom_data_double(:, 8);

pause(2);

% EXTRA DATA - lfsr seeds
lfsr_seeds = [65535, 43690, 21845, 1, 32768, 44257, 4660, 48879];

NUM = 4801;
step = round(NUM/4);

% Generate select_lfsr (vectorized, non-overlapping ranges)
select_lfsr = zeros(NUM, 1);
select_lfsr(1 : step) = 1;                 % T=1 to 1200
select_lfsr(step + 1 : 2*step) = 2;        % T=1201 to 2400
select_lfsr(2*step + 1 : 3*step) = 3;      % T=2401 to 3600
select_lfsr(3*step + 1 : end) = 4;         % T=3601 to the end (4801)

% Generate load_lfsr: pulses must line up exactly with the first cycle of each new seed
load_lfsr = zeros(NUM, 1);
load_lfsr([41, step + 1, 2*step + 1, 3*step + 1]) = 1;

% Discrete time vector (simulation step = T_sim)
tempo = (0:T_sim:T_sim*(NUM-1))';

% Package as 'timeseries' objects
ts_select_lfsr = timeseries(select_lfsr, tempo);
ts_load_lfsr   = timeseries(logical(load_lfsr), tempo);

%% AUX Functions
function out_fi = packTo256Bit(seq_in)
% 1. Padding: Force the vector length to be a multiple of 8
rem_len = mod(length(seq_in), 8);
if rem_len ~= 0
    pad_len = 8 - rem_len;
    seq_in = [seq_in; zeros(pad_len, 1)]; % Append zeros
end

% 2. Native Fixed-Point Quantization (Your Q15 method)
% Using (1, 16, 15) -> Signed, 16-bit word, 15-bit fraction
I_fi = fi(real(seq_in), 1, 16, 15);
Q_fi = fi(imag(seq_in), 1, 16, 15);

% Extract Hex strings directly from the fi objects (N x 4 char arrays)
I_hex = hex(I_fi);
Q_hex = hex(Q_fi);

% Concatenate into 32-bit samples (8 hex chars).
% Standard: Q in MSB (left), I in LSB (right).
sample_hex = [Q_hex, I_hex];

% 3. Build the 256-bit words (64 hex characters per word)
num_words = length(seq_in) / 8;

% Pre-allocate a character matrix to hold all 64-char hex strings
hex_matrix = repmat('0', num_words, 64);

for k = 1:num_words
    % Get the indices for the current block of 8 samples
    idx = (k-1)*8 + 1 : k*8;

    word_hex = '';
    % REVERSE LOOP: Sample 1 goes to LSB (right), Sample 8 goes to MSB (left)
    for j = 8:-1:1
        word_hex = [word_hex, sample_hex(idx(j), :)];
    end

    % Store in the character matrix
    hex_matrix(k, :) = word_hex;
end

% 4. Create the final 256-bit fi object
% We create it first, then assign the entire hex matrix in one vectorized operation!
out_fi = fi(zeros(num_words, 1), 0, 256, 0);
out_fi.hex = hex_matrix;
end
