#!/usr/bin/env python3
"""IMPERIUM v2.1 icon refresh: terrain, resource and technology-branch icons redrawn as one family
(same 64px white-on-transparent rules; each uses a solid mass + a 4px stroke accent and a shared ground line).
Overrides the ids of gen_icons.py (ids unchanged) and rewrites all SVGs.   Run: python3 tools/assets/gen_icons_v3.py"""
import gen_icons as g
from gen_icons import circle, dot, ellipse, line, path, poly, rect


def ic(name):
    def deco(fn):
        g.ICONS[name] = fn
        return fn
    return deco


GROUND = line((6, 54), (58, 54))


@ic("terrain_plains")
def _():
    return [GROUND, circle(44, 20, 8, True), path("M6 44 Q20 36 34 44 T58 44"), line((16, 54), (16, 40)), line((30, 54), (30, 38))]


@ic("terrain_hills")
def _():
    return [GROUND, path("M6 54 Q20 18 34 54 Z", True), path("M26 54 Q42 26 58 54 Z", True)]


@ic("terrain_mountains")
def _():
    return [GROUND, poly([(6, 54), (24, 22), (34, 38), (44, 12), (60, 54)], True, True), line((38, 24), (44, 32), (50, 24))]


@ic("terrain_forest")
def _():
    return [GROUND, poly([(20, 52), (20, 44), (8, 44), (20, 26), (12, 26), (20, 10), (28, 26), (20, 26), (32, 44), (20, 44)], True, True),
            poly([(46, 52), (46, 46), (36, 46), (46, 30), (38, 30), (46, 18), (54, 30), (46, 30), (56, 46), (46, 46)], True, True)]


@ic("terrain_desert")
def _():
    return [GROUND, path("M6 54 Q18 34 30 48 Q40 38 58 54 Z", True), circle(48, 18, 7, True), line((10, 20), (20, 20))]


@ic("terrain_jungle")
def _():
    return [GROUND, line((30, 54), (32, 24)), path("M32 24 Q18 8 6 24 Q20 20 32 24 Z", True), path("M32 24 Q46 8 58 24 Q44 20 32 24 Z", True), path("M32 28 Q22 30 14 42 Q26 36 32 28 Z", True), path("M32 28 Q42 30 50 42 Q38 36 32 28 Z", True)]


@ic("terrain_marsh")
def _():
    return [path("M6 52 Q14 46 22 52 T38 52 T58 52"), path("M6 58 Q14 52 22 58 T38 58 T58 58"), line((20, 46), (20, 22)), ellipse(20, 20, 3, 7, True), line((34, 46), (34, 14)), ellipse(34, 12, 3, 7, True), line((46, 46), (46, 26)), ellipse(46, 24, 3, 7, True)]


@ic("terrain_steppe")
def _():
    return [GROUND, path("M8 52 Q32 14 56 52 Z", True), line((32, 52), (32, 38)), line((20, 52), (24, 44)), line((44, 52), (40, 44))]


@ic("terrain_arctic")
def _():
    return [GROUND, poly([(8, 54), (22, 26), (34, 54)], True, True), poly([(28, 54), (42, 16), (58, 54)], True, True), line((36, 30), (42, 24), (48, 30))]


@ic("gold")
def _():
    return [circle(32, 32, 24), circle(32, 32, 15), line((32, 22), (32, 42)), line((26, 28), (38, 28)), line((26, 36), (38, 36))]


@ic("food")
def _():
    e = [line((32, 58), (32, 16))]
    for y in (46, 34, 22):
        e += [g.leaf(32, y, -125, 15, 6, True), g.leaf(32, y, -55, 15, 6, True)]
    e.append(g.leaf(32, 18, -90, 14, 6, True))
    return e


@ic("iron")
def _():
    return [poly([(18, 18), (52, 18), (58, 30), (12, 30)]), poly([(14, 34), (56, 34), (50, 42), (20, 42)]), poly([(22, 46), (48, 46), (46, 56), (24, 56)])]


@ic("wood")
def _():
    return [poly([(8, 20), (44, 20), (44, 44), (8, 44)]), ellipse(44, 32, 8, 12), ellipse(44, 32, 3, 5, True), line((8, 28), (36, 28)), line((8, 36), (36, 36))]


@ic("stone")
def _():
    return [poly([(8, 50), (10, 32), (22, 18), (40, 16), (54, 28), (56, 50)], True, True), line((22, 18), (28, 34), (54, 28)), line((28, 34), (26, 50))]


@ic("coal")
def _():
    return [poly([(8, 42), (16, 22), (34, 14), (48, 26), (46, 46), (24, 52)], True, True), poly([(40, 52), (46, 44), (58, 46), (56, 56), (46, 58)], True, True)]


@ic("luxury")
def _():
    return [poly([(18, 12), (46, 12), (58, 26), (32, 56), (6, 26)]), line((6, 26), (58, 26)), line((22, 26), (32, 56), (42, 26)), line((22, 26), (28, 12)), line((42, 26), (36, 12))]


@ic("t_military")
def _():
    return g.sword((12, 52), (50, 14), 10, 14) + [line((8, 58), (56, 58))]


@ic("t_economic")
def _():
    return [rect(10, 38, 10, 16, 0, True), rect(27, 28, 10, 26, 0, True), rect(44, 16, 10, 38, 0, True), line((6, 58), (58, 58))]


@ic("t_administration")
def _():
    return [poly([(12, 56), (12, 22), (32, 8), (52, 22), (52, 56)]), rect(24, 34, 16, 22, 0), line((12, 30), (52, 30))]


@ic("t_society")
def _():
    return [path("M8 14 Q20 8 32 16 Q44 8 56 14 V52 Q44 46 32 54 Q20 46 8 52 Z"), line((32, 16), (32, 54))]


if __name__ == "__main__":
    g.main()
