# Viv_Studies

- `plan_freq.m`: RF-DAC frequency planning for a carrier and a bandwidth: sampling frequency, Nyquist zone, total interpolation, its split between the PL interpolation filter and the RF-DAC (flat over 80 % of its input rate), and the clocks of the modulator and of the RF-DAC interface, e.g. `plan_freq(3.5e9, 153.6e6)`.
- `vivado_dac_validation.m` and `data_otfs_simulation.csv`: validation of the DAC output of a Vivado behavioural simulation against the reference waveform.

**The CSV is pre-boost.** `data_otfs_simulation.csv` was exported from the behavioural simulation of the earlier build, in which the pilot frame had unit amplitude. The reference waveform of this repository now has the pilot amplified by 16, so running `vivado_dac_validation.m` on this file reports a mismatch in the pilot frames. The behavioural simulation was not repeated for the final build; its hardware output is validated instead with the ILA capture (`ILA/ila_dac_validation.m`).
