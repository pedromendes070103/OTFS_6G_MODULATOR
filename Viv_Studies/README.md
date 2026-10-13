# Viv_Studies

- `plan_freq.m`: RF-DAC frequency planning (sampling frequency, Nyquist zone, interpolation and PL clock for a carrier and a bandwidth), e.g. `plan_freq(3.5e9, 150e6)`.
- `vivado_dac_validation.m` and `data_otfs_simulation.csv`: validation of the DAC output of a Vivado behavioural simulation against the reference waveform.

**The CSV is pre-boost.** `data_otfs_simulation.csv` was exported from the behavioural simulation of the earlier build, in which the pilot frame had unit amplitude. The reference waveform of this repository now has the pilot amplified by 16, so running `vivado_dac_validation.m` on this file reports a mismatch in the pilot frames. The behavioural simulation was not repeated for the final build; its hardware output is validated instead with the ILA capture (`ILA/ila_dac_validation.m`).
