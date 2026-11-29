"""Shared helpers for the extended (map600) generators."""
import math, os, re, unicodedata
import numpy as np
from shapely.geometry import Polygon, MultiPolygon, LineString, MultiLineString, GeometryCollection
from shapely.ops import unary_union

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NE = '/tmp/claude-0/ne/'
NE2 = '/tmp/claude-0/ne2/'
WORK = '/tmp/claude-0/'
CLASSIC_PKL = WORK + 'provinces_step1.pkl'
UNITS_PKL = WORK + 'units600.pkl'
MAP600_PKL = WORK + 'provinces600_step1.pkl'


def slug(s):
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode()
    s = re.sub(r'[^a-zA-Z0-9]+', '_', s).strip('_').lower()
    return s or 'x'


def km2(geom):
    c = geom.centroid
    return geom.area * 111.32 * 111.32 * math.cos(math.radians(c.y))


def polys(g):
    if g.is_empty:
        return []
    if isinstance(g, Polygon):
        return [g]
    if isinstance(g, (MultiPolygon, GeometryCollection)):
        out = []
        for x in g.geoms:
            out += polys(x)
        return out
    return []


def lines(g):
    if g.is_empty:
        return []
    if isinstance(g, LineString):
        return [g]
    if isinstance(g, (MultiLineString, GeometryCollection)):
        out = []
        for x in g.geoms:
            out += lines(x)
        return out
    return []


def hav_km(lon1, lat1, lon2, lat2):
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dl = math.radians(lon2 - lon1)
    a = math.sin((p2 - p1) / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 6371.0 * 2 * math.asin(math.sqrt(a))


def cos_lat(y):
    return math.cos(math.radians(y))


def kmeans(items, k, iters=40):
    """Deterministic area-weighted k-means on (cx, cy, w) items; returns index groups."""
    n = len(items)
    if k >= n:
        return [[i] for i in range(n)]
    P = np.array([[it['cx'] * cos_lat(it['cy']), it['cy']] for it in items])
    W = np.array([max(it['area'], 1.0) for it in items])
    idx = [int(np.argmax(W))]
    while len(idx) < k:
        d = np.min(((P[:, None, :] - P[idx][None, :, :]) ** 2).sum(-1), axis=1) * np.sqrt(W)
        idx.append(int(np.argmax(d)))
    C = P[idx].copy()
    for _ in range(iters):
        lab = ((P[:, None, :] - C[None, :, :]) ** 2).sum(-1).argmin(1)
        newC = C.copy()
        for j in range(k):
            m = lab == j
            if m.any():
                newC[j] = (P[m] * W[m, None]).sum(0) / W[m].sum()
        if np.allclose(newC, C):
            break
        C = newC
    lab = ((P[:, None, :] - C[None, :, :]) ** 2).sum(-1).argmin(1)
    return [[i for i in range(n) if lab[i] == j] for j in range(k) if (lab == j).any()]


from shapely.geometry import Point, MultiPoint
from shapely.ops import voronoi_diagram


def voronoi_cut(geom, seeds):
    """Split a polygon between seed points (lon/lat) with the Voronoi cells of the seeds."""
    k = cos_lat(geom.centroid.y)
    pts = MultiPoint([(x * k, y) for x, y in seeds])
    env = Polygon([(-400, -100), (400, -100), (400, 100), (-400, 100)])
    cells = list(voronoi_diagram(pts, envelope=env).geoms)
    out = {}
    for i, (x, y) in enumerate(seeds):
        p = Point(x * k, y)
        cell = min(cells, key=lambda c: 0 if c.contains(p) else c.distance(p))
        cell_ll = Polygon([(cx / k, cy) for cx, cy in cell.exterior.coords])
        part = geom.intersection(cell_ll)
        if not part.is_empty:
            out[i] = part
    return out


def snap_simplify(geoms, tol=0.035):
    """Same recipe as gen_map_step2: drop holes/slivers, snap to 0.0005 deg, coverage-simplify (shared borders stay
    identical), drop holes/slivers again. Input/Output: lists of shapely geometries."""
    import shapely
    from shapely.geometry import Polygon, MultiPolygon
    from shapely.ops import unary_union
    snapped = []
    for g in geoms:
        if not g.is_valid:
            g = g.buffer(0)
        parts = [Polygon(pg.exterior) for pg in polys(g) if pg.area > 1e-5]
        g = unary_union(parts) if parts else g
        snapped.append(shapely.set_precision(g, 0.0005))
    simp = shapely.coverage_simplify(np.array(snapped, dtype=object), tol)
    out = []
    for g in simp:
        parts = [Polygon(pg.exterior) for pg in polys(g) if pg.area > 2e-4]
        if not parts:
            parts = [Polygon(pg.exterior) for pg in polys(g)]
        out.append(MultiPolygon(parts) if len(parts) > 1 else parts[0])
    return out


def shared_border(ga, gb):
    """Border lines of ga that lie against gb (same recipe as step 2)."""
    return lines(ga.boundary.intersection(gb.buffer(0.02)))


def wrapped_centroid(g):
    """Centroid that is correct for geometries crossing the antimeridian (parts at -180..-170 and 170..180)."""
    from shapely.affinity import translate
    b = g.bounds
    if b[2] - b[0] <= 340:
        return g.centroid
    parts = [translate(p, xoff=360) if p.centroid.x < 0 else p for p in polys(g)]
    cen = unary_union(parts).centroid
    x = cen.x - 360 if cen.x > 180 else cen.x
    return Point(x, cen.y)
