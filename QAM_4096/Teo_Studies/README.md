# QAM_4096/Teo_Studies (4096-QAM reference model)

4096-QAM counterpart of `Teo_Studies/` (root, 4-QAM): same OTFS pipeline, LEO channel structure and LMMSE equalization approach - only the LFSR width, QAM mapping, bit-packing, channel profile and equalizer precision differ. See the root `README.md` (sections 4 and 5.2) for conventions and run order.

## Convention

Same bootstrap as every other entry-point script in this repository, but calling `setup_otfs('qam4096')` instead of `'qam4'`. Figures/tables go through `otfs_figpath('reference_model', filename)` → `figures/qam4096/reference_model/` (the 4096-QAM output filenames add a `_4096` suffix, so they never collide with the 4-QAM ones even though both scripts write to the same area name).

## Files

| File | What it does |
|---|---|
| `generate_otfs_reference_signal.m` | 4096-QAM version of the shared reference-signal generator - one extra output, `fator_escala` (peak normalization of the constellation; must be undone before any `qamdemod`/comparison against theory). Not a script - no bootstrap |
| `snr_sweep_study.m` | Full SNR sweep (0-40 dB), self-contained; overlays all reference grids on the Tx/Rx constellation plots |
| `nvalue_study.m` | BER/EVM vs the grid dimension N (16-256) |
| `doppler_frac_study.m` | BER/EVM vs fractional Doppler (0-20% of a bin) |
| `dynamic_doppler_study.m` | Static 3-path multipath + the real time-varying LEO Doppler drift |
| `required_snr_study_4096.m` | SNR required for an uncoded BER target, in the simplified and the complex (3GPP 4-path) channel profiles |
| `baseline_performance_4096.m` | Baseline numbers in one run: EVM, BER, effective SNR |
| `spectrum_plots.m` | Baseband PSD (same conditional-output behaviour as the 4-QAM version - run right after a study script for the received/combined spectra) |
| `BER_SNR_OTFS_OFDM.m` | OTFS vs OFDM, fresh random 4096-QAM data, single SNR point |
| `M_N_sel.m`, `doppler_profile_plots.m` | Copied unchanged from the root `Teo_Studies/` - QAM-agnostic (sizing tool and pure Doppler/orbital math); kept here too so this folder is self-contained once `setup_otfs('qam4096')` has put it on the path |

## Helpers used here but defined elsewhere

`helperOTFSmod`/`helperOTFSdemod` (byte-identical to the 4-QAM version - OTFS mod/demod doesn't depend on the QAM order), `lfsr_galois_xnor_vector` (96-bit-safe LFSR, needed because the 4-QAM `lfsr_galois_xnor`'s decimal-integer state can't hold 96 bits exactly), `leo_doppler_profile`/`apply_dynamic_doppler` and the `otfs_*` path helpers all live in `common/` - see the root README, section 5.1.

## See also

`Teo_Studies/` (root) - the 4-QAM original this folder adapts.
