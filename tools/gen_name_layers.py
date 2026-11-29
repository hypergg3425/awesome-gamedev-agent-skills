#!/usr/bin/env python3
"""Scenario name layers on the extended map -> data/map600/name_layers.json.

Scenario `province_names` are authored on classic ids. When a classic province is split into several extended children, a
name such as "Bursa and Bithynia" must only be shown on the child(ren) that contain the places it names. For every
(scenario, split parent) this script resolves the place tokens of the English name against Natural Earth (the same gazetteer as
tools/audit_names.py), finds the child that contains each place and writes
    {scenario_id: {classic_id: [child ids that receive the name]}}
No resolvable place: the name stays on the core child (first child). MapUpgrade.upgrade_def applies the table.
"""
import glob, json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import audit_names as A
from shapely.geometry import Point

ROOT = A.ROOT


def child_of(e, kids, kgeo):
    """Index into kids of the child holding most of place/unit e."""
    if e['geom'] is not None:
        best = max(range(len(kids)), key=lambda k: kgeo[k].intersection(e['geom']).area)
        return best if kgeo[best].intersection(e['geom']).area > 1e-6 else None
    pt = Point(e['pt'])
    for k, g in enumerate(kgeo):
        if g.contains(pt):
            return k
    d = [g.distance(pt) for g in kgeo]
    k = min(range(len(kids)), key=lambda i: d[i])
    return k if d[k] < 0.3 else None


def main():
    gz = A.load_gazetteer()
    idx = A.Index(gz['gaz'])
    classic = json.load(open(ROOT + '/data/map/provinces.json'))
    cgeo = dict(zip([p['id'] for p in classic], A.load_geoms(ROOT + '/data/map')))
    cadm = {p['id']: p['adm0'] for p in classic}
    ext = json.load(open(ROOT + '/data/map600/provinces.json'))
    egeo = dict(zip([p['id'] for p in ext], A.load_geoms(ROOT + '/data/map600')))
    parents = json.load(open(ROOT + '/data/map600/parents.json'))
    out = {}
    stats = {'moved': 0, 'multi': 0, 'core': 0}
    for f in sorted(glob.glob(ROOT + '/data/scenarios/*.json')):
        d = json.load(open(f))
        sid = d.get('id') or os.path.basename(f)[:-5]
        layer = {}
        for pid, nd in (d.get('province_names') or {}).items():
            kids = parents.get(pid, [])
            if len(kids) < 2:
                continue
            kgeo = [egeo[k] for k in kids]
            votes = []
            for frag, full, core in A.tokens_of(nd.get('en', '')):
                if core in A.HAND_VERIFIED or full in A.HAND_VERIFIED:
                    continue
                e, dist = A.resolve(cgeo[pid], cadm[pid], full, idx)
                if e is None:
                    e, dist = A.resolve(cgeo[pid], cadm[pid], core, idx)
                if e is None or dist > A.NEAR_DEG:
                    continue
                k = child_of(e, kids, kgeo)
                if k is not None and kids[k] not in votes:
                    votes.append(kids[k])
            if not votes:
                votes = [kids[0]]
                stats['core'] += 1
            elif votes != [kids[0]]:
                stats['moved'] += 1
                if len(votes) > 1:
                    stats['multi'] += 1
            layer[pid] = votes
        if layer:
            out[sid] = layer
    json.dump(out, open(ROOT + '/data/map600/name_layers.json', 'w'), ensure_ascii=False, indent=0, sort_keys=True)
    print('name layers:', {k: len(v) for k, v in out.items()}, stats)


if __name__ == '__main__':
    main()
