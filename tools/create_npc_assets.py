"""Postavy do assets/npc: portrét 32x32 do dialogu a sprite 64x32 (2 snímky dýchání po 32x32).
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
BELT = ramp("#d8a860", "#9a6a38", "#724a28", "#4e2e1e", "#24140e")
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


# --- Sprity 32x32 ve stejné jemnosti jako hráč (hra je zmenšuje na 0,75); dívají se doprava, chodidla na řádku 30 ---

LIP, BLUSH, EYE = rgb("#a04c44"), rgb("#f09a7c"), rgb("#2a1820")


def body(coat, legs, skin=SKIN, wide=6.0, skirt=False, boots=BROWN):
    px = blank(32, 32)
    if not skirt:
        for x in (12, 19): part(px, legs, ell(x, 25.5, 2.4, 3.6, 5))
    for x in (12, 19): part(px, boots, ell(x + 0.4, 28.4, 2.7, 1.5, 4))
    if skirt: part(px, coat, poly((11, 19), (20.5, 19), (23, 27.4), (8, 27.4)), None, 0.35)
    part(px, coat, ell(15.5, 21, wide, 4.6, 3))
    for x in (15.5 - wide, 15.5 + wide):
        part(px, skin, ell(x, 24.4, 1.5, 1.5))
        part(px, coat, ell(x, 20.6, 1.9, 3.1, 3))
    return px


def face(px, skin=SKIN, cy=11.0, low=0, lashes=False):
    """low posune oči níž, pod štítek čepice."""
    c = int(cy)
    part(px, skin, ell(9.4, cy + 1, 1.2, 1.8))
    part(px, skin, ell(15.5, cy, 6.4, 6.0, 2.6))
    for x in (14, 19):
        dots(px, EYE, (x, c + low), (x, c + low + 1))
        dots(px, skin[0], (x - 1, c + low + 1))
        if lashes: dots(px, EYE, (x + 1, c + low))
    dots(px, skin[2], (17, c + 2 + low // 2), (17, c + 3))
    dots(px, BLUSH, (12, c + 3), (20, c + 3))
    dots(px, LIP, (15, c + 4), (16, c + 4))


def hammer(px):
    part(px, LEATHER, ell(26, 22, 0.9, 7, 6))
    part(px, STEEL, ell(26, 14.5, 3.2, 2.2, 6))
    dots(px, STEEL[0], (24, 13), (25, 13))
    part(px, SKIN, ell(25.4, 22.4, 1.3, 1.3))


def s_otis():
    px = body(CLOTH, BROWN)
    part(px, LEATHER, ell(15.5, 23, 4.2, 4.6, 5))
    for x in (12, 19): part(px, LEATHER, ell(x, 18, 0.7, 2, 5), None, 0, False)
    dots(px, PAL["Y"], (12, 20), (19, 20))
    part(px, GREY, ell(15, 11.5, 8.2, 4.6), lambda x, y: y < 7, 0.5)
    face(px)
    dots(px, WHITE[1], (13, 9), (14, 9), (15, 10), (18, 10), (19, 9), (20, 9))
    part(px, WHITE, ell(16, 16.6, 5.8, 4.6, 2.3), lambda x, y: y < 13.5 + (abs(x - 16.5) < 1.6) - (abs(x - 16) > 4) * 2, 0.45)
    dots(px, LIP, (16, 16), (17, 16))
    part(px, LEATHER, ell(15.5, 6.6, 6.8, 1.1, 4))
    for x in (12, 17): stamp(px, ".KKKK.\nKYYBbK\nKYhGbK\nKBGgbK\n.KKKK.", x - 1, 4)
    stamp(px, "KK..KK\nKLKKLK\nKWLLsK\n.KWsK.\n.KLsK.\n.KLsK.\n.KLsK.\n.KBbK.\n.KBbK.\n..KK..", 22, 14)
    part(px, SKIN, ell(24.4, 23, 1.4, 1.3))
    return px


def s_mira():
    px = body(TEAL, COAL)
    part(px, TEAL, poly((9, 22), (22, 22), (24, 27.5), (7, 27.5)), lambda x, y: x == 16 and y > 24)  # dlouhý kabát
    dots(px, TEAL[4], (16, 22), (16, 23), (16, 24))
    dots(px, PAL["Y"], (14, 21), (14, 24), (18, 21), (18, 24), (9, 18), (22, 18))
    part(px, BELT, ell(15.5, 22.5, 6, 0.7, 6), None, 0, False)
    part(px, WHITE, ell(14.5, 10, 7.8, 7.4), lambda x, y: y > 15, 0.35)
    face(px, lashes=True)
    part(px, WHITE, ell(14.4, 6.6, 7.4, 4.4), lambda x, y: y > 6.5 + (x - 9) * 0.3 and x > 9, 0.4)
    stamp(px, ".YY.\nY..B\nY..b\n.Bb.", 18, 10)
    dots(px, PAL["B"], (21, 14), (22, 15))
    dots(px, SKIN[3], (12, 11), (12, 12), (13, 14))
    part(px, RED, ell(15.5, 17.2, 6, 1.9, 3), None, 0.35)
    part(px, RED, poly((7, 17), (11.5, 17), (9.5, 25), (5.5, 24)), None, 0.35)
    return px


def s_smith(coat, apron, skin, beard, low=0):
    px = body(coat, COAL, skin, 7.0)
    part(px, apron, ell(15.5, 23, 4.8, 4.8, 5))
    dots(px, apron[3], *((x, 22) for x in range(12, 20)))
    face(px, skin, 10.6, low)
    part(px, beard, ell(16, 16.2, 6.4, 5.2, 2.3), lambda x, y: y < 13.4 + (abs(x - 16.5) < 1.6) - (abs(x - 16) > 4.4) * 3, 0.5)
    dots(px, LIP, (16, 15), (17, 15))
    if not low: dots(px, beard[3], *((x, 9) for x in (13, 14, 15, 18, 19, 20)))
    hammer(px)
    return px


def s_brann():
    px = s_smith(RED, LEATHER, TAN, BROWN)
    dots(px, TAN[0], (12, 6), (13, 6), (12, 7))
    for y in (18, 20): dots(px, PAL["Y"], (15, y), (16, y)), dots(px, PAL["b"], (17, y))
    return px


def s_hron():
    px = s_smith(COAL, STEEL, SKIN, GREY, 2)
    part(px, COAL, ell(15.5, 7.4, 7.4, 4.8, 2.5), lambda x, y: y > 7)
    part(px, LEATHER, ell(16, 8, 7.8, 1.1, 4))
    stamp(px, ".K.\nKYK\nKbK\n.K.", 16, 3)
    dots(px, SKIN[3], (12, 13), (21, 12))
    return px


def s_vesper():
    px = body(NIGHT, COAL)
    part(px, ORANGE, poly((12, 17), (19, 17), (18, 25), (13, 25)))
    dots(px, PAL["Y"], (15, 21), (15, 23))
    part(px, BELT, ell(15.5, 24.4, 5.8, 0.7, 6), None, 0, False)
    part(px, NIGHT, ell(14.5, 11, 8, 8.4, 2.6), None, 0.35)
    face(px)
    part(px, NIGHT, ell(14.6, 7, 7.6, 4.6), lambda x, y: y > 7.6 and x > 9, 0.35)
    part(px, NIGHT, ell(9, 13, 1.7, 5), None, 0.3)
    dots(px, PAL["O"], (17, 4), (18, 5), (19, 6), (18, 4), (19, 5))
    stamp(px, "KKKKKKKKKK\nKLsssKLssK\nKhGGgKhGgK\nKGGggKGggK\n.KKKK.KKK.", 12, 9)
    part(px, ORANGE, ell(15.5, 17.4, 5.2, 1.3, 3), None, 0.35)
    stamp(px, ".KKKK.\nKYYBbK\nKhGGgK\nKGGggK\nKBBbbK\n.KKKK.", 21, 20)  # měřák v ruce
    part(px, SKIN, ell(21.6, 24.6, 1.2, 1.2))
    return px


def s_elda():
    px = body(PURPLE, COAL, skirt=True)
    part(px, WHITE, ell(12.5, 3.8, 3.6, 2.8), None, 0.5)
    part(px, WHITE, ell(14.8, 10, 7.6, 7), lambda x, y: y > 15, 0.35)
    face(px, SKIN, 11.4)
    for x in (13, 18): dots(px, SKIN[1], (x + 1, 11)), dots(px, SKIN[1], (x, 12)), dots(px, EYE, (x, 12), (x + 1, 12), (x + 2, 12))  # smějící se oči
    part(px, WHITE, ell(14.8, 7, 7.2, 3.8), lambda x, y: y > 6.4 + abs(x - 16) * 0.4 and x > 9, 0.4)
    for x in (12, 17): stamp(px, ".BB.\nB..b\nB..b\n.bb.", x, 10)
    part(px, CLOTH, poly((7.5, 18), (23.5, 18), (18, 25), (13, 25)), None, 0.4)
    stamp(px, ".K.\nKaK\nKtK\n.K.", 14, 19)
    part(px, LEATHER, ell(25, 22.5, 0.9, 7, 6))
    stamp(px, ".KKK.\nKYBbK\nKBKBK\n.K.K.", 22, 13)
    part(px, SKIN, ell(24.4, 21.6, 1.3, 1.3))
    return px


def s_tobi():
    px = blank(32, 32)
    blit(px, body(CLOTH, BLUE, SKIN, 4.8), 0, 0)
    part(px, BLUE, ell(15.5, 23, 3.8, 3.4, 5))
    for x in (12, 19): part(px, BLUE, ell(x, 19, 0.7, 2, 5), None, 0, False)
    dots(px, PAL["Y"], (12, 20), (19, 20))
    part(px, BROWN, ell(14.6, 13, 7.6, 5.6), lambda x, y: y > 17, 0.6)
    face(px, SKIN, 13)
    dots(px, SKIN[2], (11, 15), (13, 16), (21, 15), (19, 16))
    dots(px, rgb("#fff6ea"), (16, 17))
    part(px, BROWN, ell(14.6, 10, 6.6, 2.4), lambda x, y: y > 10.4 + (x * 7 % 4) * 0.5, 0.6)
    part(px, LEATHER, ell(14.6, 7.6, 7, 3.8, 2.4), lambda x, y: y > 8.4, 0.2)
    part(px, LEATHER, ell(19, 9, 5, 1.0, 4))
    dots(px, LEATHER[0], (14, 4), (15, 4))
    return px


def s_kvido():
    px = blank(32, 32)
    part(px, LEATHER, ell(5.6, 19, 3.8, 7, 5))  # krosna s konvicí a trubkou
    for y in (15, 20): dots(px, PAL["Y"], *((x, y) for x in range(3, 6))), dots(px, PAL["B"], *((x, y) for x in range(6, 9)))
    stamp(px, ".KKK.\nKYBbK\n.KBK.\n.KBK.\n.KBK.\n.KbK.", 3, 6)
    blit(px, body(GREEN, BROWN), 0, 0)
    part(px, CLOTH, poly((13, 17), (18, 17), (17.5, 24), (14, 24)))
    dots(px, PAL["Y"], (16, 21), (16, 23))
    part(px, BROWN, ell(14.6, 11.5, 7.4, 5), lambda x, y: y > 15, 0.5)
    face(px, SKIN, 11.6, 0)
    stamp(px, "v....v\nvvvvvv\n.v..v.", 14, 14, v=BROWN[3])
    stamp(px, "KK.KK\nKRKrK\nKK.KK", 13, 17)
    part(px, NIGHT, ell(15.5, 3.6, 5.2, 3.8, 6), None, 0.1)
    part(px, BRASS, ell(15.5, 6, 5.2, 0.8, 8), None, 0, False)
    part(px, NIGHT, ell(15.5, 7.8, 8.6, 1.0, 4))
    return px


def s_rusty():
    px = blank(32, 32)
    part(px, BRASS, ell(5.8, 19, 2.4, 5.4, 4))  # parní láhev
    stamp(px, "KKK\nKRK\nKKK", 5, 11)
    blit(px, body(BLUE, COAL, TAN, 6.4), 0, 0)
    for x in (9, 22): part(px, STEEL, ell(x, 18.8, 2.6, 2.2))
    part(px, BELT, ell(15.5, 24, 6, 0.8, 6), None, 0, False)
    dots(px, PAL["Y"], (15, 24), (16, 24))
    face(px, TAN, 11.4)
    part(px, BRASS, ell(16.6, 16.4, 4.2, 2.2, 2.6))
    for y in (16, 18): dots(px, PAL["K"], *((x, y) for x in range(15, 19)))
    part(px, STEEL, ell(11.4, 16.6, 1.7, 1.7)), dots(px, PAL["K"], (11, 17))
    part(px, STEEL, ell(15.4, 7.6, 7.6, 5.4, 2.4), lambda x, y: y > 8)
    part(px, STEEL, ell(16, 8.6, 8.6, 1.0, 4))
    stamp(px, ".KKKK.\nKYwwBK\nKwwyBK\nKByybK\n.KKKK.", 15, 3, y=rgb("#ffd050"))
    return px


def s_nela():
    px = blank(32, 32)
    part(px, AUBURN, ell(13.6, 15, 7.6, 9, 2.6), None, 0.5)
    blit(px, body(ORANGE, BLUE), 0, 0)
    part(px, CLOTH, poly((13, 17), (18, 17), (15.5, 21)))
    part(px, BELT, ell(15.5, 24.4, 5.8, 0.7, 6), None, 0, False)
    dots(px, PAL["Y"], (15, 24), (16, 24))
    part(px, AUBURN, ell(14, 12, 7.8, 6.4), None, 0.5)
    face(px, SKIN, 11.4)
    part(px, AUBURN, ell(9, 16.4, 2, 6), None, 0.5)
    part(px, AUBURN, ell(14, 9, 6, 2.2), lambda x, y: y > 8.4 + (x > 14) * 0.8, 0.5)
    stamp(px, ".K.\nKaK\nKtK\n.K.", 15, 18)
    part(px, BRASS, ell(15.4, 6.8, 7.2, 4.8, 2.4), lambda x, y: y > 7)
    part(px, BRASS, ell(16, 7.8, 8.2, 0.9, 4))
    stamp(px, ".KKK.\nKhaTK\nKaTtK\nKTttK\n.KKK.", 15, 2)
    return px


PAL.setdefault("a", rgb("#a8fff0")), PAL.setdefault("T", rgb("#3fd8c0")), PAL.setdefault("t", rgb("#1f7f7a"))
for make in (otis, mira, brann, vesper, elda, tobi, hron, kvido, rusty, nela):
    save("npc/%s_portrait.png" % make.__name__, make())
for make in (s_otis, s_mira, s_brann, s_vesper, s_elda, s_tobi, s_hron, s_kvido, s_rusty, s_nela):
    px = make()
    save("npc/%s_sprite.png" % make.__name__[2:], beside(px, [[CLEAR] * 32] + px[:22] + px[23:]))  # nádech: horní půlka o 1 px níž
finish()
