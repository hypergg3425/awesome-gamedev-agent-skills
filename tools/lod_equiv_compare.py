#!/usr/bin/env python3
"""Compares SimLod on/off runs written by tests/lod_equiv.tscn (one LODEQ json line per file).
usage: lod_equiv_compare.py DIR [on|on2]   (files <scenario>_<seed>_<on|off>.txt)
Per scenario: per-run scalars (alive polities, wars started, bankrupt, largest country, stuck wars) are compared as mean +- sd over the seeds
(PASS = |difference of means| <= max(2 * pooled SE, 10% of the mean, 1.0)); pooled per-country distributions (size, net treasury, techs,
stability, income) are compared with the two-sample Kolmogorov-Smirnov statistic D and the quantile shift (PASS = D <= KS_TOL)."""
import glob, json, math, os, statistics, sys
KS_TOL = 0.12
def load(d):
    runs = {}
    for f in sorted(glob.glob(os.path.join(d, "*_*_*.txt"))):
        line = open(f).read().strip()
        if not line.startswith("LODEQ "): continue
        j = json.loads(line[6:])
        runs.setdefault(j["sc"], {}).setdefault(j["mode"], []).append(j)
    return runs
def ks(a, b):
    a, b = sorted(a), sorted(b)
    i = j = 0; d = 0.0
    while i < len(a) and j < len(b):
        x = min(a[i], b[j])
        while i < len(a) and a[i] <= x: i += 1
        while j < len(b) and b[j] <= x: j += 1
        d = max(d, abs(i / len(a) - j / len(b)))
    return d
def q(a, p):
    a = sorted(a); return a[min(len(a) - 1, int(p * len(a)))]
def main():
    runs = load(sys.argv[1]); allpass = True
    mode = sys.argv[2] if len(sys.argv) > 2 else "on"
    for sc, m in runs.items():
        off, on = m.get("off", []), m.get(mode, [])
        if not on: continue
        print(f"\n## {sc}: {len(off)} seeds off, {len(on)} seeds on, turns={off[0]['turns'] if off else '?'}")
        print(f"ms/turn (whole run incl. warm-up, shared machine): off {statistics.mean(r['ms_per_turn'] for r in off):.0f}  on {statistics.mean(r['ms_per_turn'] for r in on):.0f}")
        for k in ["alive", "wars_started", "wars_active", "wars_old", "bankrupt", "top"]:
            a = [r[k] for r in off]; b = [r[k] for r in on]
            ma, mb = statistics.mean(a), statistics.mean(b)
            se = math.sqrt(statistics.pvariance(a) / len(a) + statistics.pvariance(b) / len(b)) if len(a) > 1 else 0
            tol = max(2 * se, 0.10 * abs(ma), 1.0)
            ok = abs(ma - mb) <= tol; allpass &= ok
            print(f"  {k:13s} off {ma:8.1f} (sd {statistics.pstdev(a):6.1f})  on {mb:8.1f} (sd {statistics.pstdev(b):6.1f})  tol {tol:6.1f}  {'PASS' if ok else 'FAIL'}")
        for k in ["sizes", "gold", "techs", "stab", "income"]:
            a = [x for r in off for x in r[k]]; b = [x for r in on for x in r[k]]
            d = ks(a, b); ok = d <= KS_TOL; allpass &= ok
            print(f"  {k:13s} KS D={d:.3f}  median {q(a,.5)}/{q(b,.5)}  p90 {q(a,.9)}/{q(b,.9)}  mean {statistics.mean(a):.2f}/{statistics.mean(b):.2f}  {'PASS' if ok else 'FAIL'}")
    print("\nALL PASS" if allpass else "\nSOME FAIL")
main()
