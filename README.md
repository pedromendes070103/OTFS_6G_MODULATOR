# OTFS modulator for 6G NTN / LEO on an RFSoC (ZCU208): MATLAB, Simulink and Vivado code

Code that accompanies the MSc thesis on a hardware-efficient **OTFS (Zak transform, zero-padding) modulator** for 6G non-terrestrial networks, implemented on an AMD/Xilinx Zynq UltraScale+ RFSoC ZCU208. It contains:

- the **reference model** (pure MATLAB): OTFS modulation, LEO channel, pilot-based estimation, LMMSE receiver and all the performance studies;
- the **Simulink / Vitis Model Composer** fixed-point model and the scripts that validate it against theory and export the IP cores;
- the **Vivado / Vitis** material (exported IPs, ILA and behavioural-simulation validation, frequency planning, Vitis automation);
- the **analysis of the real captures** taken with a Keysight UXA (demodulation, EVM/BER, carrier and sampling-clock corrections);
- everything twice: for **4-QAM** (the main design) and for **4096-QAM** (scalability study).

Everything that can run without Simulink, Model Composer or Vivado was re-run from a clean copy of this repository (see [Tested](#9-what-was-tested)).

---

## 1. Requirements

| | |
|---|---|
| MATLAB | R2024b (developed and tested with it) |
| Toolboxes | Communications Toolbox, Signal Processing Toolbox |
| Only for the hardware flow | Simulink, Vitis Model Composer 2025.1, Vivado 2024.2, Vitis 2024.2 (see [section 7](#7-simulink-vivado-and-vitis-hardware-flow)) |
| Data | ~75 MB of IQ captures in `data/` (see [section 6](#6-data)). If you cloned with Git LFS, run `git lfs pull` |

## 2. Quick start

```matlab
cd <path to this repository>      % only needed once per MATLAB session
setup_otfs                        % puts the code on the MATLAB path (4-QAM mode by default)

snr_sweep_study                   % 4-QAM BER/EVM vs SNR  -> figures/qam4/reference_model/
gen_thesis_figs                   % analysis of the UXA capture -> figures/qam4/uxa/

setup_otfs('qam4096')             % switch to the 4096-QAM code base
gen_thesis_figs_4096              % -> figures/qam4096/uxa/
```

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
Viv_Studies/            Vivado behavioural-simulation validation and RF-DAC frequency planning
ILA/                    ILA capture validation (script + captured CSV files and screenshots)
Automation/             Vitis (Classic) project automation from MATLAB
Extra/                  Stand-alone study: inverse-sinc filter of the RF-DAC in Mix-Mode
Models/                 Simulink models: OTFS_4.slx, OTFS_4_maxfreq.slx (2048 MHz), OTFS_4096.slx
IPS/                    IP cores exported from Model Composer (LFSR, QAM mapper, OTFS modulator)
data/uxa_captures/      IQ captures (.mat) and analyzer screenshots
figures/                Generated figures and tables (empty in git; recreated by the scripts)
docs/                   Technical notes
legacy/                 Old exploratory script, kept for reference only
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
| `tables` | CSV tables (`M_N_sel`) |

Functions that take an `outDir` argument (`gen_thesis_figs`, `channel_leo_static_fast`, `explore_frac_delay`, ...) write there instead when you pass it.

**Data.** Captures are read with `otfs_datapath('<file>.mat')` from `data/uxa_captures/`. To analyse another capture set a variable before running the script, for example `capture_file = 'iq_4qam_base_10ms.mat'; run pratic_demod`, or load your own complex baseband column vector into `Y`.

**Run order and shared workspace.** Most scripts are self-contained and clear the workspace. A few reuse the workspace on purpose, and say so in their header:

| Script | Needs |
|---|---|
| `spectrum_plots` | optional: run right after `snr_sweep_study`, `nvalue_study`, `doppler_frac_study` (or `baseline_performance`) for the received spectra; alone it plots only the theoretical PSD |
| `ber_theory_check` (part 2) | optional: `snr_sweep_study` with `SNR_vec = 0:2:20` |
| `UXA/channel_leo_static`, `UXA/channel_dynamic_doppler` (and the 4096 ones) | the workspace of `pratic_demod`; if it is not there they **run `pratic_demod` first** |
| `Sim_Studies/BER_SNR_Simulink*` | the workspace of `main_OTFS_pipeline*` (Simulink) |
| `ILA/03092026/ILA_matlab_error` | the workspace of `Sim_Studies/main_OTFS_pipeline` (Simulink) |

## 5. What each script does

### 5.1 `common/`

| File | Purpose |
|---|---|
| `helperOTFSmod`, `helperOTFSdemod` | OTFS modulator / demodulator (two-step (I)FFT, with CP or ZP), from the MathWorks OTFS example. `helperOTFSmod` divides by *M* and `helperOTFSdemod` multiplies by *M*: a signal produced by a plain `ifft` (hardware, Simulink) differs from the reference by a factor *M*, which the scripts that use captures account for |
| `leo_doppler_profile`, `apply_dynamic_doppler` | Instantaneous LEO Doppler from the orbital geometry, and its application (phase integration) to a signal |
| `lfsr_galois_xnor`, `lfsr_galois_xnor_vector` | Bit-exact copies of the Simulink LFSR (16-bit for 4-QAM; 96-bit, kept as a bit vector, for 4096-QAM) |
| `model_composer` | Loads the Vitis Model Composer environment (see [section 7](#7-simulink-vivado-and-vitis-hardware-flow)) |
| `otfs_root`, `otfs_figpath`, `otfs_datapath` | Repository root, output path of a figure/table, path of a capture |

### 5.2 Reference model and studies (pure MATLAB)

`Teo_Studies/` (4-QAM, fixed 4-path 3GPP LEO channel: delays 0/75.9/151.8/227.7 ns) and `QAM_4096/Teo_Studies/` (4096-QAM; see [docs/qam4096_differences.md](docs/qam4096_differences.md)). The names are the same in both folders; the 4096-QAM files add `_4096` to the outputs.

| Script | What it does | Output (`figures/<mode>/reference_model/` unless noted) |
|---|---|---|
| `generate_otfs_reference_signal` | Function. Deterministic LFSR → QAM → delay-Doppler grids and the time-domain reference, for given `M`, `N`, `padLen`. The 4096-QAM version has one extra output, `fator_escala` (peak normalization of the constellation) | - |
| `snr_sweep_study` | Uncoded BER/EVM vs SNR (0-40 dB), self-contained pilot-based LMMSE receiver | `const_otfs_trans`, `const_otfs`, `OTFS_BER_EVM_Performance` (4096: + `const_otfs_overlay_4096`) |
| `nvalue_study` | BER/EVM vs the grid dimension `N` (16-256) at a fixed SNR | `OTFS_N_Influence_logBER`, `OTFS_N_Influence_linBER` |
| `doppler_frac_study` | BER/EVM vs fractional Doppler (0-20 % of a bin) at fixed SNRs, inter-Doppler interference | `OTFS_Fractional_Doppler_Leakage_MultiSNR`, `const_otfs`, `constelacao_otfs` |
| `dynamic_doppler_study` | Same pipeline with the real time-varying LEO Doppler applied on the waveform. For the default grid the drift inside a frame is about 0.19 Hz, so it matches the static result | `OTFS_Doppler_Performance_<mode>_<scenario>` (4096: `OTFS_Dynamic_Doppler_Performance_4096`) |
| `required_snr_study` (4096: `required_snr_study_4096`) | SNR required for an uncoded BER target (default 10⁻⁵) in AWGN and in the LEO channel vs fractional Doppler; chooses and verifies the operating SNR | `required_snr_ber_curves`, `required_snr_evm_curves`, `required_snr_vs_fractional_doppler` (4096: `_<channel profile>` suffix) |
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
| `main_OTFS_pipeline` / `main_OTFS_pipeline_4096` | Sets the model variables, opens `Models/OTFS_4.slx` / `OTFS_4096.slx`, runs it, validates pre-IFFT, post-IFFT and DAC output against theory (fixed-point vs floating-point, with the residual EVM) and, only if all pass, exports the IPs to `IPS/`. Edit `novo_modelo` and `B_MHz` at the top to select `OTFS_4` (153.6 MHz) or `OTFS_4_maxfreq` (2048 MHz) |
| `BER_SNR_Simulink` / `BER_SNR_Simulink_4096` | After the pipeline (same session): pushes the theoretical and the DAC-captured waveforms through the same channel + LMMSE and compares BER, EVM and constellations |
| `scripts/main_calc` | LUT of the mapper, pilot ROM and LFSR seeds read by the model (4096-QAM version: 96-bit LFSR, peak-normalized 4096-point LUT) |
| `scripts/validation` (4096: `QAM_4096/scripts/validation`) | Validation steps called by the pipeline; the 4096-QAM one also exports the PSD and constellation comparison |
| `scripts/generate_IP` | Exports LFSR_Tx, QAM_Mapper and OTFS_Tx through the Model Composer Hub |
| `scripts/vitis_update` | Sets the Hub target board and clocks; kept for manual use |
| `scripts/create_layout_simulink` | Auto-generated by Simulink (model layout script); do not edit |

### 5.4 Real captures (`UXA/`, `QAM_4096/UXA/`)

| File | What it does | Output (`figures/<mode>/uxa/`) |
|---|---|---|
| `pratic_demod` | Demodulates a UXA capture: locates every reference block by magnitude correlation, estimates the CFO (4-QAM: fourth-power metric; 4096-QAM: sharpness of the pilot peak), estimates and corrects the **fractional sampling delay** (clock drift, from the pilots only), estimates the channel from the pilot (`K_taps = 4` consecutive delay taps), equalizes with LMMSE and reports EVM and BER per block. Options: `capture_file`, `K_taps`, `apply_frac_delay_correction` (set before running) | `const_otfs`, `constelacao_otfs` (+ diagnostic figures on screen) |
| `channel_leo_static` | Pushes the captured blocks through a simulated static LEO channel (4 paths for 4-QAM, simplified 3 paths for 4096-QAM) with AWGN, and computes BER/EVM vs SNR. Runs `pratic_demod` first if needed. Slow (100 trials per SNR point over the 31 blocks: tens of minutes); set `num_max_tramas_teste = 5` before running for a quick test | `UXA_static_LEO_BER_EVM`, `UXA_static_LEO_constellation` |
| `channel_dynamic_doppler` | Same with the time-varying Doppler | `UXA_dynamic_doppler_BER_EVM`, `UXA_dynamic_doppler_constellation` |
| `uxa_require_workspace` | Helper used by the two scripts above |  |

`UXA/Auxiliar_functions/` (call them by name; all accept an optional output folder):

| Function | What it does |
|---|---|
| `gen_thesis_figs` | 4-QAM capture `iq_start.mat`: block detection, CFO, sampling-delay fit, per-block EVM/BER without and with the correction, K sweep, pilot-vs-data power. Figures (in `uxa_thesis`) `fig_pilot_data_detection`, `fig_evm_ber_per_block`, `fig_frac_delay_tau`, `fig_constellation_frac_delay`, `fig_constellation_best` |
| `gen_thesis_figs_4096` | The same (figures in `uxa_thesis`) for `iq_4096_10ms.mat` (4096-QAM), including the AWGN BER expected at the effective SNR |
| `channel_leo_static_fast` | `channel_leo_static` for one block (default: block 25) with the delay correction, SNR = 0..40 dB with 18 dB included; figures `UXA_static_LEO_BER_EVM`, `UXA_static_LEO_constellation_18dB` (in `uxa_thesis`) |
| `precursor_for_leo` | Light pre-processing (detection, SNR, CFO, delay model) used by the function above |
| `estimateFracDelayModel`, `fracDelayFrame`, `fracDelay` | Fractional-delay model τ(p) = ppm·10⁻⁶·p + τ₀ estimated from the pilots, and the FFT phase-ramp delay |
| `explore_frac_delay`, `explore_sco_correction` | Diagnostics of the sampling-clock drift (per-block delay sweep; single linear model). Figures in `uxa_diagnostics/` |
| `explore_power_trend`, `explore_cfo_drift`, `explore_evm`, `explore_evm2`, `explore_evm3`, `explore_other_captures`, `check_rotation_4096` | Console-only diagnostics used to rule out gain drift, CFO drift, channel-estimation settings, rotation of the 4096-QAM constellation, etc. |

The method and the numbers obtained are summarized in [docs/uxa_sampling_drift.md](docs/uxa_sampling_drift.md).

### 5.5 Vivado, ILA, Vitis

| File | What it does |
|---|---|
| `Viv_Studies/vivado_dac_validation` | Validates the DAC output of a Vivado behavioural simulation (`data_otfs_simulation.csv`, 256-bit words = 8 lanes of Q1.15) against theory |
| `Viv_Studies/plan_freq` | Function `plan_freq(fc, BW)`: RF-DAC sampling frequency, Nyquist zone, interpolation and PL clock for a carrier and a bandwidth, e.g. `plan_freq(3.5e9, 150e6)` |
| `ILA/03092026/ILA_matlab_error` | Compares an ILA capture of the DAC output with the Simulink signal (needs the pipeline workspace). Captures in the same folder |
| `QAM_4096/ILA/ILA_matlab_error` | Same for 4096-QAM, self-contained; set `ila_file` to your CSV export (none is stored) |
| `Automation/vitis_autom` | Creates and builds the Vitis project from the exported `.xsa`. Set `OTFS_VIVADO_PROJECTS` and `OTFS_VITIS_ROOT` (see section 7) |
| `Extra/Inv_Sinc_Effect` | Simulation of the RF-DAC roll-off in Mix-Mode and of its 9-tap inverse-sinc correction |

## 6. Data

`data/uxa_captures/`: complex baseband IQ captured with the Keysight UXA (153.6 MS/s, carrier 3.5 GHz, 10 ms = 1 536 001 samples, variable `Y`).

| File | Content |
|---|---|
| `iq_start.mat` | 4-QAM, capture triggered at the **start of the transmission**: the first 31 blocks sent by the modulator (**default of the 4-QAM analysis**, "AMPL" set) |
| `iq_4qam_ampl_10ms.mat` | 4-QAM, "AMPL" set, 10 ms captured at a **random moment** |
| `iq_4qam_base_10ms.mat` | 4-QAM, "BASE" set, 10 ms at a random moment |
| `iq_4qam.mat` (2 ms), `iq_4qam_start.mat` | Older 4-QAM captures |
| `iq_4096_10ms.mat` | 4096-QAM, 10 ms at a random moment (**default of the 4096-QAM analysis**, "TRIGGER" set) |
| `iq_4096qam_start.mat` | 4096-QAM, start of the transmission |
| `screenshots/{base,ampl,trigger,max_freq,early_captures}/` | Analyzer screenshots (spectrum, channel power, ACPR, noise). `max_freq` is the 2048 MHz configuration, for which no IQ could be captured (the analyzer's IQ bandwidth is limited to 1.25 GHz) |

## 7. Simulink, Vivado and Vitis (hardware flow)

These steps need the AMD tools and were **not re-run** when this repository was assembled (see [section 9](#9-what-was-tested)). Nothing here is machine specific any more, but you must tell MATLAB where your tools are:

| Environment variable | Used by | Default |
|---|---|---|
| `OTFS_MODEL_COMPOSER_ROOT` | `common/model_composer.m` | `C:\Xilinx\2025.1\Model_Composer` |
| `OTFS_VIVADO_ROOT` | `common/model_composer.m` | `C:\Xilinx\Vivado\2024.2` |
| `OTFS_VIVADO_PROJECTS` | `Automation/vitis_autom.m` | `<repository>/../Vivado_Projects` |
| `OTFS_VITIS_ROOT` | `Automation/vitis_autom.m` | `C:\Xilinx\Vitis\2024.2` |

Typical flow: `Sim_Studies/main_OTFS_pipeline` (validates and exports the IPs to `IPS/`) → import the IPs into a Vivado block design (RF Data Converter, Clocking Wizard, GPIOs; see the thesis) → `Viv_Studies/vivado_dac_validation` and `ILA/...` to validate the behavioural simulation and the ILA capture → `Automation/vitis_autom` for the software.

`IPS/` holds the exported IP cores (`QAM4`, `QAM4/B2048`, `QAM4096`; each with `IP_LFSR`, `IP_QAM`, `IP_OTFS`): the packaged IP (`src/ip/`) and its HDL. Simulink cache and Model Composer build files were removed; they are regenerated by the pipeline.

## 8. Known limitations

- The digital-gain multiplier of the DAC output block saturates in the 4-QAM IP; the 2048 MHz and 4096-QAM IPs in `IPS/` were generated with wrap-around and must be regenerated to saturate (the default gain is `0xC000` = 1.5, see the thesis).
- In both pipelines (`Sim_Studies/main_OTFS_pipeline.m`, `QAM_4096/Sim_Studies/main_OTFS_pipeline_4096.m`) the Model Composer Hub is configured (clock periods, export folder) **before** the simulation, so that it matches `f_block` and the blocks of the model; `scripts/generate_IP.m` then only isolates and generates each block. The Hub only accepts `OTFS_Tx` as a valid subsystem while the simulation taps of `Mem_DD` (`OR`, `Delay`, `To Workspace15`) are commented out, so the pipelines comment them out for the configuration and restore them before the simulation; the Hub settings persist. This part was run with Model Composer 2025.1 (Hub configuration only). The simulation and the IP export after it were **not** completed here: the RTL co-simulation of the FFT block through Vivado's xsim failed with "Spawn failed: Broken pipe" on this machine, also for the unmodified model, so please run each pipeline once from the MATLAB desktop.
- `scripts/create_layout_simulink.m` contains one machine-specific temporary path inside a `try/catch`; it is harmless.
- The 4096-QAM analysis of the real capture does not reach error-free demodulation: the measured EVM (about 12.7 %) is far above the roughly 0.7 % needed for a BER of 10⁻⁵ (analog chain of the setup, see the thesis).

## 9. What was tested

Re-run from this repository, from a folder outside it, on MATLAB R2024b: see [docs/test_log.md](docs/test_log.md) for the list of scripts, run time and result of each run.

## 10. Citation and license

Add the thesis reference and the license of your choice here (no license file is included yet).
