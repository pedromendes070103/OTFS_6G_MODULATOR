# Captured data

See section 6 of the root `README.md` for the description of every file in `uxa_captures/`. All `.mat` files contain a single variable `Y` (single-precision complex column vector, 1 536 001 samples = 10 ms at 153.6 MS/s, carrier 3.5 GHz; the older `iq_4qam.mat` has 307 201 samples, 2 ms). If the files look like a few hundred bytes, they are Git LFS pointers: run `git lfs pull`.
