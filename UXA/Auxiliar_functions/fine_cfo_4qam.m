function S = fine_cfo_4qam(fileName, fc_carrier)
%FINE_CFO_4QAM Fine CFO from the pilot phase across blocks, for 4-QAM.
%   4-QAM counterpart of QAM_4096/UXA/Auxiliar_functions/fine_cfo_4096.m.
%   Reruns the pipeline of UXA/pratic_demod.m (CFO from the QPSK 4th-power
%   metric) with that CFO refined by the slope of the phase of the dominant
%   pilot tap versus the pilot start time. For 4-QAM the common rotation the
%   residual offset causes is already removed by the hard-decision residual
%   gain/phase correction (all decisions are correct), so only the phase
%   drift within the frame is removed here. Prints mean EVM, bit errors and
%   the angle of each quadrant's cluster centroid against the ideal point.
%
%   The carrier is only used to predict the sampling drift from the CFO
%   (CFO/fc). Running it on the 2.0 GHz capture shows that the CFO scales
%   with the carrier while the sampling drift (ppm) does not, i.e. both come
%   from the same relative error between the two oscillators.
%
%   S = fine_cfo_4qam()                            % data/uxa_captures/iq_start.mat, 3.5 GHz
%   S = fine_cfo_4qam('iq_4qam_base_10ms.mat', 2.0e9)   % same waveform at 2.0 GHz (first Nyquist zone)
%% Repository bootstrap: locate the repository root from this file and select the code base (runs from any folder)
otfs_here = fileparts(mfilename('fullpath')); if isempty(otfs_here), otfs_here = pwd; end
while ~isfile(fullfile(otfs_here, 'setup_otfs.m')) && ~strcmp(fileparts(otfs_here), otfs_here), otfs_here = fileparts(otfs_here); end
addpath(otfs_here); setup_otfs('qam4'); clear otfs_here
if nargin < 1 || isempty(fileName), fileName = 'iq_pilot.mat'; end
if nargin < 2, fc_carrier = 3.5e9; end
fn = otfs_datapath(fileName);
M = 512; N = 32; padLen = 40; padType = 'ZP'; Fs = 153.6e6;
K_taps = 4; limiar_pico = 0.4;

[blocks_3d, ~, num_blocks, ~, ~, ~, txOut_matrix] = generate_otfs_reference_signal(M, N, padLen);
pilotBin = floor(N/2) + 1;
Pdd = zeros(M,N); Pdd(1, pilotBin) = otfs_capture_pilot_gain(fileName) * exp(1i*pi/4);
frame_len = size(txOut_matrix, 1);
MN = (padLen + M)*N;
evmMeas = comm.EVM('Normalization', 'Average constellation power');

d = load(fn); rxRaw = d.Y(:); rxRaw_norm = rxRaw / rms(rxRaw);
hist_atraso = zeros(num_blocks,1); hist_pico = zeros(num_blocks,1);
for i = 1:num_blocks
    [hist_atraso(i), hist_pico(i)] = correlate_block_magnitude(rxRaw_norm, txOut_matrix(:,i));
end
validBlocks = find(hist_pico > limiar_pico);
rxRaw_dc = double(rxRaw) - mean(double(rxRaw));
t_full = (0:length(rxRaw_dc)-1)' / Fs;

b0 = validBlocks(1);
sd0 = hist_atraso(b0) + 1;
rxw0 = rxRaw_dc(sd0:sd0+frame_len-1); tj = (0:frame_len-1)'/Fs;
cfo_test = -3500:1:-1000; met = zeros(size(cfo_test));
for k = 1:numel(cfo_test)
    Yt = helperOTFSdemod(rxw0 .* exp(-1i*2*pi*cfo_test(k)*tj), M, padLen, 0, padType);
    Yt = Yt(:)/rms(Yt(:)); met(k) = abs(mean(Yt.^4));
end
[~, im] = max(met); coarse_cfo = cfo_test(im);
guard_idx = zeros(1, N*padLen);
for col = 0:N-1
    s0 = col*(M+padLen) + M + 1; guard_idx(col*padLen+1:(col+1)*padLen) = s0:s0+padLen-1;
end
np = mean(abs(rxw0(guard_idx)).^2); n0_real = np / (mean(abs(rxw0).^2) - np);
fprintf('Coarse CFO (4th power) = %d Hz\n', coarse_cfo);

fine_df = 0;
for pass = 1:2
    cfo = coarse_cfo + (pass == 2)*fine_df;
    rxRaw_cfo = rxRaw_dc .* exp(-1i*2*pi*cfo*t_full);
    ps = hist_atraso(validBlocks) + 1 - frame_len;
    ok = ps >= 1 & (ps + 2*frame_len - 1) <= length(rxRaw_cfo); ps = ps(ok);
    [ppmFit, ~, fd] = estimateFracDelayModel(rxRaw_cfo, ps, frame_len, M, N, padLen, padType, cfo/fc_carrier*1e6);
    [pS, o] = sort(fd.pos); tS = fd.tauBlock(o);
    tauOf = @(p) interp1(pS, tS, p, 'nearest', 'extrap');
    fprintf('   sampling drift = %.3f ppm (CFO/fc = %.3f ppm), residual %.3f samples rms\n', ppmFit, cfo/fc_carrier*1e6, fd.rmsRes);
    S.drift_ppm(pass) = ppmFit;

    evm = nan(num_blocks,1); nerr = zeros(num_blocks,1); cang = nan(num_blocks,4);
    pilotPos = nan(num_blocks,1); pilotPh = nan(num_blocks,1);
    for b = 1:num_blocks
        if hist_pico(b) <= limiar_pico, continue; end
        sd = hist_atraso(b) + 1; sp = sd - frame_len;
        if sp < 1 || sd + frame_len - 1 > length(rxRaw_cfo), continue; end
        Hdd = helperOTFSdemod(fracDelayFrame(rxRaw_cfo, sp, frame_len, tauOf(sp)), M, padLen, 0, padType) ...
            * conj(Pdd(1,pilotBin)) / (abs(Pdd(1,pilotBin))^2 + n0_real);
        ce = estimateMultipathTaps(Hdd, pilotBin, M, K_taps);
        pilotPos(b) = sp; pilotPh(b) = angle(ce.pathGains(1));
        rxw = fracDelayFrame(rxRaw_cfo, sd, frame_len, tauOf(sp));
        G = getG(M, N, ce, padLen);
        y = ((G'*G) + n0_real*sum(abs(ce.pathGains).^2)*speye(MN)) \ (G'*rxw);
        X = helperOTFSdemod(y, M, padLen, 0, padType); X = X(:);
        hd = (sign(real(X)) + 1i*sign(imag(X))) * sqrt(2)/2;
        X = X / (sum(conj(hd).*X)/sum(abs(hd).^2));
        ref = reshape(blocks_3d(:,:,b),[],1);
        evm(b) = evmMeas(ref, X);
        nerr(b) = sum(sign(real(X)) ~= sign(real(ref))) + sum(sign(imag(X)) ~= sign(imag(ref)));
        q = [1+1i, -1+1i, -1-1i, 1-1i] * sqrt(2)/2;
        for k = 1:4
            s = sign(real(ref)) == sign(real(q(k))) & sign(imag(ref)) == sign(imag(q(k)));
            cang(b,k) = angle(mean(X(s)) / q(k)) * 180/pi;
        end
    end
    v = ~isnan(evm);
    fprintf('\nPass %d (CFO = %.1f Hz): mean EVM = %.2f%% (%.2f to %.2f), bit errors = %d\n', ...
        pass, cfo, mean(evm(v)), min(evm(v)), max(evm(v)), sum(nerr(v)));
    S.cfo(pass) = cfo; S.evm(pass) = mean(evm(v)); S.bitErrors(pass) = sum(nerr(v));
    fprintf('   cluster-centroid angle vs ideal, mean over blocks [Q1 Q2 Q3 Q4] = [%+.2f %+.2f %+.2f %+.2f] deg\n', mean(cang(v,:)));
    if pass == 1
        [tp, o] = sort(pilotPos(v)/Fs); ph = pilotPh(v); ph = unwrap(ph(o));
        c = polyfit(tp, ph, 1); fine_df = c(1)/(2*pi);
        fprintf('Fine CFO from pilot phase: %+.1f Hz (fit residual %.2f deg rms) -> total %.1f Hz\n', ...
            fine_df, rms(ph - polyval(c, tp))*180/pi, coarse_cfo + fine_df);
    end
end

end

function chanEst = estimateMultipathTaps(Hdd, pilotBin, M, numTaps)
    [~, i] = max(abs(Hdd(:))); [lp, vp] = ind2sub(size(Hdd), i);
    dl = mod((lp-1) + (0:numTaps-1), M);
    chanEst.pathGains = Hdd(dl + 1, vp).'; chanEst.pathDelays = dl;
    chanEst.pathDopplers = (vp - pilotBin) * ones(1, numTaps);
end

function [atraso_pico, max_pico] = correlate_block_magnitude(rx_signal, block_waveform)
    L = length(block_waveform);
    r = abs(rx_signal); r = r - mean(r);
    cum = cumsum([0; r.^2]); e = cum(L+1:end) - cum(1:end-L); e(e<0) = 0;
    e = sqrt(e); e(e==0) = 1;
    t = abs(block_waveform); t = t - mean(t);
    a = filter(flipud(t), 1, r); a = a(L:end);
    [max_pico, idx] = max(abs(a) ./ (e * norm(t))); atraso_pico = idx - 1;
end

function G = getG(M,N,chanParams,padLen)
    MN = (M + padLen)*N; g = zeros(padLen+1,MN);
    for p = 1:numel(chanParams.pathDelays)
        lp = chanParams.pathDelays(p); vp = chanParams.pathDopplers(p);
        g(lp+1,:) = g(lp+1,:) + chanParams.pathGains(p)*exp(1i*2*pi/MN * vp*((0:MN-1)-lp));
    end
    G = sparse(MN,MN);
    for l = unique(chanParams.pathDelays)
        G = G + sparse((1+l):MN, 1:(MN-l), g(l+1, l+1:end), MN, MN);
    end
end
