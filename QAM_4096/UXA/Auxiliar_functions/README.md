# QAM_4096/UXA/Auxiliar_functions

4096-QAM-only equivalents of some of `UXA/Auxiliar_functions`' scripts, kept here (inside the 4096-QAM code base) because they only make sense in `setup_otfs('qam4096')` mode. All are called directly by name from any folder.

The default capture is `iq_4096_pilot.mat` (pilot frame amplified by 16). The captures of the earlier build, with a pilot of unit amplitude, are not part of this repository; when placed in `data/uxa_captures/legacy_unit_pilot/` they are selected through the arguments shown below.

| Function | What it does |
|---|---|
| `gen_thesis_figs_4096(outDir, fileName, pilotGain)` | Figures and values of the thesis: per-block EVM/BER without and with the sampling-delay correction (one-sided model, K = 7), sampling-delay fit, constellation of the block most affected by the drift, K sweep, two-sided models, SNR estimates |
| `fine_cfo_4096(fileName, figBlock, pilotGain, K_taps, twoSided, applyFracDelay)` | The receiver used by the function above. Compares the coarse CFO (pilot peak) with the coarse + fine CFO (phase of the dominant pilot tap across blocks); reports EVM, BER, residual rotation, the tangential/radial error ratio and the error versus symbol amplitude. `fine_cfo_4096('iq_4096_10ms.mat')` reproduces the analysis of the earlier capture (unit pilot, 4 taps) |
| `ifft_overflow_4096(fileName, pilotGain, twoSided)` | Predicts from the reference grid alone the symbols corrupted by the internal overflow of the 32-point IFFT (a node of its first radix-2² stage reaching 4), compares them with the symbols of the capture that have a very large error, and gives the EVM/BER with and without them. `ifft_overflow_4096('iq_4096_10ms.mat', 1, [])` for the earlier capture |
| `K_sweep_4096(Ks)` | Sweep of the number of taps K of the one-sided channel model through `pratic_demod.m`, printing the mean EVM for each |
| `channel_genie_two_sided_4096(fileName, pilotGain, twoSided)` | Data-aided (genie) test without the symbols of the IFFT overflow: the gains of the taps read from the pilot (two-sided by default, `[]` for four one-sided taps) are fitted again by least squares on the data frame, and the EVM is given with both, with and without the predicted overflow symbols. For `iq_4096_pilot.mat`: 4.47 % with the taps of the pilot and 3.03 % with the fitted ones (without the overflow symbols). |
| `channel_genie_4096(fileName, pilotGain, K_taps)` | Data-aided (genie) test: re-estimates the gains of the K one-sided taps by least squares against the known data instead of the pilot. `channel_genie_4096('iq_4096_10ms.mat', 1, 4)` for the earlier capture |
| `explore_gain_sweep_4096(variant)` | EVM/BER/in-situ SNR versus `DIGITAL_GAIN` with the one-sided model: `'pilot'` (default, `iq_4096_pilot_gain*.mat`) or `'unit'` (`iq_gain4096_*.mat`). The values with and without the symbols hit by the IFFT overflow, with the two-sided model, come from `ifft_overflow_4096` |
| `check_rotation_4096()` | Searches for a 90°/mirror/fine rotation and a scale factor that reduce the EVM (console only) |

Shared helpers used by both code bases (`fracDelayFrame`, `fracDelay`, `estimateFracDelayModel`, `cfo_to_ppm`, ...) remain in `UXA/Auxiliar_functions/`, which stays on the path in both modes (see `setup_otfs.m`).

Captures are read with `otfs_datapath('<file>.mat')` from `data/uxa_captures/` (and its `legacy_unit_pilot/` subfolder).
