"""Flag library kit: registry + op helpers. Specs are rendered by scripts/ui/flag_paint.gd (see docs/FLAGS.md)."""
import math

FLAGS = {}


def F(fid, kind, name, ops, note, conf="high", ar=1.5, shape="rect"):
    assert fid not in FLAGS, fid
    assert kind in ("historical", "heraldic_approx", "generic")
    FLAGS[fid] = dict(kind=kind, name=name, ar=ar, shape=shape, ops=ops, note=note, conf=conf)


def quarters(tl, tr, bl, br):
    return [["region", 0, 0, .5, .5, tl], ["region", .5, 0, 1, .5, tr], ["region", 0, .5, .5, 1, bl], ["region", .5, .5, 1, 1, br]]


def hbars(*cols):
    return [["h", *cols]]


def vbars(*cols):
    return [["v", *cols]]


def alt(a, b, n):
    return [a if i % 2 == 0 else b for i in range(n)]


def lis3(c="or", y0=0.3, y1=0.72, h=0.4):
    return [["ch", "fleur", 0.3, y0, h, c], ["ch", "fleur", 0.7, y0, h, c], ["ch", "fleur", 0.5, y1, h, c]]


def three(name, col, h=0.34, b=None):
    return [["ch", name, 0.5, y, h, col] + ([b] if b else []) for y in (0.2, 0.5, 0.8)]


def rot_rect(cx, cy, length, thick, ang_deg, ar):
    """Polygon op coords (u,v) of a rotated rectangle given in H-units (cx,cy are fractions)."""
    a = math.radians(ang_deg)
    ux, uy = math.cos(a), math.sin(a)
    X, Y = cx * ar, cy
    pts = []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        dx = sx * length / 2
        dy = sy * thick / 2
        px = X + dx * ux - dy * uy
        py = Y + dx * uy + dy * ux
        pts += [round(px / ar, 4), round(py, 4)]
    return pts


def raguly_saltire(col, ar=1.5, thick=0.12):
    ops = []
    for ang in (45, -45):
        ops.append(["poly", col, rot_rect(0.5, 0.5, 2.6, thick, ang, ar)])
        for k in range(-5, 6):
            off = k * 0.27
            ca, sa = math.cos(math.radians(ang)), math.sin(math.radians(ang))
            cx = (0.5 * ar + off * ca) / ar
            cy = 0.5 + off * sa
            side = 1 if k % 2 == 0 else -1
            nx, ny = -sa * side * thick * 0.55, ca * side * thick * 0.55
            ops.append(["poly", col, rot_rect(cx + nx / ar, cy + ny, thick * 0.9, thick * 0.55, ang + 90, ar)])
    return ops


def us_canton(n_stars, ring=False, w=0.4, h=0.5385, c="azure"):
    stars = []
    if ring:
        for i in range(13):
            a = -math.pi / 2 + 2 * math.pi * i / 13
            stars.append(["ch", "star5", round(0.5 + 0.34 * math.cos(a) * 0.75, 3), round(0.5 + 0.34 * math.sin(a), 3), 0.14, "argent"])
    else:
        rows = {15: [5, 5, 5], 37: [6, 5, 6, 5, 6, 5, 4], 45: [6, 5, 6, 5, 6, 5, 6, 5, 1]}[n_stars]
        if n_stars == 45:
            rows = [6, 5, 6, 5, 6, 5, 6, 5]
        nr = len(rows)
        for ri, n in enumerate(rows):
            y = (ri + 0.5) / nr
            for i in range(n):
                x = (i + 0.5) / n if n == max(rows) else (i + 1) / (n + 1)
                stars.append(["ch", "star5", round(x, 3), round(y, 3), round(0.7 / nr, 3), "argent"])
    return ["region", 0, 0, w, h, [["f", c]] + stars]
