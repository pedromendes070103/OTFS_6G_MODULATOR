# DAC_Interp_Studies: RF-DAC interpolation chain, PL interpolation filter and receiver timing

Scripts, models and data of the final build of the thesis, in which a fixed interpolation filter by 2 in the
programmable logic (PL) sits between the OTFS modulator and the RF Data Converter (RFDC), whose own interpolation
drops from 40 to 20. The folder covers:

- the analysis of the interpolation chain of the RFDC from the coefficients published in PG269, and the design of the
  PL filter (thesis, section 3.7);
- the Model Composer model of the filter, its bit-exact verification and the exported IP core (section 4.3.2);
- the receiver used for the captures of the final build: timing corrected by resampling the whole capture at the
  symbol instants, refined once, and a short channel model (section 5.5.3);
- the scripts that produce the figures and numbers of chapter 5 for the final build.

No script of this folder writes outside it, except the figures, which go to `figures/<mode>/`. The models and
scripts of the rest of the repository (`Models/*.slx`, `UXA/pratic_demod.m`, ...) are only read, or used through the
private copies kept here.

## How to run

- MATLAB R2024b with the Communications and Signal Processing Toolboxes. The Model Composer scripts also need
  Simulink and Vitis Model Composer 2025.1 (see below).
- These study scripts assume the repository at `C:\OTFS_Repo` and the captures at `C:\OTFS_Repo\captures_interp\`
  (Git LFS, see `captures_interp/README.md`). To use another location, change that path at the top of the script.
- `pd_copy.m`, `pd4096_copy.m`, `run_pd.m`, `run_pd4096.m` and `tx_options_R.mat` are in this folder, and the scripts
  of the subfolders add it to the path.

### Model Composer environment (`interp2x_mc/mc_env.m`)

The scripts of `interp2x_mc` call `mc_env`, which runs `common/model_composer.m` without changing it and:

1. sets `HDI_APPROOT`, which `model_composer.m` does not set (without it, every session opens the window "The
   environment setup is not correct for 'System Generator for DSP'");
2. removes `NoDefaultCurrentDirectoryInExePath`, which the VS Code terminals define and which prevents the internal
   Vivado from starting `compile.bat` ("Spawn failed: Broken pipe"). From such a terminal, start MATLAB without it:
   `env -u NoDefaultCurrentDirectoryInExePath matlab -batch "script"` (Git Bash);
3. points `OTFS_VIVADO_ROOT` to Vivado 2025.1, whose simulation libraries match the IP versions of Model Composer
   2025.1.

In the MATLAB session started by the Model Composer shortcut none of this is needed.

## Root: RF-DAC chain and receiver copies

| File | What it does |
|---|---|
| `tx_options.m` | Responses of the interpolation chains of the RFDC from the PG269 coefficients (FIR1a/1b/1c, FIR2/3/4, image rejection), check that they are exact Nyquist filters, and comparison of the placements of the transition band of a PL filter by 2 (thesis table 3.5). `R = tx_options()` returns the responses, saved in `tx_options_R.mat` |
| `tx_timedomain.m` | Time-domain check with OTFS frames: PL filter with 18-bit coefficients followed by the RFDC at 20x, error of the chain, peak and DSP cost for several transition widths |
| `tx_vs_rx.m` | RFDC at 40x against PL filter + RFDC at 20x, seen by receivers with a raised-cosine filter and an arbitrary sampling phase |
| `pd_copy.m`, `run_pd.m` | Copy of `UXA/pratic_demod.m` (4-QAM) that does not export figures, and a function that runs it and returns the EVM per block, the errors, the drift and the initial delay |
| `pd4096_copy.m`, `run_pd4096.m` | The same for the 4096-QAM receiver (`QAM_4096/UXA/pratic_demod.m`) |
| `gauss_test.m`, `inband_test.m`, `resample_timing_test.m` | First tests, on captures of the build without the PL filter (`data/uxa_captures`), of sampling at the symbol instants and of a clean cut at +-76.8 MHz |

## `pl_interp2x/`: filter design and RTL check

| File | What it does |
|---|---|
| `gen_pl_interp_coe.m` | Designs the filter (Parks-McClellan, pass band to 76.8 MHz, 60 dB from 80.8 MHz, 251 coefficients of 18 bits with 16 fractional, gain 2) and writes `pl_interp2x_251.coe`, `tb_in.hex` and `tb_golden.hex` |
| `pl_interp2x_251.coe` | The coefficients, used by every model of the filter |
| `pl_interp2x.v`, `tb_pl_interp2x.v`, `check_rtl.m` | An RTL version of the filter (FIR Compiler at 307.2 MHz) and its comparison with the model (no difference in 16 384 samples) |
| `sim_pl_interp2x.tcl`, `impl_ooc_pl_interp2x.tcl` | Simulation in a throw-away Vivado project and out-of-context implementation of that RTL version (`pl_interp2x_*.rpt`) |
| `e2e_test.m`, `e2e_test_ideal_timing.m` | End-to-end test with the receiver of the thesis, RFDC at 40x against PL filter + RFDC at 20x |

## `interp2x_mc/`: Model Composer model, verification and IP core

The filter is a separate Model Composer model with a single clock of 38.4 MHz: a 256-bit input register enabled once
per 19.2 MHz cycle, the selection of the half word derived from the same clock enable, two `Vector FIR` blocks (SSR 4,
interpolation by 2, synchronous reset) for I and Q, conversion to `fix16_15` with saturation and a 256-bit output
word for the AXI4-Stream interface of the RFDC.

| File | What it is |
|---|---|
| `interp2x_ip_v3c.slx` | The model of the filter used in the thesis (thesis section 4.3.2). The IP core is exported with the Model Composer Hub of the model |
| `ip/IP_INTERP2X_V3C/` | The exported IP core (`User_Company:VMC:Interp2x:1.0`; ports `gw_data[255:0]`, `clk` at 38.4 MHz, `aresetn`, `gw_m_tdata[255:0]`, `gw_m_tvalid`), used by the Vivado projects of the 4-QAM, 4096-QAM and 1024 MSps builds |
| `interp2x_ssr_model.m`, `mc_test_vectors.mat` | Cycle-by-cycle MATLAB model of the architecture, checked against `upfirdn` with the quantized coefficients (no difference in 16 384 samples) |
| `build_interp2x_tb.m`, `interp2x_tb.slx` | Test model of the filter datapath with scalar gateways, used by the checks below |
| `mc_env.m` | Model Composer environment (see above) |

Verification (thesis section 4.3.2):

| Script | What it does | Result |
|---|---|---|
| `run_sim_check.m` | `interp2x_tb.slx` with 400 data words against the MATLAB model | no difference in 5448 samples |
| `run_ctrl_check.m`, `run_ctrl_check_4096.m` | Step 1: simulates the original modulator model (private copy in `ctrl/`, created automatically) and saves the OTFS_Tx output (`otfs_output_ctrl*.mat`) | - |
| `run_chain_check.m` | Step 2 (4-QAM): passes that output through the filter model and compares it with the MATLAB model | no difference |
| `thesis_figs_interp.m`, `thesis_figs_interp_4096.m` | A pilot and a data frame of the modulator through the filter model (cached in `mc_long_out*.mat`): bit-exact check (73 296 samples), error against the floating-point reference (0.0123 % for 4-QAM, 0.0212 % for 4096-QAM), PSD figures (`PSD_sim_interp2x*.pdf`) and the LEO channel with a receiver that keeps +-76.8 MHz | thesis section 4.3.2 and 4.4.2 |
| `e2e_mc_demod.m` | Demodulation of the Model Composer waveforms with 1, 4 and 60 channel taps, RFDC at 40x against filter + RFDC at 20x | - |
| `spectra_interp2x.m`, `spectra_lfsr.m`, `tradeoff_outside.m`, `tradeoff_width_rx.m` | Emitted spectrum, edge of the band, energy outside +-76.8 MHz against error, transition of 2 against 4 MHz | console and `figs/` |

`phase_test/`: HDL simulation of the exported IP core in Vivado 2024.2. Usage:
`vivado -mode batch -source run_phase.tcl -tclargs ../ip/IP_INTERP2X_V3C/ip <tag> <0|1>` simulates the core with the
input word changing on either phase of the 38.4 MHz clock (`cmp_phase.py <tag>` compares the two outputs), and
`vivado -mode batch -source run_ila.tcl -tclargs ../ip/IP_INTERP2X_V3C/ip <tag> <phase> <reset cycle> 1` feeds it with
4096-QAM words of the modulator captured in hardware by the ILA (`ila4096_words.hex`); `python ana_ila.py
out_ila_<tag>.txt` compares the output with the model (bit-exact, 100 % of the samples, for both phases and different
reset instants).

## `temporizacao/`: receiver timing correction

| File | What it does |
|---|---|
| `resample_at_symbols.m` | Resamples a capture at the symbol instants t_n = (n - tau(n))/153.6 MHz, with tau(n) = ppm*1e-6*n + tau0, by exact FFT interpolation, optionally limited to +-76.8 MHz |
| `recetor_temporizacao.m` | The receiver of the thesis for the final build: timing estimated from the pilots, refined once on the resampled capture, one resampling of the original capture, then 1 tap, 4 taps or the two-sided model. Options `'model'`, `'cut'`, `'mod'` (`'4qam'` or `'4096'`), `'refine'` |
| `maxfreq_check7.m` | The same receiver for the 1024 MSps build (symbol rate 1024 MSps, carrier 1.72 GHz, cut at +-512 MHz), with a two-sided model of -20..39 and of -40..80 taps and the in-situ SNR (thesis section 5.5.4) |
| `maxfreq_768.m` | The same receiver for the 768 MSps build (symbol rate 768 MSps, carrier 1.72 GHz, cut at +-384 MHz, capture at 960 MS/s with the IF bandwidth at 768 MHz) |
| `timing_study_real.m`, `timing_study_sim.m` | Correction of each block by a phase ramp against one resampling of the whole capture, on captures of the build without the filter and in simulation |

## `thesis_figs/`: figures and numbers of the thesis (final build)

| Script | What it produces |
|---|---|
| `interp2x_design_figs.m` | Responses of the RFDC at 40x, of the PL filter and of the cascade with the RFDC at 20x; predicted spectrum and ACPR of the test stream and of random data (thesis sections 3.7 and 4.1.4) |
| `interp2x_model_fig.m` | Figure of the Model Composer model of the filter, from a copy of `interp2x_ip_v3c.slx` (thesis section 4.3.2) |
| `gen_thesis_figs_v3c.m` | Demodulation of the final captures (`'4qam'` or `'4096'`): timing estimate and refinement, EVM and BER per block for 1 tap, 4 taps and the two-sided model, constellations, block detection, injection of the static LEO channel, and the summary table (192, 200 and 153.6 MS/s, attenuation 0 and 6 dB) |
| `timing_iteration_test.m` | EVM along the capture with one timing estimate and with the refinement |
| `acp_oob_v3c.m` | Predicted ACP of the 4096-QAM test stream and power beyond +-80.8 MHz in the captures |
| `spectrum_checks.m` | Predicted ACP of the 4096-QAM stream with random symbols (origin of the asymmetry of the test stream), and the 1024 MSps captured spectrum against the PSD of the reference stream |
| `spectrum_checks_768.m` | The 768 MSps captured spectrum against the PSD of the reference stream |
| `papr_v3c.m` | CCDF of the instantaneous power of the data frames: captures, reference before and after the filter, random data and CP-OFDM (thesis figure of the PAPR) |
| `ntn_doppler_v3c.m` | Static LEO channel with a common Doppler shift and with different shifts per path (integer bins, terminal at 500 km/h), on the 4-QAM capture and on the theoretical waveform |

## `long_capture_avg/`: coherent average of the 50 ms captures

The 50 ms captures of `captures_interp/V3C/SESSAO_2026-10-30/<mod>/iq_192_long.mat` (192 MS/s, IF 153.6 MHz) hold seven repetitions of the 31-block sequence. Averaging the repetitions coherently separates what repeats (transmitter, chain, receiver model) from the noise of the measurement (thesis section 5, coherent average of longer captures). The averages are written to the current folder, and the console output of each run is in `*_console.txt`.

| Script | What it does |
|---|---|
| `long_avg.m` | Timing estimated on the first 10 ms with the receiver of the thesis and refined over the whole capture; one resampling at the symbol instants, cut into repetitions, phase alignment and average of 1, 2, 4 and all repetitions; each average goes through the receiver. Saves `avg_<mod>.mat` |
| `long_avg2.m` | From `avg_<mod>.mat`: the first repetition starts with about 17 000 samples with almost no signal (start of the analyzer record), so the average is repeated with repetitions 2 to 7. With 6 repetitions, 4096-QAM gives an EVM of 0.48 % and no errors in 6 094 848 bits (two-sided model) |

## `article_figs/`: figures of the article

Copies of the receiver and study scripts, left unchanged in their own folders, that draw the figures of the article at their printed size, and the comparison of OTFS and OFDM in scenarios with a different Doppler shift per path.

| Script | What it produces |
|---|---|
| `af_symbols.m` | Equalized symbols of the loopback captures (`'4qam'`, `'4096'`) and, for 4-QAM, of the static LEO channel at 18 dB on the capture and on the theoretical waveform (`af_symbols_<mod>.mat`) |
| `af_required_snr.m` | BER and EVM curves with fractional Doppler, as `Teo_Studies/required_snr_study.m` (`af_required_snr.mat`); long run time |
| `af_plots.m` | Constellation and LEO BER/EVM figures from the files above and from the log of `thesis_figs/ntn_doppler_v3c.m` (run it first) |
| `af_interp_zoom.m` | Response of the transmit interpolation chain at the edge of the band |
| `leo_otfs_vs_ofdm_scenarios.m` | OTFS and OFDM on the same grid (512 subcarriers of 300 kHz for OFDM, one-tap equalizer with a denoised estimate) in scenarios with a different Doppler shift per path: city with and without pre-compensation, train at 500 km/h, moving reflectors, terminal on an aircraft at 28 GHz, integer bins and Doppler spread; BER and EVM at 18 dB (`leo_otfs_vs_ofdm_scenarios_console.txt`); thesis section 4.1.4 |
| `leo_otfs_vs_ofdm_snr.m` | BER and EVM against SNR for four of those scenarios (`leo_otfs_vs_ofdm_snr.mat`, `_console.txt`) and the figure `otfs_vs_ofdm_scenarios.pdf`; long run time |
| `ntn_scenarios_capture.m` | Copy of `thesis_figs/ntn_doppler_v3c.m` with the scenarios that are physical at 3.5 GHz (reference, train, moving reflectors, Doppler spread), on the 4-QAM capture and on the theoretical waveform (`ntn_scenarios_capture.mat`, `_console.txt`) |

The ILA captures of the final build and their analysis are in `data/ila_v3c/` and `ILA/ila_interp2x_validation.m`.

## Known details

- The pilot output of `generate_otfs_reference_signal` already includes the amplification by 16.
- Model Composer 2025.1: the `Vector Convert` and `Vector Real Gateway In` blocks pass the type "Signed (2's comp)"
  with one space to their internal blocks, whose menu has two spaces, and the internal blocks become unsigned. The
  model uses scalar blocks with the exact menu text.
- Periods of the HDL blocks of Model Composer are given in seconds with 17 digits (`num2str(x, 17)`) or as
  expressions of `T_sim`.
