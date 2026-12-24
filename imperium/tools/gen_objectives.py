#!/usr/bin/env python3
"""Generates data/scenarios/objectives/<scenario>.json (per-country objectives).
Usage: python3 tools/gen_objectives.py [modern_world|historical|all]
Sources: tools/objectives_data/*.py (hand-written lists + rule-based fillers calibrated on tools/objectives_data/modern_calibration.json)."""
import json, sys, os, fnmatch, collections
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'objectives_data'))
import lib
from lib import mk, ROOT, PROV
OUT = ROOT + '/data/scenarios/objectives/'

def load_scen(sid):
    return json.load(open(ROOT + f'/data/scenarios/{sid}.json'))

def owners(d):
    own = {}
    for cid, c in d['countries'].items():
        for pat in c.get('provinces', []):
            if pat.startswith('-'): continue
            for pid in PROV:
                if fnmatch.fnmatchcase(pid, pat): own[pid] = cid
    return own

def entries_to_objs(tag, entries):
    out = []
    for (oid, spec, name, why, by) in entries:
        kind = 'challenge'
        out.append(mk(f'{tag.lower()}_{oid}', spec, name, why, by=by, kind=kind))
    return out

def modern():
    import modern_bespoke_a, modern_auto
    d = load_scen('modern_world')
    lib.NAMES.clear()
    lib.NAMES.update({k: (v['short']['en'], v['short']['tr']) for k, v in d['countries'].items()})
    own = owners(d)
    cal = modern_auto.CAL
    order = sorted(cal, key=lambda t: -cal[t]['inc'])
    rank = {t: i + 1 for i, t in enumerate(order)}
    bespoke = modern_bespoke_a.B()
    nb = {t: collections.Counter() for t in d['countries']}
    for pid, o in own.items():
        for a in PROV[pid]['adj']:
            o2 = own.get(a)
            if o2 and o2 != o: nb[o][o2] += 1
    sub = {}
    coastal = collections.defaultdict(bool)
    cult = collections.defaultdict(collections.Counter)
    for pid, o in own.items():
        coastal[o] |= bool(PROV[pid]['coastal'])
        cult[o][PROV[pid]['culture']] += 1
    for cid, c in d['countries'].items():
        sub[cid] = PROV[c['capital']]['subregion']
    by_sub = collections.defaultdict(list)
    for t in order: by_sub[sub[t]].append(t)
    allied = collections.defaultdict(set)
    for a, b in d['relations'].get('alliances', []) + d['relations'].get('defensive', []):
        allied[a].add(b); allied[b].add(a)
    result = {'_replace_global': True,
              '_comment': 'Per-country gameplay goals for modern_world (built with tools/gen_objectives.py). kind=challenge: gameplay aims inspired by publicly stated policy, not predictions.'}
    seen = {}
    for tag in sorted(d['countries']):
        if tag in bespoke:
            entries = bespoke[tag]
        else:
            nbrs = [t for t, _ in sorted(nb[tag].items(), key=lambda kv: -cal[kv[0]]['inc']) if cal[t]['inc'] >= cal[tag]['inc'] * 0.5]
            cs = cult[tag].most_common(1)[0][1] / max(1, sum(cult[tag].values())) if cult[tag] else 1.0
            ctx = {'rank': rank[tag], 'sub': sub[tag], 'nbrs': nbrs, 'anchors': [t for t in by_sub[sub[tag]] if t != tag][:3],
                   'allied': allied[tag], 'names': lib.NAMES, 'coastal': coastal[tag], 'culture_share': cs}
            entries = modern_auto.auto_goals(tag, ctx)
        objs = entries_to_objs(tag, entries)
        sig = tuple(json.dumps({k: v for k, v in o.items() if k not in ('id', 'name', 'desc', 'reward', 'score', 'kind')}, sort_keys=True) for o in objs)
        if sig in seen:
            print('DUPLICATE signature', tag, seen[sig]); sys.exit(1)
        seen[sig] = tag
        result[tag] = objs
    return result

def write(sid, data):
    os.makedirs(OUT, exist_ok=True)
    with open(OUT + sid + '.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    n = sum(len(v) for k, v in data.items() if not k.startswith('_'))
    print(f'{sid}: {len([k for k in data if not k.startswith("_")])} countries, {n} objectives')

if __name__ == '__main__':
    what = sys.argv[1] if len(sys.argv) > 1 else 'all'
    if what in ('modern_world', 'all'): write('modern_world', modern())
    if what in ('historical', 'all'):
        import historical
        for sid, data in historical.build_all(load_scen).items(): write(sid, data)
