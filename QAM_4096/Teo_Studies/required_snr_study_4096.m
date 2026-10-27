% =========================================================================
% REQUIRED SNR FOR A BER TARGET - 4096-QAM, LEO CHANNEL vs. FRACTIONAL DOPPLER
% =========================================================================
% 4096-QAM version of Teo_Studies/required_snr_study.m, in the same four steps:
%
%   1. Fixes an uncoded BER target (target_ber below).
%   2. Computes the SNR that target needs in plain AWGN (theory) and in the
%      selected LEO channel profile with no fractional Doppler (simulation).
%   3. Repeats the LEO simulation for increasing fractional Doppler shifts.
%   4. Chooses the operating SNR = worst-case required SNR + margin_dB and
%      verifies it (BER upper bound and EVM) at every fractional shift.
%
% Differences from the 4-QAM study
%   - Theory: Gray-coded square 4096-QAM in AWGN,
%       BER ~ (4/log2(M)) * (1 - 1/sqrt(M)) * Q( sqrt( 3*SNR/(M-1) ) ),  SNR = Es/N0.
%   - EVM: the reference constellation is scaled by fator_escala so that its peak
%     is ~1 (average power ~0.69, not 1). comm.EVM with 'Average constellation
%     power' divides by its AveragePower property (default 1), which would UNDER-
%     state the EVM by ~17%; here it is set to the real average power.
%   - Es (used for the LMMSE regularization n0) is the real average power too.
%   - Solver settings of the 4096-QAM studies (pcg tol 1e-8, 800 iterations):
%     the loose 4-QAM settings leave an error that dominates the 4096-QAM BER.
%   - A frame carries 12*M*N = 196608 bits, so a BER of 1e-5 needs far fewer
%     frames than in 4-QAM. The cost per frame (pcg) is the limiting factor.
%
% channel_profile: 'simplified' (3 paths, as in snr_sweep_study.m of this folder)
%                  'complex'    (3GPP Dense Urban LOS 4-path; expect an error floor)
% clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4096'); clear otfs_here
rng(1);

%% Settings
channel_profile = 'simplified';
target_ber      = 1e-5;                 % uncoded BER target (design criterion)
frac_shifts_pct = [0 2 4 6 8 10 14 20]; % fractional Doppler shifts to test (% of one Doppler bin)
snr_grid        = 36:2:70;              % SNR points tried per shift, ascending (dB)
margin_dB       = 2;                    % margin added to the worst-case required SNR
check_snr_dB    = 45;                   % an SNR to verify as well (the one used so far in the thesis)
residual_pct    = 10;                   % pre-compensated scenario: largest residual fractional Doppler (%)
min_errors      = 100;                  % a point stops once this many bit errors were counted...
max_frames      = 60;                   % ...or after this many frames (60 frames = 1.2e7 bits)
verify_frames   = 40;                   % frames per point in the final verification
pcg_tol         = 1e-8;
pcg_maxit       = 800;

Mq = 4096;
Qf    = @(x) 0.5 * erfc(x / sqrt(2));
Qinvf = @(p) sqrt(2) * erfcinv(2 * p);
berTheory   = @(snr_lin) (4/log2(Mq)) * (1 - 1/sqrt(Mq)) * Qf(sqrt(3*snr_lin/(Mq-1)));
snrTheoryFor = @(ber) (Qinvf(ber / ((4/log2(Mq))*(1 - 1/sqrt(Mq)))))^2 * (Mq-1) / 3;   % linear Es/N0

%% General Parameters
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot amplified by 16 (see common/otfs_pilot_gain.m)

[blocks_3d, output_matrix_16bit, num_blocks, fator_escala] = generate_otfs_reference_signal(M, N, padLen);
Es = mean(abs(blocks_3d(:)).^2);                 % real average power of the (peak-scaled) constellation
fprintf('4096-QAM average constellation power: %.4f (peak-scaled; QPSK reference would be 1)\n', Es);

% Nominal LEO Doppler bin
G_grav = 6.6743e-11; M_e = 5.9722e24; RE = 6371e3; H = 700e3;
v_ms_target = sqrt((G_grav * M_e) / (RE + H));
c = physconst('LightSpeed');
alpha_deg = 5;
T_orbit = (2*pi*(RE+H)) / v_ms_target;
theta_max = acos(RE*cos(deg2rad(alpha_deg)) / (RE+H)) - deg2rad(alpha_deg);
SU_max = sqrt(RE^2 + (RE+H)^2 - 2*RE*(RE+H)*cos(theta_max));
v_radial_max = (RE*(RE+H)*sin(theta_max)*(2*pi/T_orbit)) / SU_max;
fd_target_Hz = (v_radial_max * fc) / c;
T = (M+padLen)/(M*df);
k_d_integer = round(fd_target_Hz / (1/(N*T)));

switch channel_profile
    case 'simplified'
        delays_ns = [0, 5, 10];            gains = [1, 0.5, 0.25];
    case 'complex'
        delays_ns = [0, 75.9, 151.8, 227.7]; gains = [1, 0.264, 0.16, 0.097];
    otherwise
        error('Unknown channel_profile "%s".', channel_profile);
end
chanParams.pathDelays = round(delays_ns*1e-9 / (1/B));
chanParams.pathGains  = gains;
fprintf('Channel profile: %s | nominal Doppler bin %d | delay bins [%s]\n', channel_profile, k_d_integer, num2str(chanParams.pathDelays));

% Hard-decision demapper (undo fator_escala, demodulate, undo the column flip of the generator)
demap = @(Grid) fliplr(qamdemod(reshape(Grid(:), 8, []).' / fator_escala, Mq, 'UnitAveragePower', false));

ctx = struct('M',M,'N',N,'padLen',padLen,'padType',padType,'Pdd',Pdd_pilot,'pilotBin',pilotBin, ...
    'blocks_3d',blocks_3d,'bits',output_matrix_16bit,'num_blocks',num_blocks,'chanParams',chanParams, ...
    'fsamp',M*df,'Meff',M+padLen,'T',T,'Es',Es,'demap',demap,'pcg_tol',pcg_tol,'pcg_maxit',pcg_maxit);

%% Steps 1-3
theory_req = 10*log10(snrTheoryFor(target_ber));
fprintf('\nStep 1-2: BER target %.0e -> needs Es/N0 = %.2f dB in plain AWGN (4096-QAM theory).\n', target_ber, theory_req);
fprintf('          (for reference: 1e-3 -> %.2f dB, 1e-5 -> %.2f dB; the EVM that goes with %.2f dB is %.2f%%)\n', ...
    10*log10(snrTheoryFor(1e-3)), 10*log10(snrTheoryFor(1e-5)), theory_req, 100/sqrt(10^(theory_req/10)));

nS = numel(frac_shifts_pct);
required_snr = nan(1, nS); required_flag = cell(1, nS);
curveSNR = cell(1, nS); curveBER = cell(1, nS); curveEVM = cell(1, nS);
for si = 1:nS
    shift = frac_shifts_pct(si);
    bin = k_d_integer + shift/100;
    fprintf('\n--- Fractional Doppler %.0f%% ---\n', shift);
    snrs = []; bers = []; evms = [];
    for snrdB = snr_grid
        [nErr, nBits, evmMean, nFr] = simulateFrames(snrdB, bin, max_frames, min_errors, ctx);
        if nErr == 0, berEff = 3/nBits; tag = sprintf('< %.1e (0 errors)', berEff); else, berEff = nErr/nBits; tag = sprintf('%.2e', berEff); end
        fprintf('  SNR %4.1f dB | BER %s | EVM %.3f%% | %d frames\n', snrdB, tag, evmMean, nFr);
        snrs(end+1) = snrdB; bers(end+1) = berEff; evms(end+1) = evmMean; %#ok<AGROW>
        if berEff <= target_ber, break; end
    end
    curveSNR{si} = snrs; curveBER{si} = bers; curveEVM{si} = evms;
    k = find(bers <= target_ber, 1);
    if isempty(k)
        required_snr(si) = snrs(end); required_flag{si} = '>';
    elseif k == 1
        required_snr(si) = snrs(1);   required_flag{si} = '<=';
    else
        l1 = log10(bers(k-1)); l2 = log10(bers(k));
        required_snr(si) = snrs(k-1) + (log10(target_ber) - l1) * (snrs(k) - snrs(k-1)) / (l2 - l1);
        required_flag{si} = ' ';
    end
end

fprintf('\n=========== Required SNR for BER = %.0e (4096-QAM, %s channel) ===========\n', target_ber, channel_profile);
fprintf('%14s %16s %20s\n', 'Frac. Doppler', 'Required SNR', 'Penalty vs AWGN');
for si = 1:nS
    fprintf('%13.0f%%   %2s %.2f dB %15.2f dB\n', frac_shifts_pct(si), required_flag{si}, required_snr(si), required_snr(si) - theory_req);
end
fprintf('AWGN theory: %.2f dB\n', theory_req);
if any(strcmp(required_flag, '>')), fprintf('NOTE: ">" means the target was not reached inside snr_grid (error floor, or extend snr_grid).\n'); end
if any(strcmp(required_flag, '<=')), fprintf('NOTE: "<=" means the target was already met at the first SNR of snr_grid; lower it.\n'); end

%% Step 4
unreach = strcmp(required_flag, '>');
fprintf('\nStep 4: operating SNR = ceil(worst-case required SNR + %.1f dB margin)\n', margin_dB);
if any(unreach)
    worst_unc = NaN; snr_unc = NaN;
    fprintf('  Not compensated (0..%.0f%%):       target NOT reachable for shifts >= %.0f%% (error floor of this receiver).\n', ...
        max(frac_shifts_pct), min(frac_shifts_pct(unreach)));
else
    worst_unc = max(required_snr); snr_unc = ceil(worst_unc + margin_dB);
    fprintf('  Not compensated (0..%.0f%%):       worst case %.2f dB -> %d dB\n', max(frac_shifts_pct), worst_unc, snr_unc);
end
sel = frac_shifts_pct <= residual_pct & ~unreach;
if any(sel)
    worst_pre = max(required_snr(sel)); snr_pre = ceil(worst_pre + margin_dB);
    fprintf('  Pre-compensated (residual <= %.0f%%): worst case %.2f dB -> %d dB\n', residual_pct, worst_pre, snr_pre);
else
    worst_pre = NaN; snr_pre = NaN;
    fprintf('  Pre-compensated (residual <= %.0f%%): target not reachable.\n', residual_pct);
end
verify_snrs = unique([snr_unc, snr_pre, check_snr_dB]);
verify_snrs = verify_snrs(~isnan(verify_snrs));
fprintf('\n--- Verification (up to %d frames per point) ---\n', verify_frames);
fprintf('%8s %14s %26s %10s %8s\n', 'SNR dB', 'Frac. Doppler', 'BER', 'EVM %', 'BER ok?');
for sv = verify_snrs
    for si = 1:nS
        [nErr, nBits, evmMean] = simulateFrames(sv, k_d_integer + frac_shifts_pct(si)/100, verify_frames, min_errors, ctx);
        if nErr == 0, berTxt = sprintf('< %.1e (0 errors, %d bits)', 3/nBits, nBits); ok = 3/nBits <= target_ber;
        else, berTxt = sprintf('%.2e', nErr/nBits); ok = nErr/nBits <= target_ber; end
        fprintf('%8d %13.0f%% %26s %10.3f %8s\n', sv, frac_shifts_pct(si), berTxt, evmMean, mat2str(ok));
    end
end

%% Figures
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
cols = lines(nS);
plotIdx = 1:nS;
snr_th = min(snr_grid):0.25:max(snr_grid);

figure('Color', 'w', 'Position', [100, 100, 560, 620]);   % printed at half the text width
semilogy(snr_th, berTheory(10.^(snr_th/10)), 'k-', 'LineWidth', 1.5, 'DisplayName', 'AWGN theory'); hold on;
for si = plotIdx
    semilogy(curveSNR{si}, curveBER{si}, '-o', 'Color', cols(si,:), 'LineWidth', 1.5, 'MarkerSize', 5, ...
        'DisplayName', sprintf('%.0f%% frac. Doppler', frac_shifts_pct(si)));
end
yline(target_ber, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5, 'HandleVisibility', 'off');
grid on; xlabel('SNR [dB]'); ylabel('Bit Error Rate (BER)');
ylim([target_ber/100 1]); legend('Location', 'southoutside','NumColumns',2,'FontSize',12);
set(get(gca, 'Toolbar'), 'Visible', 'off');   % keep the axes toolbar out of the exported figure
exportgraphics(gcf, otfs_figpath('reference_model', ['required_snr_ber_curves_4096_' channel_profile '.pdf']), 'ContentType', 'vector');
%%
figure('Color', 'w', 'Position', [100, 100, 560, 620]);
plot(snr_th, 100 ./ sqrt(10.^(snr_th/10)), 'k-', 'LineWidth', 1.5, 'DisplayName', 'Noise-limited: 1/\surdSNR'); hold on;
for si = plotIdx
    plot(curveSNR{si}, curveEVM{si}, '-s', 'Color', cols(si,:), 'LineWidth', 1.5, 'MarkerSize', 5, ...
        'DisplayName', sprintf('%.0f%% frac. Doppler', frac_shifts_pct(si)));
end
grid on; xlabel('SNR [dB]'); ylabel('EVM [%]'); legend('Location', 'southoutside','NumColumns',2,'FontSize',12);
set(get(gca, 'Toolbar'), 'Visible', 'off');
exportgraphics(gcf, otfs_figpath('reference_model', ['required_snr_evm_curves_4096_' channel_profile '.pdf']), 'ContentType', 'vector');
%%
figure('Color', 'w', 'Position', [100, 100, 640, 420]);
plot(frac_shifts_pct(~unreach), required_snr(~unreach), '-o', 'Color', [0 0.4470 0.7410], 'LineWidth', 2, 'MarkerSize', 6, 'DisplayName', 'LEO channel (simulated)'); hold on;
if any(unreach)
    plot(frac_shifts_pct(unreach), max(snr_grid) * ones(1, nnz(unreach)), 'x', 'Color', [0.8 0 0], 'LineWidth', 2, 'MarkerSize', 9, ...
        'DisplayName', 'Target not reached (error floor)');
end
yline(theory_req, '--', 'Color', 'k', 'LineWidth', 1.5, 'DisplayName', 'AWGN (theory)');
xline(residual_pct, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5, 'DisplayName', 'Pre-compensation residual');
yline(check_snr_dB, ':', 'Color', [0.8500 0.3250 0.0980], 'LineWidth', 2, 'DisplayName', sprintf('%d dB', check_snr_dB));
grid on; xlabel('Fractional Doppler shift (% of \Delta\nu)'); ylabel(sprintf('SNR required for BER = %.0e [dB]', target_ber));
legend('Location', 'northwest');
exportgraphics(gcf, otfs_figpath('reference_model', ['required_snr_vs_fractional_doppler_4096_' channel_profile '.pdf']), 'ContentType', 'vector');

%% Helper functions
function [nErr, nBits, evmMean, nFr] = simulateFrames(snrdB, dopplerBin, maxFrames, minErrors, ctx)
% Simulates up to MAXFRAMES 4096-QAM OTFS frames (pilot + data) through the LEO channel with every path at
% Doppler DOPPLERBIN, at the given SNR. Stops early after MINERRORS bit errors.
    M = ctx.M; N = ctx.N; padLen = ctx.padLen; padType = ctx.padType; Meff = ctx.Meff;
    n0 = ctx.Es / 10^(snrdB/10);
    cp = ctx.chanParams;
    cp.pathDopplers = dopplerBin * ones(1, numel(cp.pathDelays));
    cp.pathDopplerFreqs = cp.pathDopplers / (N * ctx.T);
    numSamps = Meff * N;
    % Normalize by the real average power of the peak-scaled constellation (default AveragePower = 1 would understate the EVM)
    evmMeas = comm.EVM('Normalization', 'Average constellation power', 'AverageConstellationPower', ctx.Es);
    nErr = 0; nBits = 0; totEvm = 0; nFr = 0;
    txPilot = helperOTFSmod(ctx.Pdd, padLen, padType);
    p2 = 2.^(11:-1:0);
    for f = 1:maxFrames
        nFr = f;
        b = mod(f-1, ctx.num_blocks) + 1;
        Xgrid = ctx.blocks_3d(:, :, b);

        % Common noise level in both frames, set by the power of the data frame (see common/otfs_add_noise.m)
        txData = helperOTFSmod(Xgrid, padLen, padType);
        cleanData = dopplerChannel(txData, ctx.fsamp, cp);
        chPilot = otfs_add_noise(dopplerChannel(txPilot, ctx.fsamp, cp), snrdB, cleanData);
        Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
        Hdd = Ydd * conj(ctx.Pdd(1, ctx.pilotBin)) / (abs(ctx.Pdd(1, ctx.pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        est.pathDelays = lp - 1;
        est.pathDopplers = vp - ctx.pilotBin;

        chData = otfs_add_noise(cleanData, snrdB, cleanData);
        G = sparse(getG(M, N, est, padLen, padType));
        if snrdB > 45, reg = 1e-10; else, reg = n0; end      % same rule as snr_sweep_study.m of this folder
        [y, ~] = pcg((G'*G) + reg*speye(numSamps), G' * chData(1:numSamps), ctx.pcg_tol, ctx.pcg_maxit);
        Xhat = helperOTFSdemod(y, M, padLen, 0, padType);

        totEvm = totEvm + evmMeas(Xgrid(:), Xhat(:));
        rxInt = ctx.demap(Xhat);                              % [M*N/8 x 8], each entry 0..4095
        rxBits = zeros(M*N/8, 96);
        for col = 1:8
            sym = rxInt(:, col);
            for k = 1:12
                rxBits(:, 12*(col-1) + k) = bitand(floor(sym / p2(k)), 1);
            end
        end
        r0 = (b-1) * (M*N/8) + 1;
        txBits = ctx.bits(r0 : r0 + (M*N/8) - 1, :);
        nErr = nErr + biterr(txBits, rxBits);
        nBits = nBits + numel(txBits);
        if nErr >= minErrors, break; end
    end
    evmMean = totEvm / nFr;
end

function y = dopplerChannel(x, fs, chanParams)
    numPaths = length(chanParams.pathDelays);
    maxPathDelay = max(chanParams.pathDelays);
    txOutSize = length(x);
    y = zeros(txOutSize + maxPathDelay, 1);
    for k = 1:numPaths
        pathOut = zeros(txOutSize + maxPathDelay, 1);
        pathShift = frequencyOffset(x, fs, chanParams.pathDopplerFreqs(k));
        pathOut(1 + chanParams.pathDelays(k) : chanParams.pathDelays(k) + txOutSize) = pathShift * chanParams.pathGains(k);
        y = y + pathOut;
    end
end

function G = getG(M, N, chanParams, padLen, padType)
    if strcmp(padType, 'ZP') || strcmp(padType, 'CP')
        Meff = M + padLen;
        lmax = max(padLen, max(chanParams.pathDelays));
    else
        Meff = M;
        lmax = max(chanParams.pathDelays);
    end
    MN = Meff * N;
    P = length(chanParams.pathDelays);
    g = zeros(lmax + 1, MN);
    for p = 1:P
        gp = chanParams.pathGains(p);
        lp = round(chanParams.pathDelays(p));
        vp = chanParams.pathDopplers(p);
        g(lp+1, :) = g(lp+1, :) + gp * exp(1i*2*pi/MN * vp * ((0:MN-1) - lp));
    end
    G = sparse(MN, MN);
    for l = unique(chanParams.pathDelays(:)).'
        vec = g(l+1, :);
        G = G + spdiags(vec(:), -l, MN, MN);
    end
end
