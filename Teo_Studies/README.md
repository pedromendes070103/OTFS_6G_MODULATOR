# Teo_Studies (4-QAM reference model)

Pure-MATLAB OTFS reference model and performance studies for the 4-QAM design: deterministic LFSR → QPSK → delay-Doppler grid, pilot-based LMMSE receiver, a fixed 4-path 3GPP LEO channel (delays 0/75.9/151.8/227.7 ns). No Simulink/Model Composer/Vivado needed. See the root `README.md` (sections 4 and 5.2) for conventions, run order and what each script's output means - this file only lists what lives here.

## Convention

Every entry-point script starts with the same bootstrap block (locates the repository root from the script's own path, calls `setup_otfs('qam4')`), so it runs from any folder with no `cd`/`addpath`. Figures/tables go through `otfs_figpath('reference_model', filename)` → `figures/qam4/reference_model/`.

## Files

| File | What it does |
|---|---|
| `generate_otfs_reference_signal.m` | Shared helper: (re)builds the deterministic LFSR → QPSK → delay-Doppler reference used by every script below. Not a script - no bootstrap, called after the caller's own `setup_otfs` |
| `snr_sweep_study.m` | Uncoded BER/EVM vs SNR (0-40 dB), self-contained |
| `nvalue_study.m` | BER/EVM vs the grid dimension N (16-256) |
| `doppler_frac_study.m` | BER/EVM vs fractional Doppler (0-20% of a bin), inter-Doppler interference |
| `dynamic_doppler_study.m` | Same pipeline with the real time-varying LEO Doppler (`common/apply_dynamic_doppler.m`) instead of a static per-frame value |
| `required_snr_study.m` | SNR required for an uncoded BER target in AWGN and in the LEO channel vs fractional Doppler; chooses and verifies the operating SNR |
| `baseline_performance.m` | Thesis baseline numbers in one run: EVM, BER, effective SNR, ACPR |
| `ber_theory_check.m` | Checks the SNR definition and QPSK/AWGN theory; optionally overlays the OTFS sweep |
| `spectrum_plots.m` | Baseband PSD. Does **not** clear the workspace - run right after `snr_sweep_study`, `nvalue_study` or `doppler_frac_study` (same session) for the received/combined spectra, or alone for the theoretical PSD only |
| `BER_SNR_OTFS_OFDM.m` | OTFS vs OFDM at one SNR, fresh random data per frame |
| `M_N_sel.m` | Grid-sizing tool: (M, N) pairs satisfying the efficiency/Doppler/frame-duration/resolution constraints; exports `figures/qam4/tables/valid_MN_combinations.csv` |
| `altitude_window_analysis.m` | Satellite altitudes for which the fractional Doppler stays within tolerance |
| `doppler_profile_plots.m` | Doppler drift within a frame and along a full pass (not a BER simulation; needs only `common/leo_doppler_profile.m`) |
| `initial_model_validation.m` | Cycle-by-cycle MATLAB model of the parallel memory/IFFT hardware architecture (8 lanes) against the serial modulator |

## Helpers used here but defined elsewhere

`helperOTFSmod`/`helperOTFSdemod`, `lfsr_galois_xnor`, `leo_doppler_profile`/`apply_dynamic_doppler` and the `otfs_*` path helpers all live in `common/` (shared with every other code base in this repository) - see the root README, section 5.1.

## See also

- `QAM_4096/Teo_Studies/` - the 4096-QAM counterpart of this folder (same file names; its `README.md` lists what changed).
- All the scripts of this folder use the pilot amplified by 16 (`common/otfs_pilot_gain.m`), the same noise level in the pilot and data frames (`common/otfs_add_noise.m`) and the noise-aware tap threshold (`common/otfs_detect_taps.m`); `pilot_noise_study.m` compares this with the unit pilot and per-frame noise of the MathWorks example.
