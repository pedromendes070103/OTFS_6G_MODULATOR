# Compares the Interp2x outputs of the two input phases: an IP that does not depend on the phase gives the same
# output words, possibly shifted by a few cycles. Reports, per lane half, the fraction of equal samples.
import sys
def load(f):
    out = []
    for l in open(f):
        v, d = l.split(); 
        if v == '1' and 'x' not in d.lower(): out.append(int(d, 16))
    return out
def lanes(w): return [(w >> (32*k)) & 0xffffffff for k in range(8)]
tag = sys.argv[1]
a, b = load(f'out_{tag}_ph0.txt'), load(f'out_{tag}_ph1.txt')
a = a[200:]; best = None
for s in range(-6, 7):
    n = min(len(a), len(b) - 200 - s) - 10
    bb = b[200 + s: 200 + s + n]; aa = a[:n]
    eq_all = sum(x == y for x, y in zip(aa, bb)) / n
    lo = sum(lanes(x)[:4] == lanes(y)[:4] for x, y in zip(aa, bb)) / n
    hi = sum(lanes(x)[4:] == lanes(y)[4:] for x, y in zip(aa, bb)) / n
    if best is None or eq_all > best[1]: best = (s, eq_all, lo, hi)
    print(f'{tag} shift {s:+d}: words equal {eq_all:.3f} | lanes 0-3 {lo:.3f} | lanes 4-7 {hi:.3f}')
print(f'{tag} BEST shift {best[0]:+d}: words equal {best[1]:.3f}, lanes 0-3 {best[2]:.3f}, lanes 4-7 {best[3]:.3f}')
