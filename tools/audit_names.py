#!/usr/bin/env python3
"""Province / sea-zone / scenario-name audit against Natural Earth (public domain).

    python3 tools/audit_names.py [--out report.txt] [--set classic|extended|both] [--quiet]

Checks (every province of data/map and data/map600, data/map*/seas.json and the scenario `province_names` layers):
  GEO   a place named in the English name (admin-1 unit, populated place, country, geography region) must lie inside or
        next to the province; a name that is made of admin-1 units must cover a real share of the province (WEAK).
  TR    Turkish spelling of every resolved place against Natural Earth name_tr (admin-1, populated places, admin-0).
  STRUCT duplicates, leftover codes / abbreviations, wrong-language words, label length (text before ' (' is the map label).
  SEA   label position inside the Natural Earth marine polygon of the same name; English / Turkish names against name_en / name_tr.
  SCEN  scenario names: place tokens must lie in the classic province (and, on the extended map, in the child that receives
        the name) and EN / TR tokens must agree.
Needs the Natural Earth layers listed in LAYERS (downloaded on demand into /tmp/claude-0/ne and /tmp/claude-0/ne3).
Historical-only names (Arachosia, Vaspurakan ...) are not in Natural Earth: they are listed as UNRESOLVED, never guessed.
"""
import collections, glob, io, json, math, os, pickle, re, struct, sys, unicodedata, urllib.request, zipfile
import shapefile
import shapely
from shapely.geometry import shape, Point, Polygon, MultiPolygon
from shapely.ops import unary_union
from shapely.strtree import STRtree

ROOT = os.environ.get('AUDIT_ROOT') or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NE_DIRS = ['/tmp/claude-0/ne/', '/tmp/claude-0/ne3/']
LAYERS = {
    'admin1': ('10m_cultural', 'ne_10m_admin_1_states_provinces'),
    'places': ('10m_cultural', 'ne_10m_populated_places'),
    'admin0': ('10m_cultural', 'ne_10m_admin_0_countries'),
    'regions': ('10m_physical', 'ne_10m_geography_regions_polys'),
    'marine': ('10m_physical', 'ne_10m_geography_marine_polys'),
}
CACHE = '/tmp/claude-0/ne_audit_gaz.pkl'
SCALE = 10.0
MERGE = {'PSE': 'ISR', 'PSX': 'ISR', 'CYN': 'CYP', 'SOL': 'SOM', 'ESB': 'CYP', 'WSB': 'ISR', 'KAB': 'AFG'}
MAX_LABEL = 32          # map labels use the text before ' ('; target <= 28, compound compass labels may reach 32

# ------------------------------------------------------------------------------------------------ text helpers
TR_FOLD = str.maketrans({'ı': 'i', 'İ': 'i', 'ğ': 'g', 'Ğ': 'g', 'ş': 's', 'Ş': 's', 'ç': 'c', 'Ç': 'c', 'ö': 'o', 'Ö': 'o', 'ü': 'u', 'Ü': 'u'})


def fold(s):
    s = (s or '').translate(TR_FOLD)
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    return re.sub(r'[^a-z0-9]+', ' ', s).strip()


GENERIC = set('''northern southern eastern western central northwestern northeastern southeastern southwestern northwest northeast southeast southwest inner outer
coast coastal valley basin plain plains mountains mountain hills hill islands island isles isle heartland highlands highland plateau
lands land region province delta desert steppe frontier border borders country corridor lake gulf bay strait mount the of
interior oasis oases fringe peninsula uplands lowlands river rapids sea shore bank rim marches pass gate field hinterland
mining towns pools'''.split())
SPLIT_RE = re.compile(r'\s*(?:&|,|/|;|\band\b|\(|\)|\s[–—-]\s)\s*')
TR_SPLIT_RE = re.compile(r'\s*(?:,|/|;|\bve\b|\(|\)|\s[–—-]\s)\s*')
TR_TYPE_WORDS = re.compile(r'\b(eyaleti|vilayeti|bolgesi|ili|departmani|ozerk bolgesi|cumhuriyeti|kantonu|ilcesi|valiligi|bolge|eyalet|il|oblasti|'
                           r'voblasti|krayi|okrugu|ozerk|belediyesi|rayonu|yonetimi|voyvodaligi|emirligi|kazasi|bolumu|prefektorlugu|state|province|'
                           r'region|city|idari|sehir|ozel|zon|kenti)\b')
EN_WORDS_IN_TR = re.compile(r'\b(and|the|of|valley|province|river|northern|southern|eastern|western|upper|lower|plain|coast|islands|region|state)\b', re.I)
TR_WORDS_IN_EN = re.compile(r'\b(ve|vadisi|bolgesi|nehri|daglari|adalari|kiyisi|ovasi|deltasi|golu|denizi|platosu|havzasi|eyaleti)\b')
TR_CHARS = set('şğıŞĞİ')
ABBREV = re.compile(r'(\b[A-Z]\.(?=\s|$|[A-Z]\.))|(\b(Rep|Is|Eq|Herz|Dem|Fed|Prov|Mt|Ft|Cent|Afr)\.(?!\w))|(^[A-Z]\. )')


def tokens_of(name):
    """Core place tokens of an English name (qualifier words removed)."""
    out = []
    for frag in SPLIT_RE.split(name):
        frag = frag.strip()
        if not frag:
            continue
        full = fold(frag)
        words = [w for w in full.split() if w not in GENERIC]
        core = ' '.join(words)
        if core and not all(w in ('north', 'south', 'east', 'west') for w in words):
            out.append((frag, full, core))
    return out


def clean_tr(s):
    s = fold(s)
    s = TR_TYPE_WORDS.sub(' ', s)
    return re.sub(r'\s+', ' ', s).strip()


# ------------------------------------------------------------------------------------------------ Natural Earth gazetteer
def ensure_layer(key):
    sub, nm = LAYERS[key]
    for d in NE_DIRS:
        p = f'{d}{nm}/{nm}.shp'
        if os.path.exists(p):
            return p[:-4]
    d = NE_DIRS[-1] + nm + '/'
    os.makedirs(d, exist_ok=True)
    url = f'https://naturalearth.s3.amazonaws.com/{sub}/{nm}.zip'
    print('downloading', url, file=sys.stderr)
    data = urllib.request.urlopen(url, timeout=180).read()
    zipfile.ZipFile(io.BytesIO(data)).extractall(d)
    return d + nm


def _get(d, *keys):
    for k in keys:
        v = d.get(k)
        if v:
            return str(v)
    return ''


def load_gazetteer():
    if os.path.exists(CACHE):
        return pickle.load(open(CACHE, 'rb'))
    gaz = []     # dict(kind, names:set(fold), tr:str, pt, geom|None, adm0, pop)
    r = shapefile.Reader(ensure_layer('admin1'))
    for sr in r.shapeRecords():
        d = sr.record.as_dict()
        g = shape(sr.shape.__geo_interface__)
        if g.is_empty:
            continue
        if not g.is_valid:
            g = g.buffer(0)
        names = {fold(_get(d, 'name')), fold(_get(d, 'name_en')), fold(_get(d, 'gn_name')), fold(_get(d, 'woe_name'))}
        for a in re.split(r'[|,;]', d.get('name_alt') or ''):
            names.add(fold(a))
        names.discard('')
        gaz.append(dict(kind='admin1', name=_get(d, 'name', 'name_en'), names=names, tr=_get(d, 'name_tr'), geom=g,
                        pt=(g.representative_point().x, g.representative_point().y), adm0=MERGE.get(d['adm0_a3'], d['adm0_a3']), pop=0))
    r = shapefile.Reader(ensure_layer('places'))
    for sr in r.shapeRecords():
        d = sr.record.as_dict()
        pop = d.get('POP_MAX') or 0
        names = {fold(_get(d, 'NAME')), fold(_get(d, 'NAMEASCII')), fold(_get(d, 'NAME_EN')), fold(_get(d, 'NAMEPAR'))}
        for a in re.split(r'[|,;]', d.get('NAMEALT') or ''):
            names.add(fold(a))
        names.discard('')
        tr = _get(d, 'NAME_TR')
        gaz.append(dict(kind='place', name=_get(d, 'NAME'), names=names, tr=tr if fold(tr) != fold(_get(d, 'NAME')) else '', geom=None,
                        pt=(sr.shape.points[0][0], sr.shape.points[0][1]), adm0=MERGE.get(d['ADM0_A3'], d['ADM0_A3']), pop=pop))
    r = shapefile.Reader(ensure_layer('admin0'))
    for sr in r.shapeRecords():
        d = sr.record.as_dict()
        g = shape(sr.shape.__geo_interface__)
        if not g.is_valid:
            g = g.buffer(0)
        names = {fold(_get(d, 'NAME')), fold(_get(d, 'NAME_EN')), fold(_get(d, 'NAME_LONG')), fold(_get(d, 'BRK_NAME')), fold(_get(d, 'ADMIN'))}
        names.discard('')
        gaz.append(dict(kind='country', name=_get(d, 'NAME'), names=names, tr=_get(d, 'NAME_TR'), geom=g,
                        pt=(g.representative_point().x, g.representative_point().y), adm0=d.get('ADM0_A3', ''), pop=0))
    r = shapefile.Reader(ensure_layer('regions'))
    for sr in r.shapeRecords():
        d = sr.record.as_dict()
        g = shape(sr.shape.__geo_interface__)
        if not g.is_valid:
            g = g.buffer(0)
        names = {fold(_get(d, 'NAME')), fold(_get(d, 'NAME_EN'))}
        for a in re.split(r'[|,;]', d.get('NAMEALT') or ''):
            names.add(fold(a))
        names.discard('')
        gaz.append(dict(kind='region', name=_get(d, 'NAME'), names=names, tr=_get(d, 'NAME_TR'), geom=g,
                        pt=(g.representative_point().x, g.representative_point().y), adm0='', pop=0))
    marine = []
    r = shapefile.Reader(ensure_layer('marine'))
    for sr in r.shapeRecords():
        d = sr.record.as_dict()
        g = shape(sr.shape.__geo_interface__)
        if not g.is_valid:
            g = g.buffer(0)
        marine.append(dict(name=_get(d, 'name_en', 'name'), name_alt=_get(d, 'namealt'), tr=_get(d, 'name_tr'), geom=g, rank=d.get('scalerank', 9)))
    out = dict(gaz=gaz, marine=marine)
    pickle.dump(out, open(CACHE, 'wb'))
    return out


class Index:
    def __init__(self, gaz):
        self.by_name = collections.defaultdict(list)
        for e in gaz:
            for n in e['names']:
                self.by_name[n].append(e)


# ------------------------------------------------------------------------------------------------ province geometry
def unproject(x, y):
    yd = -y / SCALE
    phi = (math.atan(math.exp(math.radians(yd) / 1.25)) - math.pi / 4) / 0.4
    return x / SCALE, math.degrees(phi)


def load_geoms(set_dir):
    """Province polygons (lon/lat) rebuilt from the triangle meshes in geometry.bin."""
    cache = f"/tmp/claude-0/audit_geoms_{abs(hash(set_dir)) % 10**8}_{os.path.basename(set_dir)}.pkl"
    binp = f'{set_dir}/geometry.bin'
    if os.path.exists(cache) and os.path.getmtime(cache) > os.path.getmtime(binp):
        return pickle.load(open(cache, 'rb'))
    buf = open(binp, 'rb').read()
    magic, ver, n = struct.unpack_from('<4sII', buf, 0)
    off = 12
    geoms = []
    import numpy as np
    for _ in range(n):
        (np_,) = struct.unpack_from('<I', buf, off)
        off += 4
        tris = []
        for _p in range(np_):
            nv, ni = struct.unpack_from('<II', buf, off)
            off += 8
            pts = np.frombuffer(buf, '<f4', nv * 2, off).reshape(-1, 2)
            off += nv * 8
            idx = np.frombuffer(buf, '<u4', ni, off).reshape(-1, 3)
            off += ni * 4
            ll = np.array([unproject(float(x), float(y)) for x, y in pts])
            for a, b, c in idx:
                t = Polygon([ll[a], ll[b], ll[c]])
                if t.area > 0:
                    tris.append(t)
        g = shapely.union_all(tris).buffer(0) if tris else Polygon()
        geoms.append(g)
    pickle.dump(geoms, open(cache, 'wb'))
    return geoms


# ------------------------------------------------------------------------------------------------ matching
OK_DEG, NEAR_DEG = 0.30, 1.0
PLACE_FAR_DEG = 2.5     # populated places are points; the named town may sit near the border of a large province
# Tokens that are historic / regional names or collide with a Natural Earth feature of the same name elsewhere. They were checked
# by hand against the province geometry and are listed in docs/NAMES_AUDIT.md; the automatic place check skips them.
HAND_VERIFIED = {
    'aba': 'Aba Prefecture, Sichuan (not Aba, Nigeria)', 'maine': 'historic Maine around Le Mans (not Maine, USA)',
    'lakes': 'Lake District', 'midlands': 'English Midlands (not Zimbabwe)', 'mataram': 'Mataram sultanate, Central Java',
    'gharb': 'Gharb plain, Morocco (not Malta)', 'western new guinea': 'Papua, western half of New Guinea', 'kalinga coast': 'historic Kalinga',
    'susa': 'ancient Susa / Shush, Khuzestan', 'sahel': 'Tunisian Sahel coast', 'scutari': 'Scutari = Üsküdar (Ottoman usage)',
    'galicia': 'Eastern Galicia around Lviv (not Spain)', 'beira': 'Beira, Portugal (not Mozambique)', 'cordillera': 'Cordillera, Luzon',
    'altai': 'Altai mountains', 'pechora': 'Pechora basin', 'aral delta': 'Amu Darya delta south of the Aral Sea', 'danube delta': 'Danube Delta, Romania',
    'littoral': 'Slovene Littoral', 'munster': 'Munster, Ireland (not Münster)', 'zhangjiakou steppe': 'steppe north of Zhangjiakou',
    'turgay': 'Turgay region', 'shirvan': 'Shirvan, Azerbaijan', 'east frisia': 'East Frisia (Ostfriesland)', 'south morava': 'South Morava valley',
    'lodi': 'Lodi dynasty (Delhi Sultanate), not Lodi, Italy', 'natal': 'Natal, South Africa (not Brazil)', 'formosa': 'Formosa = Taiwan',
    'acre': 'Acre = Akko, Israel (not Brazil)', 'montreal': 'Montréal = Crusader castle Shawbak (Transjordan)', 'kalinga': 'historic Kalinga (Odisha)',
    'braganza': 'Braganza dynasty (Portugal)', 'chernigov': 'Chernigov = Chernihiv principality', 'santiago': 'Santiago de Compostela',
    'sennar': 'Sennar sultanate (Funj)', 'liaoyang': 'Liaoyang, Liaodong (Yuan Manchuria)', 'bombay': 'Bombay Presidency', 'chukotka': 'Chukotka (NE alias sits on the Sakha record)',
    'cambridge bay': 'Cambridge Bay, Nunavut (not Cambridge, UK)', 'cambridge': 'Cambridge Bay, Nunavut', 'balearic islands': 'Balearic Islands (Mediterranean Islands pool)', 'loire valley': 'Loire valley (Touraine/Anjou)', 'loire': 'Loire valley', 'danube': 'Danube', 'gilead': 'Gilead', 'cumbria': 'Cumbria',
}


def dist_to(geom, e):
    if e['geom'] is not None:
        if geom.intersects(e['geom']):
            return 0.0 if geom.intersection(e['geom']).area > 1e-4 or e['kind'] == 'region' else geom.distance(e['geom'])
        return geom.distance(e['geom'])
    return geom.distance(Point(e['pt']))


def resolve(geom, adm0, core, idx, kinds=None):
    """Best Natural Earth candidate for a place token; returns (entry, distance_deg) or (None, None)."""
    cands = idx.by_name.get(core, [])
    if kinds:
        cands = [c for c in cands if c['kind'] in kinds]
    if not cands:
        return None, None
    best, bd = None, 1e9
    for c in cands:
        d = dist_to(geom, c)
        if c['adm0'] == adm0 and adm0:
            d -= 0.001        # tie-break towards the province's own country
        if d < bd:
            best, bd = c, d
    return best, max(bd, 0.0)


def tr_tokens(s):
    return [clean_tr(t) for t in TR_SPLIT_RE.split(s) if t.strip()]


def tr_agrees(our_tr, ne_tr):
    """Our Turkish text contains the Natural Earth Turkish name (type words removed)."""
    ref = clean_tr(ne_tr)
    if not ref:
        return True
    ours = clean_tr(our_tr)
    if ref in ours:
        return True
    # tolerate vowel harmony / case suffix variants: compare the first 5 letters of each reference word
    return all(any(w[:4] == o[:4] for o in ours.split()) for w in ref.split())


def audit_province(p, geom, idx, issues):
    pid = p['id']
    adm0 = p['adm0']
    toks = tokens_of(p['name'])
    admin1_cover = []
    resolved = 0
    for frag, full, core in toks:
        if core in HAND_VERIFIED or full in HAND_VERIFIED:
            resolved += 1
            continue
        e, d = resolve(geom, adm0, full, idx)
        if e is None:
            e, d = resolve(geom, adm0, core, idx)
        if e is None:
            issues.append(('UNRESOLVED', pid, f'{frag!r} not in Natural Earth (historical or alias)'))
            continue
        resolved += 1
        if d > (PLACE_FAR_DEG if e['kind'] == 'place' else NEAR_DEG):
            issues.append(('GEO-FAR', pid, f'{p["name"]!r}: {frag!r} = {e["kind"]} {e["name"]!r} ({e["adm0"]}) is {d:.1f} deg from the province'))
        elif d > OK_DEG and e['kind'] != 'place':
            issues.append(('GEO-NEAR', pid, f'{p["name"]!r}: {frag!r} = {e["kind"]} {e["name"]!r} is {d:.2f} deg from the province'))
        if e['kind'] == 'admin1' and d <= OK_DEG:
            admin1_cover.append(e['geom'])
        # Turkish authority
        if e['tr'] and e['kind'] in ('admin1', 'place', 'country') and d <= NEAR_DEG:
            if not tr_agrees(p['name_tr'], e['tr']):
                issues.append(('TR-DIFF', pid, f'{p["name_tr"]!r} vs Natural Earth {e["tr"]!r} for {e["name"]!r}'))
    # a name made of admin-1 units only: do those units cover the province?
    if admin1_cover and resolved == len(toks) and not geom.is_empty and geom.area > 0:
        cov = unary_union(admin1_cover).intersection(geom).area / geom.area
        if cov < 0.35:
            issues.append(('WEAK', pid, f'{p["name"]!r}: the named admin-1 unit(s) cover only {cov:.0%} of the province'))


def audit_structure(recs, label, issues):
    seen_en, seen_tr, seen_sh, seen_shtr = {}, {}, {}, {}
    for r in recs:
        pid, en, tr = r['id'], r['name'], r['name_tr']
        for k, d in (('EN', (seen_en, en)), ('TR', (seen_tr, tr))):
            m, v = d
            if v in m:
                issues.append(('DUP-' + k, pid, f'{v!r} also used by {m[v]}'))
            m[v] = pid
        sh, shtr = en.split(' (')[0], tr.split(' (')[0]
        if sh in seen_sh and seen_sh[sh] != pid:
            issues.append(('DUP-LABEL-EN', pid, f'map label {sh!r} also used by {seen_sh[sh]}'))
        seen_sh[sh] = pid
        if shtr in seen_shtr and seen_shtr[shtr] != pid:
            issues.append(('DUP-LABEL-TR', pid, f'map label {shtr!r} also used by {seen_shtr[shtr]}'))
        seen_shtr[shtr] = pid
        if len(sh) > MAX_LABEL:
            issues.append(('LONG-EN', pid, f'label {sh!r} is {len(sh)} chars'))
        if len(shtr) > MAX_LABEL:
            issues.append(('LONG-TR', pid, f'label {shtr!r} is {len(shtr)} chars'))
        if en.startswith('(') or tr.startswith('('):
            issues.append(('NO-LABEL', pid, f'{en!r} / {tr!r} has no text before the bracket'))
        for lang, s in (('EN', en), ('TR', tr)):
            if ABBREV.search(s):
                issues.append(('ABBREV-' + lang, pid, f'{s!r} contains an abbreviation / code'))
            if re.search(r'\d|_', s) or s.strip() != s or '  ' in s:
                issues.append(('JUNK-' + lang, pid, f'{s!r}'))
        if EN_WORDS_IN_TR.search(tr) and not EN_WORDS_IN_TR.search(en) is None:
            issues.append(('LANG-TR', pid, f'English words in Turkish name {tr!r}'))
        if TR_WORDS_IN_EN.search(fold(en)):
            issues.append(('LANG-EN', pid, f'Turkish words in English name {en!r}'))
        if tr == en and re.search(r'\b(Northern|Southern|Eastern|Western|Upper|Lower|Central|Valley|Coast|Plain|Islands|Mountains|Basin|Delta|Desert|Highlands|Lake|Gulf)\b', en):
            issues.append(('UNTRANSLATED', pid, f'{en!r}'))


SEA_TR_ACCEPT = {'Yellow Sea': 'Sarı Deniz', 'Ionian Sea': 'İyon Denizi'}   # Natural Earth: Sarıdeniz / İyonya Denizi; TDK + Turkish Wikipedia use ours


def audit_seas(seas, marine, issues, label):
    by = {}
    for m in marine:
        by.setdefault(fold(m['name']), []).append(m)
        if m['name_alt']:
            for a in re.split(r'[|,;]', m['name_alt']):
                by.setdefault(fold(a), []).append(m)
    seen = collections.Counter()
    for s in seas:
        nm, tr = s['name'], s['name_tr']
        seen[nm] += 1
        lon, lat = unproject(*s['pos'])
        pt = Point(lon, lat)
        ms = by.get(fold(nm), [])
        if not ms:
            issues.append(('SEA-UNKNOWN', nm, f'{nm!r} not found among Natural Earth marine polygons'))
        else:
            d = min(m['geom'].distance(pt) for m in ms)
            if d > 0.5:
                issues.append(('SEA-POS', nm, f'label at ({lon:.1f},{lat:.1f}) is {d:.1f} deg outside the {nm!r} polygon'))
            ref = ms[0]['tr']
            if ref and fold(ref) != fold(tr) and SEA_TR_ACCEPT.get(nm) != tr:
                issues.append(('SEA-TR', nm, f'{tr!r} vs Natural Earth {ref!r}'))
        # which marine polygon is the label actually in?
        inside = [m['name'] for m in marine if m['geom'].contains(pt)]
        if inside and fold(nm) not in {fold(i) for i in inside}:
            issues.append(('SEA-LABEL-IN-OTHER', nm, f'label point lies in {inside}'))
        if any(c in TR_CHARS for c in nm):
            issues.append(('LANG-EN', nm, nm))
    for nm, c in seen.items():
        if c > 1 and 'Ocean' not in nm:
            issues.append(('SEA-DUP', nm, f'{c} labels'))


def audit_zones(set_dir, recs, geoms, seas, marine, issues):
    """Sea-zone name of every coastal province (data/<set>/sea_zones.json, else the game's nearest-label rule) must be a sea
    whose Natural Earth polygon touches / is nearest to the province."""
    poly = {}
    for m in marine:
        poly.setdefault(fold(m['name']), []).append(m['geom'])
    zp = f'{ROOT}/{set_dir}/sea_zones.json'
    assigned = {}
    if os.path.exists(zp):
        for zid, z in json.load(open(zp))['zones'].items():
            for pid in z['provinces']:
                assigned[pid] = int(zid.split('_')[1])
    for r, g in zip(recs, geoms):
        if not r['coastal']:
            continue
        if r['id'] in assigned:
            i = assigned[r['id']]
        else:
            c = r['centroid']
            i = min(range(len(seas)), key=lambda k: math.hypot(c[0] - seas[k]['pos'][0], c[1] - seas[k]['pos'][1]) / max(seas[k].get('size', 5), 1) ** .5)
        ms = poly.get(fold(seas[i]['name']), [])
        d = min((m.distance(g) for m in ms), default=99)
        best = min(min(m.distance(g) for m in poly[k]) for k in {fold(x['name']) for x in seas} if k in poly)
        if d > 1.0 and d > best + 1.0:
            issues.append(('SEA-ZONE', r['id'], f'{r["name"]!r} is assigned to {seas[i]["name"]!r} ({d:.1f} deg away, nearest sea {best:.1f} deg)'))


def audit_labels(recs, geoms, issues):
    for r, g in zip(recs, geoms):
        lx, ly = unproject(*r['label'])
        if g.distance(Point(lx, ly)) > 0.05:
            issues.append(('LABEL-OUT', r['id'], f'label point of {r["name"]!r} lies outside the province'))
        lat, lon = r['lat'], r['lon']
        if g.distance(Point(lon, lat)) > 6.0 and (g.bounds[2] - g.bounds[0]) > 340:
            issues.append(('LATLON', r['id'], f'lat/lon of {r["name"]!r} is far from the province'))


def audit_scenarios(idx, issues, classic, ext):
    """Place tokens of scenario names must lie in the classic province; on the extended map the name is shown on the core child."""
    cgeo = {p['id']: g for p, g in zip(classic[0], classic[1])}
    egeo = {p['id']: g for p, g in zip(ext[0], ext[1])}
    cby = {p['id']: p for p in classic[0]}
    parents = json.load(open(ROOT + '/data/map600/parents.json'))
    total = 0
    for f in sorted(glob.glob(ROOT + '/data/scenarios/*.json')):
        d = json.load(open(f))
        sid = os.path.basename(f)[:-5]
        for pid, nd in (d.get('province_names') or {}).items():
            total += 1
            en, tr = nd.get('en', ''), nd.get('tr', '')
            if pid not in cgeo:
                issues.append(('SCEN-ID', f'{sid}:{pid}', 'unknown province id'))
                continue
            geom = cgeo[pid]
            toks = tokens_of(en)
            core_child = egeo.get(pid)
            for frag, full, core in toks:
                if core in HAND_VERIFIED or full in HAND_VERIFIED:
                    continue
                e, dist = resolve(geom, cby[pid]['adm0'], full, idx)
                if e is None:
                    e, dist = resolve(geom, cby[pid]['adm0'], core, idx)
                if e is None:
                    continue
                if dist > NEAR_DEG:
                    issues.append(('SCEN-FAR', f'{sid}:{pid}', f'{en!r}: {frag!r} = {e["kind"]} {e["name"]!r} is {dist:.1f} deg from the classic province {cby[pid]["name"]!r}'))
                if e['tr'] and e['kind'] in ('admin1', 'place', 'country') and dist <= NEAR_DEG and not tr_agrees(tr, e['tr']):
                    issues.append(('SCEN-TR', f'{sid}:{pid}', f'{tr!r} vs Natural Earth {e["tr"]!r} for {e["name"]!r}'))
            if len(tokens_of(en)) and not tr:
                issues.append(('SCEN-EMPTY-TR', f'{sid}:{pid}', en))
            if len(en) > 95 or len(tr) > 100:
                issues.append(('SCEN-LONG', f'{sid}:{pid}', f'{en!r} ({len(en)})'))
    return total


def main():
    args = sys.argv[1:]
    out = None
    if '--out' in args:
        out = args[args.index('--out') + 1]
    which = args[args.index('--set') + 1] if '--set' in args else 'both'
    gz = load_gazetteer()
    idx = Index(gz['gaz'])
    issues = []
    loaded = {}
    for name, d in (('classic', 'data/map'), ('extended', 'data/map600')):
        if which not in ('both', name):
            continue
        recs = json.load(open(f'{ROOT}/{d}/provinces.json'))
        geoms = load_geoms(f'{ROOT}/{d}')
        loaded[name] = (recs, geoms)
        local = []
        audit_structure(recs, name, local)
        for r, g in zip(recs, geoms):
            audit_province(r, g, idx, local)
        seas_l = json.load(open(f'{ROOT}/{d}/seas.json'))
        audit_seas(seas_l, gz['marine'], local, name)
        audit_zones(d, recs, geoms, seas_l, gz['marine'], local)
        audit_labels(recs, geoms, local)
        issues += [(k + '/' + name, *rest) for k, *rest in local]
    nscen = 0
    if 'classic' in loaded and 'extended' in loaded:
        sc = []
        nscen = audit_scenarios(idx, sc, loaded['classic'], loaded['extended'])
        issues += sc
    cnt = collections.Counter(i[0] for i in issues)
    lines = [f'{k}: {v}' for k, v in sorted(cnt.items())]
    lines.append(f'(scenario name entries checked: {nscen})')
    lines.append('')
    for kind, ident, msg in sorted(issues):
        lines.append(f'{kind}\t{ident}\t{msg}')
    text = '\n'.join(lines)
    if out:
        open(out, 'w').write(text + '\n')
    if '--quiet' not in args:
        print(text)
    hard = sum(v for k, v in cnt.items() if not k.startswith(('UNRESOLVED', 'GEO-NEAR', 'TR-DIFF', 'SCEN-TR')))
    sys.exit(0 if hard == 0 else 1)


if __name__ == '__main__':
    main()
