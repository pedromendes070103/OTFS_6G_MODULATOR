# Analysis of the HDL simulation of the Interp2x IP fed with real 4096-QAM OTFS_Tx words captured by the ILA
# (ila4096_words.hex, written by run_ila.tcl to out_ila_<tag>.txt).
#   - bit-exact comparison with the model of the filter: the input samples interpolated by 2 with the 251 quantized
#     coefficients (../../pl_interp2x/pl_interp2x_251.coe, 16 fractional bits), accumulated at full precision,
#     rounded to the nearest integer and saturated to fix16_15; the latency is found by searching the shift;
#   - spectrum of the output (307.2 MSps), power beyond +-80.8 MHz and saturated samples.
# Usage: python ana_ila.py out_ila_<tag>.txt [more files]
import numpy as np, re, sys, os
here = os.path.dirname(os.path.abspath(__file__))
coe = open(os.path.join(here, '..', '..', 'pl_interp2x', 'pl_interp2x_251.coe')).read()
h = np.array([int(x) for x in re.findall(r'-?\d+', coe.split('coefdata=')[1])], dtype=np.int64)

def lanes(word):
    # 8 samples per 256-bit word, lane 0 in the least significant bits, Q above I in each 32-bit lane
    out = []
    for k in range(8):
        v = (word >> (32 * k)) & 0xffffffff
        i = v & 0xffff; q = v >> 16
        out.append((i - 65536 if i >= 32768 else i, q - 65536 if q >= 32768 else q))
    return out

def model(comp):
    up = np.zeros(2 * len(comp), dtype=np.int64); up[0::2] = comp
    acc = np.convolve(up, h)
    return np.clip((acc + (1 << 15)) >> 16, -32768, 32767)

inw = [int(l.strip(), 16) for l in open(os.path.join(here, 'ila4096_words.hex')) if l.strip()]
x = np.array([c for w in inw for c in lanes(w)], dtype=np.int64)
ri, rq = model(x[:, 0]), model(x[:, 1])

for f in sys.argv[1:]:
    w = [int(l.split()[-1], 16) for l in open(f) if l.strip() and 'x' not in l.lower()]
    y = np.array([c for ww in w for c in lanes(ww)], dtype=np.int64)
    n = min(60000, len(y) - 4000); best = (0.0, 0)
    for sh in range(-2000, 2000, 2):
        if 4000 + sh < 0 or 4000 + sh + n > len(ri):
            continue
        eq = np.mean((y[4000:4000 + n, 0] == ri[4000 + sh:4000 + sh + n]) & (y[4000:4000 + n, 1] == rq[4000 + sh:4000 + sh + n]))
        if eq > best[0]:
            best = (eq, sh)
    print(f'{f}: {len(y)} output samples; equal to the model in {best[0] * 100:.3f} % of {n} samples (shift {best[1]:+d})')
    s = (y[2000:, 0] + 1j * y[2000:, 1]) / 32768.0
    nf = 8192; win = np.hanning(nf); P = np.zeros(nf)
    for k in range(0, len(s) - nf, nf // 2):
        P += np.abs(np.fft.fftshift(np.fft.fft(s[k:k + nf] * win))) ** 2
    fr = (np.arange(nf) - nf // 2) / nf * 307.2
    out_b = 10 * np.log10(P[np.abs(fr) >= 80.8].sum() / P[np.abs(fr) < 76.8].sum())
    sat = np.mean((np.abs(s.real) >= 32767 / 32768) | (np.abs(s.imag) >= 32767 / 32768))
    print(f'   power beyond +-80.8 MHz {out_b:.1f} dBc | peak {np.abs(s).max():.3f} FS | saturated samples {sat * 100:.3f} %')
