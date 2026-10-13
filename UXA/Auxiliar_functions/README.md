# UXA/Auxiliar_functions

Functions that support the analysis of the real UXA captures (4-QAM and 4096-QAM): thesis figures, the fractional sampling-delay (clock drift) correction, and diagnostics of the EVM residual. All are called directly by name from any folder (same portability bootstrap as every other entry-point script - `setup_otfs('qam4')`, `otfs_datapath`, `otfs_figpath`). See the root `README.md` (section 5.4) for the bigger picture.

They split into three groups: functions that **generate thesis figures**, the **sampling-delay correction** itself, and **diagnostics** (console output, sometimes a figure in `uxa_diagnostics`).

## Generate thesis figures (`uxa_thesis` area)

| Function | What it does |
|---|---|
| `gen_thesis_figs(outDir, captureFile, pilotGain, K_taps, twoSided, fc_carrier)` | 4-QAM capture (default `iq_pilot.mat`, pilot x16, two-sided channel model): block detection, CFO, sampling-delay fit, per-block EVM/BER without and with the correction, K sweep, two-sided models, SNR estimates. `gen_thesis_figs(out, 'iq_start.mat', 1, 4, [])` reproduces the analysis of the earlier unit-pilot capture |
| `channel_leo_static_fast(outDir, best_block_only, num_max_tramas_teste)` | `channel_leo_static` for one block (default: block 25) through a simulated static LEO channel, SNR = 0-40 dB; applies the sampling-delay correction |
| `precursor_for_leo()` | Light pre-processing used by `channel_leo_static_fast` (detection, SNR, CFO, delay model) - avoids running the full `pratic_demod.m` |

The 4096-QAM-only equivalents (`gen_thesis_figs_4096`, `fine_cfo_4096`, `ifft_overflow_4096`, `K_sweep_4096`, ...) live in `QAM_4096/UXA/Auxiliar_functions/` instead, alongside the rest of the 4096-QAM code base.

## Sampling-delay correction (no figures)

| Function | What it does |
|---|---|
| `estimateFracDelayModel` | Blind (pilot-only) fit of τ(p) = ppm·10⁻⁶·p + τ0, the per-block fractional sampling delay, from the sharpness of the pilot's delay-Doppler peak |
| `fracDelayFrame`, `fracDelay` | Apply that delay to a frame via an FFT phase ramp (Fourier shift theorem) |

These are also duplicated as local functions inside `UXA/pratic_demod.m` and `QAM_4096/UXA/pratic_demod.m`, so each of those scripts is self-contained; the standalone copies here are for the diagnostics below and for `gen_thesis_figs*`/`channel_leo_static_fast`.

## Diagnostics (`uxa_diagnostics` area, or console-only)

Investigate the EVM residual left after the sampling-delay correction (chapter 5 of the thesis).

| Function | What it does |
|---|---|
| `explore_evm`, `explore_evm2`, `explore_evm3` | Sweep channel-estimate settings (tap count, threshold, CFO, regularization) on a single block; `evm3` uses a sparse channel matrix and is faster |
| `explore_cfo_drift` | Per-block CFO vs. the single global estimate, to check for CFO drift during the capture |
| `explore_power_trend` | Signal power per block and over the whole capture, to check for gain drift |
| `explore_other_captures` | Runs detection + CFO + EVM/BER on other `.mat` captures |
| `explore_frac_delay(blocksList, taus, fileName, outDir)` | Per-block delay sweep (τ ∈ [-0.5, 0.5] samples) - checks whether a fractional sampling delay explains the EVM variation between blocks, before `estimateFracDelayModel` existed |
| `explore_sco_correction(ppm, tau0, fileName, outDir)` | Applies a single linear delay model to every block and reports EVM/BER with vs. without it |
| `explore_channel_genie(fileName, pilotGain, K_taps)` | Data-aided (genie) test: re-estimates the gains of the channel taps by least squares against the known data instead of the pilot, e.g. `explore_channel_genie('iq_pilot.mat', 16, 4)`; default is the earlier capture `iq_start.mat` with a unit pilot |
| `explore_channel_pilot_averaging(fileName)` | Coherent average of the per-block pilot-based channel estimates (receiver-realizable, unlike the genie test); v1, found to average incoherently because of residual CFO drift |
| `explore_channel_pilot_averaging_v2(fileName)` | Fixes v1: fits and removes a linear residual-phase-drift model before averaging |
| `explore_channel_tail(fileName, cfgs)` | Response of the whole chain outside the 4 modelled taps: two-sided impulse response around the pilot, read in the time domain (best on `iq_pilot.mat`), guard power of the data frames against the (quiet) pilot frames, i.e. noise-plus-leakage against additive noise, EVM with two-sided channel models (delays -Kpre..Kpost) using taps from the pilot and taps fitted on the data, and the shape of the error cloud with a search for the image term of an I/Q imbalance |
| `sim_interp_filter_tail()` | Simulation of a generic 2x interpolation stage flat over 80% of the input band followed by a band-limited receiver: reproduces the symmetric, alternating-sign tail at about -30 dB that `explore_channel_tail` measures |
| `fine_cfo_4qam(fileName, fc_carrier)` | 4-QAM counterpart of `QAM_4096/UXA/Auxiliar_functions/fine_cfo_4096`: refines the 4th-power CFO with the slope of the pilot phase across blocks and reruns the pipeline; for 4-QAM it barely changes the EVM, since the hard-decision residual correction already removes the common rotation. With `('iq_4qam_base_10ms.mat', 2.0e9)` it runs on the 2.0 GHz capture, showing that the CFO scales with the carrier while the sampling drift (ppm) does not |
| `explore_gain_sweep(variant)` | EVM/BER/SNR vs. `DIGITAL_GAIN` through `gen_thesis_figs`: `'pilot'` (default, `iq_pilot_gain*.mat`, two-sided model) or `'unit'` (`iq_gain*.mat` of the earlier build, 4 taps) |
| `explore_phase_vs_amplitude_error(fileName, pilotGain, K_taps)` | Decomposes the error vector into radial (amplitude) and tangential (phase) components, to tell phase noise apart from amplitude impairments, e.g. `explore_phase_vs_amplitude_error('iq_pilot.mat', 16, 7)` |
| `check_raw_amplitude()` | Sanity check on the earlier gain-sweep captures: does the RMS amplitude of the capture scale with the nominal digital gain (the same check is part of the table printed by `explore_gain_sweep`) |

The diagnostics whose default is an earlier capture (`iq_start.mat`, `iq_gain*.mat`) look for it in `data/uxa_captures/legacy_unit_pilot/`, which is not part of this repository; several of them (`explore_evm*`, `explore_cfo_drift`, `explore_power_trend`, `explore_other_captures`, `explore_frac_delay`, `explore_sco_correction`, `explore_channel_pilot_averaging*`) were written for those captures, with a pilot of unit amplitude, and were not adapted to the amplified pilot.

## Dependencies

Captures are read with `otfs_datapath('<file>.mat')` from `data/uxa_captures/` (4-QAM) or the 4096-QAM equivalent. These functions use `generate_otfs_reference_signal`, `helperOTFSdemod` and the rest of `Teo_Studies/`/`UXA/` (put on the path by `setup_otfs`), and require the Communications Toolbox (`comm.EVM`, `awgn`, `frequencyOffset`, `biterr`, `qamdemod`).
