# UXA captures: sampling-clock drift and how it is corrected

**Symptom.** After the carrier offset is corrected, the EVM of the 31 blocks of `iq_start.mat` follows a U shape (6.8 % to 69 %, mean 35.8 %, bit errors in 13 blocks), while the signal power and the CFO are constant from block to block.

**Cause.** The RF-DAC of the board and the UXA do not share their reference clock. The relative frequency error shows on the carrier as a CFO (about -3.2 kHz at 3.5 GHz, -0.92 ppm) and on the sampling instants as a fractional delay that grows linearly (about -0.95 ppm, 0.034 sample per block, one full sample every ~1.05 million samples). Block detection has a resolution of one sample, so what remains is a fractional delay in [-0.5, 0.5] that changes from block to block. A fractional delay spreads the pilot over several delay rows, and the channel estimate (few integer-delay taps) becomes wrong.

**Correction (in `pratic_demod`, `gen_thesis_figs*`).** Every block is delayed by τ(p) = ppm·10⁻⁶·p + τ₀ (p = start sample of the block), applied with an FFT phase ramp (Fourier shift theorem). The parameters are estimated **from the pilot bursts only**: per block, the τ that maximizes the peak of the pilot's delay-Doppler response (grid of 0.05 samples, parabolic refinement); a line is then fitted with the slope initialized at CFO/f_c and outliers (more than 0.15 sample) are left out; blocks near ±0.5 sample can sit one sample away from their neighbours, so τ, τ-1 and τ+1 are tested and the value that puts the pilot peak on the same delay row as the other blocks is kept.

**Results (`iq_start.mat`, K = 4 delay taps).**

| | Without correction | With correction |
|---|---|---|
| Mean EVM (worst / best) | 35.8 % (69.0 / 6.8 %) | 7.16 % (8.49 / 6.15 %) |
| Blocks with bit errors | 13 of 31 | 0 (no error in 1 015 808 bits) |
| Fitted drift | | -0.951 ppm (CFO/f_c: -0.920 ppm), residual 0.012 sample rms |
| In-situ SNR (guard samples) | 22.0 dB (16.7-29.8) | 28.7 dB (27.3-30.5) |

`iq_4qam_ampl_10ms.mat` gives the same drift (-0.952 ppm), EVM 7.74 % and no errors; `iq_4096_10ms.mat` (4096-QAM) gives -0.950 ppm and EVM 12.7 % (BER 0.21, fully explained by that EVM).

**Real fix.** Lock the analyzer and the board to a common 10 MHz reference. In a receiver built from scratch the timing offset would have to be tracked block by block (pilot-based estimate, loop filter and interpolator) instead of fitted offline on the whole capture.
