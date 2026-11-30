"""Extended map refinement: split every extended province that is much larger than the typical one.

Used by gen_map600_step1 after the authored splits (tools/map600_splits.py). A child larger than SPLIT_MIN is cut into
regional provinces that partition it exactly:
  * its polygon parts are tagged with the admin-1 unit they belong to (Natural Earth, public domain);
  * a part much bigger than the target size T (one huge unit such as Nunavut) is cut by a Voronoi diagram of area-balanced
    seeds (frontiers approximate) and named "<compass sector> <unit>";
  * the other parts are grouped by area-weighted k-means into ~T sized provinces named after the units they contain
    (tools/map_names.py), so a name only ever lists places that lie inside the province.
The group holding the label point of the old province keeps its id (stable references); all other ids are new.
"""
import math
import numpy as np
from shapely.geometry import Point
from shapely.ops import unary_union
from map600_common import polys, km2, kmeans, voronoi_cut, slug
import map_names

T_KM2 = 170000.0               # target province size of the refined regions
SPLIT_MIN = 1.7 * T_KM2        # children larger than this are refined
CUT_MIN = 1.45 * T_KM2         # single parts larger than this are Voronoi-cut
MIN_GROUP = 0.4 * T_KM2        # groups smaller than this merge into a neighbour


def _wrap_x(x, wide):
    return x + 360.0 if wide and x < 0 else x


def _samples(geom, step=0.25):
    pts = []
    for poly in polys(geom):
        x0, y0, x1, y1 = poly.bounds
        y = y0 + step / 2
        while y < y1:
            x = x0 + step / 2
            while x < x1:
                if poly.contains(Point(x, y)):
                    pts.append((x, y))
                x += step
            y += step
    if len(pts) < 8:
        rp = geom.representative_point()
        pts = [(rp.x, rp.y)]
    return pts


def _cut_part(poly, m):
    """Voronoi cut of one polygon into m area-balanced regions; returns list of polygons (lon/lat)."""
    pts = _samples(poly, step=max(0.1, min(0.5, math.sqrt(poly.area) / 40)))
    items = [dict(cx=x, cy=y, area=1.0) for x, y in pts]
    groups = kmeans(items, min(m, len(items)))
    seeds = []
    for g in groups:
        cx = sum(items[i]['cx'] for i in g) / len(g)
        cy = sum(items[i]['cy'] for i in g) / len(g)
        j = min(g, key=lambda i: (items[i]['cx'] - cx) ** 2 + (items[i]['cy'] - cy) ** 2)
        seeds.append((items[j]['cx'], items[j]['cy']))
    cut = voronoi_cut(poly, seeds)
    return [cut[i] for i in sorted(cut)], [seeds[i] for i in sorted(cut)]


def _unique_dirs(seeds, centre, radius, force_fine=False):
    """Distinct compass labels (keys of DIR_EN, or DIR16_EN when more than 9 seeds / sectors run out) for seeds around a centre."""
    n = len(seeds)
    fine = n > 9 or force_fine
    ring = map_names.RING16 if fine else ['E', 'NE', 'N', 'NW', 'W', 'SW', 'S', 'SE']
    dist = [math.hypot((x - centre[0]) * math.cos(math.radians(centre[1])), y - centre[1]) for x, y in seeds]
    taken, out = set(), [None] * n
    for i in sorted(range(n), key=lambda i: dist[i]):
        x, y = seeds[i]
        if fine:
            d = map_names.compass16(x, y, centre[0], centre[1])
        else:
            d = map_names.compass(x, y, centre[0], centre[1], radius, central=0.22)
            if d == 'C' and 'C' in taken:
                d = map_names.compass(x, y, centre[0], centre[1], radius, central=0.0)
        if d in taken:
            k = ring.index(d) if d in ring else 0
            d = next((ring[(k + o) % len(ring)] for o in (1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8)
                      if ring[(k + o) % len(ring)] not in taken), None)
        if d is not None:
            taken.add(d)
        out[i] = d
    if None in out and not fine:
        return _unique_dirs(seeds, centre, radius, True)
    return out, fine


def _dir_name(d, fine, en, tr, k):
    if d is None:
        return f'{en} {k + 1}', f'{tr} {k + 1}'
    if fine:
        return f'{map_names.DIR16_EN[d]} {en}', f'{map_names.DIR16_TR[d]} {tr}'
    return f'{map_names.DIR_EN[d]} {en}', f'{map_names.DIR_TR[d]} {tr}'


def _country_ref(children):
    ref = {}
    by = {}
    for c in children:
        by.setdefault(c['adm0'], []).append(c)
    for a3, cs in by.items():
        tot = sum(c['area'] for c in cs) or 1.0
        rx = sum(c['geom'].centroid.x * c['area'] for c in cs) / tot
        ry = sum(c['geom'].centroid.y * c['area'] for c in cs) / tot
        ref[a3] = (rx, ry, math.sqrt(tot / math.pi) / 111.32)
    return ref


def _parts_of(child, units):
    """[(unit, polygon)] covering the child's geometry exactly."""
    g = child['geom']
    out = []
    for u in units:
        if not u['geom'].intersects(g):
            continue
        x = u['geom'].intersection(g)
        for q in polys(x):
            if q.area > 1e-7:
                out.append((u, q))
    cover = unary_union([q for _, q in out]) if out else None
    rest = g.difference(cover) if cover is not None else g
    for q in polys(rest):
        if q.area > 1e-7 and out:
            near = min(out, key=lambda t: t[1].distance(q))
            out.append((near[0], q))
    return out


def refine_child(child, units, country, ref, used):
    """Returns a list of dicts (name, name_tr, geom) partitioning the child, anchor group first; None when not refined."""
    parts = _parts_of(child, units)
    if not parts:
        return None
    wide = child['geom'].bounds[2] - child['geom'].bounds[0] > 340
    groups = []   # dict(kind, parts=[(unit, geom)], geom)
    by_unit = {}
    for u, q in parts:
        k = (u['adm0'], u['name'])
        by_unit.setdefault(k, [u, []])[1].append(q)
    pieces_u = [(u, unary_union(qs)) for u, qs in by_unit.values()]
    big = [(u, g) for u, g in pieces_u if km2(g) > CUT_MIN]
    small = [(u, g) for u, g in pieces_u if km2(g) <= CUT_MIN]
    for u, q in big:
        m = max(2, round(km2(q) / T_KM2))
        pieces, seeds = _cut_part(q, m)
        seeds = [(_wrap_x(x, wide), y) for x, y in seeds]
        main = max(polys(q), key=lambda x: x.area)
        c = main.centroid
        c = Point(_wrap_x(c.x, wide), c.y)
        rad = math.sqrt(q.area / math.pi)
        en_u, tr_u = map_names.unit_names(u, country['name'], country['name_tr'])
        if m > 9:
            for pg in pieces:
                pl = map_names.place_name_in(pg)
                if pl:
                    groups.append(dict(kind='cut', parts=[(u, pg)], geom=pg, name=f'{pl[0]} Region', tr=f'{pl[1]} Bölgesi', place=True))
                else:
                    groups.append(dict(kind='cut', parts=[(u, pg)], geom=pg, name=None, tr=None, seed=None))
            todo = [g for g in groups if g['name'] is None]
            if todo:
                sub = [pg for pg in pieces if any(pg is g['geom'] for g in todo)]
                sseeds = [seeds[pieces.index(pg)] for pg in sub]
                dirs, fine = _unique_dirs(sseeds, (c.x, c.y), rad)
                for g, d in zip(todo, dirs):
                    g['name'], g['tr'] = _dir_name(d, fine, en_u, tr_u, 0)
            continue
        dirs, fine = _unique_dirs(seeds, (c.x, c.y), rad)
        for k, (pg, d) in enumerate(zip(pieces, dirs)):
            nm = _dir_name(d, fine, en_u, tr_u, k)
            groups.append(dict(kind='cut', parts=[(u, pg)], geom=pg, name=nm[0], tr=nm[1]))
    if small:
        tot = sum(km2(q) for _, q in small)
        n = max(1, round(tot / T_KM2)) if big or tot > SPLIT_MIN else 1
        items = []
        for u, q in small:
            c = max(polys(q), key=lambda x: x.area).representative_point()
            items.append(dict(cx=_wrap_x(c.x, wide), cy=c.y, area=km2(q)))
        for g in kmeans(items, min(n, len(items))):
            groups.append(dict(kind='units', parts=[small[i] for i in g], geom=unary_union([small[i][1] for i in g])))
    # merge undersized groups into the nearest neighbour
    changed = True
    while changed and len(groups) > 1:
        changed = False
        groups.sort(key=lambda g: km2(g['geom']))
        g0 = groups[0]
        if km2(g0['geom']) < MIN_GROUP:
            others = groups[1:]
            near = min(others, key=lambda o: g0['geom'].distance(o['geom']))
            near['parts'] = near['parts'] + g0['parts']
            near['geom'] = unary_union([near['geom'], g0['geom']])
            if near['kind'] == 'cut' and g0['kind'] != 'cut':
                near['kind'] = 'units'
            groups.remove(g0)
            changed = True
    if len(groups) < 2:
        return None
    # names
    rx, ry, rad = ref
    for g in groups:
        g['area'] = km2(g['geom'])
    base = child['name'].split(' (')[0]
    base_tr = child['name_tr'].split(' (')[0]
    directional = child.get('seeded') and not child.get('refined') and '&' not in base and ',' not in base and len(base) <= 18
    sel = [g for g in groups if not g.get('place')]
    if directional and sel:
        reps = [max(polys(g['geom']), key=lambda q: q.area).representative_point() for g in sel]
        tot = sum(g['area'] for g in sel)
        xs = [_wrap_x(p.x, wide) for p in reps]
        cx = sum(x * g['area'] for x, g in zip(xs, sel)) / tot
        cy = sum(p.y * g['area'] for p, g in zip(reps, sel)) / tot
        dirs, fine = _unique_dirs([(x, p.y) for x, p in zip(xs, reps)], (cx, cy), math.sqrt(tot / math.pi) / 111.32)
        for k, (g, d) in enumerate(zip(sel, dirs)):
            g['name'], g['tr'] = _dir_name(d, fine, base, base_tr, k)
            g['kind'] = 'cut'
    for g in groups:
        if g.get('name') and len(g['name']) > 30 and not g.get('place'):
            pl = map_names.place_name_in(g['geom'])
            if pl:
                g['name'], g['tr'], g['place'] = f'{pl[0]} Region', f'{pl[1]} Bölgesi', True
    for g in sorted(groups, key=lambda g: -g['area']):
        if g['kind'] == 'cut':
            if g['name'] in used:
                g['name'], g['tr'] = f"{g['name']}, {country['name']}", f"{g['tr']}, {map_names.country_tr_short(country['name_tr'])}"
        else:
            bigp = max(polys(g['geom']), key=lambda q: q.area)
            rp = bigp.representative_point()
            en, tr = map_names.name_group([(u, km2(q)) for u, q in g['parts']], country, (rx, ry, rad, rp.x, rp.y), used)
            g['name'], g['tr'] = en, tr
        used.add(g['name'])
    # anchor group first
    lp = child['geom'].representative_point()
    try:
        from shapely.ops import polylabel
        lp = polylabel(max(polys(child['geom']), key=lambda q: q.area), 0.05)
    except Exception:
        pass
    anchor = min(groups, key=lambda g: 0 if g['geom'].contains(lp) else g['geom'].distance(lp))
    groups.remove(anchor)
    groups.sort(key=lambda g: -g['area'])
    return [anchor] + groups


def refine_all(children, parents_units, countries, parent_map, used_ids):
    """Refine oversized children in place; returns the new child list. parent_map is updated (children order kept)."""
    ref = _country_ref(children)
    used_names = {}
    out = []
    n_ref = 0
    for c in children:
        a3 = c['adm0']
        if c.get('archipelago') or c['area'] <= SPLIT_MIN or a3 not in countries:
            out.append(c)
            continue
        used = used_names.setdefault(a3, {x['name'] for x in children if x['adm0'] == a3 and x is not c})
        res = refine_child(c, parents_units.get(c['parent'], []), countries[a3], ref[a3], used)
        if res is None:
            out.append(c)
            continue
        n_ref += 1
        ids = []
        for i, g in enumerate(res):
            if i == 0:
                cid = c['id']
            else:
                cid = f"{a3.lower()}_{slug(g['name'])}"
                base, k = cid, 2
                while cid in used_ids:
                    cid = f'{base}_{k}'
                    k += 1
            used_ids.add(cid)
            n = dict(c)
            n.update(id=cid, name=g['name'], name_tr=g['tr'], geom=g['geom'], area=g['area'], seeded=True, refined=True)
            n.pop('reason_hint', None)
            n['reason_hint'] = ''
            out.append(n)
            ids.append(cid)
        kids = parent_map[c['parent']]
        k = kids.index(c['id'])
        parent_map[c['parent']] = kids[:k] + ids + kids[k + 1:]
    print('refined children:', n_ref, 'provinces', len(children), '->', len(out))
    return out
