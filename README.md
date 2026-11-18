# OTFS modulator for 6G NTN / LEO on an RFSoC (ZCU208): MATLAB, Simulink and Vivado code

Code that accompanies the MSc thesis on a hardware-efficient **OTFS (Zak transform, zero-padding) modulator** for 6G non-terrestrial networks, implemented on an AMD/Xilinx Zynq UltraScale+ RFSoC ZCU208. It contains:

- the **reference model** (pure MATLAB): OTFS modulation, LEO channel, pilot-based estimation, LMMSE receiver and all the performance studies;
- the **Simulink / Vitis Model Composer** fixed-point model and the scripts that validate it against theory and export the IP cores;
- the **Vivado / Vitis** material (exported IPs, ILA and behavioural-simulation validation, frequency planning, Vitis automation);
- the **interpolation filter by 2 in the PL** that the final build places between the modulator and the RF Data Converter (design, Model Composer model and IP core, bit-exact checks), and the receiver used for its captures (`DAC_Interp_Studies/`);
- the **analysis of the real captures** taken with a Keysight UXA (demodulation, EVM/BER, carrier and sampling-clock corrections);
- everything twice: for **4-QAM** (the main design) and for **4096-QAM** (scalability study).

**Design conventions used everywhere.** The pilot frame is amplified by 16 (a 4-bit shift in the DAC output stage; `common/otfs_pilot_gain.m`), the noise of every simulation has the same level in the pilot and data frames (`common/otfs_add_noise.m`), and the channel taps are detected with a noise-aware threshold (`common/otfs_detect_taps.m`). `Teo_Studies/pilot_noise_study.m` shows why: with a pilot of unit amplitude and a common noise level, the pilot-based estimate fails at the operating SNR. The scripts can still process captures of the earlier build, whose pilot had unit amplitude (`pilot_gain = 1; K_taps = 4; two_sided_taps = [];`), but that material (captures, screenshots, ILA exports and the scripts of the earlier models, in folders named `legacy_unit_pilot`) is **not part of this repository**. A capture placed in `data/uxa_captures/legacy_unit_pilot/` is found by name and is processed with a unit pilot by the functions that choose the pilot amplitude by themselves (`common/otfs_capture_pilot_gain.m`).

**Two hardware builds.** The results of the thesis come from the **final build**, with the PL interpolation filter and the RF Data Converter interpolating by 20: its captures are in `captures_interp/` and its analysis in `DAC_Interp_Studies/` (receiver with the timing corrected by resampling the whole capture at the symbol instants and a short channel model). The captures in `data/uxa_captures/` and the analysis in `UXA/` and `QAM_4096/UXA/` are from the **earlier build without the filter** (RF Data Converter at 40x); they are kept because several studies of the repository use them.

Everything that can run without Simulink, Model Composer or Vivado was re-run from this repository (see [section 9](#9-what-was-tested)); [section 10](#10-figures-of-the-thesis) gives the script of each figure of the thesis.

---

## 1. Requirements

| | |
|---|---|
| MATLAB | R2024b (developed and tested with it) |
| Toolboxes | Communications Toolbox, Signal Processing Toolbox |
| Only for the hardware flow | Simulink, Vitis Model Composer 2025.1, Vivado 2024.2, Vitis 2024.2 (see [section 7](#7-simulink-vivado-and-vitis-hardware-flow)) |
| Data | ~550 MB of IQ captures in `data/` and ~320 MB in `captures_interp/` (see [section 6](#6-data)), tracked with Git LFS (see `.gitattributes`). After cloning, run `git lfs pull` |

## 2. Quick start

```matlab
cd <path to this repository>      % only needed once per MATLAB session
setup_otfs                        % puts the code on the MATLAB path (4-QAM mode by default)

snr_sweep_study                   % 4-QAM BER/EVM vs SNR  -> figures/qam4/reference_model/
gen_thesis_figs                   % analysis of a capture of the build without the filter -> figures/qam4/uxa_thesis/

setup_otfs('qam4096')             % switch to the 4096-QAM code base
gen_thesis_figs_4096              % -> figures/qam4096/uxa_thesis/
```

The figures and numbers of the final build (chapter 5 of the thesis) are produced by the scripts of `DAC_Interp_Studies/thesis_figs/`, for example `gen_thesis_figs_v3c('4qam')` and `gen_thesis_figs_v3c('4096')` (see `DAC_Interp_Studies/README.md`).

You can also run any script with the **Run** button or from any other folder (`run('.../Teo_Studies/snr_sweep_study.m')`): every entry-point script starts with a small *bootstrap* block that finds the repository root from the script's own location and selects the right code base, so **no `cd` and no `addpath` is needed**. Running a single section from the editor (F9) works as long as MATLAB's current folder is inside the repository.

Outputs never go to the folder you run from: figures and tables are written to `figures/<mode>/<area>/` (see [section 4](#4-conventions-modes-figures-data-and-run-order)).

## 3. Repository layout

```
setup_otfs.m            Path setup; selects the 4-QAM or the 4096-QAM code base
common/                 Code shared by both code bases (one copy of each helper) + path/figure/data helpers
Teo_Studies/            4-QAM reference model and performance studies (pure MATLAB)
Sim_Studies/            4-QAM Simulink pipeline: validation against theory and post-channel comparison
scripts/                4-QAM Simulink/Model Composer helpers (LUTs, pilot ROM, validation, IP export)
UXA/                    Analysis of the real UXA captures, 4-QAM
UXA/Auxiliar_functions/ Thesis figures, diagnostics and the sampling-delay correction (4-QAM and 4096-QAM)
QAM_4096/               The same four folders for 4096-QAM: Teo_Studies, Sim_Studies, scripts, UXA, ILA
Pilot_Max/              Only IPS/ (IPs of Models/OTFS_4_Pilot.slx, read by the Vivado project); the x16-pilot scripts were merged into the root tree (see Pilot_Max/README.md)
Viv_Studies/            Vivado behavioural-simulation validation and RF-DAC frequency planning
ILA/                    ILA capture validation (ila_dac_validation.m; ila_interp2x_validation.m for the final build, data/ila_v3c/)
DAC_Interp_Studies/     RF-DAC interpolation chain (PG269 coefficients), PL 2x interpolation filter (design, RTL, Model Composer model and IP) and the receiver timing correction
Models/                 Simulink models: OTFS_4_Pilot.slx (4-QAM, the design), OTFS_4_maxfreq.slx (1024 MHz), OTFS_4096.slx; OTFS_4.slx is the earlier unit-pilot model
IPS/                    IP cores exported from Model Composer (LFSR, QAM mapper, OTFS modulator)
data/                   ILA captures of the modulator output (iladata_*.csv: build without the filter; ila_v3c/: final build)
data/uxa_captures/      IQ captures (.mat) and analyzer screenshots of the build without the filter
captures_interp/        IQ captures of the final build used by the thesis (see captures_interp/README.md)
figures/                Generated figures and tables (empty in git; recreated by the scripts)
```

## 4. Conventions: modes, figures, data and run order

**Two code bases, one at a time.** The 4-QAM and the 4096-QAM folders contain functions with the same name but different behaviour (for example `generate_otfs_reference_signal`, whose 4096-QAM version returns one extra output). `setup_otfs('qam4')` (default) or `setup_otfs('qam4096')` puts exactly one of them on the path. Every entry-point script selects its own mode, so mixing them is only a concern if you call functions by hand: run `setup_otfs('qam4096')` first.

**Figures.** Scripts save through `otfs_figpath(area, filename)` to `figures/<mode>/<area>/`:

| Area | Produced by |
|---|---|
| `reference_model` | `Teo_Studies` / `QAM_4096/Teo_Studies` |
| `simulink` | `Sim_Studies`, `scripts/validation` |
| `uxa` | `pratic_demod`, `channel_leo_static`, `channel_dynamic_doppler` |
| `uxa_thesis` | `gen_thesis_figs`, `gen_thesis_figs_4096`, `channel_leo_static_fast` (the figures of the thesis chapter on the real captures) |
| `uxa_diagnostics` | `explore_*`, `check_rotation_4096` |
| `vivado`, `ila` | `Viv_Studies`, `ILA` |
| `interp2x`, `uxa_v3c` | `DAC_Interp_Studies/thesis_figs` (filter, PAPR, model figure; demodulation of the final build) |
| `tables` | CSV tables (`M_N_sel`) |

Functions that take an `outDir` argument (`gen_thesis_figs`, `channel_leo_static_fast`, `explore_frac_delay`, ...) write there instead when you pass it.

**Data.** Captures are read with `otfs_datapath('<file>.mat')` from `data/uxa_captures/`. To analyse another capture set a variable before running the script, for example `capture_file = 'iq_pilot_start.mat'; run pratic_demod`, or load your own complex baseband column vector into `Y`.

**Run order and shared workspace.** Most scripts are self-contained and clear the workspace. A few reuse the workspace on purpose, and say so in their header:

| Script | Needs |
|---|---|
| `spectrum_plots` | optional: run right after `snr_sweep_study`, `nvalue_study`, `doppler_frac_study` (or `baseline_performance`) for the received spectra; alone it plots only the theoretical PSD |
| `ber_theory_check` (part 2) | optional: `snr_sweep_study` with `SNR_vec = 0:2:20` |
| `UXA/channel_leo_static`, `UXA/channel_dynamic_doppler` (and the 4096 ones) | the workspace of `pratic_demod`; if it is not there they **run `pratic_demod` first** |
| `Sim_Studies/BER_SNR_Simulink*` | the workspace of `main_OTFS_pipeline*` (Simulink) |

## 5. What each script does

### 5.1 `common/`

| File | Purpose |
|---|---|
| `helperOTFSmod`, `helperOTFSdemod` | OTFS modulator / demodulator (two-step (I)FFT, with CP or ZP), from the MathWorks OTFS example. `helperOTFSmod` divides by *M* and `helperOTFSdemod` multiplies by *M*: a signal produced by a plain `ifft` (hardware, Simulink) differs from the reference by a factor *M*, which the scripts that use captures account for |
| `leo_doppler_profile`, `apply_dynamic_doppler` | Instantaneous LEO Doppler from the orbital geometry, and its application (phase integration) to a signal |
| `lfsr_galois_xnor`, `lfsr_galois_xnor_vector` | Bit-exact copies of the Simulink LFSR (16-bit for 4-QAM; 96-bit, kept as a bit vector, for 4096-QAM) |
| `model_composer` | Loads the Vitis Model Composer environment (see [section 7](#7-simulink-vivado-and-vitis-hardware-flow)) |
| `otfs_root`, `otfs_figpath`, `otfs_datapath` | Repository root, output path of a figure/table, path of a capture (also searched in `legacy_unit_pilot/`) |
| `otfs_pilot_gain`, `otfs_add_noise`, `otfs_detect_taps` | Pilot amplification of the design (16); AWGN with a common level for the pilot and data frames; pilot bins kept as channel taps (larger of 5 % of the peak and 4 standard deviations of the noise) |

### 5.2 Reference model and studies (pure MATLAB)

`Teo_Studies/` (4-QAM, fixed 4-path 3GPP LEO channel: delays 0/75.9/151.8/227.7 ns) and `QAM_4096/Teo_Studies/` (4096-QAM). The names are the same in both folders; the 4096-QAM files add `_4096` to the outputs.

| Script | What it does | Output (`figures/<mode>/reference_model/` unless noted) |
|---|---|---|
| `generate_otfs_reference_signal` | Function. Deterministic LFSR → QAM → delay-Doppler grids and the time-domain reference, for given `M`, `N`, `padLen`. The 4096-QAM version has one extra output, `fator_escala` (peak normalization of the constellation) | - |
| `snr_sweep_study` | Uncoded BER/EVM vs SNR (0-40 dB), self-contained pilot-based LMMSE receiver | `const_otfs_trans`, `const_otfs`, `OTFS_BER_EVM_Performance` (4096: + `const_otfs_overlay_4096`) |
| `nvalue_study` | BER/EVM vs the grid dimension `N` (16-256) at a fixed SNR | `OTFS_N_Influence_logBER`, `OTFS_N_Influence_linBER` |
| `doppler_frac_study` | BER/EVM vs fractional Doppler (0-20 % of a bin) at fixed SNRs, inter-Doppler interference | `OTFS_Fractional_Doppler_Leakage_MultiSNR`, `const_otfs`, `constelacao_otfs` |
| `dynamic_doppler_study` | Same pipeline with the real time-varying LEO Doppler applied on the waveform. For the default grid the drift inside a frame is about 0.19 Hz, so it matches the static result | `OTFS_Doppler_Performance_<mode>_<scenario>` (4096: `OTFS_Dynamic_Doppler_Performance_4096`) |
| `required_snr_study` (4096: `required_snr_study_4096`) | SNR required for an uncoded BER target (default 10⁻⁵) in AWGN and in the LEO channel vs fractional Doppler; chooses and verifies the operating SNR | `required_snr_ber_curves`, `required_snr_evm_curves`, `required_snr_vs_fractional_doppler` (4096: `_<channel profile>` suffix) |
| `pilot_noise_study` (4-QAM only) | EVM/BER vs SNR for a unit pilot with per-frame noise (MathWorks example), a unit pilot with a common noise level, and the pilot x16 with a common noise level | `pilot_noise_evm` |
| `baseline_performance` (4096: `baseline_performance_4096`) | Baseline numbers of the thesis in one run: EVM (mean ± std), BER or its 95 % bound, effective SNR, ACPR of the transmitted waveform | `PSD_tx_rx_comparison`, `const_otfs` (4096 only) |
| `ber_theory_check` | Checks the SNR definition and the QPSK/AWGN theory (BER, EVM ≈ 1/√SNR); optionally overlays the OTFS sweep | (figures on screen) |
| `spectrum_plots` | Baseband PSD: theoretical always; received / combined / AGC-compensated after a study script (see the table in [section 4](#4-conventions-modes-figures-data-and-run-order)) | `PSD_teo`, `PSD_rx`, `PSD_combined`, `PSD_tx_rx_comparison` |
| `BER_SNR_OTFS_OFDM` | OTFS vs OFDM at one SNR, fresh random data per frame | (table + constellation on screen) |
| `M_N_sel` | Grid-sizing tool: (M, N) pairs that satisfy the efficiency, Doppler-coverage, frame-duration and resolution constraints | `figures/<mode>/tables/valid_MN_combinations.csv` |
| `altitude_window_analysis` (4-QAM only) | Satellite altitudes for which the fractional Doppler stays within a tolerance | `altitude_window_analysis` |
| `doppler_profile_plots` | Doppler drift inside a frame and along a full pass | `doppler_frame_drift`, `doppler_curve` |
| `initial_model_validation` (4-QAM only) | Cycle-by-cycle MATLAB model of the parallel memory / IFFT architecture (8 lanes) against the serial modulator | (figure on screen) |

### 5.3 Simulink pipeline (needs Simulink and Model Composer)

`Sim_Studies/` and `scripts/` for 4-QAM; `QAM_4096/Sim_Studies/` and `QAM_4096/scripts/` for 4096-QAM.

| File | What it does |
|---|---|
| `main_OTFS_pipeline` / `main_OTFS_pipeline_maxfreq` / `main_OTFS_pipeline_4096` | Sets the model variables, opens `Models/OTFS_4_Pilot.slx` / `OTFS_4_maxfreq.slx` (1024 MHz) / `OTFS_4096.slx`, runs it, validates pre-IFFT, post-IFFT and DAC output against theory (fixed-point vs floating-point, with the residual EVM) and, only if all pass, exports the IPs (`Pilot_Max/IPS/`, `IPS/QAM4/B1024/`, `IPS/QAM4096/`) and saves the model |
| `run_sim_only_4qam` / `run_sim_only_maxfreq` / `run_sim_only_4096` | The same validation without exporting IPs or saving the model, followed (4-QAM, 4096-QAM) by the channel comparison below; the output is also written to `mc_log_*.txt` in the repository root |
| `valid_moredata` | 4-QAM: simulates a temporary copy of `OTFS_4_Pilot.slx` for 36 blocks and checks that, after the 31 blocks of the test sequence, the transmission restarts at block 1 (LFSR back at its seed, output valid never dropping, blocks 32 to 35 bit-identical to blocks 1 to 4); does not export IPs or save the model |
| `BER_SNR_Simulink` / `BER_SNR_Simulink_4096` | After the pipeline (same session): pushes the theoretical and the DAC-captured waveforms through the same channel + LMMSE and compares BER, EVM and constellations |
| `scripts/main_calc` | LUT of the mapper, pilot ROM and LFSR seeds read by the model (4096-QAM version: 96-bit LFSR, peak-normalized 4096-point LUT) |
| `scripts/validation` (4096: `QAM_4096/scripts/validation`) | Validation steps called by the pipeline; the 4096-QAM one also exports the PSD and constellation comparison |
| `scripts/generate_IP` | Exports LFSR_Tx, QAM_Mapper and OTFS_Tx through the Model Composer Hub |
| `scripts/vitis_update` | Sets the Hub target board and clocks; kept for manual use |
| `scripts/create_layout_simulink` | Auto-generated by Simulink (model layout script); do not edit |

### 5.4 Real captures of the build without the filter (`UXA/`, `QAM_4096/UXA/`)

These scripts analyse the captures of `data/uxa_captures/` (RF Data Converter at 40x, no PL filter). The receiver of the final build, with the same CFO estimation, LMMSE equalizer and pilot-based channel estimate, but with the timing corrected by one resampling of the whole capture, is `DAC_Interp_Studies/temporizacao/recetor_temporizacao.m`.

| File | What it does | Output (`figures/<mode>/uxa/`) |
|---|---|---|
| `pratic_demod` | Demodulates a UXA capture: locates every reference block by magnitude correlation, estimates the CFO (4-QAM: fourth-power metric; 4096-QAM: sharpness of the pilot peak), estimates and corrects the **fractional sampling delay** (clock drift, from the pilots only), estimates the channel from the pilot (two-sided model: taps from 20 samples before to 39 after the pilot impulse, read in the time domain; or `K_taps` consecutive delay taps when `two_sided_taps = []`), equalizes with LMMSE and reports EVM and BER per block. Options: `capture_file`, `pilot_gain`, `K_taps`, `two_sided_taps`, `apply_frac_delay_correction` (set before running; for the unit-pilot captures use `pilot_gain = 1; K_taps = 4; two_sided_taps = [];`) | `const_otfs`, `constelacao_otfs` (+ diagnostic figures on screen) |
| `channel_leo_static` | Pushes the captured blocks through a simulated static LEO channel (4 paths for 4-QAM, simplified 3 paths for 4096-QAM) with AWGN of the same level in the pilot and data frames, and computes BER/EVM vs SNR. Runs `pratic_demod` first if needed. Slow (100 trials per SNR point over the 31 blocks: tens of minutes); set `num_max_tramas_teste = 5` before running for a quick test | `UXA_static_LEO_BER_EVM`, `UXA_static_LEO_constellation` |
| `channel_dynamic_doppler` | Same with the time-varying Doppler | `UXA_dynamic_doppler_BER_EVM`, `UXA_dynamic_doppler_constellation` |
| `uxa_require_workspace` | Helper used by the two scripts above |  |

`UXA/Auxiliar_functions/` (call them by name; all accept an optional output folder):

| Function | What it does |
|---|---|
| `gen_thesis_figs` | 4-QAM capture `iq_pilot.mat` (pilot x16; other captures and channel models through its optional arguments): block detection, CFO, sampling-delay fit, per-block EVM/BER without and with the correction, K sweep, pilot-vs-data power. Figures (in `uxa_thesis`) `fig_pilot_data_detection`, `fig_evm_ber_per_block`, `fig_frac_delay_tau`, `fig_constellation_frac_delay`, `fig_constellation_best` |
| `channel_leo_static_fast` | `channel_leo_static` for one block (default: block 25; the thesis uses block 31) with the delay correction, SNR = 0..40 dB with 18 dB included; figures `UXA_static_LEO_BER_EVM`, `UXA_static_LEO_constellation_18dB` (in `uxa_thesis`) |
| `precursor_for_leo` | Light pre-processing (detection, SNR, CFO, delay model) used by the function above |
| `estimateFracDelayModel`, `fracDelayFrame`, `fracDelay` | Fractional-delay model τ(p) = ppm·10⁻⁶·p + τ₀ estimated from the pilots, and the FFT phase-ramp delay |
| `explore_gain_sweep` | EVM/BER/SNR versus the digital gain (`iq_pilot_gain*.mat`; `explore_gain_sweep('unit')` for the earlier captures) |
| `explore_channel_genie`, `explore_phase_vs_amplitude_error` | Genie-aided re-estimation of the tap gains against the known data, and radial/tangential split of the error (phase-noise test). Arguments: capture, pilot gain, number of taps, e.g. `explore_channel_genie('iq_pilot.mat', 16, 4)` |
| `explore_channel_tail`, `sim_interp_filter_tail` | Two-sided response of the chain around the pilot impulse, and a simulation of an interpolation stage with an 80 % passband that reproduces it |
| `fine_cfo_4qam` | CFO refined from the pilot phase across blocks, e.g. `fine_cfo_4qam('iq_pilot_2ghz.mat', 2.0e9)` |
| `explore_spectrum_shape` | Why the 4-QAM spectrum is comb-like and the 4096-QAM one flat: PSD ripple of the reference sequence against the same frames with random symbols, and symbol correlation of the LFSR data along the delay axis |
| `explore_frac_delay`, `explore_sco_correction` | Diagnostics of the sampling-clock drift (per-block delay sweep; single linear model). Figures in `uxa_diagnostics/` |
| `explore_power_trend`, `explore_cfo_drift`, `explore_evm`, `explore_evm2`, `explore_evm3`, `explore_other_captures` | Console-only diagnostics used to rule out gain drift, CFO drift, channel-estimation settings, etc. |

`QAM_4096/UXA/Auxiliar_functions/` holds the 4096-QAM-only equivalents, since they only make sense in `setup_otfs('qam4096')` mode:

| Function | What it does |
|---|---|
| `gen_thesis_figs_4096` | Figures and values of the thesis for `iq_4096_pilot.mat`: per-block EVM/BER without and with the delay correction, sampling-delay fit, constellation, K sweep and two-sided models |
| `fine_cfo_4096` | Receiver used by the function above: CFO from the pilot peak refined by the pilot phase, one- or two-sided channel model, error versus symbol amplitude. Arguments: capture, figure block, pilot gain, taps, two-sided taps, delay correction on/off |
| `ifft_overflow_4096` | Predicts, from the reference grid alone, the symbols corrupted by the internal overflow of the 32-point IFFT (a node of its first stage reaching 4), compares them with the capture and gives the EVM/BER with and without them |
| `channel_genie_two_sided_4096` | Genie-aided test without the symbols of the IFFT overflow: taps read from the pilot against taps fitted on the data frame (4.47 % and 3.03 % for `iq_4096_pilot.mat`) |
| `channel_genie_4096`, `explore_gain_sweep_4096` | Genie-aided test and digital-gain sweep with the one-sided model (`iq_4096_pilot*.mat`; `explore_gain_sweep_4096('unit')` and `channel_genie_4096('iq_4096_10ms.mat', 1, 4)` for the earlier captures) |
| `K_sweep_4096` | Sweep of the number of pilot-based channel taps K, printing the mean EVM for each |
| `check_rotation_4096` | Console-only: searches for a 90°/mirror/fine rotation and a scale factor that reduce the EVM |

### 5.5 Vivado, ILA, Vitis

| File | What it does |
|---|---|
| `Viv_Studies/vivado_dac_validation` | Validates the DAC output of a Vivado behavioural simulation (`data_otfs_simulation.csv`, 256-bit words = 8 lanes of Q1.15) against theory |
| `Viv_Studies/vivado_interp2x_validation` | Behavioral simulation of the complete datapath of the final build (modulator at 19.2 MHz and PL filter at 38.4 MHz, outputs in `Viv_Studies/final_build/`): modulator output against the floating-point reference (0.0095 %) and filter output against the reference interpolated with the quantized coefficients (0.0109 %, at most 3 LSB), latency of the filter (72 cycles of 38.4 MHz) |
| `Viv_Studies/plan_freq` | Function `plan_freq(fc, BW)`: RF-DAC sampling frequency, Nyquist zone, total interpolation, its split between the PL interpolation filter and the RF-DAC (whose interpolation filters are flat over 80 % of their input rate), and the clocks of the modulator and of the RF-DAC interface, e.g. `plan_freq(3.5e9, 153.6e6)` |
| `ILA/ila_dac_validation` | `ila_dac_validation('qam4')` / `('qam4096')` or `ila_dac_validation(mode, csvFile)`: compares an ILA capture of the modulator output with the reference waveform. Finds the 256-bit bus and the valid flag in the CSV by itself, locates the capture in the transmitted sequence (circular correlation), estimates the digital gain and reports the error and any sample that deviates. The default files `data/iladata_4qam.csv` and `data/iladata_4096qam.csv` are from the build without the filter (4-QAM: maximum error 8.2e-5; 4096-QAM: 12 samples of block 3 hit by the IFFT overflow of the peak-normalized constellation used then) |
| `ILA/ila_interp2x_validation` | `ila_interp2x_validation('qam4')` / `('qam4096')`: the two ILA captures of the final build (`data/ila_v3c/`): the modulator output at 19.2 MHz against the floating-point reference (0.0096 % and 0.0219 %), and the output of the PL filter at 38.4 MHz against the reference interpolated with the quantized coefficients (0.0109 % and 0.0222 %, at most 3 and 4 LSB); figures of the start-up and of the filter output (`figures/<mode>/ila/`) |

### 5.6 RF-DAC interpolation chain and PL interpolation filter (`DAC_Interp_Studies/`)

| File | What it does |
|---|---|
| `tx_options.m` | Responses of the RF-DAC interpolation chains (coefficients of PG269 v2.6, pp. 123-125) and of candidate PL 2x filters: response at the band edge, emission outside the band, error left for a receiver that keeps +-76.8 MHz, DSP cost |
| `pl_interp2x/gen_pl_interp_coe.m` | Design of the PL filter (Parks-McClellan, 251 taps, pass band to 76.8 MHz, stop band from 80.8 MHz at 60 dB, 18-bit coefficients): writes `pl_interp2x_251.coe` and the RTL test vectors |
| `thesis_figs/interp2x_design_figs.m` | Responses of the chain with and without the PL filter, predicted emitted spectrum and ACPR of the test stream (`figures/qam4/interp2x/`) |
| `interp2x_mc/` | Model Composer model of the filter (`interp2x_ip_v3c.slx`, 8 samples per 38.4 MHz cycle), its bit-exact checks against the MATLAB model, the exported IP core (`ip/IP_INTERP2X_V3C/`) and its HDL simulation (`phase_test/`); the scripts call `mc_env.m` to set up Model Composer |
| `temporizacao/recetor_temporizacao.m` | Receiver of the final build: drift and offset estimated from the pilots and refined once, then the whole capture resampled once at the symbol instants (optionally cut to +-76.8 MHz for captures wider than 153.6 MS/s), 1 tap, 4 taps or two-sided channel model |
| `thesis_figs/` | Figures and numbers of chapter 5 for the final build: demodulation (`gen_thesis_figs_v3c`), PAPR (`papr_v3c`), Doppler per path with integer bins (`ntn_doppler_v3c`), ACP (`acp_oob_v3c`, `spectrum_checks`), model figure (`interp2x_model_fig`) |
| `article_figs/leo_otfs_vs_ofdm_scenarios.m`, `leo_otfs_vs_ofdm_snr.m` | OTFS and OFDM on the same grid in scenarios with a different Doppler shift per path (thesis section 4.1.4): BER and EVM at 18 dB, and BER against SNR |
| `article_figs/ntn_scenarios_capture.m` | The scenarios of section 4.1.4 that are physical at 3.5 GHz (train, moving reflectors, Doppler spread) applied to the 4-QAM capture and to the theoretical waveform |

See `DAC_Interp_Studies/README.md` for every script of the folder.

## 6. Data

**Final build (PL interpolation filter).** `captures_interp/` holds the captures used by chapter 5 of the thesis (see `captures_interp/README.md`), and `data/ila_v3c/` the ILA exports of the modulator output (19.2 MHz) and of the filter output (38.4 MHz).

**Build without the filter.** `data/uxa_captures/`: complex baseband IQ captured with the Keysight UXA (153.6 MS/s, carrier 3.5 GHz, 10 ms = 1 536 001 samples, variable `Y`). The EVM values below are those of the receiver of `UXA/` for that build.

| File | Content |
|---|---|
| `iq_pilot.mat` | **4-QAM, reference capture of the build without the filter** (pilot x16, 31 blocks). Default of `UXA/pratic_demod.m` and `gen_thesis_figs`: mean EVM 4.22 % with the two-sided channel model (6.01 % with 4 one-sided taps, 5.53 % with 7), no bit errors |
| `iq_pilot_start.mat` | 4-QAM, second capture in another session: 4.48 % |
| `iq_pilot_2ghz.mat` | 4-QAM at a carrier of **2.0 GHz** (first Nyquist zone): 4.12 %. Process with `gen_thesis_figs(out, 'iq_pilot_2ghz.mat', [], [], [], 2.0e9)` |
| `iq_pilot_gain02.mat` ... `iq_pilot_gain20.mat` | 4-QAM, digital gain 0.2 to 2.0 (`explore_gain_sweep`) |
| `iq_gauss.mat`, `iq_gaussv2.mat` | 4-QAM captured at **200 MSps** with the analyzer's Gaussian filter (filter BW 200 MHz and 153.6 MHz). They need resampling to 153.6 MSps before demodulation and show the same chain-response tail as `iq_pilot.mat`: evidence that the tail does not come from the analyzer's digital filter |
| `iq_4096_pilot.mat` | **4096-QAM, reference capture of the build without the filter** (pilot x16, 31 blocks, peak-normalized constellation): 7.18 %, and 4.45 % without the 332 symbols hit by the IFFT overflow (`ifft_overflow_4096`) |
| `iq_4096_pilot_gain02.mat` ... `_gain20.mat` | 4096-QAM, digital gain 0.2 to 2.0 |
| `iq_4096_pilot_noinv.mat` | 4096-QAM with the **inverse sinc filter of the DAC disabled** at run time (`XRFdc_SetInvSincFIR(..., 0)`): same result, which rules that filter out |
| `screenshots/qam4_3500MHz`, `qam4_2000MHz`, `qam4096_3500MHz`, `qam4_2048MHz_bandwidth` | Analyzer screenshots (spectrum, channel power, ACPR) of the build without the filter, including an earlier 2048 MHz configuration whose IQ could not be captured (the analyzer's IQ bandwidth is limited to 1.25 GHz); the final wide-band build is the 1024 MSps one of `captures_interp/` |

## 7. Simulink, Vivado and Vitis (hardware flow)

These steps need the AMD tools and were **not re-run** when this repository was assembled (see [section 9](#9-what-was-tested)). Nothing here is machine specific any more, but you must tell MATLAB where your tools are:

| Environment variable | Used by | Default |
|---|---|---|
| `OTFS_MODEL_COMPOSER_ROOT` | `common/model_composer.m` | `C:\Xilinx\2025.1\Model_Composer` |
| `OTFS_VIVADO_ROOT` | `common/model_composer.m` | `C:\Xilinx\Vivado\2024.2` |

The 768 MSps build uses the IP cores of the 1024 MSps one: only the clocks of the MMCM (96 and 192 MHz instead of 128 and 256 MHz) and the interpolation of the RF-DAC (4 instead of 3) change, as given by `Viv_Studies/plan_freq`.

Typical flow: `Sim_Studies/main_OTFS_pipeline` (validates `Models/OTFS_4_Pilot.slx` and exports the IPs to `Pilot_Max/IPS/`; `Sim_Studies/run_sim_only_4qam` does the validation and the channel comparison without exporting or saving) → import the IPs into a Vivado block design (RF Data Converter, Clocking Wizard, GPIOs; see the thesis) → `Viv_Studies/vivado_dac_validation` and `ILA/ila_dac_validation` to validate the behavioural simulation and the ILA capture.

`IPS/` holds the exported IP cores (`QAM4`, `QAM4/B2048` of the earlier 2048 MHz configuration, `QAM4096`; each with `IP_LFSR`, `IP_QAM`, `IP_OTFS`): the packaged IP (`src/ip/`) and its HDL. Simulink cache and Model Composer build files were removed; they are regenerated by the pipeline. The IP core of the PL interpolation filter is `DAC_Interp_Studies/interp2x_mc/ip/IP_INTERP2X_V3C/`.

## 8. Known limitations

- **IFFT headroom with 4096-QAM.** The FFT core is used in scaled mode with two bits of scaling in its first stage. With the constellation normalized by the peak of each component, some combinations of corner symbols overflowed it (332 symbols of the captures `iq_4096_pilot*.mat`, see `ifft_overflow_4096`). The current 4096-QAM design normalizes the constellation by the modulus of its corner point, `1/(63*sqrt(2))`, which gives the IFFT the same headroom as 4-QAM (`ifft_headroom_4096`); the captures of the final build are free of it.
- The digital-gain multiplier of the DAC output block saturates in all the current models (the default gain is `0xC000` = 1.5, see the thesis).
- In both pipelines (`Sim_Studies/main_OTFS_pipeline.m`, `QAM_4096/Sim_Studies/main_OTFS_pipeline_4096.m`) the Model Composer Hub is configured (clock periods, export folder) **before** the simulation, so that it matches `f_block` and the blocks of the model; `scripts/generate_IP.m` then only isolates and generates each block. The Hub only accepts `OTFS_Tx` as a valid subsystem while the simulation taps of `Mem_DD` (`OR`, `Delay`, `To Workspace15`) are commented out, so the pipelines comment them out for the configuration and restore them before the simulation; the Hub settings persist. The taps are commented out again for the IP generation and the model is saved in that state. The pipelines must be run from the MATLAB desktop started by Model Composer: from `matlab -batch` the RTL co-simulation of the FFT block through Vivado's xsim fails with "Spawn failed: Broken pipe".
- `scripts/create_layout_simulink.m` contains one machine-specific temporary path inside a `try/catch`; it is harmless.
- 4096-QAM is not demodulated error-free in the test setup: with the final build the EVM is 1.30 % with 4 taps and 1.12 % with the two-sided model (BER 6.1e-3 and 2.6e-3, those of AWGN for that EVM), above the roughly 0.68 % needed for a BER of 10⁻⁵, a limit set by the noise of the measurement chain (in-situ SNR 39.5 dB, see the thesis).
- The scripts of `DAC_Interp_Studies/` assume the repository at `C:\OTFS_Repo` (see `DAC_Interp_Studies/README.md`).

## 9. What was tested

MATLAB R2024b. Every `.m` file of the repository passes a syntax check.

**Final build (the results of the thesis).** Run from this repository with the captures of `captures_interp/` and the ILA exports of `data/ila_v3c/`, giving the values of the thesis:

- `DAC_Interp_Studies/thesis_figs/gen_thesis_figs_v3c` in both modes: 4-QAM EVM of 1.34 / 1.16 / 0.98 % (1 tap / 4 taps / two-sided) with no bit errors in 1 015 808 bits; 4096-QAM 1.48 / 1.30 / 1.12 % (BER 1.1e-2 / 6.1e-3 / 2.6e-3); the LEO channel applied to the 4-QAM capture (13.4 % at 18 dB, no bit errors from 15 dB);
- `timing_iteration_test`, `papr_v3c`, `ntn_doppler_v3c`, `acp_oob_v3c`, `spectrum_checks`, `interp2x_design_figs`, `interp2x_model_fig`, `temporizacao/maxfreq_768` and `thesis_figs/spectrum_checks_768` (768 MSps: 1.01 % two-sided, 4.61 % with 4 taps, no bit errors in 1 015 808 bits; envelope correlation of 0.99 with the reference), `temporizacao/maxfreq_check7` (1024 MSps: 4.78 % two-sided, no bit errors);
- `article_figs/leo_otfs_vs_ofdm_scenarios`, `leo_otfs_vs_ofdm_snr` and `ntn_scenarios_capture` (results in their `*_console.txt` and `.mat` files): OTFS keeps a BER below 1e-5 at 18 dB in every scenario except the strong Doppler spread at 28 GHz; on the capture, the BER is below 1e-5 from 15 dB in the four scenarios at 3.5 GHz;
- `ILA/ila_interp2x_validation` in both modes (0.0096 % / 0.0109 % for 4-QAM, 0.0219 % / 0.0222 % for 4096-QAM) and `interp2x_mc/phase_test/ana_ila.py`;
- `Viv_Studies/vivado_interp2x_validation` (behavioural simulation of the complete datapath);
- `Teo_Studies/required_snr_study` and `QAM_4096/Teo_Studies/required_snr_study_4096` (Tables 4.2 and 4.7 of the thesis, fixed seed);
- `Sim_Studies/valid_moredata` (36 blocks: blocks 32 to 35 bit-identical to blocks 1 to 4) and, from a temporary copy of `OTFS_4096.slx`, the validation of `QAM_4096/scripts/validation` followed by `BER_SNR_Simulink_4096` (fixed-point errors of the thesis).

The Simulink pipelines were also run from the MATLAB desktop of Model Composer 2025.1 (`run_sim_only_*`).

**Earlier builds (without the PL filter).** The scripts of `UXA/` and `QAM_4096/UXA/` (`gen_thesis_figs`, `pratic_demod`, `gen_thesis_figs_4096`, `ifft_overflow_4096`, `channel_leo_static*`, `channel_dynamic_doppler`, the gain sweeps) and `ILA/ila_dac_validation` work on the captures of the build without the filter, in `data/`. They reproduce the values of that build (for example 4.22 % for 4-QAM), which are not the final ones of the thesis. Not re-run after the last changes: `doppler_frac_study`, `snr_sweep_study`, the 4096-QAM `channel_leo_static` / `channel_dynamic_doppler`, and `Viv_Studies/vivado_dac_validation` (its CSV is from the earlier build).

## 10. Figures of the thesis

Figures of chapters 3 to 5 generated by a script of this repository (the others are block diagrams drawn by hand, analyzer screenshots or the Vivado simulator waveform):

| Thesis | Figure file | Script |
|---|---|---|
| 3.3, 4.4 | `doppler_curve`, `doppler_frame_drift` | `Teo_Studies/doppler_profile_plots.m` |
| 3.4 | `OTFS_N_Influence_linBER` | `Teo_Studies/nvalue_study.m` |
| 3.20, 4.8 | `interp2x_response`, `interp2x_response_zoom`, `interp2x_psd_prediction` | `DAC_Interp_Studies/thesis_figs/interp2x_design_figs.m` |
| 4.1 | `pilot_noise_evm` | `Teo_Studies/pilot_noise_study.m` |
| 4.2, 4.3 | `required_snr_ber_curves`, `required_snr_evm_curves`, `required_snr_vs_fractional_doppler` | `Teo_Studies/required_snr_study.m` |
| 4.6 | `otfs_vs_ofdm_scenarios` | `DAC_Interp_Studies/article_figs/leo_otfs_vs_ofdm_snr.m` |
| 4.7 | `const_otfs`, `PSD_tx_rx_comparison` | `Teo_Studies/baseline_performance.m` |
| 4.14 | `const_sim_overlay`, `PSD_sim` | `Sim_Studies/BER_SNR_Simulink.m`, `Sim_Studies/main_OTFS_pipeline.m` (or `run_sim_only_4qam.m`) |
| 4.15 | `interp2x_mc_model` | `DAC_Interp_Studies/thesis_figs/interp2x_model_fig.m` |
| 4.16, 4.21 | `PSD_sim_interp2x`, `PSD_sim_interp2x_4096` | `DAC_Interp_Studies/interp2x_mc/thesis_figs_interp.m`, `thesis_figs_interp_4096.m` |
| 4.17 | `required_snr_*_4096_simplified` | `QAM_4096/Teo_Studies/required_snr_study_4096.m` |
| 4.18 | `const_otfs_4096`, `PSD_tx_rx_comparison_4096` | `QAM_4096/Teo_Studies/baseline_performance_4096.m` |
| 4.19, 4.20 | `constellation_zoom_theory_vs_hardware_4096`, `PSD_sim_4096` | `QAM_4096/Sim_Studies/BER_SNR_Simulink_4096.m`, `QAM_4096/scripts/validation.m` |
| 5.5, 5.6 | `ILA_startup_4qam`, `ILA_interp_4qam` | `ILA/ila_interp2x_validation.m` |
| 5.10 | `papr_ccdf_v3c` | `DAC_Interp_Studies/thesis_figs/papr_v3c.m` |
| 5.12 to 5.17, 5.23 to 5.25 | `fig_*_v3c`, `UXA_static_LEO_*_v3c` | `DAC_Interp_Studies/thesis_figs/gen_thesis_figs_v3c.m` (`'4qam'` and `'4096'`) |
| 5.18 | `UXA_LEO_scenarios_v3c` | data from `DAC_Interp_Studies/article_figs/ntn_scenarios_capture.m` (the integer-bin case of the text: `thesis_figs/ntn_doppler_v3c.m`) |

The Simulink figures (4.14, 4.19, 4.20) need the workspace of the corresponding pipeline (Model Composer).
