function R = gen_thesis_figs_4096(outDir, fileName, pilotGain)
%GEN_THESIS_FIGS_4096  Thesis figures and values for the UXA 4096-QAM loopback capture.
%   gen_thesis_figs_4096()                    iq_4096_pilot.mat (pilot amplified by 16), PDFs to figures/<mode>/uxa_thesis
%   gen_thesis_figs_4096(outDir, fileName, pilotGain)
%
%   Uses fine_cfo_4096.m (same receiver as pratic_demod.m: block detection, CFO from the pilot peak refined by
%   the pilot phase, fractional-delay correction, LMMSE). The effect of the delay correction is shown with the
%   one-sided channel model (K = 7), where it is visible; the adopted two-sided model is evaluated afterwards.
%   Writes:
%     fig_evm_ber_per_block_4096.pdf        EVM and BER per block, without and with the delay correction (one-sided)
%     fig_frac_delay_tau_4096.pdf           fractional delay estimated per block and fitted model
%     fig_constellation_frac_delay_4096.pdf block most affected by the drift, without and with the correction
%   and prints the K sweep, the two-sided models, the SNR estimates and the error versus symbol amplitude.
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
if nargin < 1 || isempty(outDir), outDir = fileparts(otfs_figpath('uxa_thesis', 'x')); end
if nargin < 2 || isempty(fileName), fileName = 'iq_4096_pilot.mat'; end
if nargin < 3 || isempty(pilotGain), pilotGain = otfs_pilot_gain(); end
if ~exist(outDir, 'dir'), mkdir(outDir); end
Fs = 153.6e6; K = 7;

A = fine_cfo_4096(fileName, [], pilotGain, K, [], false);        % one-sided, without the delay correction
B = fine_cfo_4096(fileName, [], pilotGain, K, [], true);         % one-sided, with it
C = fine_cfo_4096(fileName, [], pilotGain, K, [20 39], true);    % two-sided model (adopted)
D = fine_cfo_4096(fileName, [], pilotGain, K, [20 39], false);   % two-sided, without the delay correction
blk = B.blocks; eA = A.evm_blocks{2}; eB = B.evm_blocks{2}; bA = A.ber_blocks{2}; bB = B.ber_blocks{2};

fprintf('\n=================== 4096-QAM SUMMARY (%s, %d blocks) ===================\n', fileName, numel(blk));
fprintf('Correlation peaks %.2f to %.2f | CFO coarse %.0f Hz, fine %+.1f Hz, total %.1f Hz\n', min(B.peaks), max(B.peaks), B.cfo(1), B.fine_df, B.cfo(2));
fprintf('Sampling drift %.3f ppm (prior from the CFO %.3f), fit residual %.4f samples rms\n', B.frac_ppm, B.fd.ppm_prior, B.fd.rmsRes);
fprintf('Coarse-CFO pass (one-sided): EVM %.2f%%, rotation %.2f deg | fine: EVM %.2f%%, rotation %.2f deg\n', B.evm_hd(1), B.rot_deg(1), B.evm_hd(2), B.rot_deg(2));
fprintf('One-sided K=%d, no delay correction: EVM mean %.2f%% (%.2f to %.2f), BER %.3e (%.2f to %.2f)\n', K, mean(eA), min(eA), max(eA), A.ber(2), min(bA), max(bA));
fprintf('One-sided K=%d, corrected          : EVM mean %.2f%% (%.2f to %.2f), std %.2f, BER %.3e (%.2f to %.2f)\n', K, mean(eB), min(eB), max(eB), std(eB), B.ber(2), min(bB), max(bB));
fprintf('Two-sided -20..39, corrected       : EVM mean %.2f%% (%.2f to %.2f), std %.2f, BER %.3e\n', C.evm_hd(2), min(C.evm_blocks{2}), max(C.evm_blocks{2}), std(C.evm_blocks{2}), C.ber(2));
fprintf('Two-sided -20..39, no correction   : EVM mean %.2f%% (%.2f to %.2f), BER %.3e\n', D.evm_hd(2), min(D.evm_blocks{2}), max(D.evm_blocks{2}), D.ber(2));
fprintf('Bits: %d | tangential/radial ratio (two-sided) %.2f\n', C.nBlocks*512*32*12, C.tanRad(2));
fprintf('In-situ SNR (data guard): mean %.1f dB (%.1f to %.1f), first block %.1f | additive (pilot frame) %.1f dB | pilot/data %.1f dB\n', ...
    C.snr_guard_dB, C.snr_guard_range, C.snr_guard_first, C.snr_additive_dB, C.pilot_to_data_dB);
for Kk = [1 4 7 8 12 16]
    T = fine_cfo_4096(fileName, [], pilotGain, Kk, [], true);
    fprintf('K = %2d (one-sided): mean EVM %.2f%%, BER %.3e\n', Kk, T.evm_hd(2), T.ber(2));
end
T = fine_cfo_4096(fileName, [], pilotGain, K, [12 12], true);
fprintf('Two-sided -12..12: mean EVM %.2f%%, BER %.3e\n', T.evm_hd(2), T.ber(2));
close all force;

FS = 14; set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
% ---------- EVM and BER per block, without and with the delay correction (one-sided model) ----------
fig2 = figure('Color','w','Units','centimeters','Position',[2 2 18 14]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
plot(blk, eA, '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(blk, eB, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('EVM [%]'); grid on; xlim([min(blk) max(blk)]); ylim([0 max([eA; eB])*1.1]); set(gca, 'XTickLabel', []);
legend('Without delay correction', 'With delay correction', 'Location', 'northoutside', 'Orientation', 'horizontal');
nexttile;
plot(blk, bA, '--o', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0.75 0.2 0.1]); hold on;
plot(blk, bB, '-s', 'LineWidth', 1.5, 'MarkerSize', 5, 'Color', [0 0.2 0.5]);
ylabel('BER'); xlabel('Transmitted Block Index'); grid on; xlim([min(blk) max(blk)]); ylim([0 max([bA; bB])*1.1]);
exportgraphics(fig2, fullfile(outDir,'fig_evm_ber_per_block_4096.pdf'), 'ContentType','vector');

% ---------- fractional delay per block and fitted model ----------
fig3 = figure('Color','w','Units','centimeters','Position',[2 2 16 9]);
posB = B.fd.pos; tms = @(p) p / Fs * 1e3;
plot(tms(posB), B.fd.tauB, 'o', 'MarkerSize', 6, 'Color', [0.75 0.2 0.1], 'LineWidth', 1.2); hold on;
pg = linspace(min(posB), max(posB), 4000).'; tm = B.frac_ppm*1e-6*pg + B.frac_tau0; tauW = tm - round(tm);
tauW([false; abs(diff(tauW)) > 0.5]) = NaN;
plot(tms(pg), tauW, '-', 'LineWidth', 1.8, 'Color', [0 0.2 0.5]);
yline(0.5, ':', 'Color', [0.5 0.5 0.5]); yline(-0.5, ':', 'Color', [0.5 0.5 0.5]);
xlabel('Capture time [ms]'); ylabel('Fractional delay [samples]'); grid on;
ylim([-0.6 0.6]); xlim([tms(min(posB)) tms(max(posB))]);
legend('Estimated per block (pilot only)', 'Fitted model', 'Location', 'northoutside', 'Orientation', 'horizontal');
exportgraphics(fig3, fullfile(outDir,'fig_frac_delay_tau_4096.pdf'), 'ContentType','vector');

% ---------- constellation of the block most affected by the drift ----------
[~, w] = max(eA); bw = blk(w);
fig4 = figure('Color','w','Units','centimeters','Position',[2 2 18 9]);
tiledlayout(1,2,'TileSpacing','compact','Padding','compact');
Xs = {A.X{bw}, B.X{bw}};
for k = 1:2
    nexttile;
    plot(real(Xs{k}), imag(Xs{k}), '.', 'Color', [0 0.2 0.5], 'MarkerSize', 3); hold on;
    grid on; axis([-1.5 1.5 -1.5 1.5]); axis square;
    xline(0, '--', 'Color', [0.6 0.6 0.6]); yline(0, '--', 'Color', [0.6 0.6 0.6]);
    xlabel('In-Phase (I)'); if k == 1, ylabel('Quadrature (Q)'); end
end
exportgraphics(fig4, fullfile(outDir,'fig_constellation_frac_delay_4096.pdf'), 'ContentType','image','Resolution',300);
fprintf('Constellation block %d: EVM %.2f%% -> %.2f%%, BER %.3e -> %.3e\n', bw, eA(w), eB(w), bA(w), bB(w));
[~, i0] = min(abs(B.tau_blocks)); fprintf('Block closest to zero delay: %d (EVM without correction %.2f%%)\n', blk(i0), eA(i0));
fprintf('Figures written to: %s\n', outDir);
R = struct('A', rmfield(A, 'X'), 'B', rmfield(B, 'X'), 'C', rmfield(C, 'X'), 'D', rmfield(D, 'X'));
end
