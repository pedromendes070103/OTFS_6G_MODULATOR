% =========================================================================
% BER / EVM vs. SNR: THEORY CHECK (QPSK IN AWGN) AND IMPLEMENTATION LOSS
% =========================================================================
% Shows, step by step, how SNR is defined in a simulation, what the
% theoretical QPSK curves are, and how far the OTFS results are from them.
%
% Part 1 - self-contained. Plain QPSK over AWGN (no OTFS): checks that the
%          noise generated for a given SNR gives exactly the theoretical
%          BER and EVM. This is the "is my SNR handled correctly?" test.
% Part 2 - optional. If the workspace holds SNR_vec, berOTFS_vec and
%          evmOTFS_vec (e.g. after running snr_sweep_study.m with a sweep such
%          as SNR_vec = 0:2:20), it overlays the theory on those results and
%          prints the implementation loss (in dB) and the SNR penalty
%          derived from the EVM.
%
% Does NOT clear the workspace, so Part 2 can use the sweep results.
%
% Definitions used here
%   SNR   = Es/N0 = average symbol energy / noise power density. For complex
%           noise of variance N0 per sample and unit-power symbols, N0 = 1/SNR.
%   Eb/N0 = Es/N0 / log2(M). For QPSK (2 bits/symbol): Eb/N0 = Es/N0 - 3.01 dB.
%   BER (QPSK, Gray, AWGN) = Q(sqrt(Es/N0)) = Q(sqrt(2*Eb/N0)).
%   EVM (rms, noise only)  = 1/sqrt(SNR)   ->  SNR = 1/EVM^2.

%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);

Qf    = @(x) 0.5 * erfc(x / sqrt(2));      % Gaussian tail probability Q(x)
Qinvf = @(p) sqrt(2) * erfcinv(2 * p);     % inverse of Q

%% Part 1 - QPSK over AWGN: simulation vs. theory
rng(1);
EsN0_dB = 0:1:14;                          % Es/N0 values to test (dB)
nBits   = 4e6;                             % bits per point (more bits = lower measurable BER)

bits = randi([0 1], nBits/2, 2);           % two bits per symbol
sym  = ((1 - 2*bits(:,1)) + 1i*(1 - 2*bits(:,2))) / sqrt(2);   % Gray QPSK, unit average power
Es   = mean(abs(sym).^2);                  % = 1

ber_sim = zeros(size(EsN0_dB));
evm_sim = zeros(size(EsN0_dB));
for k = 1:numel(EsN0_dB)
    N0    = Es / 10^(EsN0_dB(k)/10);                                 % noise power per complex sample
    noise = sqrt(N0/2) * (randn(size(sym)) + 1i*randn(size(sym)));   % N0/2 per real dimension
    rx    = sym + noise;
    bits_hat = [real(rx) < 0, imag(rx) < 0];                         % hard decision on the sign
    ber_sim(k) = mean(bits_hat(:) ~= bits(:));
    evm_sim(k) = 100 * sqrt(mean(abs(rx - sym).^2) / mean(abs(sym).^2));
end
ber_theory = Qf(sqrt(10.^(EsN0_dB/10)));
evm_theory = 100 ./ sqrt(10.^(EsN0_dB/10));

fprintf('--- Part 1: QPSK over AWGN (%d bits per point) ---\n', nBits);
fprintf('%9s %9s %12s %12s %10s %10s\n', 'Es/N0 dB', 'Eb/N0 dB', 'BER sim', 'BER theory', 'EVM sim %', 'EVM th. %');
for k = 1:numel(EsN0_dB)
    fprintf('%9.1f %9.2f %12.3e %12.3e %10.2f %10.2f\n', EsN0_dB(k), EsN0_dB(k) - 10*log10(2), ...
        ber_sim(k), ber_theory(k), evm_sim(k), evm_theory(k));
end

% What SNR does a given BER target need? (QPSK, AWGN, uncoded)
targets = [1e-2 1e-3 1e-5 1e-9];
fprintf('\nEs/N0 needed for a BER target (QPSK in AWGN):\n');
for t = targets
    fprintf('  BER %.0e -> Es/N0 = %5.2f dB (Eb/N0 = %5.2f dB)\n', t, 10*log10(Qinvf(t)^2), 10*log10(Qinvf(t)^2) - 10*log10(2));
end
fprintf('EVM of 17.5%% corresponds to an SNR of %.2f dB (SNR = 1/EVM^2)\n', 10*log10(1/0.175^2));

% The same check with MATLAB's awgn (SNR 'measured' = Es/N0 per sample, because the symbols have unit power)
if exist('awgn', 'file')
    k0 = find(EsN0_dB == 8, 1);
    rx_awgn = awgn(sym, EsN0_dB(k0), 'measured');
    ber_awgn = mean([real(rx_awgn) < 0, imag(rx_awgn) < 0] ~= bits, 'all');
    fprintf('\nawgn(sym, %d dB, ''measured''): BER = %.3e (theory %.3e)\n', EsN0_dB(k0), ber_awgn, ber_theory(k0));
end

figure('Color', 'w', 'Position', [100, 100, 650, 420]);
semilogy(EsN0_dB, ber_theory, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Theory: Q(\surd(E_s/N_0))'); hold on;
semilogy(EsN0_dB, ber_sim, 'o', 'Color', [0 0.4470 0.7410], 'MarkerSize', 6, 'LineWidth', 1.5, 'DisplayName', 'Simulation (AWGN)');
grid on; xlabel('E_s/N_0 (dB)'); ylabel('Bit Error Rate (BER)');
ylim([1e-6 1]); legend('Location', 'southwest');

%% Part 2 - overlay on the OTFS results (only if a sweep is in the workspace)
if ~(exist('SNR_vec', 'var') && exist('berOTFS_vec', 'var') && exist('evmOTFS_vec', 'var')) || numel(SNR_vec) < 2
    fprintf('\nPart 2 skipped: run snr_sweep_study.m with a sweep (e.g. SNR_vec = 0:2:20) first, in the same session.\n');
    return;
end

snr = SNR_vec(:).';
ber = berOTFS_vec(:).';
evm = evmOTFS_vec(:).';
ber_th = Qf(sqrt(10.^(snr/10)));

% Note on the SNR definition: awgn(..., 'measured') sets the SNR against the mean power of the whole
% time-domain signal, which includes the zero-padding samples. The Es/N0 of the data symbols is therefore
% about 10*log10((M+padLen)/M) = 0.34 dB higher than the nominal SNR. It is small next to the losses
% below, but it should be stated in the text.

fprintf('\n--- Part 2: OTFS results vs. theory ---\n');
fprintf('%8s %12s %12s %10s %14s %12s\n', 'SNR dB', 'BER OTFS', 'BER theory', 'EVM %', 'SNR from EVM', 'Penalty dB');
snr_eff = -20*log10(evm/100);              % SNR that a noise-only EVM of this size would correspond to
for k = 1:numel(snr)
    fprintf('%8.1f %12.3e %12.3e %10.2f %14.2f %12.2f\n', snr(k), ber(k), ber_th(k), evm(k), snr_eff(k), snr(k) - snr_eff(k));
end

% Implementation loss at a BER target: horizontal distance (dB) between the OTFS curve and the theory
target = 1e-3;
valid = ber > 0;
lb = log10(ber(valid));  sv = snr(valid);
idx = find(lb(1:end-1) > log10(target) & lb(2:end) <= log10(target), 1);
if isempty(idx)
    fprintf('\nBER target %.0e is not crossed by the OTFS curve in this SNR range (or it has a floor).\n', target);
else
    snr_otfs = sv(idx) + (log10(target) - lb(idx)) * (sv(idx+1) - sv(idx)) / (lb(idx+1) - lb(idx));
    snr_th   = 10*log10(Qinvf(target)^2);
    fprintf('\nBER %.0e is reached at SNR = %.2f dB (OTFS) vs %.2f dB (theory): implementation loss = %.2f dB\n', ...
        target, snr_otfs, snr_th, snr_otfs - snr_th);
end

figure('Color', 'w', 'Position', [100, 100, 650, 420]);
semilogy(EsN0_dB, ber_theory, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Theory (QPSK, AWGN)'); hold on;
semilogy(snr, max(ber, 1e-7), '-o', 'Color', [0 0.4470 0.7410], 'LineWidth', 2, 'MarkerSize', 6, 'DisplayName', 'OTFS (LEO channel)');
yline(target, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
grid on; xlabel('SNR (dB)'); ylabel('Bit Error Rate (BER)');
ylim([1e-6 1]); legend('Location', 'southwest');

figure('Color', 'w', 'Position', [100, 100, 650, 420]);
plot(EsN0_dB, evm_theory, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Theory: 1/\surdSNR'); hold on;
plot(snr, evm, '-s', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 2, 'MarkerSize', 6, 'DisplayName', 'OTFS (LEO channel)');
yline(17.5, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
grid on; xlabel('SNR (dB)'); ylabel('EVM (%)');
xlim([min(snr) max(snr)]); legend('Location', 'northeast');
