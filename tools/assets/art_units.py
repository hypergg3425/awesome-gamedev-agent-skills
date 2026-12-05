"""Unit class illustrations (12 groups) as gilt roundels, reusing the achievement-badge frame. Original vector art."""
import math
from art_kit import Art, PAL, ROOT, galleon, soldier, save_png, smoke
from art_ui import badge

P = PAL["parchment"]
PD = PAL["parchment_dark"]
GL = PAL["gold_light"]
G = PAL["gold"]
INK = PAL["ink"]
BUR = PAL["burgundy_light"]
OUT = ROOT / "assets" / "illustrations" / "units"

GROUPS = {
    "spear": ["spearmen", "pikemen", "halberdiers", "swiss_pikemen", "hoplites_phalanx", "housecarls", "ashigaru"],
    "heavy_foot": ["men_at_arms", "guard_infantry", "grenadiers", "janissaries", "samurai", "tercios", "landsknechts", "streltsy"],
    "musket": ["musketeers", "line_infantry", "riflemen", "skirmishers", "sharpshooters", "jaegers", "mountain_troops"],
    "archer": ["archers", "longbowmen", "crossbowmen"],
    "light_cav": ["light_cavalry", "hussars", "lancers", "mounted_rifles", "cossacks", "dragoons", "horse_archers"],
    "heavy_cav": ["knights", "gendarmes", "cuirassiers", "mamluks", "sipahis"],
    "elephant": ["war_elephants"],
    "artillery": ["bombards", "cannons", "field_guns", "rifled_artillery", "horse_artillery", "rocket_corps"],
    "engineer": ["sappers", "field_engineers", "pontonniers"],
    "galley": ["galley", "dromon", "longship", "war_junk", "xebec"],
    "sail": ["cog", "carrack", "galleon", "fluyt", "ship_of_the_line", "frigate"],
    "steam": ["ironclad", "steam_cruiser", "steam_transport"],
    "mech": ["mechanized_infantry"],
    "tank": ["main_battle_tank"],
    "jet": ["fighter_squadron"],
    "destroyer": ["destroyer"],
    "heli": ["attack_helicopter"],
    "missile": ["missile_battery"],
    "sub": ["submarine"],
    "carrier": ["aircraft_carrier"],
}


def horse(a, x, y, s, col, rear=0.0):
    a.ellipse(x, y, 34 * s, 17 * s, col)
    a.poly([(x - 24 * s, y - 8 * s), (x - 44 * s, y - 38 * s), (x - 60 * s, y - 40 * s), (x - 64 * s, y - 30 * s), (x - 48 * s, y - 24 * s), (x - 30 * s, y + 6 * s)], col)
    a.poly([(x - 44 * s, y - 38 * s), (x - 48 * s, y - 50 * s), (x - 40 * s, y - 40 * s)], col)
    for dx, ph in ((-24, 1), (-12, -1), (14, 1), (26, -1)):
        a.line([(x + dx * s, y + 8 * s), (x + (dx + ph * 8) * s, y + 36 * s)], col, 6 * s)
    a.line([(x + 32 * s, y - 6 * s), (x + 52 * s, y + 8 * s), (x + 50 * s, y + 24 * s)], col, 5 * s)


def rider(a, x, y, s, col, lance=True, shield=None):
    a.poly([(x - 8 * s, y), (x + 8 * s, y), (x + 6 * s, y - 28 * s), (x - 6 * s, y - 28 * s)], col)
    a.circle(x, y - 36 * s, 8 * s, col)
    a.poly([(x - 9 * s, y - 38 * s), (x + 9 * s, y - 38 * s), (x + 6 * s, y - 50 * s), (x - 6 * s, y - 50 * s)], col)
    if lance:
        a.line([(x + 4 * s, y - 22 * s), (x - 46 * s, y - 60 * s)], col, 3 * s)
        a.poly([(x - 46 * s, y - 60 * s), (x - 58 * s, y - 68 * s), (x - 48 * s, y - 54 * s)], col)
    if shield:
        a.circle(x + 6 * s, y - 20 * s, 10 * s, shield)


def em_spear(a):
    for dx, c in ((-38, PD), (38, PD), (0, P)):
        soldier(a, 128 + dx, 190, 120 if dx == 0 else 100, c, pike=True, helm=True)
    a.circle(112, 150, 22, GL, INK, 1.5)
    a.circle(112, 150, 5, BUR)


def em_heavy(a):
    soldier(a, 128, 196, 130, P, pike=False, helm=True)
    a.poly([(86, 120), (130, 120), (130, 170), (108, 196), (86, 170)], GL, INK, 1.6)
    a.line([(98, 130), (118, 130)], BUR, 4)
    a.line([(108, 126), (108, 180)], BUR, 4)
    a.line([(148, 150), (178, 78)], P, 5)
    a.poly([(178, 78), (172, 66), (186, 72)], PD)
    a.line([(160, 134), (176, 138)], GL, 5)


def em_musket(a):
    soldier(a, 112, 196, 130, P, pike=False, helm=True)
    a.poly([(90, 76), (134, 76), (126, 66), (98, 66)], P)
    a.line([(86, 148), (198, 100)], PD, 5)
    a.line([(150, 130), (176, 118)], GL, 5)
    a.poly([(196, 96), (206, 96), (206, 104), (196, 104)], GL)
    smoke(a, 214, 92, 30, 18, P, 110, 3)


def em_archer(a):
    soldier(a, 100, 196, 130, P, pike=False, helm=False)
    pts = [(150 + 40 * math.sin(t), 160 - 90 * math.cos(t) * 1.0) for t in [i * math.pi / 14 - math.pi / 2 for i in range(15)]]
    pts = [(150 + 38 * math.cos(t * 0.9) * 0 + 26 * math.sin(t), 120 + 54 * t / 1.57) for t in [i * 3.14 / 14 - 1.57 for i in range(15)]]
    a.line(pts, GL, 5)
    a.line([pts[0], pts[-1]], P, 1.6)
    a.line([(108, 128), (186, 120)], PD, 2.4)
    a.poly([(186, 120), (172, 114), (172, 126)], P)


def em_lightcav(a):
    horse(a, 138, 170, 1.4, PD)
    rider(a, 128, 160, 1.3, P)
    a.poly([(100, 106), (120, 92), (116, 112)], BUR)


def em_heavycav(a):
    horse(a, 138, 172, 1.45, PD)
    a.poly([(112, 150), (170, 150), (172, 178), (112, 182)], GL, INK, 1.4)
    a.line([(120, 160), (166, 160)], BUR, 3)
    rider(a, 130, 164, 1.4, P, True, GL)


def em_elephant(a):
    a.ellipse(138, 150, 56, 38, PD)
    a.poly([(88, 128), (62, 140), (50, 170), (54, 198), (66, 200), (70, 172), (84, 160)], PD)
    a.line([(60, 150), (36, 168)], P, 5)
    for dx in (-30, -8, 28, 50):
        a.poly([(138 + dx - 8, 170), (138 + dx + 8, 170), (138 + dx + 7, 206), (138 + dx - 7, 206)], PD)
    a.poly([(112, 116), (166, 116), (160, 94), (118, 94)], BUR, INK, 1.4)
    a.poly([(122, 94), (156, 94), (138, 74)], GL, INK, 1.2)
    a.circle(138, 100, 8, P)
    a.line([(186, 140), (204, 168)], PD, 5)


def wheel(a, x, y, r, col):
    a.circle(x, y, r, None, col, 5)
    a.circle(x, y, 5, col)
    for i in range(8):
        t = i * math.pi / 4
        a.line([(x, y), (x + r * math.cos(t), y + r * math.sin(t))], col, 2.4)


def em_artillery(a):
    wheel(a, 112, 178, 34, PD)
    a.poly([(70, 120), (176, 98), (184, 116), (78, 142)], P, INK, 1.5)
    a.poly([(70, 120), (60, 124), (62, 146), (78, 142)], GL)
    a.line([(112, 150), (150, 192)], PD, 7)
    for i, (x, y) in enumerate(((176, 200), (196, 204), (186, 190))):
        a.circle(x, y, 9, INK)
        a.circle(x - 2, y - 2, 3, PD)
    a.poly([(186, 100), (206, 88), (200, 104)], BUR)


def em_engineer(a):
    a.line([(84, 90), (172, 190)], P, 9)
    a.poly([(60, 84), (110, 68), (118, 90), (86, 108)], PD)
    a.line([(172, 90), (84, 190)], P, 9)
    a.poly([(184, 196), (200, 180), (190, 166), (172, 184)], GL)
    a.poly([(60, 196), (196, 196), (196, 208), (60, 208)], PD)
    for x in range(66, 196, 26):
        a.poly([(x, 196), (x, 184), (x + 16, 184), (x + 16, 196)], PD)


def em_galley(a):
    a.poly([(48, 150), (208, 150), (190, 182), (66, 182)], P, INK, 1.5)
    a.poly([(48, 150), (30, 138), (56, 144)], GL)
    a.line([(128, 150), (128, 70)], PD, 4)
    a.poly([(128, 76), (186, 96), (128, 128)], GL, INK, 1.3)
    for x in range(72, 190, 20):
        a.line([(x, 166), (x - 26, 206)], PD, 3)
    a.line([(40, 198), (216, 198)], PD, 2)


def em_sail(a):
    galleon(a, 128, 170, 150, PD, P, GL, INK)


def em_steam(a):
    a.poly([(40, 168), (216, 168), (196, 192), (62, 192)], PD, INK, 1.5)
    a.poly([(64, 148), (190, 148), (196, 168), (58, 168)], P, INK, 1.3)
    for x in (100, 142):
        a.poly([(x - 8, 148), (x + 8, 148), (x + 6, 110), (x - 6, 110)], BUR, INK, 1.2)
        smoke(a, x, 104, 38, 22, P, 130, x)
    a.line([(176, 148), (176, 96)], PD, 3)
    a.poly([(176, 98), (200, 106), (176, 114)], GL)
    a.poly([(70, 158), (180, 158), (176, 164), (74, 164)], INK)


def em_mech(a):
    a.poly([(52, 150), (92, 118), (176, 118), (206, 150), (206, 176), (52, 176)], P, INK, 1.5)
    a.poly([(100, 118), (112, 100), (150, 100), (160, 118)], PD, INK, 1.2)
    a.line([(150, 108), (206, 96)], P, 5)
    a.poly([(104, 128), (136, 128), (136, 146), (104, 146)], GL)
    for x in (80, 120, 160, 192):
        a.circle(x, 182, 15, INK)
        a.circle(x, 182, 9, PD)
    a.line([(40, 196), (216, 196)], PD, 2)


def em_tank(a):
    a.poly([(52, 164), (204, 164), (216, 150), (44, 150)], PD, INK, 1.3)
    a.ellipse(128, 184, 86, 18, PD, INK, 1.5)
    for x in range(66, 200, 22):
        a.circle(x, 184, 8, INK)
    a.poly([(86, 150), (100, 122), (164, 122), (178, 150)], P, INK, 1.5)
    a.poly([(110, 122), (116, 108), (150, 108), (156, 122)], P, INK, 1.2)
    a.line([(152, 126), (232, 112)], P, 7)
    a.line([(100, 108), (90, 84)], PD, 2)


def em_jet(a):
    a.poly([(128, 52), (140, 100), (206, 148), (206, 166), (146, 150), (142, 190), (160, 204), (160, 214), (128, 206), (96, 214), (96, 204), (114, 190), (110, 150), (50, 166), (50, 148), (116, 100)], P, INK, 1.5)
    a.poly([(122, 76), (134, 76), (132, 104), (124, 104)], GL)
    a.line([(128, 60), (128, 200)], PD, 2)
    a.circle(76, 160, 5, BUR)
    a.circle(180, 160, 5, BUR)


def em_destroyer(a):
    a.poly([(30, 156), (226, 150), (200, 186), (62, 186)], P, INK, 1.5)
    a.poly([(96, 156), (104, 128), (150, 128), (160, 154)], PD, INK, 1.3)
    a.poly([(116, 128), (122, 100), (142, 100), (146, 128)], P, INK, 1.2)
    a.line([(132, 100), (132, 62)], PD, 3)
    a.line([(118, 76), (148, 76)], PD, 2)
    a.poly([(176, 152), (196, 152), (192, 140), (180, 140)], PD, INK, 1.1)
    a.line([(186, 142), (216, 132)], P, 4)
    a.poly([(60, 154), (84, 154), (80, 142), (64, 142)], PD, INK, 1.1)
    a.line([(40, 198), (216, 198)], PD, 2)
    a.line([(70, 206), (190, 206)], PD, 2)


def em_heli(a):
    a.ellipse(116, 150, 52, 26, P, INK, 1.5)
    a.poly([(150, 142), (214, 128), (214, 142), (150, 162)], P, INK, 1.3)
    a.poly([(206, 118), (218, 118), (218, 150), (206, 150)], PD, INK, 1.1)
    a.line([(116, 124), (116, 108)], PD, 5)
    a.line([(46, 104), (186, 104)], P, 5)
    a.poly([(80, 142), (112, 142), (106, 158), (84, 158)], GL)
    a.line([(70, 188), (166, 188)], PD, 4)
    a.line([(88, 174), (84, 188)], PD, 3)
    a.line([(150, 174), (154, 188)], PD, 3)
    a.line([(52, 168), (30, 178)], P, 4)
    a.poly([(60, 160), (78, 168), (74, 176)], BUR)


def em_missile(a):
    a.poly([(60, 196), (196, 196), (196, 184), (60, 184)], PD, INK, 1.3)
    a.poly([(86, 184), (170, 184), (176, 170), (80, 170)], P, INK, 1.3)
    a.line([(112, 170), (176, 74)], PD, 10)
    a.poly([(176, 74), (166, 98), (190, 88)], P, INK, 1.2)
    a.poly([(176, 74), (186, 62), (196, 66), (190, 88)], GL, INK, 1.2)
    a.poly([(112, 170), (98, 168), (104, 154), (120, 158)], BUR)
    smoke(a, 104, 176, 30, 16, P, 120, 5)
    a.circle(100, 190, 5, INK)
    a.circle(156, 190, 5, INK)


def em_sub(a):
    a.ellipse(128, 160, 92, 24, P, INK, 1.5)
    a.poly([(108, 140), (116, 118), (146, 118), (152, 140)], PD, INK, 1.3)
    a.line([(130, 118), (130, 84)], PD, 4)
    a.line([(130, 88), (146, 88)], PD, 4)
    a.poly([(38, 148), (24, 134), (30, 168), (40, 172)], PD)
    a.circle(100, 160, 5, GL)
    a.circle(128, 162, 5, GL)
    a.circle(156, 160, 5, GL)
    for y, x0 in ((200, 60), (210, 90)):
        a.line([(x0, y), (x0 + 110, y)], PD, 2)


def em_carrier(a):
    a.poly([(24, 150), (232, 150), (212, 190), (54, 190)], PD, INK, 1.5)
    a.poly([(20, 138), (236, 138), (232, 150), (24, 150)], P, INK, 1.4)
    a.line([(36, 144), (220, 144)], PD, 2)
    a.poly([(160, 138), (168, 106), (196, 106), (200, 138)], PD, INK, 1.3)
    a.line([(182, 106), (182, 78)], PD, 3)
    a.poly([(78, 138), (88, 124), (110, 124), (102, 138)], GL)
    a.poly([(120, 138), (130, 126), (148, 126), (140, 138)], GL)
    a.line([(40, 200), (216, 200)], PD, 2)


EMBLEMS = {"spear": em_spear, "heavy_foot": em_heavy, "musket": em_musket, "archer": em_archer, "light_cav": em_lightcav, "heavy_cav": em_heavycav,
           "elephant": em_elephant, "artillery": em_artillery, "engineer": em_engineer, "galley": em_galley, "sail": em_sail, "steam": em_steam, "mech": em_mech, "tank": em_tank, "jet": em_jet, "destroyer": em_destroyer, "heli": em_heli, "missile": em_missile, "sub": em_sub, "carrier": em_carrier}


def render_all():
    for g, fn in EMBLEMS.items():
        field = "burgundy" if g in ("heavy_cav", "artillery", "heavy_foot", "tank") else "navy"
        img = badge(fn, field)
        save_png(img, OUT / f"unit_{g}.png")
    import json
    (ROOT / "data" / "unit_art.json").write_text(json.dumps({"groups": GROUPS}, indent=1))


if __name__ == "__main__":
    render_all()
