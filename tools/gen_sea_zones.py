#!/usr/bin/env python3
"""Sea-zone assignment for both map sets -> data/map/sea_zones.json, data/map600/sea_zones.json.

SeaZones (scripts/systems/sea_zones.gd) names the sea a coastal province borders. Its built-in rule (nearest sea label, size
weighted) put Algiers on the Atlantic, Catalonia on the Bay of Biscay and Michigan on the Gulf of Mexico. This script assigns
every coastal province to the labelled sea whose Natural Earth marine polygon is nearest to the province (ties: the more
specific, higher-scalerank polygon). Zone ids stay "sea_<index>" into seas.json, names are the seas.json names.
Oceans that have two labels (Atlantic, Pacific) use the label nearest to the province.
"""
import json, math, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audit_names as A

ROOT = A.ROOT


def assign(set_dir):
    gz = A.load_gazetteer()
    recs = json.load(open(f'{ROOT}/{set_dir}/provinces.json'))
    seas = json.load(open(f'{ROOT}/{set_dir}/seas.json'))
    geoms = A.load_geoms(f'{ROOT}/{set_dir}')
    poly = {}
    for m in gz['marine']:
        poly.setdefault(A.fold(m['name']), []).append(m)
    # labelled seas grouped by name
    groups = {}
    for i, s in enumerate(seas):
        groups.setdefault(A.fold(s['name']), []).append(i)
    zones = {f'sea_{i}': [] for i in range(len(seas))}
    for r, g in zip(recs, geoms):
        if not r['coastal']:
            continue
        best = None
        c = r['centroid']
        for key, idxs in groups.items():
            ms = poly.get(key)
            if not ms:
                continue
            d = min(m['geom'].distance(g) for m in ms)
            rank = max(m['rank'] for m in ms)
            cand = (round(d, 1), -rank, key)
            if best is None or cand < best[0]:
                best = (cand, idxs)
        idxs = best[1]
        i = min(idxs, key=lambda k: math.hypot(c[0] - seas[k]['pos'][0], c[1] - seas[k]['pos'][1]))
        zones[f'sea_{i}'].append(r['id'])
    out = {'zones': {f'sea_{i}': {'name': {'en': s['name'], 'tr': s['name_tr']}, 'provinces': sorted(zones[f'sea_{i}'])}
                     for i, s in enumerate(seas)},
           'note': 'tools/gen_sea_zones.py: nearest Natural Earth marine polygon per coastal province'}
    json.dump(out, open(f'{ROOT}/{set_dir}/sea_zones.json', 'w'), ensure_ascii=False, indent=0)
    n = sum(len(v) for v in zones.values())
    print(set_dir, 'coastal provinces assigned:', n, 'zones with provinces:', sum(1 for v in zones.values() if v))


if __name__ == '__main__':
    for d in ('data/map', 'data/map600'):
        assign(d)
