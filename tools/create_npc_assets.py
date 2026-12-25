"""Postavy do assets/npc: portrét 32x32 do dialogu a sprite 48x24 (2 snímky dýchání po 24x24, chodidla na řádku 22).
Světlo jde zleva shora, obrys je tmavý odstín výplně. Spuštění: python tools/create_npc_assets.py [náhled.png]"""
import math

from make_room_tiles import rgb
from pixel_art import CLEAR, PAL, art, beside, blank, blit, finish, save


def ramp(*cols):
    return [rgb(c) for c in cols]


# Odstíny od světla do stínu, poslední je obrys
SKIN = ramp("#ffdcb8", "#f0b98e", "#cf8a66", "#9c5c4c", "#4a2830")
TAN = ramp("#f0c094", "#d89a6c", "#b0704e", "#7e4a3c", "#3c2028")
WHITE = ramp("#ffffff", "#dfe0ea", "#aeb2c6", "#7a7e98", "#3a3a50")
GREY = ramp("#c4c2cc", "#98959f", "#6c6976", "#494653", "#221f2a")
STEEL = ramp("#c9ced8", "#8f96a4", "#626978", "#434856", "#1c1c26")
BRASS = ramp("#fff0b8", "#ecc878", "#b98a3e", "#7a5226", "#2e1c14")
BROWN = ramp("#a8703e", "#80502c", "#5c3722", "#3e241a", "#1e1212")
AUBURN = ramp("#d07844", "#a4522e", "#783624", "#52241e", "#26121a")
NIGHT = ramp("#7a6690", "#54446a", "#3a2e4e", "#281f38", "#120e1c")
LEATHER = ramp("#c48650", "#9a6236", "#724526", "#4e2e1e", "#24140e")
CLOTH = ramp("#dccfb8", "#b8a88e", "#8e7e6a", "#665a50", "#2c2628")
TEAL = ramp("#7ad8c4", "#3fa394", "#2a746e", "#1c5054", "#0e2630")
RED = ramp("#f08068", "#d0453a", "#98292e", "#681c2a", "#300e18")
ORANGE = ramp("#ffb060", "#ee7a30", "#b8501e", "#7e3218", "#38140e")
PURPLE = ramp("#b894dc", "#8a62b4", "#64448a", "#463064", "#1e142e")
BLUE = ramp("#7ea6dc", "#4c78b4", "#365688", "#263c62", "#101a30")
GREEN = ramp("#a4be78", "#6e9050", "#4c6a3c", "#344a30", "#141e18")
COAL = ramp("#7c8290", "#585e6c", "#40444f", "#2c2f38", "#121318")
GLASS = {"g": rgb("#1f7f8c"), "G": rgb("#4fe0e8"), "h": rgb("#e4ffff")}


def ell(cx, cy, rx, ry, p=2.0):
    """Tvar (elipsa, s vyšším p zakulacený obdélník) a světlo na jeho povrchu od -1 do 1."""
    return (lambda x, y: abs((x - cx) / rx) ** p + abs((y - cy) / ry) ** p <= 1,
            lambda x, y: (x - cx) / rx * 0.6 + (y - cy) / ry * 0.7)


def poly(*pts):
    x0, x1, y0, y1 = min(p[0] for p in pts), max(p[0] for p in pts), min(p[1] for p in pts), max(p[1] for p in pts)

    def inside(x, y):
        hit = False
        for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
            if (ay > y) != (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax: hit = not hit
        return hit
    return inside, lambda x, y: ((x - x0) / max(1, x1 - x0) * 2 - 1) * 0.6 + ((y - y0) / max(1, y1 - y0) * 2 - 1) * 0.5


def part(px, tones, shape, cut=None, strands=0.0, edge=True):
    """Vybarví tvar bez výřezu cut; strands = síla pramenů (vlasy, vousy)."""
    inside, light = shape
    body = {(x, y) for y in range(len(px)) for x in range(len(px[0])) if inside(x, y) and not (cut and cut(x, y))}
    if edge:
        for x, y in body:
            for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if (a, b) not in body and 0 <= b < len(px) and 0 <= a < len(px[0]) and not (cut and cut(a, b)):
                    px[b][a] = tones[4]
    for x, y in body:
        t = light(x, y) + strands * math.sin(x * 2.1 + 0.6 * math.sin(y * 0.7))
        px[y][x] = tones[0 if t < -0.62 else 1 if t < 0.12 else 2 if t < 0.72 else 3]


def dots(px, color, *pts):
    for x, y in pts:
        px[y][x] = color


def stamp(px, text, x, y, /, **extra):
    blit(px, art(text, {**GLASS, **extra}), x, y)


# --- Portréty -----------------------------------------------------------------------------------

def scene(color):
    """Pozadí portrétu: tmavá stěna s tečkovanou září v barvě postavy."""
    px, col = blank(32, 32), rgb(color)
    for y in range(32):
        for x in range(32):
            glow = 1 - math.hypot(x - 11, y - 9) / 25
            k = 0.12 + 0.1 * int(max(0, glow) * 4 + ((x + y) % 2) * 0.5)
            px[y][x] = tuple(int(a + (b - a) * k) for a, b in zip(rgb("#15111a"), col))[:3] + (255,)
    return px


def head(px, skin, wide=7.0, tall=8.6, cy=14.5):
    part(px, [skin[2], skin[2], skin[3], skin[3], skin[4]], ell(15.5, 23.5, 3.4, 4, 4))  # krk
    for x in (15.5 - wide, 15.5 + wide):
        part(px, skin, ell(x, cy + 1, 1.6, 2.4))
    part(px, skin, ell(15.5, cy, wide, tall, 2.5))
    dots(px, skin[2], (17, 16), (17, 17), (15, 18), (16, 18), (17, 18))  # nos
    dots(px, skin[0], (15, 16), (15, 17))
    dots(px, skin[2], (11, 17), (20, 17))


def eyes(px, iris, brow, tired=False, y=13):
    for x in (11, 18):
        stamp(px, "DDD\nWiW\nWKW" if not tired else "DDD\nWKi", x, y + tired, D=rgb("#2a1820"), W=rgb("#fbf4ee"), i=rgb(iris))
        for a in range(-1, 4) if brow else ():
            px[y - 2 + (1 if a == (3 if x == 11 else -1) else 0)][x + a] = brow


def mouth(px, skin, text="mmmm", x=14, y=21):
    stamp(px, text, x, y, m=rgb("#8a3c3c"), l=skin[2], w=rgb("#fff6ea"))


def torso(px, tones, wide=13.5):
    part(px, tones, ell(15.5, 35, wide, 11, 2.7))


def otis():
    px = scene("#b98a3e")
    torso(px, CLOTH)
    part(px, LEATHER, ell(15.5, 34, 7, 7, 5))
    for x in (8, 21): part(px, LEATHER, ell(x + 0.5, 27, 1.4, 4, 4))
    dots(px, PAL["Y"], (9, 29), (22, 29))
    part(px, GREY, ell(15.5, 14, 10, 6.5), lambda x, y: y < 9, 0.5)  # rozježené vlasy po stranách
    head(px, SKIN)
    eyes(px, "#4a86a8", WHITE[1], True)
    part(px, WHITE, ell(15.5, 22.5, 7.6, 6.2, 2.3), lambda x, y: y < 18 + (abs(x - 15.5) < 2) - (abs(x - 15.5) > 5.5) * 3, 0.45)
    part(px, WHITE, poly((8, 21), (12, 17.6), (15.5, 19), (19, 17.6), (23.5, 21), (19, 21.8), (15.5, 20.6), (12, 21.8)), None, 0.2)  # knír
    dots(px, rgb("#8a3c3c"), (15, 22), (16, 22))
    part(px, LEATHER, ell(15.5, 8, 7.6, 1.6, 4))
    for x in (8, 16):  # brýle na čele
        stamp(px, ".KKKKK.\nKYYBBbK\nKYhGgbK\nKBGGgbK\nKBGggbK\n.KbbbK.", x, 5)
    return px


def mira():
    px = scene("#3fa394")
    torso(px, TEAL)
    dots(px, PAL["Y"], (9, 29), (9, 31), (6, 27), (7, 27), (24, 27), (25, 27))
    part(px, WHITE, ell(15.5, 13, 9.2, 9.4), lambda x, y: y > 19, 0.35)
    head(px, SKIN)
    part(px, WHITE, ell(14.5, 8.5, 9, 6), lambda x, y: y > 7 + (x - 9) * 0.32 and x < 21 and x > 8, 0.4)  # sčesaná patka
    eyes(px, "#3a9a8c", WHITE[2])
    mouth(px, SKIN, "mmml")
    dots(px, SKIN[3], (10, 11), (10, 12), (11, 16), (11, 17), (12, 18), (12, 19))  # jizva přes oko
    stamp(px, ".YYY.\nY...B\nY...B\nY...b\n.Bbb.", 17, 12)
    dots(px, PAL["B"], (22, 16), (22, 17), (23, 18), (23, 19), (23, 20))  # řetízek
    dots(px, rgb("#e4ffff"), (18, 13))
    part(px, RED, ell(15.5, 25.5, 7.6, 2.8, 3), None, 0.35)
    part(px, RED, poly((18, 26), (23, 26), (24, 32), (20, 32)), None, 0.3)
    return px


def smith(px, skin, beard, apron, long_beard):
    """Široká ramena, zástěra, plnovous."""
    part(px, apron, ell(15.5, 35, 7.6, 9, 5))
    head(px, skin, 7.6, 8.4)
    part(px, beard, ell(15.5, 21, 8.4, long_beard, 2.3), lambda x, y: y < 18 - (abs(x - 15.5) > 5.5) * 5 + (abs(x - 15.5) < 2), 0.5)
    part(px, beard, poly((10, 20), (13, 17.6), (18.5, 17.6), (21.5, 20), (15.5, 19.6)), None, 0.3)
    dots(px, rgb("#7a3434"), (14, 21), (15, 21), (16, 21), (17, 21))


def brann():
    px = scene("#c87838")
    torso(px, RED, 15.5)
    smith(px, TAN, BROWN, LEATHER, 8)
    eyes(px, "#7a5226", BROWN[2])
    dots(px, BROWN[2], (11, 12), (12, 12), (13, 12), (18, 12), (19, 12), (20, 12))
    dots(px, TAN[0], (12, 7), (13, 7), (12, 8))  # lesk na pleši
    dots(px, TAN[3], (19, 8), (20, 9), (19, 9))  # saze
    for y in (24, 27): dots(px, PAL["Y"], (14, y), (15, y), (16, y)), dots(px, PAL["b"], (17, y))  # kroužky ve vousech
    return px


def hron():
    px = scene("#8e4a44")
    torso(px, COAL, 15)
    smith(px, SKIN, GREY, COAL, 6)
    eyes(px, "#5a6a7a", GREY[3], True)
    part(px, COAL, ell(15.5, 9, 8.8, 6.4, 2.6), lambda x, y: y > 9)  # lisařská čepice s odznakem
    part(px, LEATHER, ell(15.5, 9.6, 9.4, 1.3, 4))
    stamp(px, ".KK.\nKYBK\nKBbK\n.KK.", 14, 4)
    dots(px, SKIN[3], (10, 16), (10, 17), (11, 18), (21, 16))  # saze
    dots(px, PAL["B"], (6, 28), (6, 30), (25, 28), (25, 30))
    return px


def vesper():
    px = scene("#ee7a30")
    torso(px, NIGHT)
    part(px, ORANGE, poly((10, 25), (21, 25), (18, 33), (13, 33)))
    part(px, NIGHT, ell(15.5, 14, 10, 11, 2.6), None, 0.3)
    head(px, SKIN)
    part(px, NIGHT, ell(16.5, 8, 9.4, 6.4), lambda x, y: y > 10.5 - (x - 13) ** 2 * 0.05 and 7 < x < 24, 0.35)  # rovná ofina
    part(px, NIGHT, ell(7.5, 16, 2, 7), None, 0.3), part(px, NIGHT, ell(23.5, 16, 2, 7), None, 0.3)
    dots(px, PAL["O"], (20, 4), (21, 5), (22, 6), (21, 4), (22, 5), (23, 7))  # oranžový pramen
    for x in (9, 16):  # svářečské brýle
        stamp(px, ".KKKKK.\nKLsssSK\nKhGGGgK\nKGGGggK\nKGggggK\n.KKKKK.", x, 11)
    mouth(px, SKIN, "lmmm\n..m.", 14, 20)
    part(px, ORANGE, ell(15.5, 25, 6.4, 1.8, 3), None, 0.3)
    return px


def elda():
    px = scene("#8a62b4")
    torso(px, PURPLE)
    part(px, WHITE, ell(15.5, 3.6, 4.8, 3.6), None, 0.5)  # drdol
    part(px, WHITE, ell(15.5, 13, 9, 9), lambda x, y: y > 18, 0.35)
    head(px, SKIN, 7, 8.4)
    part(px, WHITE, ell(15.5, 8.5, 8.6, 5), lambda x, y: y > 6.5 + abs(x - 15.5) * 0.55, 0.4)
    stamp(px, "DD.\n.DD", 11, 13, D=SKIN[4]), stamp(px, ".DD\nDD.", 18, 13, D=SKIN[4])  # smějící se oči
    dots(px, WHITE[2], (11, 11), (12, 11), (13, 11), (18, 11), (19, 11), (20, 11))
    dots(px, SKIN[2], (10, 15), (21, 15), (9, 13), (22, 13), (12, 19), (19, 19), (12, 20), (19, 20), (14, 9), (15, 9), (16, 9), (17, 9))  # vrásky
    dots(px, rgb("#f09a86"), (10, 17), (11, 17), (20, 17), (21, 17), (11, 18), (20, 18))
    for x in (9, 17): stamp(px, ".BBBB.\nY....B\nY....b\nB....b\n.BBbb.", x, 12)  # kulaté brýle
    dots(px, PAL["B"], (15, 13), (16, 13))
    mouth(px, SKIN, "m..m\n.mm.", 14, 20)
    part(px, PURPLE, poly((5, 27), (13, 23), (15.5, 29), (18, 23), (26, 27), (18, 33), (13, 33)), None, 0.35)  # šátek
    stamp(px, ".KK.\nKaTK\nKTtK\n.KK.", 14, 27)
    return px


def tobi():
    px = scene("#4c78b4")
    torso(px, CLOTH, 11.5)
    part(px, BLUE, ell(15.5, 35, 6, 6.5, 5))
    for x in (10, 21): part(px, BLUE, ell(x, 28, 1.2, 4, 4))
    dots(px, PAL["Y"], (10, 30), (21, 30))
    part(px, BROWN, ell(15.5, 14, 9.4, 8), lambda x, y: y > 20, 0.6)
    head(px, SKIN, 7.4, 7.8, 16)
    part(px, BROWN, ell(15.5, 10, 8.6, 4), lambda x, y: y > 11 + (x * 7 % 5) * 0.6, 0.5)  # rozcuchaná ofina
    eyes(px, "#4c9a50", BROWN[2], False, 14)
    dots(px, SKIN[2], (10, 18), (12, 19), (11, 18), (19, 19), (21, 18))  # pihy
    dots(px, SKIN[3], (12, 18), (20, 18))
    mouth(px, SKIN, "mmmmm\n.wKw.", 14, 21)
    part(px, LEATHER, ell(15.5, 6.5, 9.6, 4.6, 2.4), lambda x, y: y > 8, 0.15)  # čepice se štítkem
    part(px, LEATHER, ell(19, 9.2, 8, 1.3, 3))
    dots(px, LEATHER[0], (15, 2), (16, 2))
    return px


def kvido():
    px = scene("#d8a848")
    part(px, LEATHER, ell(26, 24, 5, 9, 4))  # krosna za zády
    stamp(px, "KKKKKKKK\nKYBBBBbK\nKKKKKKKK", 23, 19)
    torso(px, GREEN, 12.5)
    part(px, CLOTH, poly((12, 25), (19, 25), (15.5, 33)))
    part(px, BROWN, ell(15.5, 13.5, 8.8, 7), lambda x, y: y > 19, 0.5)
    head(px, SKIN, 6.8, 8.8)
    eyes(px, "#8a6a2a", BROWN[2])
    dots(px, BROWN[2], (18, 10), (19, 10), (20, 10), (21, 11))  # zdvižené obočí
    stamp(px, "v......v\nvv.vv.vv\n.vvvvvv.", 12, 18, v=BROWN[3])  # nakroucený knír
    dots(px, BROWN[1], (13, 19), (16, 19), (14, 20))
    mouth(px, SKIN, ".mmm\nl...", 14, 22)
    stamp(px, "KKK.KKK\nKRRKrrK\nKRrKrrK\nKKK.KKK", 12, 25)  # motýlek
    part(px, NIGHT, ell(15.5, 3.5, 6.4, 5.5, 6), None, 0.1)  # cylindr
    part(px, BRASS, ell(15.5, 6.6, 6.4, 1.1, 8))
    part(px, NIGHT, ell(15.5, 9, 10.6, 1.2, 3))
    return px


def rusty():
    px = scene("#7a8494")
    torso(px, BLUE, 12)
    for x in (4.5, 26.5): part(px, STEEL, ell(x, 28, 5, 4.6))
    dots(px, PAL["Y"], (4, 27), (26, 27))
    head(px, TAN, 7.2, 8.6)
    eyes(px, "#d8a030", BROWN[3], True)
    dots(px, TAN[3], (9, 17), (10, 18), (22, 16))
    part(px, BRASS, ell(15.5, 21.5, 5.6, 4.2, 2.6))  # respirátor
    for y in (20, 22, 24): dots(px, PAL["K"], *((x, y) for x in range(13, 19)))
    for x in (8.5, 22.5): part(px, STEEL, ell(x, 22.5, 2.6, 2.6)), dots(px, PAL["K"], (int(x), 22), (int(x) + 1, 23))
    part(px, STEEL, ell(15.5, 9, 9.4, 7.6, 2.4), lambda x, y: y > 10)  # přilba
    part(px, STEEL, ell(15.5, 10.4, 10.6, 1.3, 4))
    dots(px, PAL["K"], (8, 8), (23, 8), (11, 4), (20, 4))
    stamp(px, "..KKKK..\n.KYYBBK.\nKYwwhhBK\nKYwwwyBK\nKBwwyybK\nKBhyyybK\n.KBbbbK.\n..KKKK..", 12, 2, h=rgb("#ffe070"), y=rgb("#ffc040"))
    return px


def nela():
    px = scene("#ee7a30")
    part(px, AUBURN, ell(15.5, 18, 10, 12, 2.6), None, 0.5)  # dlouhé vlasy za rameny
    torso(px, ORANGE, 12)
    part(px, CLOTH, poly((12, 24), (19, 24), (15.5, 31)))
    dots(px, PAL["Y"], (10, 30), (21, 30))
    head(px, SKIN, 6.8, 8.4)
    part(px, AUBURN, ell(15.5, 10, 8.4, 4.4), lambda x, y: y > 8 + abs(x - 13) * 0.45, 0.5)
    for x, y in ((7, 20), (24, 20)): part(px, AUBURN, ell(x, y, 2.2, 8), None, 0.5)
    eyes(px, "#6a4a9a", AUBURN[2])
    dots(px, rgb("#f09a86"), (10, 17), (11, 17), (20, 17), (21, 17))
    dots(px, SKIN[3], (20, 18), (21, 19))
    mouth(px, SKIN, "m...m\n.mmm.", 13, 20)
    part(px, BRASS, ell(15.5, 7, 9, 6, 2.4), lambda x, y: y > 7)  # mosazná přilba
    part(px, BRASS, ell(15.5, 7.8, 10.2, 1.2, 4))
    stamp(px, ".KKKK.\nKWWLsK\nKaaTsK\nKaTTSK\nKTTtSK\n.KKKK.", 13, 1, a=rgb("#e4ffff"))
    stamp(px, ".K.\nKaK\nKTK\nKtK\n.K.", 14, 27)  # krystal na krku
    return px


# --- Sprity: hlava 10 px, tělo 7 px, boty; dívají se doprava (hra je překlápí) ------------------

def body(coat, legs, skin=SKIN, wide=4.6, top=13, skirt=False):
    px = blank(24, 24)
    if skirt: part(px, coat, poly((8, 14), (15, 14), (17, 21.5), (6, 21.5)), None, 0.3)
    else:
        for x in (9, 14): part(px, legs, ell(x, 19.5, 1.6, 2.5, 5))
    for x in (9, 14): part(px, BROWN, ell(x + 0.3, 21.6, 1.8, 1.0, 4))
    part(px, coat, ell(11.5, top + 3, wide, 4.2, 3))
    for x in (11.5 - wide, 11.5 + wide):
        part(px, coat, ell(x, top + 2.8, 1.4, 2.7, 3))
        dots(px, skin[1], (round(x), top + 6)), dots(px, skin[2], (round(x) + 1, top + 6))
    return px


def face(px, skin=SKIN, cy=8.0, low=0):
    """low posune oči níž, pod štítek čepice."""
    part(px, skin, ell(11.5, cy, 4.7, 4.8, 2.5))
    for x in (11, 14): dots(px, rgb("#2a1820"), (x, int(cy) + low), (x, int(cy) + low + 1))
    dots(px, skin[2], (13, int(cy) + 2 + low // 2), (12, int(cy) + 3), (13, int(cy) + 3))


def tool_hammer(px):
    part(px, LEATHER, ell(20, 15, 0.7, 5, 6))
    part(px, STEEL, ell(20, 10, 2.4, 1.6, 6))


def s_otis():
    px = body(CLOTH, BROWN)
    part(px, LEATHER, ell(11.5, 17, 3, 3.6, 5))
    part(px, GREY, ell(11, 8.5, 6, 4), lambda x, y: y < 6, 0.5)
    face(px)
    part(px, WHITE, ell(12, 12.2, 4.8, 3.6), lambda x, y: y < 10, 0.4)
    part(px, LEATHER, ell(11.5, 5, 4.8, 0.9, 5))
    stamp(px, "KKKKKK\nKhGKhG\nKKKKKK", 10, 4)
    dots(px, PAL["Y"], (10, 4), (12, 4), (15, 4))
    stamp(px, "KK.KK\nKWKLK\nKWLLK\n.KLK.\n.KLK.\n.KBK.\n.KBK.\n.KKK.", 17, 11)
    return px


def s_mira():
    px = body(TEAL, COAL)
    part(px, TEAL, poly((7, 17), (16, 17), (17, 20), (6, 20)))  # dlouhý kabát
    dots(px, PAL["Y"], (12, 16), (12, 18), (7, 14), (16, 14))
    part(px, WHITE, ell(11, 7.5, 5.6, 5.6), None, 0.3)
    face(px)
    part(px, WHITE, ell(10.5, 4.6, 5.4, 3), lambda x, y: y > 4.5 + (x - 8) * 0.25 and x > 7, 0.4)
    stamp(px, "YY\nYB", 14, 8, K=PAL["K"])
    dots(px, PAL["K"], (14, 8))
    part(px, RED, ell(11.5, 13, 4.6, 1.2, 3), None, 0.3)
    part(px, RED, poly((6, 13), (9, 13), (7.5, 19), (4.5, 18)), None, 0.3)
    return px


def s_smith(coat, apron, skin, beard, low=0):
    px = body(coat, COAL, skin, 5.6)
    part(px, apron, ell(11.5, 17, 3.6, 4, 5))
    face(px, skin, 7.6, low)
    part(px, beard, ell(12, 11.8, 5, 3.8), lambda x, y: y < 9.6 + (abs(x - 12) < 2), 0.5)
    tool_hammer(px)
    return px


def s_brann():
    px = s_smith(RED, LEATHER, TAN, BROWN)
    dots(px, TAN[0], (9, 4), (10, 4))
    dots(px, BROWN[3], (10, 6), (11, 6), (14, 6), (15, 6))
    dots(px, PAL["Y"], (12, 14), (13, 14))
    return px


def s_hron():
    px = s_smith(COAL, STEEL, SKIN, GREY, 1)
    part(px, COAL, ell(11.5, 5, 5.4, 3.2), lambda x, y: y > 5)
    part(px, LEATHER, ell(12, 5.6, 5.8, 0.9, 4))
    dots(px, PAL["Y"], (13, 3))
    return px


def s_vesper():
    px = body(NIGHT, COAL)
    part(px, ORANGE, ell(11.5, 16, 2.2, 3.6, 4))
    part(px, NIGHT, ell(11, 8, 5.8, 6), None, 0.3)
    face(px)
    part(px, NIGHT, ell(11, 4.8, 5.4, 3), lambda x, y: y > 5.5 and x > 7, 0.3)
    dots(px, PAL["O"], (13, 3), (14, 4))
    stamp(px, "KKKKKKK\nKGhKGhK\nKgGKgGK\nKKKKKKK", 10, 6)
    part(px, ORANGE, ell(11.5, 13, 4, 1, 3), None, 0.3)
    stamp(px, ".KKK\nKhGK\nKGgK\nKKKK\n.Kb.", 17, 14)  # přístroj v ruce
    return px


def s_elda():
    px = body(PURPLE, COAL, skirt=True)
    part(px, WHITE, ell(9, 2.6, 2.6, 2), None, 0.4)
    part(px, WHITE, ell(11, 7.5, 5.4, 5.2), None, 0.3)
    face(px, SKIN, 8.4)
    part(px, WHITE, ell(11, 5, 5, 2.6), lambda x, y: y > 5.5 and x > 8, 0.4)
    dots(px, SKIN[1], (11, 8), (14, 8))  # přivřené oči
    part(px, CLOTH, poly((6, 13), (17, 13), (13, 18), (10, 18)), None, 0.4)
    dots(px, PAL["T"], (12, 15)), dots(px, PAL["K"], (12, 16))
    part(px, LEATHER, ell(19, 17, 0.6, 5.4, 6))
    dots(px, LEATHER[1], (18, 12), (18, 11), (19, 11))
    return px


def s_tobi():
    px = body(CLOTH, BLUE, SKIN, 3.8, 14)
    part(px, BLUE, ell(11.5, 18, 2.8, 2.8, 5))
    dots(px, PAL["Y"], (10, 16), (13, 16))
    part(px, BROWN, ell(11, 9.5, 5.4, 4), None, 0.6)
    face(px, SKIN, 10, 1)
    dots(px, SKIN[2], (10, 12), (15, 12))
    part(px, BROWN, ell(11, 7.4, 4.6, 1.8), None, 0.6)
    part(px, LEATHER, ell(11, 5.8, 5, 2.6), lambda x, y: y > 6)
    part(px, LEATHER, ell(14, 7, 3.6, 0.8, 4))
    return px


def s_kvido():
    px = blank(24, 24)
    part(px, LEATHER, ell(4.5, 14, 2.8, 5, 5))  # krosna
    dots(px, PAL["Y"], (3, 12), (4, 12), (5, 12), (3, 16), (4, 16), (5, 16))
    stamp(px, "KKK\nKYK\nKBK\nKbK", 3, 5)
    blit(px, body(GREEN, BROWN), 0, 0)
    part(px, CLOTH, ell(12, 15.5, 1.4, 2.6))
    dots(px, PAL["R"], (11, 13), (13, 13)), dots(px, PAL["r"], (12, 13))
    part(px, BROWN, ell(11, 8.5, 5.4, 4), None, 0.5)
    face(px, SKIN, 8.6, 1)
    dots(px, BROWN[3], (10, 11), (11, 11), (12, 11), (13, 11), (14, 11), (15, 11), (16, 10), (9, 10))
    part(px, NIGHT, ell(11.5, 2.4, 3.8, 2.6, 6))
    part(px, BRASS, ell(11.5, 4, 3.8, 0.6, 8), None, 0, False)
    part(px, NIGHT, ell(11.5, 5.6, 6.4, 0.7, 4))
    return px


def s_rusty():
    px = blank(24, 24)
    stamp(px, "KKKK\nKYBK\nKYbK\nKYbK\nKYbK\nKYbK\nKYbK\nKKKK", 3, 9)  # parní láhev
    blit(px, body(BLUE, COAL, TAN, 5), 0, 0)
    dots(px, PAL["B"], *((x, 17) for x in range(8, 16)))
    face(px, TAN, 8.4)
    part(px, BRASS, ell(12.5, 11.6, 3.4, 1.8, 3))
    dots(px, PAL["K"], *((x, 12) for x in range(11, 15)))
    part(px, STEEL, ell(11.5, 5.4, 5.6, 4), lambda x, y: y > 6)
    part(px, STEEL, ell(12, 6.4, 6.4, 0.8, 4))
    stamp(px, ".KK.\nKwyK\nKyOK\n.KK.", 12, 2, y=rgb("#ffe070"))
    return px


def s_nela():
    px = blank(24, 24)
    part(px, AUBURN, ell(10.5, 11, 5.8, 6.5, 2.6), None, 0.5)
    blit(px, body(ORANGE, BLUE), 0, 0)
    dots(px, PAL["T"], (12, 15)), dots(px, PAL["a"], (12, 14))
    dots(px, PAL["B"], *((x, 18) for x in range(8, 16)))
    part(px, AUBURN, ell(10.5, 9, 5.6, 5), None, 0.5)
    face(px, SKIN, 8.4, 1)
    part(px, AUBURN, ell(7, 11.5, 1.5, 4), None, 0.5)
    part(px, BRASS, ell(11.5, 5, 5.4, 3.6), lambda x, y: y > 5)
    part(px, BRASS, ell(12, 5.8, 6.2, 0.8, 4))
    stamp(px, ".KK.\nKhaK\nKaTK\n.KK.", 12, 1)
    return px


PAL.setdefault("a", rgb("#a8fff0")), PAL.setdefault("T", rgb("#3fd8c0")), PAL.setdefault("t", rgb("#1f7f7a"))
for make in (otis, mira, brann, vesper, elda, tobi, hron, kvido, rusty, nela):
    save("npc/%s_portrait.png" % make.__name__, make())
for make in (s_otis, s_mira, s_brann, s_vesper, s_elda, s_tobi, s_hron, s_kvido, s_rusty, s_nela):
    px = make()
    save("npc/%s_sprite.png" % make.__name__[2:], beside(px, [[CLEAR] * 24] + px[:18] + px[19:]))  # nádech: horní půlka o 1 px níž
finish()
