#!/usr/bin/env python3
"""IMPERIUM v2.2 icon redesign (workstream M): ALL building icons (b_<id>, 31 base + 18 modern) and ALL unit-class icons (unit_<class>) in one coherent
"landmark" style. Original geometry, no third-party artwork.

Style rules (shared with the terrain / resource / tech icons of gen_icons_v3.py)
  * 64x64 viewBox, pure white #ffffff on transparent (tinted in engine), ~6 px padding, one concept per icon.
  * SOLID silhouette for the main mass with NEGATIVE-SPACE cut-outs (fill-rule evenodd) for doors, windows and details; every cut-out is at least
    4 px wide so it still reads at 24-28 px. A slight 1.2 px rounded edge softens corners.
  * 4 px round-capped strokes only for thin structure (masts, rails, cranes, strings); fine detail strokes are 2.5 px.
  * Buildings stand on the shared ground line y=54 (x 6..58) where it helps; units are drawn without ground.
  * Each id has a distinct outer silhouette (checked on the contact sheet, tests/ui_icon_gallery.tscn).

Run (after gen_icons.py / gen_icons_ext.py / gen_icons_v3.py):  python3 tools/assets/gen_icons_m.py
"""
import math
import os

import gen_icons as g
from gen_icons import f, polar

ICONS = {}


def icon(*names):
    def deco(fn):
        for n in names:
            ICONS[n] = fn
        return fn
    return deco


# --------------------------------------------------------------------------- sub-path helpers (used inside S())
def P(*p):
    """closed polygon sub-path"""
    return "M" + " L".join(f"{f(x)} {f(y)}" for x, y in p) + " Z"


def R(x, y, w, h):
    return P((x, y), (x + w, y), (x + w, y + h), (x, y + h))


def C(cx, cy, r):
    return f"M{f(cx - r)} {f(cy)} a{f(r)} {f(r)} 0 1 0 {f(2 * r)} 0 a{f(r)} {f(r)} 0 1 0 {f(-2 * r)} 0 Z"


def ARCH(x0, x1, ybase, ytop):
    """doorway: rectangle with semicircular head"""
    r = (x1 - x0) / 2
    return f"M{f(x0)} {f(ybase)} V{f(ytop + r)} A{f(r)} {f(r)} 0 0 1 {f(x1)} {f(ytop + r)} V{f(ybase)} Z"


def rot(pts, cx, cy, deg):
    a = math.radians(deg)
    ca, sa = math.cos(a), math.sin(a)
    return [(cx + (x - cx) * ca - (y - cy) * sa, cy + (x - cx) * sa + (y - cy) * ca) for x, y in pts]


def S(*subs, w=1.2):
    """solid shape: first sub-path is the outline, the following ones are cut-outs (evenodd)"""
    return f'<path d="{" ".join(subs)}" fill="#ffffff" fill-rule="evenodd" stroke-width="{w}"/>'


def L(*p, w=None):
    """stroke polyline (4 px by default)"""
    e = g.line(*zip(p[0::2], p[1::2]))
    return e.replace("/>", f' stroke-width="{w}"/>') if w else e


def ST(d, w=None):
    e = f'<path d="{d}"/>'
    return e.replace("/>", f' stroke-width="{w}"/>') if w else e


def D(cx, cy, r):
    """solid dot"""
    return f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}" fill="#ffffff" stroke-width="1"/>'


GROUND = g.line((6, 54), (58, 54))
GROUND_S = g.line((6, 55), (58, 55)).replace("/>", ' stroke-width="3"/>')


def gearpts(cx, cy, ro, ri, n):
    step = 360 / n
    out = []
    for i in range(n):
        a = i * step
        out += [polar(cx, cy, ri, a - step * 0.30), polar(cx, cy, ro, a - step * 0.16), polar(cx, cy, ro, a + step * 0.16), polar(cx, cy, ri, a + step * 0.30)]
    return out


def merlons(x0, x1, ytop, h, n, base):
    """crenellated wall top from x0 to x1: returns polygon points (clockwise from bottom-left)"""
    w = (x1 - x0) / (2 * n - 1)
    pts = [(x0, base)]
    for i in range(n):
        a = x0 + 2 * i * w
        pts += [(a, ytop), (a + w, ytop)]
        if i < n - 1:
            pts += [(a + w, ytop + h), (a + 2 * w, ytop + h)]
    pts += [(x1, base)]
    return pts


# =========================================================================== BUILDINGS (base 31)
@icon("b_farm")
def _():
    return [S(P((8, 54), (8, 32), (32, 14), (56, 32), (56, 54)), P((24, 54), (24, 40), (40, 40), (40, 54)), R(27, 25, 10, 6)), GROUND]


@icon("b_market")
def _():
    awn = P((6, 14), (58, 14), (62, 30), (2, 30))
    return [S(awn, P((12, 14), (18, 14), (16, 30), (9, 30)), P((26, 14), (32, 14), (32, 30), (25, 30)), P((40, 14), (46, 14), (47, 30), (40, 30))),
            L(12, 32, 12, 54), L(52, 32, 52, 54), S(R(8, 42, 48, 7)), GROUND]


@icon("b_workshop")
def _():
    anvil = P((4, 22), (50, 22), (60, 22), (54, 32), (42, 34), (40, 44), (50, 48), (50, 54), (14, 54), (14, 48), (24, 44), (22, 34), (10, 32))
    return [S(anvil, R(46, 25, 7, 3)), L(26, 10, 38, 10), L(32, 10, 32, 18, w=3)]


@icon("b_mine")
def _():
    return [S(P((6, 54), (22, 20), (32, 32), (42, 12), (60, 54)), ARCH(24, 42, 54, 32)), L(10, 24, 18, 14, w=3), GROUND]


@icon("b_sawmill")
def _():
    return [S(C(24, 38, 18), C(24, 38, 12)), D(24, 38, 5.5), L(38, 56, 54, 12, w=4), S(P((44, 6), (58, 4), (60, 14), (50, 22), (46, 14))), GROUND]


@icon("b_port")
def _():
    return [ST("M32 14 V54"), g.circle(32, 11, 4), L(20, 24, 44, 24), ST("M10 38 Q14 52 32 54 Q50 52 54 38"), g.poly([(6, 42), (10, 36), (16, 42)], True, True),
            g.poly([(58, 42), (54, 36), (48, 42)], True, True)]


@icon("b_trading_center")
def _():
    return [L(32, 10, 32, 50), L(10, 18, 54, 18), L(24, 54, 40, 54),
            S(P((6, 28), (22, 28), (20, 38), (14, 41), (8, 38))), S(P((42, 28), (58, 28), (56, 38), (50, 41), (44, 38))),
            L(14, 18, 14, 28, w=2.5), L(50, 18, 50, 28, w=2.5)]


@icon("b_barracks")
def _():
    return [S(P((4, 30), (32, 16), (60, 30), (60, 34), (56, 34), (56, 54), (8, 54), (8, 34), (4, 34)), ARCH(14, 26, 54, 38), ARCH(38, 50, 54, 38)),
            L(32, 16, 32, 5, w=3), S(P((32, 5), (46, 9), (32, 13))), GROUND]


@icon("b_fort")
def _():
    wall = merlons(6, 58, 16, 7, 5, 54)
    return [S(P(*wall), ARCH(24, 40, 54, 36), R(14, 30, 4, 8), R(46, 30, 4, 8)), GROUND]


@icon("b_arsenal")
def _():
    balls = [(18, 46), (32, 46), (46, 46), (25, 33), (39, 33), (32, 20)]
    return [D(x, y, 7) for x, y in balls] + [S(R(6, 52, 52, 4))]


@icon("b_military_academy")
def _():
    blade = P((32, 4), (36, 10), (36, 34), (32, 38), (28, 34), (28, 10))
    return [S(blade, R(31, 12, 2, 16)), S(R(20, 36, 24, 5)), S(R(29.5, 41, 5, 9)), D(32, 52, 3.5),
            S(P((6, 50), (6, 40), (18, 42), (18, 52))), S(P((58, 50), (58, 40), (46, 42), (46, 52)))]


@icon("b_government_office")
def _():
    out = [S(P((4, 24), (32, 8), (60, 24)), P((20, 20), (44, 20), (32, 14))), S(R(6, 25, 52, 4))]
    for x in (10, 22, 34, 46):
        out.append(S(R(x, 31, 8, 17)))
    out.append(S(R(4, 49, 56, 5)))
    return out


@icon("b_court")
def _():
    head = rot([(12, 14), (36, 14), (36, 28), (12, 28)], 24, 21, -35)
    handle = rot([(34, 19), (58, 19), (58, 24), (34, 24)], 24, 21, -35)
    return [S(P(*head)), S(P(*handle)), S(R(10, 48, 30, 6), R(14, 50, 22, 2)), D(50, 48, 0.1)]


@icon("b_tax_office")
def _():
    return [S(P((20, 16), (28, 8), (36, 8), (44, 16), (38, 22), (46, 30), (52, 42), (48, 52), (36, 56), (28, 56), (16, 52), (12, 42), (18, 30), (26, 22)),
             C(32, 40, 9)), D(32, 40, 4)]


@icon("b_admin_center")
def _():
    dome = "M16 32 A16 16 0 0 1 48 32 Z"
    return [S(dome), L(32, 10, 32, 4, w=3), S(R(26, 32, 12, 6)), S(R(6, 38, 52, 16), ARCH(27, 37, 54, 42), R(12, 43, 5, 6), R(47, 43, 5, 6), R(21.5, 43, 0.01, 0.01))]


@icon("b_road")
def _():
    return [S(P((25, 8), (39, 8), (60, 54), (4, 54)), P((30.5, 12), (33.5, 12), (34.5, 20), (29.5, 20)), P((29, 27), (35, 27), (36.5, 38), (27.5, 38)), P((27, 45), (37, 45), (39, 53), (25, 53)))]


@icon("b_bridge")
def _():
    return [S(P((4, 20), (60, 20), (60, 54), (4, 54)), "M12 54 V44 A8 8 0 0 1 28 44 V54 Z", "M36 54 V44 A8 8 0 0 1 52 44 V54 Z", R(10, 25, 44, 3)),
            S(P((4, 16), (60, 16), (60, 20), (4, 20)))]


@icon("b_canal")
def _():
    return [S(P((4, 20), (20, 20), (26, 54), (4, 54))), S(P((60, 20), (44, 20), (38, 54), (60, 54))),
            ST("M28 28 Q32 24 36 28", w=3), ST("M27 38 Q32 34 37 38", w=3), ST("M26 48 Q32 44 38 48", w=3), L(4, 14, 24, 14), L(40, 14, 60, 14)]


@icon("b_railway")
def _():
    return [L(22, 6, 6, 56), L(42, 6, 58, 56), L(19, 16, 45, 16, w=3), L(15, 28, 49, 28, w=3), L(11, 41, 53, 41, w=3), L(7, 54, 57, 54, w=3)]


@icon("b_university")
def _():
    return [S(P((2, 24), (32, 8), (62, 24), (32, 40)), P((32, 15), (46, 24), (32, 32), (18, 24))), S(P((14, 34), (32, 44), (50, 34), (50, 46), (32, 54), (14, 46))),
            L(58, 26, 58, 44, w=3), D(58, 46, 3)]


@icon("b_hospital")
def _():
    return [S(R(6, 16, 52, 38), P((26, 24), (38, 24), (38, 31), (45, 31), (45, 43), (38, 43), (38, 50), (26, 50), (26, 43), (19, 43), (19, 31), (26, 31))), GROUND]


@icon("b_cultural_institution")
def _():
    return [ST("M14 10 Q8 32 20 46 Q30 54 40 50"), ST("M50 10 Q56 32 44 46"), L(14, 10, 50, 10), L(24, 14, 24, 44, w=2.5), L(32, 14, 32, 48, w=2.5), L(40, 14, 40, 46, w=2.5),
            L(28, 56, 52, 56)]


@icon("b_religious_building")
def _():
    return [S(P((32, 4), (44, 24), (44, 54), (20, 54), (20, 24)), "M26 54 V38 A6 6 0 0 1 38 38 V54 Z", R(30, 22, 4, 7)), S(P((6, 54), (6, 36), (18, 46), (18, 54))), S(P((58, 54), (58, 36), (46, 46), (46, 54)))]


# =========================================================================== BUILDINGS (v2.1 era, 8)
@icon("b_granary")
def _():
    return [S("M16 24 A16 10 0 0 1 48 24 V54 H16 Z", R(19, 32, 26, 3), R(19, 41, 26, 3), ARCH(28, 36, 54, 46)), L(32, 6, 32, 12, w=3)]


@icon("b_bank")
def _():
    return [S(P((6, 12), (58, 12), (58, 54), (6, 54)), C(32, 33, 15)), S(C(32, 33, 9), C(32, 33, 3)), L(32, 20, 32, 46, w=2.5), L(18, 33, 46, 33, w=2.5),
            S(R(10, 54, 6, 2)), D(12, 56, 0.1)]


@icon("b_stock_exchange")
def _():
    return [S(R(8, 36, 10, 18)), S(R(25, 28, 10, 26)), S(R(42, 20, 10, 34)), L(8, 22, 24, 12, 34, 20, 56, 6, w=3), g.poly([(56, 6), (56, 16), (46, 8)], True, True), GROUND]


@icon("b_factory")
def _():
    saw = P((6, 54), (6, 34), (22, 24), (22, 34), (38, 24), (38, 54))
    return [S(saw, R(11, 40, 6, 6), R(27, 40, 6, 6)), S(R(44, 12, 10, 42), R(46.5, 40, 5, 6)), S(R(40, 38, 4, 16)), ST("M44 8 Q48 2 54 6", w=3), GROUND_S]


@icon("b_post_office")
def _():
    return [S(R(6, 14, 52, 36), P((6, 20), (32, 40), (58, 20), (58, 27), (32, 47), (6, 27)))]


@icon("b_intelligence_office")
def _():
    return [S("M3 32 Q32 6 61 32 Q32 58 3 32 Z", C(32, 32, 12)), S(C(32, 32, 6)), L(8, 54, 56, 54, w=3)]


@icon("b_shipyard")
def _():
    hull = P((6, 38), (58, 38), (48, 52), (14, 52))
    return [S(hull, R(16, 41, 3, 8), R(25, 41, 3, 8), R(34, 41, 3, 8), R(43, 41, 3, 8)), L(50, 38, 50, 8, 52, 8, 52, 8), L(50, 8, 28, 8), L(30, 8, 30, 22, w=3), L(24, 56, 52, 56, w=3)]


@icon("b_gendarmerie")
def _():
    st = g.star(32, 30, 11, 5)
    return [S(P((32, 5), (55, 13), (55, 34), (32, 58), (9, 34), (9, 13)), P(*st))]


# =========================================================================== BUILDINGS (modern, 18)
@icon("b_power_plant")
def _():
    tower = "M14 54 Q27 36 21 12 H43 Q37 36 50 54 Z"
    bolt = P((34, 22), (24, 38), (31, 38), (28, 50), (40, 33), (33, 33), (36, 22))
    return [S(tower, bolt), ST("M24 7 Q27 2 31 6", w=3), ST("M34 7 Q37 2 41 6", w=3)]


@icon("b_oil_refinery")
def _():
    return [S("M8 54 V26 A6 6 0 0 1 20 26 V54 Z", R(11, 34, 6, 3), R(11, 42, 6, 3)), S("M24 54 V34 A6 6 0 0 1 36 34 V54 Z", R(27, 42, 6, 3)), L(14, 20, 14, 14, w=3), L(30, 28, 30, 22, w=3),
            L(36, 46, 46, 46), L(48, 54, 48, 18), S("M48 4 Q58 12 52 20 Q48 24 44 20 Q42 14 48 4 Z", C(48, 16, 0.01)), GROUND_S]


@icon("b_highway")
def _():
    return [S(R(4, 24, 56, 7)), S(R(10, 31, 6, 23)), S(R(48, 31, 6, 23)), S(P((24, 24), (24, 16), (30, 11), (44, 11), (50, 16), (50, 24)), P((28, 16), (32, 13), (36, 13), (36, 20), (28, 20)), P((39, 13), (45, 13), (46, 17), (46, 20), (39, 20))),
            L(20, 44, 26, 44, w=3), L(30, 44, 36, 44, w=3), L(40, 44, 46, 44, w=3), GROUND_S]


@icon("b_airport")
def _():
    return [S(P((14, 12), (50, 12), (46, 24), (18, 24)), R(20, 15, 24, 4)), L(32, 12, 32, 5, w=3), S(P((27, 24), (37, 24), (40, 52), (24, 52))), S(R(20, 50, 24, 4)), L(4, 58, 14, 58, w=3), L(22, 58, 32, 58, w=3), L(40, 58, 50, 58, w=3), L(56, 58, 60, 58, w=3)]


@icon("b_container_port")
def _():
    out = [S(R(6, 38, 24, 14), R(11, 41, 2.5, 8), R(17, 41, 2.5, 8), R(23, 41, 2.5, 8)), S(R(8, 24, 20, 13), R(12, 27, 2.5, 7), R(18, 27, 2.5, 7), R(24, 27, 2.5, 7)),
           L(48, 54, 48, 6), L(30, 8, 58, 8), L(38, 8, 38, 18, w=3), S(R(33, 18, 10, 8)), L(4, 56, 60, 56, w=3)]
    return out


@icon("b_telecom_hub")
def _():
    return [L(20, 56, 32, 16, 44, 56), L(24, 42, 40, 42, w=3), L(27, 30, 37, 30, w=3), L(24, 42, 37, 30, w=2.5), L(40, 42, 27, 30, w=2.5), D(32, 13, 4),
            ST("M20 14 Q16 8 20 3", w=3), ST("M44 14 Q48 8 44 3", w=3), L(8, 56, 56, 56, w=3)]


@icon("b_internet_exchange")
def _():
    nodes = [(32, 10), (54, 32), (32, 54), (10, 32)]
    out = [L(32, 32, x, y, w=3) for x, y in nodes]
    out += [D(x, y, 6) for x, y in nodes]
    out += [S(C(32, 32, 10), C(32, 32, 4))]
    return out


@icon("b_financial_district")
def _():
    def win(x, y0, rows):
        return [R(x, y0 + 7 * i, 3, 3) for i in range(rows)] + [R(x + 6, y0 + 7 * i, 3, 3) for i in range(rows)]
    return [S(R(5, 26, 17, 28), *win(8, 30, 3)), S(R(24, 12, 17, 42), *win(27, 17, 5)), S(R(43, 22, 16, 32), *win(46, 27, 3)), L(32, 12, 32, 5, w=3), GROUND_S]


@icon("b_research_lab")
def _():
    flask = P((26, 6), (38, 6), (38, 8), (35, 10), (35, 26), (54, 52), (50, 57), (14, 57), (10, 52), (29, 26), (29, 10), (26, 8))
    return [S(flask, P((20, 46), (44, 46), (47, 52), (17, 52)), C(34, 33, 2.4)), L(24, 6, 40, 6, w=3)]


@icon("b_tech_park")
def _():
    out = [S(R(16, 16, 32, 32), R(23, 23, 18, 18)), D(32, 32, 5)]
    for t in (22, 32, 42):
        out += [L(t, 6, t, 14, w=3), L(t, 50, t, 58, w=3), L(6, t, 14, t, w=3), L(50, t, 58, t, w=3)]
    return out


@icon("b_mechanised_base")
def _():
    hull = P((16, 46), (16, 40), (24, 38), (28, 31), (40, 31), (42, 38), (48, 38), (48, 46))
    return [S("M4 54 V34 A28 20 0 0 1 60 34 V54 Z", hull, R(40, 34, 14, 2.5), R(16, 47, 32, 3)), GROUND_S]


@icon("b_air_base")
def _():
    jet = P((32, 4), (36, 20), (58, 40), (58, 46), (38, 40), (37, 50), (44, 56), (44, 60), (32, 57), (20, 60), (20, 56), (27, 50), (26, 40), (6, 46), (6, 40), (28, 20))
    return [S(jet, R(30, 14, 4, 8))]


@icon("b_missile_defense")
def _():
    dish = "M10 14 Q8 40 36 44 Q40 22 10 14 Z"
    return [S(dish), L(24, 26, 44, 12, w=3), D(46, 10, 3.5), L(30, 44, 30, 54, w=4), L(18, 54, 42, 54, w=4), ST("M46 28 Q54 28 56 20", w=3), ST("M46 38 Q60 38 60 22", w=3)]


@icon("b_nuclear_plant")
def _():
    out = []
    for k in range(3):
        a0 = -90 + 120 * k - 30
        p = [polar(32, 32, 8.5, a0), polar(32, 32, 24, a0), polar(32, 32, 24, a0 + 60), polar(32, 32, 8.5, a0 + 60)]
        r1, r2 = 24, 8.5
        d = (f"M{f(p[0][0])} {f(p[0][1])} L{f(p[1][0])} {f(p[1][1])} A{r1} {r1} 0 0 1 {f(p[2][0])} {f(p[2][1])} "
             f"L{f(p[3][0])} {f(p[3][1])} A{r2} {r2} 0 0 0 {f(p[0][0])} {f(p[0][1])} Z")
        out.append(S(d))
    out.append(D(32, 32, 4.5))
    return out


@icon("b_modern_hospital")
def _():
    win = []
    for y in (26, 33, 40):
        win += [R(23, y, 4, 3), R(30, y, 4, 3), R(37, y, 4, 3)]
    cross = P((29, 11), (35, 11), (35, 15), (39, 15), (39, 21), (35, 21), (35, 25), (29, 25), (29, 21), (25, 21), (25, 15), (29, 15))
    return [S(R(20, 8, 24, 46), *win, cross),
            S(R(6, 34, 14, 20), R(10, 38, 6, 4)), S(R(44, 34, 14, 20), R(48, 38, 6, 4)), GROUND_S]


@icon("b_university_campus")
def _():
    return [S(P((32, 4), (40, 14), (40, 28), (24, 28), (24, 14)), C(32, 19, 4)), S(R(22, 28, 20, 26), ARCH(28, 36, 54, 40)), S(R(4, 36, 16, 18), R(8, 40, 3, 5), R(13, 40, 3, 5)),
            S(R(44, 36, 16, 18), R(48, 40, 3, 5), R(53, 40, 3, 5)), GROUND_S]


@icon("b_industrial_park")
def _():
    return [S(P(*gearpts(32, 24, 20, 15, 12)), C(32, 24, 7)), S(R(6, 46, 20, 8), R(10, 49, 3, 3)), S(R(38, 46, 20, 8), R(42, 49, 3, 3)), S(R(26, 44, 12, 10)), GROUND_S]


@icon("b_renewable_park")
def _():
    blades = [P((32, 22), (35, 22), (35, 4), (32, 6)), P((32, 22), (22, 31), (20, 28), (30, 18))]
    b2 = rot([(32, 21), (35, 21), (35, 3), (32, 5)], 32, 22, 0)
    out = []
    for a in (0, 120, 240):
        out.append(S(P(*rot([(31, 22), (34, 22), (35, 3), (32, 3)], 32, 22, a))))
    out += [D(32, 22, 4), S(P((30, 25), (34, 25), (36, 54), (28, 54)))]
    out += [D(53, 12, 5), L(53, 20, 53, 22, w=2.5), L(60, 12, 62, 12, w=2.5), L(53, 4, 53, 2, w=2.5), L(46, 12, 44, 12, w=2.5), GROUND]
    return out


# =========================================================================== UNIT CLASSES (8)
@icon("unit_infantry")
def _():
    return [D(30, 14, 8), S("M12 56 Q12 26 30 26 Q48 26 48 56 Z", R(24, 40, 12, 3)),
            L(52, 10, 52, 56), S(P((52, 4), (55, 12), (49, 12)))]


@icon("unit_heavy_infantry")
def _():
    return [S("M12 58 V32 Q12 6 32 6 Q52 6 52 32 V58 H44 V46 H20 V58 Z", R(20, 25, 24, 5), R(30, 30, 4, 10), R(24, 33, 3, 3), R(37, 33, 3, 3))]


@icon("unit_archers")
def _():
    return [ST("M16 6 Q50 32 16 58", w=4), L(16, 6, 16, 58, w=2.5), L(8, 32, 56, 32, w=3), g.poly([(60, 32), (50, 26), (50, 38)], True, True), L(10, 28, 6, 24, w=3), L(10, 36, 6, 40, w=3)]


@icon("unit_cavalry")
def _():
    head = P((14, 58), (18, 30), (22, 14), (28, 4), (33, 14), (41, 16), (50, 30), (58, 42), (58, 50), (52, 54), (44, 50), (38, 44), (34, 58))
    return [S(head, C(38, 26, 3))]


@icon("unit_heavy_cavalry")
def _():
    return [L(8, 56, 52, 8, w=4), S(P((52, 4), (60, 12), (50, 14))), S("M26 22 H54 V36 Q54 50 40 58 Q26 50 26 36 Z", R(38, 28, 4, 22), R(30, 33, 20, 4))]


@icon("unit_artillery")
def _():
    barrel = rot([(8, 22), (46, 22), (50, 28), (46, 34), (8, 34)], 28, 28, -16)
    return [S(P(*barrel)), S(C(30, 44, 14), C(30, 44, 8)), D(30, 44, 4), D(54, 48, 5), D(46, 55, 4)]


@icon("unit_engineer")
def _():
    blade = rot([(6, 24), (18, 24), (19, 10), (12, 4), (5, 10)], 12, 14, -45)
    return [L(10, 56, 46, 20), ST("M34 6 Q56 10 60 32", w=5), L(54, 56, 22, 24), S(P(*blade))]


@icon("unit_naval")
def _():
    return [S(P((6, 40), (58, 40), (50, 52), (14, 52))), L(32, 6, 32, 40), S(P((34, 8), (54, 34), (34, 34))), S(P((29, 14), (10, 34), (29, 34))), ST("M6 58 Q14 54 22 58 T38 58 T54 58", w=2.5)]


# =========================================================================== RESOURCES and TECH BRANCHES (re-cut in the same solid style)
def grain(cx, cy, deg, ln=9, wd=4.5):
    return S(P(*rot([(cx, cy - ln), (cx + wd, cy), (cx, cy + ln), (cx - wd, cy)], cx, cy, deg)))


@icon("gold")
def _():
    return [S(C(32, 32, 25), C(32, 32, 20)), S(C(32, 32, 16), P(*g.star(32, 32, 9, 4)))]


@icon("food")
def _():
    out = [L(32, 58, 32, 24)]
    for y in (44, 33, 22):
        out += [grain(23, y, -35), grain(41, y, 35)]
    return out + [grain(32, 11, 0, 8, 4)]


@icon("iron")
def _():
    def ingot(x, y, w, h):
        return S(P((x + 5, y), (x + w - 5, y), (x + w, y + h), (x, y + h)), R(x + w / 2 - 4, y + 3, 8, 3))
    return [ingot(4, 38, 28, 16), ingot(32, 38, 28, 16), ingot(18, 20, 28, 16)]


@icon("wood")
def _():
    return [S(C(19, 41, 13), C(19, 41, 8)), S(C(45, 41, 13), C(45, 41, 8)), S(C(32, 20, 13), C(32, 20, 8)), D(19, 41, 3), D(45, 41, 3), D(32, 20, 3)]


@icon("stone")
def _():
    return [S(P((6, 54), (10, 34), (24, 18), (44, 16), (58, 32), (58, 54)), P((24, 18), (31, 32), (30, 54), (27, 54), (28, 33), (22, 20)), P((31, 32), (56, 33), (55, 36), (31, 36))), GROUND_S]


@icon("coal")
def _():
    return [S(P((8, 54), (6, 40), (16, 28), (30, 32), (32, 54)), P((14, 38), (20, 34), (22, 38), (16, 42))),
            S(P((26, 54), (28, 30), (38, 16), (52, 24), (54, 54)), P((36, 28), (44, 24), (46, 30), (40, 34))), S(P((46, 54), (48, 42), (58, 40), (60, 54)))]


@icon("luxury")
def _():
    return [S(P((16, 12), (48, 12), (60, 26), (32, 58), (4, 26)), P((10, 26), (22, 26), (32, 48)), P((54, 26), (42, 26), (32, 48)), P((26, 16), (38, 16), (36, 22), (28, 22)))]


@icon("t_military")
def _():
    out = []
    for a in (40, -40):
        blade = rot([(30, 4), (34, 4), (35, 36), (32, 40), (29, 36)], 32, 32, a)
        guard = rot([(21, 38), (43, 38), (43, 42), (21, 42)], 32, 32, a)
        grip = rot([(30, 42), (34, 42), (34, 54), (30, 54)], 32, 32, a)
        out += [S(P(*blade)), S(P(*guard)), S(P(*grip))]
    return out


@icon("t_economic")
def _():
    return [S(R(8, 36, 12, 18)), S(R(26, 26, 12, 28)), S(R(44, 14, 12, 40)), GROUND_S]


@icon("t_administration")
def _():
    return [S(P((12, 4), (44, 4), (52, 12), (52, 60), (12, 60)), R(19, 14, 26, 3), R(19, 22, 26, 3), R(19, 30, 18, 3), C(38, 47, 9)), D(38, 47, 4)]


@icon("t_society")
def _():
    return [S(P((4, 12), (28, 16), (30, 52), (4, 48))), S(P((60, 12), (36, 16), (34, 52), (60, 48))), S(P((29, 18), (35, 18), (35, 54), (29, 54)))]


# --------------------------------------------------------------------------- output
def main():
    for n, fn in ICONS.items():
        els = [e for e in fn() if e]
        with open(os.path.join(g.OUT_DIR, n + ".svg"), "w", encoding="utf-8") as fh:
            fh.write(g.HEAD + "\n".join(els) + "\n" + g.TAIL)
    print(f"wrote {len(ICONS)} redesigned building and unit icons")


if __name__ == "__main__":
    main()
