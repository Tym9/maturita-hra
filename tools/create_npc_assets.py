"""Postavy do assets/npc: portrét 32x32 do dialogu a sprite 48x24 (2 snímky dýchání po 24x24).
Světlo jde zleva shora, obrys je tmavý odstín výplně. Spuštění: python tools/create_npc_assets.py [náhled.png]"""
import math

from make_room_tiles import rgb
from pixel_art import CLEAR, PAL, art, beside, blank, blit, finish, outline, save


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


def part(px, tones, shape, cut=None):
    """Vybarví tvar bez výřezu cut dvěma odstíny s obrysem."""
    inside, light = shape
    body = {(x, y) for y in range(len(px)) for x in range(len(px[0])) if inside(x, y) and not (cut and cut(x, y))}
    for x, y in body:
        for a, b in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if (a, b) not in body and 0 <= b < len(px) and 0 <= a < len(px[0]) and not (cut and cut(a, b)):
                px[b][a] = tones[4]
    for x, y in body:
        px[y][x] = tones[1 if light(x, y) < 0.4 else 2]


def dots(px, color, *pts):
    for x, y in pts:
        px[y][x] = color


def stamp(px, text, x, y, /, **extra):
    blit(px, art(text, {**GLASS, **extra}), x, y)


# --- Portréty -----------------------------------------------------------------------------------

def scene(color):
    """Pozadí portrétu: jedna tmavá plocha v barvě postavy."""
    return [[tuple(int(a + (b - a) * 0.3) for a, b in zip(rgb("#15111a"), rgb(color)))[:3] + (255,)] * 32 for _ in range(32)]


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
    part(px, GREY, ell(15.5, 14, 10, 6.5), lambda x, y: y < 9)  # rozježené vlasy po stranách
    head(px, SKIN)
    eyes(px, "#4a86a8", WHITE[1], True)
    part(px, WHITE, ell(15.5, 22.5, 7.6, 6.2, 2.3), lambda x, y: y < 18 + (abs(x - 15.5) < 2) - (abs(x - 15.5) > 5.5) * 3)
    part(px, WHITE, poly((8, 21), (12, 17.6), (15.5, 19), (19, 17.6), (23.5, 21), (19, 21.8), (15.5, 20.6), (12, 21.8)))  # knír
    dots(px, rgb("#8a3c3c"), (15, 22), (16, 22))
    part(px, LEATHER, ell(15.5, 8, 7.6, 1.6, 4))
    for x in (8, 16):  # brýle na čele
        stamp(px, ".KKKKK.\nKYYBBbK\nKYhGgbK\nKBGGgbK\nKBGggbK\n.KbbbK.", x, 5)
    return px


def mira():
    px = scene("#3fa394")
    torso(px, TEAL)
    dots(px, PAL["Y"], (9, 29), (9, 31), (6, 27), (7, 27), (24, 27), (25, 27))
    part(px, WHITE, ell(15.5, 13, 9.2, 9.4), lambda x, y: y > 19)
    head(px, SKIN)
    part(px, WHITE, ell(14.5, 8.5, 9, 6), lambda x, y: y > 7 + (x - 9) * 0.32 and x < 21 and x > 8)  # sčesaná patka
    eyes(px, "#3a9a8c", WHITE[2])
    mouth(px, SKIN, "mmml")
    dots(px, SKIN[3], (10, 11), (10, 12), (11, 16), (11, 17), (12, 18), (12, 19))  # jizva přes oko
    stamp(px, ".YYY.\nY...B\nY...B\nY...b\n.Bbb.", 17, 12)
    dots(px, PAL["B"], (22, 16), (22, 17), (23, 18), (23, 19), (23, 20))  # řetízek
    dots(px, rgb("#e4ffff"), (18, 13))
    part(px, RED, ell(15.5, 25.5, 7.6, 2.8, 3))
    part(px, RED, poly((18, 26), (23, 26), (24, 32), (20, 32)))
    return px


def smith(px, skin, beard, apron, long_beard):
    """Široká ramena, zástěra, plnovous."""
    part(px, apron, ell(15.5, 35, 7.6, 9, 5))
    head(px, skin, 7.6, 8.4)
    part(px, beard, ell(15.5, 21, 8.4, long_beard, 2.3), lambda x, y: y < 18 - (abs(x - 15.5) > 5.5) * 5 + (abs(x - 15.5) < 2))
    part(px, beard, poly((10, 20), (13, 17.6), (18.5, 17.6), (21.5, 20), (15.5, 19.6)))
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
    part(px, NIGHT, ell(15.5, 14, 10, 11, 2.6))
    head(px, SKIN)
    part(px, NIGHT, ell(16.5, 8, 9.4, 6.4), lambda x, y: y > 10.5 - (x - 13) ** 2 * 0.05 and 7 < x < 24)  # rovná ofina
    part(px, NIGHT, ell(7.5, 16, 2, 7)), part(px, NIGHT, ell(23.5, 16, 2, 7))
    dots(px, PAL["O"], (20, 4), (21, 5), (22, 6), (21, 4), (22, 5), (23, 7))  # oranžový pramen
    for x in (9, 16):  # svářečské brýle
        stamp(px, ".KKKKK.\nKLsssSK\nKhGGGgK\nKGGGggK\nKGggggK\n.KKKKK.", x, 11)
    mouth(px, SKIN, "lmmm\n..m.", 14, 20)
    part(px, ORANGE, ell(15.5, 25, 6.4, 1.8, 3))
    return px


def elda():
    px = scene("#8a62b4")
    torso(px, PURPLE)
    part(px, WHITE, ell(15.5, 3.6, 4.8, 3.6))  # drdol
    part(px, WHITE, ell(15.5, 13, 9, 9), lambda x, y: y > 18)
    head(px, SKIN, 7, 8.4)
    part(px, WHITE, ell(15.5, 8.5, 8.6, 5), lambda x, y: y > 6.5 + abs(x - 15.5) * 0.55)
    stamp(px, "DD.\n.DD", 11, 13, D=SKIN[4]), stamp(px, ".DD\nDD.", 18, 13, D=SKIN[4])  # smějící se oči
    dots(px, WHITE[2], (11, 11), (12, 11), (13, 11), (18, 11), (19, 11), (20, 11))
    dots(px, SKIN[2], (10, 15), (21, 15), (9, 13), (22, 13), (12, 19), (19, 19), (12, 20), (19, 20), (14, 9), (15, 9), (16, 9), (17, 9))  # vrásky
    dots(px, rgb("#f09a86"), (10, 17), (11, 17), (20, 17), (21, 17), (11, 18), (20, 18))
    for x in (9, 17): stamp(px, ".BBBB.\nY....B\nY....b\nB....b\n.BBbb.", x, 12)  # kulaté brýle
    dots(px, PAL["B"], (15, 13), (16, 13))
    mouth(px, SKIN, "m..m\n.mm.", 14, 20)
    part(px, PURPLE, poly((5, 27), (13, 23), (15.5, 29), (18, 23), (26, 27), (18, 33), (13, 33)))  # šátek
    stamp(px, ".KK.\nKaTK\nKTtK\n.KK.", 14, 27)
    return px


def tobi():
    px = scene("#4c78b4")
    torso(px, CLOTH, 11.5)
    part(px, BLUE, ell(15.5, 35, 6, 6.5, 5))
    for x in (10, 21): part(px, BLUE, ell(x, 28, 1.2, 4, 4))
    dots(px, PAL["Y"], (10, 30), (21, 30))
    part(px, BROWN, ell(15.5, 14, 9.4, 8), lambda x, y: y > 20)
    head(px, SKIN, 7.4, 7.8, 16)
    part(px, BROWN, ell(15.5, 10, 8.6, 4), lambda x, y: y > 11 + (x * 7 % 5) * 0.6)  # rozcuchaná ofina
    eyes(px, "#4c9a50", BROWN[2], False, 14)
    dots(px, SKIN[2], (10, 18), (12, 19), (11, 18), (19, 19), (21, 18))  # pihy
    dots(px, SKIN[3], (12, 18), (20, 18))
    mouth(px, SKIN, "mmmmm\n.wKw.", 14, 21)
    part(px, LEATHER, ell(15.5, 6.5, 9.6, 4.6, 2.4), lambda x, y: y > 8)  # čepice se štítkem
    part(px, LEATHER, ell(19, 9.2, 8, 1.3, 3))
    dots(px, LEATHER[0], (15, 2), (16, 2))
    return px


def kvido():
    px = scene("#d8a848")
    part(px, LEATHER, ell(26, 24, 5, 9, 4))  # krosna za zády
    stamp(px, "KKKKKKKK\nKYBBBBbK\nKKKKKKKK", 23, 19)
    torso(px, GREEN, 12.5)
    part(px, CLOTH, poly((12, 25), (19, 25), (15.5, 33)))
    part(px, BROWN, ell(15.5, 13.5, 8.8, 7), lambda x, y: y > 19)
    head(px, SKIN, 6.8, 8.8)
    eyes(px, "#8a6a2a", BROWN[2])
    dots(px, BROWN[2], (18, 10), (19, 10), (20, 10), (21, 11))  # zdvižené obočí
    stamp(px, "v......v\nvv.vv.vv\n.vvvvvv.", 12, 18, v=BROWN[3])  # nakroucený knír
    dots(px, BROWN[1], (13, 19), (16, 19), (14, 20))
    mouth(px, SKIN, ".mmm\nl...", 14, 22)
    stamp(px, "KKK.KKK\nKRRKrrK\nKRrKrrK\nKKK.KKK", 12, 25)  # motýlek
    part(px, NIGHT, ell(15.5, 3.5, 6.4, 5.5, 6))  # cylindr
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
    part(px, AUBURN, ell(15.5, 18, 10, 12, 2.6))  # dlouhé vlasy za rameny
    torso(px, ORANGE, 12)
    part(px, CLOTH, poly((12, 24), (19, 24), (15.5, 31)))
    dots(px, PAL["Y"], (10, 30), (21, 30))
    head(px, SKIN, 6.8, 8.4)
    part(px, AUBURN, ell(15.5, 10, 8.4, 4.4), lambda x, y: y > 8 + abs(x - 13) * 0.45)
    for x, y in ((7, 20), (24, 20)): part(px, AUBURN, ell(x, y, 2.2, 8))
    eyes(px, "#6a4a9a", AUBURN[2])
    dots(px, rgb("#f09a86"), (10, 17), (11, 17), (20, 17), (21, 17))
    dots(px, SKIN[3], (20, 18), (21, 19))
    mouth(px, SKIN, "m...m\n.mmm.", 13, 20)
    part(px, BRASS, ell(15.5, 7, 9, 6, 2.4), lambda x, y: y > 7)  # mosazná přilba
    part(px, BRASS, ell(15.5, 7.8, 10.2, 1.2, 4))
    stamp(px, ".KKKK.\nKWWLsK\nKaaTsK\nKaTTSK\nKTTtSK\n.KKKK.", 13, 1, a=rgb("#e4ffff"))
    stamp(px, ".K.\nKaK\nKTK\nKtK\n.K.", 14, 27)  # krystal na krku
    return px


# --- Sprity 24x24 ve stylu Celeste jako hráč: plochy ve dvou odstínech (malé písmeno světlo, velké stín), 1 pixel = 1 pixel hry ---

FLAT = {k: rgb(v) for k, v in {
    "f": "#f2c9a0", "F": "#cf9474", "t": "#d89a6c", "T": "#a86c4c", "k": "#2a1a2c", "o": "#6a4030", "O": "#452a28", "b": "#4a4a5e", "B": "#333346",
    "y": "#e0b458", "Y": "#9a6a30", "s": "#a4a8b8", "S": "#62667a", "m": "#8a5a38", "M": "#5c3826", "r": "#d8432f", "R": "#982a34",
    "g": "#58e0d0", "e": "#f0e6d0"}.items()}
OLD, BEARD, TEAL2 = ("#e8e6ee", "#b0aec4"), ("#7a4a2c", "#563220"), ("#3fa394", "#2a6e6c")
SPRITES = {  # jméno: (barvy h vlasy, a kabát, c druhá látka, kresba)
    "otis": (OLD, ("#b8a88e", "#8a7a68"), ("#8a5a38", "#5c3826"), """
....ffffff
...ffffffff
..mmyyymyyym
..mmygymygym
..hhyyyfyyy
..hhfkffkff
..hhfkffkff
...hhhhhhhh
...hhhhhhhh
..ahhhhhhhA
.aahhhhhhHAA
.aachhhhHCAA
.aaccchHCCAA
.ffccccccCFF
...bbb.BBB
...bbb.BBB
...ooo.OOO
"""),
    "mira": (OLD, TEAL2, TEAL2, """
....hhhhhh
...hhhhhhhh
..hhhhhhhhhh
..hhhhhhhhfh
..hhhhffffff
..hhfkffyyy
..hhfkffyky
...hFfffyyy
...rrrrrrR
..rrrrrrrR
..rRaaaaaAA
.arraayaaAAA
.arRaaaaaAAA
.frraayaaAFF
..aRaaaaaAA
..aaaaaAAAA
..aaaa.AAAA
...ooo.OOO
"""),
    "brann": (BEARD, ("#d8432f", "#982a34"), ("#8a5a38", "#5c3826"), """
....tttttt
...tttttttt
...tttttttt
..Tthhtthht
..Tttkttktt..sss
..httkttktt.sssSS
..hhhhhhhhh.sssSS
..hhhhhhhhh...m
.ahhhhhhhhHA..m
.aahhhhhhHAA..m
.aachhhhHCAA..m
.aacchhHCCAAttm
.ttccccccCAAttm
..cccccccCC...m
...bbb.BBB....m
...bbb.BBB....m
..oooo.OOOO...m
"""),
    "vesper": (("#6e5296", "#48356a"), ("#4e587a", "#363d58"), ("#ee7a30", "#b8501e"), """
....hhhhhh
...hhhhhhhh
..hhhhhhhcch
..hhhhhhhhch
..hhhhffffff
..hhyyyyyyyy
..hhyggyyggy
..hhyyyyyyyy
..hhhFfffff
..hhcccccC
..hacccccCA
.aaaaccaaAAA
.aaaaaaaaAAA
.ffyyyyyyYFF
..aaaaaaaAA
...bbb.BBB
...bbb.BBB
...ooo.OOO
"""),
    "elda": (OLD, ("#8a62b4", "#5e4488"), ("#d8c8ac", "#a89478"), """
....hhh
...hhhhhhh
...hhhhhhhh
..hhhhhhhhhh
..hhhhffffff
..hhyyyfyyy
..hhykyfyky
..hhyyyfyyy
...hFfffff
...ccccccC...mm
..ccccgcccC.m
..cccccccCC.m
..aaccccCAA.m
..aaaccCAAffm
..aaaaaaaAA.m
..aaaaaaaAA.m
..aaaaaaaAA.m
...ooo.OOO..m
"""),
    "tobi": (BEARD, ("#4c78b4", "#345488"), ("#d8c8ac", "#a89478"), """
....mmmmmm
...mmmmmmmm
..mmmmmmmmmm
..hMMMMMMMMMM
..hhfffffff
..hhfkffkff
..hhfkffkff
...hFfffff
....ccccC
...caccaCC
...caaaaAC
...faaaaAF
....aaaAA
....aa.AA
....aa.AA
....oo.OOO
"""),
    "hron": (("#a09ca8", "#706c7a"), ("#5a6078", "#3e4358"), ("#8088a0", "#5c6278"), """
....aaaaaa
...aaaaaaaa
..aaaaayyaaa
..AAAAAAAAAAA
..hffffffff
..hffkffkff
..hffkffkff
..hhhhhhhhh
..hhhhhhhhh
.aahhhhhhhAA
.aachhhhHCAA
.aaccccccCAA
.ffccccccCFF
..cccccccCC
...bbb.BBB
...bbb.BBB
..oooo.OOOO
"""),
    "kvido": (BEARD, ("#6e9050", "#486638"), ("#6a5088", "#483560"), """
.....cccccC
.....cccccC
.....cccccC
.....rrrrrR
...ccccccccCC
....hffffff
....hfkffkf
....hfkffkf
.mm.hfhhhhh
mmmm.Fffff
yyyyaarraAA
mmmmaaeeaAA
mmmMaaeeaAA
yyyyffeeaFF
mmmM.aaaAA
.MM..bb.BB
.....bb.BB
....ooo.OOO
"""),
    "rusty": (BEARD, ("#4c78b4", "#345488"), TEAL2, """
....ssssss
...sssseess
..ssssseessS
..SSSSSSSSSSS
..htttttttt
..httkttktt
..httkttktt
..hhyyyyyyy
...yyYyYyYy
..aayyyyyYA
.aaaaaaaaAAA
.aaayaayaAAA
.aaaaaaaaAAA
.ttyyyyyyYTT
...aaa.AAA
...aaa.AAA
...ooo.OOO
"""),
    "nela": (("#a4522e", "#743422"), ("#ee7a30", "#b8501e"), ("#d8c8ac", "#a89478"), """
....yyyyyy
...yyyyggyy
..yyyyyggyyY
..YYYYYYYYYYY
..hhhffffff
..hhfkffkff
..hhfkffkff
.hhhhFffff
.hhhacccA
.hhaaacaaAA
.hhaaagaaAA
.hhaaaaaaAA
.hHffaaaaFF
..HaaaaaAA
...bbb.BBB
...bbb.BBB
...ooo.OOO
"""),
}


def sprite(hair, coat, cloth, text):
    """Dva snímky dýchání: v druhém je všechno nad koleny o 1 px níž. Chodidla na řádku 19, tělo na středu."""
    px, extra = blank(24, 24), dict(FLAT)
    for k, pair in zip("hac", (hair, coat, cloth)):
        extra[k], extra[k.upper()] = map(rgb, pair)
    kresba = art(text, extra)
    blit(px, kresba, 5, 20 - len(kresba))
    outline(px)
    return beside(px, [[CLEAR] * 24] + px[:17] + px[18:])


PAL.setdefault("a", rgb("#a8fff0")), PAL.setdefault("T", rgb("#3fd8c0")), PAL.setdefault("t", rgb("#1f7f7a"))
for make in (otis, mira, brann, vesper, elda, tobi, hron, kvido, rusty, nela):
    save("npc/%s_portrait.png" % make.__name__, make())
for name, spec in SPRITES.items():
    save("npc/%s_sprite.png" % name, sprite(*spec))
finish()
