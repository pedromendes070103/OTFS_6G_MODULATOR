function R = ifft_cmodel_overflow_4096(vivadoRoot, norm)
%IFFT_CMODEL_OVERFLOW_4096 Why the fixed-point simulation does not show the IFFT overflow of 4096-QAM.
%   Runs the bit-accurate C model of the AMD FFT v9.1 core (the one used by the Model Composer block,
%   simulation_model = xfftv9_cmodel) on its own, with the configuration of the 4096-QAM IFFT:
%   32 points, pipelined streaming I/O, scaled, convergent rounding, 16-bit data and phase factors,
%   SCALE_SCH = 011010 (= [2 2 1], stage 0 first), inverse transform. Every delay row of the 31
%   reference blocks is transformed, and the rows where the model raises its overflow flag are compared
%   with the rows predicted by ifft_overflow_4096.m, and its output with the ideal IFFT.
%
%   Result obtained: the overflow flag is raised in exactly the 83 predicted rows and in no other, but
%   the output of the model stays within 5e-5 of the ideal IFFT in all rows. The model detects the
%   overflow but does not reproduce the wrap-around of the hardware in its output data; since the
%   overflow flag was not enabled in the block, the fixed-point simulation passed without showing it.
%
%   The C model ships with Vivado (data/ip/xilinx/xfft_v9_1/cmodel). Its MEX example does not set the
%   generics C_NSSR and C_SYSTOLICFFT_INV, which makes the model reject the scaling schedule, so this
%   function builds the MEX from a patched copy in tempdir. Needs a C++ compiler configured for mex.
%
%   R = ifft_cmodel_overflow_4096()                          Vivado in C:/Xilinx/2025.1/Vivado
%   R = ifft_cmodel_overflow_4096('D:/Xilinx/2025.1/Vivado')
%   R = ifft_cmodel_overflow_4096([], 'modulus')   with the normalization by the modulus of the corner point
%                                                   (default 'peak': the earlier builds, where the overflow occurs)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if nargin < 1 || isempty(vivadoRoot), vivadoRoot = 'C:/Xilinx/2025.1/Vivado'; end
if nargin < 2 || isempty(norm), norm = 'peak'; end
qam4096_set_norm(norm);

%% Build the MEX of the C model (once)
cdir = fullfile(tempdir, 'xfft_v9_1_cmodel');
if ~isfile(fullfile(cdir, ['xfft_v9_1_bitacc_mex.' mexext]))
    zipFile = fullfile(vivadoRoot, 'data', 'ip', 'xilinx', 'xfft_v9_1', 'cmodel', 'xfft_v9_1_bitacc_cmodel_nt64.zip');
    if ~isfile(zipFile), error('C model not found: %s', zipFile); end
    unzip(zipFile, cdir);
    src = fullfile(cdir, 'xfft_v9_1_bitacc_mex.cpp');
    s = fileread(src);
    anchor = 'generics.C_HAS_ROUNDING = (int)input_val;';
    s = strrep(s, anchor, [anchor newline '  generics.C_NSSR = 1; generics.C_SYSTOLICFFT_INV = 0;']);
    fid = fopen(src, 'w'); fwrite(fid, s); fclose(fid);
    old = cd(cdir); c = onCleanup(@() cd(old));
    make_xfft_v9_1_mex();
    clear c
end
addpath(cdir);
setenv('PATH', [cdir pathsep getenv('PATH')]);    % DLLs of the C model

%% Reference grid and prediction (same rule as ifft_overflow_4096.m)
M = 512; N = 32; padLen = 40;
[blocks_3d, ~, num_blocks] = generate_otfs_reference_signal(M, N, padLen);
w4 = exp(1i*2*pi*(0:3).'*(0:3)/4);
predRow = false(M, num_blocks);
for b = 1:num_blocks
    X = blocks_3d(:,:,b);
    for c = 0:7
        cols = c + 1 + 8*(0:3);
        T = (X(:, cols) * w4) .* exp(1i*2*pi*c*(0:3)/N);
        predRow(max(max(abs(real(T)), abs(imag(T))), [], 2) >= 4, b) = true;
    end
end

%% C model on every delay row
g.C_NFFT_MAX = 5; g.C_ARCH = 3; g.C_HAS_NFFT = 0; g.C_USE_FLT_PT = 0;
g.C_INPUT_WIDTH = 16; g.C_TWIDDLE_WIDTH = 16; g.C_HAS_SCALING = 1; g.C_HAS_BFP = 0; g.C_HAS_ROUNDING = 1;
sch = [2 2 1];                                      % SCALE_SCH = 011010
q = @(x) round(x * 2^15) / 2^15;
ovf = false(M, num_blocks); errMax = zeros(M, num_blocks);
for b = 1:num_blocks
    for r = 1:M
        x = q(blocks_3d(r, :, b));
        x = min(max(real(x), -1), 1 - 2^-15) + 1i*min(max(imag(x), -1), 1 - 2^-15);
        [y, ~, o] = xfft_v9_1_bitacc_mex(g, 5, x, sch, 0);
        ovf(r, b) = o == 1; errMax(r, b) = max(abs(y(:).' - ifft(x)));
    end
end

fprintf('Rows predicted to overflow          : %d (in %d of the %d blocks)\n', nnz(predRow), nnz(any(predRow, 1)), num_blocks);
fprintf('Rows with the C model overflow flag : %d (%d of them predicted, %d not predicted)\n', nnz(ovf), nnz(ovf & predRow), nnz(ovf & ~predRow));
fprintf('Max error of the C model output vs ideal IFFT: %.2g (rows with overflow flag: %.2g)\n', max(errMax(:)), max([errMax(ovf); 0]));
R = struct('predRow', predRow, 'ovf', ovf, 'errMax', errMax);
end
