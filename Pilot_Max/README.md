# Pilot_Max

This folder used to hold a separate variant of the 4-QAM scripts for the design with the pilot frame amplified by 16. That design is now the main one, so the scripts were merged into the root tree (`Teo_Studies/`, `Sim_Studies/`, `UXA/`), which use `common/otfs_pilot_gain.m` (16), `common/otfs_add_noise.m` (same noise level in the pilot and data frames) and `common/otfs_detect_taps.m`.

Only `IPS/` remains here: it is the folder to which `Sim_Studies/main_OTFS_pipeline.m` exports the IPs of `Models/OTFS_4_Pilot.slx`, and the Vivado project of that design (`OTFS_ampl_pilot`) reads `IPS/IP_OTFS` from this path. Do not move it without updating the IP repository path of the project.

The scripts for the earlier models with a pilot of unit amplitude (`OTFS_4`, `OTFS_4_maxfreq`) are kept in `Sim_Studies/legacy_unit_pilot/`, which is not part of this repository. Captures taken with those builds are processed with `UXA/pratic_demod.m` after setting `pilot_gain = 1; K_taps = 4; two_sided_taps = [];`.
