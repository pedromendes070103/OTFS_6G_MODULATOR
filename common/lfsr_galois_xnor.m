function out = lfsr_galois_xnor(seed, poly, n_bits, n_steps)
%LFSR_GALOIS_XNOR Replicates the Simulink "LFSR" block
%   (Type: Galois, Gate type: XNOR)
%
%   out = lfsr_galois_xnor(seed, poly, n_bits, n_steps)
%
%   seed     : initial value (decimal or hex, e.g. hex2dec('ACE1'))
%   poly     : feedback polynomial (decimal or hex, e.g. hex2dec('002D'))
%   n_bits   : number of bits in the LFSR (e.g. 16)
%   n_steps  : number of output samples to generate
%
%   out      : column vector of decimal outputs (state BEFORE each update,
%              matching the Simulink block's output convention)
%
%   Example (matches the block in the screenshot):
%       out = lfsr_galois_xnor(hex2dec('ACE1'), hex2dec('002D'), 16, 4);
%       % out = [44257; 22979; 45994; 26453]

    mask = bitshift(1, n_bits) - 1;
    s = bitand(seed, mask);
    out = zeros(n_steps, 1);

    for k = 1:n_steps
        out(k) = s;                                  % output = state BEFORE update

        msb = bitget(s, n_bits);                      % MSB before shifting out
        s = bitand(bitshift(s, 1), mask);              % shift left, keep n_bits
        s = bitxor(s, 1);                               % constant toggle of bit 0

        if msb == 0                                     % XNOR condition (inverted vs XOR)
            s = bitxor(s, poly);                         % apply full feedback polynomial
        end
    end
end
