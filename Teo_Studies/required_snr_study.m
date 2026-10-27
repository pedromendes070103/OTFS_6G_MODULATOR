% =========================================================================
% REQUIRED SNR FOR A BER TARGET - LEO CHANNEL vs. FRACTIONAL DOPPLER
% =========================================================================
% Justifies the operating SNR of the reference receiver without relying on
% any EVM threshold. It follows four steps, all automatic:
%
%   1. Fixes an uncoded BER target (target_ber below).
%   2. Computes the SNR that target needs in plain AWGN (theory, closed form)
%      and in the complex 4-path LEO channel with no fractional Doppler
%      (simulation). The difference is the channel + equalizer penalty.
%   3. Repeats the LEO simulation for increasing fractional Doppler shifts
%      (0% ... 8% of a Doppler bin) and reports how much the required SNR grows.
%   4. Chooses the operating SNR = worst-case required SNR + margin_dB, and
%      verifies it (BER upper bound and EVM) at every fractional shift.
%
% Same channel, pilot-based estimator and LMMSE receiver as
% doppler_frac_study.m, so the results are directly comparable to it.
% Run time is long (many frames per point): lower max_frames, or raise
% target_ber (e.g. 1e-3), for a quick run.
clear; clc; close all;
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
rng(1);

%% Settings
target_ber      = 1e-5;                 % uncoded BER target (design criterion)
frac_shifts_pct = [0 2 4 6 8 10 12 14 20 30 40 50];   % fractional Doppler shifts to test (% of one Doppler bin; 50% is the worst case)
snr_grid        = 8:1:26;               % SNR points tried per shift, in ascending order (dB); a shift stops at the first point below the target
plot_shifts_pct = [0 8 14 20 30 50];   % fractional Doppler curves drawn in the BER/EVM figures (keeps them readable)
residual_pct    = 10;                   % pre-compensated scenario: largest residual fractional Doppler (%) left after compensation
margin_dB       = 2;                    % margin added to the worst-case required SNR
check_snr_dB    = 18;                   % an SNR to verify as well (the one used in the thesis)
min_errors      = 50;                   % a point stops once this many bit errors were counted...
max_frames      = 200;                  % ...or after this many frames (limits the smallest measurable BER)
verify_frames   = 100;                  % frames per point in the final verification
pcg_tol         = 1e-3;                 % same solver settings as doppler_frac_study.m
pcg_maxit       = 50;

Qf    = @(x) 0.5 * erfc(x / sqrt(2));
Qinvf = @(p) sqrt(2) * erfcinv(2 * p);

%% General Parameters (same as doppler_frac_study.m)
M = 512; N = 32; B = 153.6e6; df = B/M; fc = 3.5e9; padLen = 40; padType = 'ZP';
pilotBin = floor(N/2)+1;
Pdd_pilot = zeros(M,N);
Pdd_pilot(1, pilotBin) = otfs_pilot_gain() * exp(1i*pi/4);   % pilot x16 (see otfs_pilot_gain)

[blocks_3d, output_matrix_16bit, num_blocks] = generate_otfs_reference_signal(M, N, padLen);

% Nominal LEO Doppler bin (worst-case radial velocity at the edge of the visible arc)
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
fprintf('Nominal Doppler bin: %d\n', k_d_integer);

% 3GPP Dense Urban LOS 4-path profile
delays_ns = [0, 75.9, 151.8, 227.7];
chanParams.pathDelays = round(delays_ns*1e-9 / (1/B));
chanParams.pathGains  = [1, 0.264, 0.16, 0.097];

ctx = struct('M',M,'N',N,'padLen',padLen,'padType',padType,'Pdd',Pdd_pilot,'pilotBin',pilotBin, ...
    'blocks_3d',blocks_3d,'bits16',output_matrix_16bit,'num_blocks',num_blocks,'chanParams',chanParams, ...
    'fsamp',M*df,'Meff',M+padLen,'T',T,'Es',mean(abs(pskmod(0:3,4,pi/4).^2)), ...
    'pcg_tol',pcg_tol,'pcg_maxit',pcg_maxit);

%% Steps 1-3: required SNR for the BER target, for every fractional shift
theory_req = 10*log10(Qinvf(target_ber)^2);     % AWGN, QPSK: BER = Q(sqrt(Es/N0))
fprintf('\nStep 1-2: BER target %.0e -> needs Es/N0 = %.2f dB in plain AWGN (theory).\n', target_ber, theory_req);

nS = numel(frac_shifts_pct);
required_snr = nan(1, nS);
required_flag = cell(1, nS);
curveSNR = cell(1, nS); curveBER = cell(1, nS); curveEVM = cell(1, nS);

for si = 1:nS
    shift = frac_shifts_pct(si);
    bin = k_d_integer + shift/100;
    fprintf('\n--- Fractional Doppler %.0f%% ---\n', shift);
    snrs = []; bers = []; evms = [];
    for snrdB = snr_grid
        [nErr, nBits, evmMean, nFr] = simulateFrames(snrdB, bin, max_frames, min_errors, ctx);
        if nErr == 0, berEff = 3/nBits; tag = sprintf('< %.1e (0 errors)', berEff); else, berEff = nErr/nBits; tag = sprintf('%.2e', berEff); end
        fprintf('  SNR %4.1f dB | BER %s | EVM %.2f%% | %d frames\n', snrdB, tag, evmMean, nFr);
        snrs(end+1) = snrdB; bers(end+1) = berEff; evms(end+1) = evmMean; %#ok<AGROW>
        if berEff <= target_ber, break; end          % crossed the target: no need to go higher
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

%% Step 3 summary
fprintf('\n=========== Required SNR for BER = %.0e ===========\n', target_ber);
fprintf('%14s %16s %20s\n', 'Frac. Doppler', 'Required SNR', 'Penalty vs AWGN');
for si = 1:nS
    fprintf('%13.0f%%   %2s %.2f dB %15.2f dB\n', frac_shifts_pct(si), required_flag{si}, required_snr(si), required_snr(si) - theory_req);
end
fprintf('AWGN theory: %.2f dB\n', theory_req);
if any(strcmp(required_flag, '>'))
    fprintf('NOTE: ">" means the target was not reached inside snr_grid; extend snr_grid.\n');
end
if any(strcmp(required_flag, '<='))
    fprintf('NOTE: "<=" means the target was already met at the first SNR of snr_grid; lower it.\n');
end

%% Step 4: operating SNR = worst case + margin, for the two Doppler scenarios, then verify
% Not compensated : along a pass the fractional part of the Doppler index sweeps the whole 0..50% range,
%                   so the worst case over ALL tested shifts counts.
% Pre-compensated : the transmitter/terminal removes the predicted Doppler (ephemeris + GNSS); only the
%                   residual up to residual_pct is left, so only shifts <= residual_pct count.
unreach = strcmp(required_flag, '>');            % shifts for which the BER target was never reached (error floor)
worst_pre = max(required_snr(frac_shifts_pct <= residual_pct & ~unreach));
snr_pre = ceil(worst_pre + margin_dB);
fprintf('\nStep 4: operating SNR = ceil(worst-case required SNR + %.1f dB margin)\n', margin_dB);
if any(unreach)
    worst_unc = NaN; snr_unc = NaN;
    fprintf('  Not compensated (0..%.0f%%):       target NOT reachable for shifts >= %.0f%% (error floor of this receiver).\n', ...
        max(frac_shifts_pct), min(frac_shifts_pct(unreach)));
else
    worst_unc = max(required_snr);
    snr_unc = ceil(worst_unc + margin_dB);
    fprintf('  Not compensated (0..%.0f%%):       worst case %.2f dB -> %d dB\n', max(frac_shifts_pct), worst_unc, snr_unc);
end
fprintf('  Pre-compensated (residual <= %.0f%%): worst case %.2f dB -> %d dB\n', residual_pct, worst_pre, snr_pre);
fprintf('  SNR of the thesis (%d dB): margin of %+.2f dB over the pre-compensated worst case.\n', check_snr_dB, check_snr_dB - worst_pre);

% Largest fractional Doppler that check_snr_dB still covers (interpolating the required-SNR curve)
okpts = ~unreach;
epsAxis = frac_shifts_pct(okpts); reqAxis = required_snr(okpts);
for m = [margin_dB 0]
    limitSNR = check_snr_dB - m;
    if limitSNR >= max(reqAxis)
        fprintf('  %d dB covers every tested shift up to %.0f%% (margin %.1f dB).\n', check_snr_dB, max(epsAxis), m);
    elseif limitSNR >= min(reqAxis)
        fprintf('  %d dB with a %.1f dB margin covers fractional Doppler up to about %.1f%%.\n', check_snr_dB, m, interp1(reqAxis, epsAxis, limitSNR));
    end
end

verify_snrs = unique([snr_unc, snr_pre, check_snr_dB]);
verify_snrs = verify_snrs(~isnan(verify_snrs));
fprintf('\n--- Verification (up to %d frames per point) ---\n', verify_frames);
fprintf('%8s %14s %26s %10s %8s\n', 'SNR dB', 'Frac. Doppler', 'BER', 'EVM %', 'BER ok?');
for sv = verify_snrs
    for si = 1:nS
        [nErr, nBits, evmMean] = simulateFrames(sv, k_d_integer + frac_shifts_pct(si)/100, verify_frames, min_errors, ctx);
        if nErr == 0
            berTxt = sprintf('< %.1e (0 errors, %d bits)', 3/nBits, nBits); ok = 3/nBits <= target_ber;
        else
            berTxt = sprintf('%.2e', nErr/nBits); ok = nErr/nBits <= target_ber;
        end
        fprintf('%8d %13.0f%% %26s %10.2f %8s\n', sv, frac_shifts_pct(si), berTxt, evmMean, mat2str(ok));
    end
end

%% Figures
FS = 14;  % single font size for tick numbers, axis labels and legends (change here only)
set(groot, 'DefaultAxesFontSize', FS, 'DefaultAxesLabelFontSizeMultiplier', 1, 'DefaultLegendFontSize', FS);
cols = lines(nS);

figure('Color', 'w', 'Position', [100, 100, 560, 460]);   % printed at half the text width
snr_th = min(snr_grid):0.25:max(snr_grid);
semilogy(snr_th, Qf(sqrt(10.^(snr_th/10))), 'k-', 'LineWidth', 1.5, 'DisplayName', 'AWGN theory'); hold on;
plotIdx = find(ismember(frac_shifts_pct, plot_shifts_pct));
for si = plotIdx
    semilogy(curveSNR{si}, curveBER{si}, '-o', 'Color', cols(si,:), 'LineWidth', 1.5, 'MarkerSize', 5, ...
        'DisplayName', sprintf('LEO, %.0f%% frac. Doppler', frac_shifts_pct(si)));
end
yline(target_ber, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 1.5, 'HandleVisibility', 'off');
grid on; xlabel('SNR [dB]','FontSize',18); ylabel('Bit Error Rate (BER)','FontSize',18);
ylim([target_ber/100 0.1]); legend('Location', 'southeast','FontSize',13);
set(get(gca, 'Toolbar'), 'Visible', 'off');   % keep the axes toolbar out of the exported figure
exportgraphics(gcf, otfs_figpath('reference_model', 'required_snr_ber_curves.pdf'), 'ContentType', 'vector');
%%
figure('Color', 'w', 'Position', [100, 100, 560, 460]);
plot(snr_th, 100 ./ sqrt(10.^(snr_th/10)), 'k-', 'LineWidth', 1.5, 'DisplayName', 'Noise-limited: 1/\surdSNR'); hold on;
for si = plotIdx
    plot(curveSNR{si}, curveEVM{si}, '-s', 'Color', cols(si,:), 'LineWidth', 1.5, 'MarkerSize', 5, ...
        'DisplayName', sprintf('LEO, %.0f%% frac. Doppler', frac_shifts_pct(si)));
end
grid on; xlabel('SNR [dB]','FontSize',18); ylabel('EVM [%]','FontSize',18);
legend('Location', 'southeast','FontSize',13);
set(get(gca, 'Toolbar'), 'Visible', 'off');
exportgraphics(gcf, otfs_figpath('reference_model', 'required_snr_evm_curves.pdf'), 'ContentType', 'vector');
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
legend('Location', 'northwest','FontSize',13);
exportgraphics(gcf, otfs_figpath('reference_model', 'required_snr_vs_fractional_doppler.pdf'), 'ContentType', 'vector');

%% Helper functions
function [nErr, nBits, evmMean, nFr] = simulateFrames(snrdB, dopplerBin, maxFrames, minErrors, ctx)
% Simulates up to MAXFRAMES OTFS frames (pilot + data) through the LEO channel with every path at
% Doppler DOPPLERBIN, at the given SNR. Stops early after MINERRORS bit errors.
    M = ctx.M; N = ctx.N; padLen = ctx.padLen; padType = ctx.padType; Meff = ctx.Meff;
    n0 = ctx.Es / 10^(snrdB/10);
    cp = ctx.chanParams;
    cp.pathDopplers = dopplerBin * ones(1, numel(cp.pathDelays));
    cp.pathDopplerFreqs = cp.pathDopplers / (N * ctx.T);
    numSamps = Meff * N;
    evmMeas = comm.EVM('Normalization', 'Average constellation power');
    demap = @(Grid) fliplr(reshape((imag(Grid) < 0) * 2 + (real(Grid) < 0), 8, M*N/8).');

    nErr = 0; nBits = 0; totEvm = 0; nFr = 0;
    txPilot = helperOTFSmod(ctx.Pdd, padLen, padType);
    for f = 1:maxFrames
        nFr = f;
        Xgrid = ctx.blocks_3d(:, :, mod(f-1, ctx.num_blocks) + 1);

        % Data frame through the channel (its power sets the noise level of both frames)
        txData = helperOTFSmod(Xgrid, padLen, padType);
        cleanD = dopplerChannel(txData, ctx.fsamp, cp);

        % Channel estimation from the (noisy) pilot (same noise power as the data frame, see otfs_add_noise)
        chPilot = otfs_add_noise(dopplerChannel(txPilot, ctx.fsamp, cp), snrdB, cleanD);
        Ydd = helperOTFSdemod(chPilot(1:numSamps), M, padLen, 0, padType);
        Hdd = Ydd * conj(ctx.Pdd(1, ctx.pilotBin)) / (abs(ctx.Pdd(1, ctx.pilotBin))^2 + n0);
        [lp, vp] = otfs_detect_taps(Hdd);
        est.pathGains = Hdd(sub2ind(size(Hdd), lp, vp));
        est.pathDelays = lp - 1;
        est.pathDopplers = vp - ctx.pilotBin;

        % Data frame, LMMSE equalization
        chData = otfs_add_noise(cleanD, snrdB, cleanD);
        G = sparse(getG(M, N, est, padLen, padType));
        [y, ~] = pcg((G'*G) + n0*speye(numSamps), G' * chData(1:numSamps), ctx.pcg_tol, ctx.pcg_maxit);
        Xhat = helperOTFSdemod(y, M, padLen, 0, padType);

        totEvm = totEvm + evmMeas(Xgrid(:), Xhat(:));
        rxInt = demap(Xhat);
        rxBits = zeros(M*N/8, 16);
        for col = 1:8
            rxBits(:, 2*col-1) = floor(rxInt(:, col) / 2);
            rxBits(:, 2*col)   = mod(rxInt(:, col), 2);
        end
        r0 = mod((f-1) * (M*N/8), size(ctx.bits16, 1)) + 1;
        txBits = ctx.bits16(r0 : r0 + (M*N/8) - 1, :);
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
