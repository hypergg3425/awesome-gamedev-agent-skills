#!/usr/bin/env python3
"""Audit fix (workstream AK): provinces tagged 'arctic' terrain below 58 deg latitude (Michigan, Minnesota, southern Quebec, ...)
come from a coarse 'Tundra' cover class. Applies the same rule as tools/gen_map_step2.terrain_for (ARCTIC_MIN_LAT) to the
generated data/map*/provinces.json without needing the Natural Earth inputs: hills with mountain cover > 0.24, forest from 48 deg N,
else plains. Fertility / wood are rescaled by the terrain base values. Idempotent."""
import json, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARCTIC_MIN_LAT = 58.0
FERT = {'plains': 0.85, 'steppe': 0.55, 'forest': 0.5, 'hills': 0.55, 'arctic': 0.1}
WOOD = {'forest': 0.9, 'hills': 0.5, 'plains': 0.3, 'arctic': 0.25}
for ms in ('data/map', 'data/map600'):
    path = os.path.join(ROOT, ms, 'provinces.json')
    raw = open(path, encoding='utf-8').read()
    provs = json.loads(raw)
    changed = []
    for p in provs:
        if p['terrain'] != 'arctic' or abs(p['lat']) >= ARCTIC_MIN_LAT:
            continue
        if p.get('mountain_cover', 0) > 0.24:
            t = 'hills'
        elif p['lat'] >= 48:
            t = 'forest'
        else:
            t = 'plains'
        p['fert'] = round(min(1.0, p['fert'] / FERT['arctic'] * FERT[t]), 2)
        if 'wood' in p:
            p['wood'] = round(min(1.0, p['wood'] / WOOD['arctic'] * WOOD[t]), 2)
        p['terrain'] = t
        changed.append((p['id'], t))
    print(ms, len(changed), changed)
    if changed:
        indent = 1 if raw.startswith('[\n ') else None
        out = json.dumps(provs, indent=indent, ensure_ascii=False, separators=(',', ': ') if indent else (',', ':'))
        open(path, 'w', encoding='utf-8').write(out + ('\n' if raw.endswith('\n') else ''))
