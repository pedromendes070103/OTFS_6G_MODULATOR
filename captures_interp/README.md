# Captures of the final build (PL interpolation filter)

IQ captures taken with the Keysight UXA from the final build, in which the interpolation filter by 2 of the PL
(`DAC_Interp_Studies/interp2x_mc`) feeds the RF Data Converter at 20x. Each `.mat` file holds one complex baseband
column vector (carrier 3.5 GHz unless noted, about 10 ms). They are stored with Git LFS: after cloning, run
`git lfs pull`. Only the captures used by the thesis are published.

| File | Content |
|---|---|
| `V3C/ATEN0DB/4_QAM/iq_192.mat` | 4-QAM, 192 MS/s with the IF bandwidth of the analyzer at 153.6 MHz, input attenuation 0 dB. **Main capture of the thesis** (4 taps: EVM 1.16 %, no bit errors) |
| `V3C/ATEN0DB/4_QAM/iq_200.mat` | 4-QAM, 200 MS/s, band cut in software by the receiver, 0 dB |
| `V3C/ATEN0DB/4_QAM/iq_153.mat` | 4-QAM, 153.6 MS/s, 0 dB |
| `V3C/ATEN0DB/4096_QAM/iq_192.mat` | 4096-QAM, as `4_QAM/iq_192.mat` (4 taps: EVM 1.30 %, BER 6.1e-3) |
| `V3C/ATEN0DB/4096_QAM/iq_200.mat`, `iq_153.mat` | 4096-QAM at 200 and 153.6 MS/s, 0 dB |
| `V3C/4_QAM/iq_200.mat`, `V3C/4096_QAM/iq_200.mat` | 200 MS/s with an input attenuation of 6 dB (the noise of the analyzer limits the result) |
| `V3C/4_QAM_MAX_FREQ/iq_1250newg15.mat`, `iq_1250newg2.mat` | 1024 MSps build (carrier 1.72 GHz), captured at 1.25 GS/s with the IF bandwidth at 1000 MHz, digital gain 1.5 and 2 |

| `V3C/SESSAO_2026-10-30/4_QAM_MAX_FREQ/iq_768.mat` | 768 MSps build (carrier 1.72 GHz), captured at 960 MS/s with the IF bandwidth at 768 MHz, input attenuation 0 dB, digital gain 1.5 |
| `V3C/SESSAO_2026-10-30/4_QAM_MAX_FREQ/*.png` | Analyzer screens of that build: channel power, ACPR with an offset of 768 MHz (`acp_768.png`) and 788 MHz (`acp_788.png`, `acp_788_nc.png` with the noise correction of the analyzer) |
| `V3C/SESSAO_2026-10-30/4_QAM/*.png`, `4096_QAM/*.png` | Analyzer screens of the 153.6 MSps builds at 3.5 GHz: channel power, ACPR with an offset of 153.6 MHz (`acp_153.png`) and 157.6 MHz (`acp_157.png`, `acp_157_nc.png` with the noise correction of the analyzer) |

Digital gain: 1.5 for 4-QAM and 2 for 4096-QAM, unless noted. The scripts that read these files are
`DAC_Interp_Studies/thesis_figs/gen_thesis_figs_v3c.m` (and the other scripts of that folder) and
`DAC_Interp_Studies/temporizacao/maxfreq_check7.m` and `maxfreq_768.m`.
