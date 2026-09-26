# Test log

Every script listed below was run in **MATLAB R2024b, in a fresh MATLAB process started outside the repository** (`run('<repo>/<folder>/<script>.m')` or `setup_otfs; <function>`), on 26 Sep 2026, after the repository was assembled. "OK" means the script ran to the end without error and wrote its outputs to `figures/`. A copy of the repository in a different folder was also run (`Teo_Studies/doppler_profile_plots`, `UXA/pratic_demod`) to check that nothing depends on the original location.

Results that can be compared with the thesis were reproduced: `gen_thesis_figs` (4-QAM, `iq_start.mat`): mean EVM 7.16 % (6.15-8.49 %), no bit error in 1 015 808 bits, drift -0.951 ppm; `pratic_demod` with `iq_4qam_ampl_10ms.mat`: 7.74 %, no errors; `gen_thesis_figs_4096`: mean EVM 12.74 %, BER 0.214, drift -0.950 ppm.

## 4-QAM

| Script(s) | Run time | Result |
|---|---|---|
| `snr_sweep_study` + `spectrum_plots` | 6 min | OK |
| `nvalue_study` | 1 min | OK |
| `doppler_frac_study` | 25 min | OK |
| `dynamic_doppler_study` | 2 min | OK |
| `BER_SNR_OTFS_OFDM` | 1 min | OK |
| `M_N_sel`, `altitude_window_analysis`, `ber_theory_check`, `initial_model_validation` | < 1 min each | OK |
| `baseline_performance` + `spectrum_plots` | 2 min | OK |
| `required_snr_study` | 9 min | OK |
| `doppler_profile_plots` | < 1 min | OK |
| `UXA/pratic_demod` (`iq_start.mat`; also with `capture_file = 'iq_4qam_ampl_10ms.mat'`) | 4 min | OK |
| `UXA/channel_leo_static`, `UXA/channel_dynamic_doppler` (runs `pratic_demod` first; `num_max_tramas_teste = 3`) | 4 min | OK |
| `gen_thesis_figs`, `channel_leo_static_fast`, `explore_frac_delay`, `explore_sco_correction`, `explore_evm`, `explore_evm2`, `explore_evm3`, `explore_cfo_drift`, `explore_power_trend`, `explore_other_captures` | 1-11 min each | OK |
| `Viv_Studies/vivado_dac_validation`, `plan_freq(3.5e9, 150e6)` | 2 min | OK |
| `Extra/Inv_Sinc_Effect` | 2 min | OK |

## 4096-QAM

| Script(s) | Run time | Result |
|---|---|---|
| `snr_sweep_study` + `spectrum_plots` | 4 min | OK |
| `nvalue_study`, `doppler_frac_study`, `dynamic_doppler_study`, `BER_SNR_OTFS_OFDM` | 2-3 min each | OK |
| `M_N_sel`, `doppler_profile_plots` | 2 min | OK |
| `baseline_performance_4096` | 3 min | OK |
| `required_snr_study_4096` | 5 min | OK |
| `QAM_4096/UXA/pratic_demod` (via `gen_thesis_figs_4096`) | 2 min | OK |
| `QAM_4096/UXA/channel_leo_static`, `channel_dynamic_doppler` (`num_max_tramas_teste = 3`) | 3 min | OK (the first run failed on a block whose windows fall outside the capture; those blocks are now skipped) |
| `gen_thesis_figs_4096`, `check_rotation_4096` | 2-4 min | OK |
| `QAM_4096/ILA/ILA_matlab_error` with the 4-QAM CSV as `ila_file` | < 1 min | Runs (paths and parsing); the numbers are meaningless because the CSV is a 4-QAM capture |

## Not tested (needs software or data that was not available)

| Script | Why |
|---|---|
| `Sim_Studies/main_OTFS_pipeline`, `QAM_4096/Sim_Studies/main_OTFS_pipeline_4096` | Run with Model Composer 2025.1 / Vivado 2024.2 up to the end of the **Hub configuration** (which now comes before the simulation), for both models: OK. The simulation that follows failed here before reaching the validation, in the Vivado xsim co-simulation of the FFT block ("Spawn failed: Broken pipe"), also with the plain, unmodified model and in a `-nodesktop` session, so the validation, the figures and the IP export were not run. Run each pipeline once from the MATLAB desktop |
| `Sim_Studies/BER_SNR_Simulink`, `QAM_4096/Sim_Studies/BER_SNR_Simulink_4096`, `scripts/*`, `QAM_4096/scripts/*` | Need the workspace of the pipeline above |
| `ILA/03092026/ILA_matlab_error` | Needs `txOut_f` / `txOut_complex_DAC` from the Simulink pipeline |
| `Automation/vitis_autom` | Needs Vitis and a Vivado project folder |
| `common/model_composer` | Needs Model Composer; the install folders are now read from environment variables |

`channel_leo_static` and `channel_dynamic_doppler` with the default 100 trials per SNR point take tens of minutes; they were only run with 3 trials. `channel_leo_static_fast` is the quick alternative.
