"""Naming helpers shared by the classic and extended map generators.

Auto-clustered provinces used to be named after the largest admin-1 unit of the cluster, which is wrong whenever the
cluster is much bigger than that unit (a "Hunan" that is mostly Hubei). `name_group` names a set of admin-1 unit pieces
only with places that really make up the province:
  1. one unit covering >= 60 % of it           -> that unit
  2. two units covering >= 55 %                -> "A & B"
  3. a compass sector of the country (unique)  -> "Northern Brazil"
  4. three units covering >= 65 %              -> "A, B & C"
English names come from Natural Earth `name_en` (fallback `name`), Turkish names from `name_tr` with administrative type
words removed; nothing is invented.  `NAME_FIX` holds hand corrections found by tools/audit_names.py (id -> (en, tr)).
"""
import math, os, re, shapefile

NE = '/tmp/claude-0/ne/'
MERGE = {'PSE': 'ISR', 'PSX': 'ISR', 'CYN': 'CYP', 'SOL': 'SOM', 'ESB': 'CYP', 'WSB': 'ISR', 'KAB': 'AFG'}

DIR_EN = {'N': 'Northern', 'NE': 'Northeastern', 'E': 'Eastern', 'SE': 'Southeastern', 'S': 'Southern', 'SW': 'Southwestern',
          'W': 'Western', 'NW': 'Northwestern', 'C': 'Central'}
DIR_TR = {'N': 'Kuzey', 'NE': 'Kuzeydoğu', 'E': 'Doğu', 'SE': 'Güneydoğu', 'S': 'Güney', 'SW': 'Güneybatı', 'W': 'Batı',
          'NW': 'Kuzeybatı', 'C': 'Orta'}
GENERIC = {'northern', 'southern', 'eastern', 'western', 'central', 'north', 'south', 'east', 'west', 'upper', 'lower',
           'northern province', 'southern province', 'eastern province', 'western province', 'central province',
           'northern region', 'southern region', 'eastern region', 'western region', 'central region',
           'northern division', 'southern division', 'eastern division', 'western division', 'central division', 'unit'}
TYPE_TR = re.compile(r'\s+(State|Region|Province|Division|Vilayeti|Eyaleti|Bölgesi|Departmanı|İli|Valiliği|Yönetimi|Kazası|kazası|Rayonu|Voyvodalığı|Belediyesi|'
                     r'Prefektörlüğü|İdari Bölgesi|Özerk Bölgesi|Emirliği|Voblastı|Bölümü|Zon|ili|eyaleti|vilayeti|bölgesi|departmanı)$')
TYPE_EN = re.compile(r'\s+(Province|Region|Department|District|Prefecture|Division|Governorate|Municipality|County|State|Voivodeship|Territory)$')
SUFFIX_EN = (' Autonomous Okrug', ' Autonomous Oblast', ' Autonomous Republic', ' Autonomous Region', ' Autonomous Province', ' Krai',
             ' Oblast', ' National Park', ' Republic')
SUFFIX_TR = (' Özerk Okrugu', ' Özerk Oblastı', ' Özerk Cumhuriyeti', ' Krayı', ' Oblastı', ' Ulusal Parkı', ' Cumhuriyeti')
KEEP_EN = {'Free State', 'Northern Territory', 'Australian Capital Territory', 'Federal Capital Territory'}
UNIT_TR_FIX = {'Sakha': 'Saha', 'Khyber Pakhtunkhwa': 'Hayber Pahtunhva', 'West New Britain': 'Batı Yeni Britanya',
               'Southern Nations': 'Güney Ulusları', 'Red Sea': 'Kızıldeniz', 'Gulf': 'Gulf', 'Ayacucho': 'Ayacucho',
               'Boquerón': 'Boquerón', 'Alto Paraguay': 'Alto Paraguay', 'Ouham-Pendé': 'Ouham-Pendé', 'Ombella-M\'Poko': 'Ombella-M\'Poko',
               'Lower Juba': 'Aşağı Cuba', 'Trarza': 'Trarza', 'Inchiri': 'Inchiri','Guangxi': 'Guangxi', 'Ningxia': 'Ningxia', 'Xinjiang': 'Sincan', 'Quebec': 'Quebec', 'Odisha': 'Odişa',
               'Manawatū-Whanganui': 'Manawatu-Whanganui', 'Nghệ An': 'Nghe An', 'Sơn La': 'Son La', 'Đắk Lắk': 'Dak Lak',
               'Free State': 'Özgür Devlet', 'Tombouctou': 'Tombouktu', 'Équateur': 'Équateur', 'Madre de Dios': 'Madre de Dios'}

_ADMIN1 = {}
_PLACES = []
EN_FIX = {'Magellan and the Chilean Antarctic': 'Magallanes', 'Republic of Buryatia': 'Buryatia', 'Aisén del General Carlos Ibáñez del Campo': 'Aysén',
          'Sakha Republic': 'Sakha', 'Zabaykalsky': 'Zabaykalsky'}
EN_FIX_TR = {'Magallanes': 'Magallanes', 'Buryatia': 'Buryatya', 'Aysén': 'Aysén'}


def admin1():
    if not _ADMIN1:
        r = shapefile.Reader(NE + 'ne_10m_admin_1_states_provinces/ne_10m_admin_1_states_provinces')
        for rec in r.records():
            d = rec.as_dict()
            _ADMIN1.setdefault((MERGE.get(d['adm0_a3'], d['adm0_a3']), d['name'] or d['name_alt'] or d['gn_name'] or 'Unit'), d)
    return _ADMIN1


def _strip_tr(s):
    s = (s or '').strip()
    for _ in range(2):
        s = TYPE_TR.sub('', s)
    return s.strip()


def unit_names(u, country_en, country_tr):
    """(English, Turkish) display name of an admin-1 unit dict (keys name, name_tr, adm0)."""
    d = admin1().get((u['adm0'], u['name']), {})
    en = (d.get('name_en') or u['name']).strip()
    tr = _strip_tr(d.get('name_tr') or u.get('name_tr') or '') or en
    if tr == en and (d.get('name_tr') or '') == '':
        tr = en
    if tr in DIR_TR_OF.values() and en.lower() not in GENERIC:
        tr = en
    if en.lower() in AMBIG_UNIT:
        en, tr = AMBIG_UNIT[en.lower()](country_en, country_tr)
        return en, tr
    if en.lower() in GENERIC:
        return f'{en} {country_en}', f'{_strip_tr(tr) if tr != en else DIR_TR_OF.get(en.lower(), en)} {country_tr}'
    short = TYPE_EN.sub('', en) if en not in KEEP_EN else en
    if short.lower() not in GENERIC:
        en = short
    for suf in SUFFIX_EN:
        if en.endswith(suf) and len(en) > len(suf) + 2:
            en = en[:-len(suf)]
    for suf in SUFFIX_TR:
        if tr.endswith(suf) and len(tr) > len(suf) + 2:
            tr = tr[:-len(suf)]
    if en in EN_FIX:
        en = EN_FIX[en]
        tr = EN_FIX_TR.get(en, tr)
    if bad_tr(tr):
        tr = en
    tr = UNIT_TR_FIX.get(en, tr)
    return en, tr


def bad_tr(tr):
    """Natural Earth Turkish names with obvious data errors (numbers, Vietnamese words, lower-case start)."""
    return (not tr) or tr[0].islower() or bool(re.search(r'\d|Quận|\b[IVX]{2,}\b|Huyện|Tỉnh', tr)) or len(tr) > 40


AMBIG_UNIT = {'coast': lambda c, t: (f'{c} Coast', f'{t} Kıyısı'), 'rift valley': lambda c, t: (f'{c} Rift Valley', f'{t} Rift Vadisi')}
DIR_TR_OF = {'northern': 'Kuzey', 'southern': 'Güney', 'eastern': 'Doğu', 'western': 'Batı', 'central': 'Orta', 'north': 'Kuzey',
             'south': 'Güney', 'east': 'Doğu', 'west': 'Batı', 'upper': 'Yukarı', 'lower': 'Aşağı'}


def compass(cx, cy, rx, ry, radius, central=0.25):
    """Compass sector of (cx, cy) around the reference point (rx, ry); radius in degrees."""
    dx = (cx - rx) * math.cos(math.radians((cy + ry) / 2))
    dy = cy - ry
    if math.hypot(dx, dy) < central * radius:
        return 'C'
    ang = math.degrees(math.atan2(dy, dx)) % 360     # 0 = east, 90 = north
    names = ['E', 'NE', 'N', 'NW', 'W', 'SW', 'S', 'SE']
    return names[int(((ang + 22.5) % 360) // 45)]


def join_en(names):
    return names[0] if len(names) == 1 else ', '.join(names[:-1]) + ' & ' + names[-1]


def join_tr(names):
    return names[0] if len(names) == 1 else ', '.join(names[:-1]) + ' ve ' + names[-1]


def name_group(parts, country, ref, used=None):
    """parts: list of (unit dict, area_km2); country: dict(name, name_tr); ref: (rx, ry, radius_deg, cx, cy) of the group within
    its country. Returns (en, tr)."""
    parts = sorted(parts, key=lambda t: -t[1])
    tot = sum(a for _, a in parts) or 1.0
    # merge pieces of one unit
    merged = {}
    for u, a in parts:
        k = (u['adm0'], u['name'])
        merged[k] = (u, merged.get(k, (u, 0.0))[1] + a)
    parts = sorted(merged.values(), key=lambda t: -t[1])
    nm = [(unit_names(u, country['name'], country['name_tr']), a / tot) for u, a in parts]
    used = used if used is not None else set()

    def ok(en):
        return en not in used and len(en) <= 28
    if nm[0][1] >= 0.6 and ok(nm[0][0][0]):
        return nm[0][0]
    if len(nm) >= 2:
        en = nm[0][0][0] + ' & ' + nm[1][0][0]
        if ok(en):
            return en, nm[0][0][1] + ' ve ' + nm[1][0][1]
    if len(nm) >= 3:
        en = join_en([x[0][0] for x in nm[:3]])
        if ok(en):
            return en, join_tr([x[0][1] for x in nm[:3]])
    if ok(nm[0][0][0]):
        return nm[0][0]
    rx, ry, radius, cx, cy = ref
    d = compass(cx, cy, rx, ry, radius)
    en = f"{DIR_EN[d]} {country['name']}"
    if ok(en):
        return en, f"{DIR_TR[d]} {country_tr_short(country['name_tr'])}"
    return f"{nm[0][0][0]}, {country['name']}", f"{nm[0][0][1]}, {country_tr_short(country['name_tr'])}"


def country_tr_short(tr):
    return re.sub(r'\s+(Halk |Demokratik |Federal |Birleşik )?(Cumhuriyeti|Devleti)$', '', tr) or tr


def apply_fixes(provs, fixes):
    for p in provs:
        f = fixes.get(p['id'])
        if f:
            p['name'], p['name_tr'] = f
    return provs


def uniquify_labels(provs, auto_ids, country_names):
    """Auto-named provinces whose map label (text before ' (') equals another province's label get ', <country>'."""
    by = {}
    for p in provs:
        by.setdefault(p['name'].split(' (')[0], []).append(p)
    for lab, ps in by.items():
        if len(ps) < 2:
            continue
        autos = [p for p in ps if p['id'] in auto_ids]
        keep_one = len(autos) == len(ps)        # all auto: the largest keeps the plain name
        autos.sort(key=lambda p: -p['area'])
        for i, p in enumerate(autos):
            if keep_one and i == 0:
                continue
            c = country_names.get(p['adm0'])
            if c and not p['name'].endswith(', ' + c[0]) and c[0] not in p['name']:
                p['name'] = f"{p['name']}, {c[0]}"
                p['name_tr'] = f"{p['name_tr']}, {c[1]}"

# id -> (en, tr) hand corrections (found by tools/audit_names.py; sources and reasoning in docs/NAMES_AUDIT.md)
COMMON_NAME_FIX = {
    'caf_central_african_rep': ('Central African Republic', 'Orta Afrika Cumhuriyeti'),
    'dom_dominican_rep': ('Dominican Republic', 'Dominik Cumhuriyeti'),
    'flk_falkland_is': ('Falkland Islands', 'Falkland Adaları'),
    'gnq_eq_guinea': ('Equatorial Guinea', 'Ekvator Ginesi'),
    'sah_w_sahara': ('Western Sahara', 'Batı Sahra'),
    'sds_s_sudan': ('South Sudan', 'Güney Sudan'),
    'slb_solomon_is': ('Solomon Islands', 'Solomon Adaları'),
    'eth_somali': ('Somali Region', 'Somali Bölgesi'),
    'png_west_new_britain': ('West New Britain', 'Batı Yeni Britanya'),
    'tza_morogoro': ('Morogoro', 'Morogoro'),
    'per_madre_de_dios': ('Madre de Dios', 'Madre de Dios'),
    'fra_guyane_francaise': ('French Guiana', 'Fransız Guyanası'),
    'twn_taiwan': ('Northern Taiwan (Taipei & Hsinchu)', 'Kuzey Tayvan (Taypey ve Hsinçu)'),
}
CLASSIC_NAME_FIX = dict(COMMON_NAME_FIX)
CLASSIC_NAME_FIX.update({
    'bih_bosnia_and_herz': ('Bosnia and Herzegovina', 'Bosna-Hersek'),
    'irn_azerbaijan_persia': ('Iranian Azerbaijan', 'İran Azerbaycanı'),
    'twn_taiwan': ('Taiwan', 'Tayvan'),
})

EXTENDED_NAME_FIX = dict(COMMON_NAME_FIX)
EXTENDED_NAME_FIX.update({
    'ukr_galicia_volhynia': ('Eastern Galicia (Lviv)', 'Doğu Galiçya (Lviv)'),
    'rus_ingria': ('Ingria (Neva & St Petersburg)', 'İngria (Neva ve Sankt Petersburg)'),
    'deu_pomerania': ('Western Pomerania', 'Vorpommern'),
    'pol_west_pomerania': ('West Pomerania (Szczecin)', 'Batı Pomeranya (Şçecin)'),
    'mmr_chin': ('Chin Hills', 'Chin Tepeleri'),
    'egy_giza': ('Giza & Bahariya', 'Giza ve Bahariye'),
    'chn_hebei': ('Hebei (Yan & Zhao)', 'Hebei (Yan ve Zhao)'),
})


RING16 = ['E', 'ENE', 'NE', 'NNE', 'N', 'NNW', 'NW', 'WNW', 'W', 'WSW', 'SW', 'SSW', 'S', 'SSE', 'SE', 'ESE']
DIR16_EN = {'N': 'North', 'NNE': 'North-northeast', 'NE': 'Northeast', 'ENE': 'East-northeast', 'E': 'East', 'ESE': 'East-southeast',
            'SE': 'Southeast', 'SSE': 'South-southeast', 'S': 'South', 'SSW': 'South-southwest', 'SW': 'Southwest',
            'WSW': 'West-southwest', 'W': 'West', 'WNW': 'West-northwest', 'NW': 'Northwest', 'NNW': 'North-northwest'}
DIR16_TR = {'N': 'Kuzey', 'NNE': 'Kuzey-kuzeydoğu', 'NE': 'Kuzeydoğu', 'ENE': 'Doğu-kuzeydoğu', 'E': 'Doğu', 'ESE': 'Doğu-güneydoğu',
            'SE': 'Güneydoğu', 'SSE': 'Güney-güneydoğu', 'S': 'Güney', 'SSW': 'Güney-güneybatı', 'SW': 'Güneybatı',
            'WSW': 'Batı-güneybatı', 'W': 'Batı', 'WNW': 'Batı-kuzeybatı', 'NW': 'Kuzeybatı', 'NNW': 'Kuzey-kuzeybatı'}


def compass16(cx, cy, rx, ry):
    dx = (cx - rx) * math.cos(math.radians((cy + ry) / 2))
    ang = math.degrees(math.atan2(cy - ry, dx)) % 360
    return RING16[int(((ang + 11.25) % 360) // 22.5)]


def places():
    """Natural Earth populated places: list of dict(name, tr, pt, pop, adm0)."""
    if not _PLACES:
        for d in ('/tmp/claude-0/ne3/pp/', '/tmp/claude-0/ne/ne_10m_populated_places/'):
            if os.path.exists(d + 'ne_10m_populated_places.shp'):
                r = shapefile.Reader(d + 'ne_10m_populated_places')
                break
        else:
            raise SystemExit('ne_10m_populated_places missing: run tools/audit_names.py once to download it')
        for sr in r.shapeRecords():
            rec = sr.record.as_dict()
            nm = rec.get('NAME') or rec.get('NAMEASCII')
            tr = rec.get('NAME_TR') or nm
            _PLACES.append(dict(name=nm, tr=tr if not bad_tr(tr) else nm, pt=tuple(sr.shape.points[0]), pop=rec.get('POP_MAX') or 0))
    return _PLACES


def place_name_in(geom):
    """Largest populated place inside geom (EN, TR) or None."""
    from shapely.geometry import Point
    best = None
    minx, miny, maxx, maxy = geom.bounds
    for p in places():
        x, y = p['pt']
        if minx <= x <= maxx and miny <= y <= maxy and (best is None or p['pop'] > best['pop']) and geom.contains(Point(x, y)):
            best = p
    return (best['name'], best['tr']) if best else None
