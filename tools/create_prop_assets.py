"""Textury herních prvků (assets/props): kámen, truhla, krystaly, trysky, pružiny, kotvy, mířidla, lis, pás, zámek, klíč, oheň a láva.
Smrtící = rudá a oranžová, pomocné = tyrkys a mosaz.
Spuštění: python tools/create_prop_assets.py [zvětšený náhled.png], potom godot --headless --import"""
import math

from make_room_tiles import noise, rgb
from pixel_art import CLEAR, PAL, art, beside, blank, blit, finish, outline, save

PAL.update({
    "t": rgb("#1a544e"), "T": rgb("#2fae97"), "a": rgb("#a8f5e0"),  # tyrkys: pomocné prvky
    "d": rgb("#3a2414"), "D": rgb("#6b4226"), "f": rgb("#96643a"),  # dřevo
    "1": rgb("#2b2428"), "2": rgb("#453a3c"), "3": rgb("#655654"), "4": rgb("#8d7b72"),  # kámen
})

# --- Padající kámen 16x16: klid (praskliny doutnají) a uvolněný (žhnou) ---
ROCK = """
KKKKKKKKKKKKKKKK
K43343x333432321
K33333xx33333221
K3343y3x33232221
.K333yy3333x221K
.K4333yx33xx221K
.K33433xyxx3211K
..K33333yx32221K
..K3x333x33221K.
..K3xx3xx22221K.
...K3yxx322211K.
...K333x32221K..
....K33222211K..
....K3222211K...
.....KK2211K....
.......KKKK.....
"""
save("props/rock.png", beside(art(ROCK, {"x": rgb("#7a2f1c"), "y": rgb("#b8542a")}), art(ROCK, {"x": PAL["R"], "y": PAL["O"]})))

# --- Truhla 28x24: zavřená, otevřená; dno je na spodním okraji ---
CHEST_BODY = """
.KKKKKKKKKKKKKKKKKKKKKKKKKK.
.KYBbffffffffffffffffffBBbK.
.KBBbDDDDDDDDDDDDDDDDDDBBbK.
.KBBbdddddddddddddddddd bbK.
.KBYbfDDDfDDDDDfDDDDDfDBYbK.
.KBBbDDDDDDDDDDDDDDDDDDBBbK.
.KBBbdddddddddddddddddd bbK.
.KBYbDfDDDDDfDDDDDDfDDDBYbK.
.KBBbDDDDDDDDDDDDDDDDDDBBbK.
.KYBBBBBBBBBBBBBBBBBBBBBBbK.
.KbbbbbbbbbbbbbbbbbbbbbbbbK.
.KKKKKKKKKKKKKKKKKKKKKKKKKK.
""".replace(" ", "b")
LID = """
...KKKKKKKKKKKKKKKKKKKKKK...
..KYBbffffffffffffffffYBbK..
.KYBbffDDDDDDDDDDDDDDffBBbK.
.KBBbDDDDDDDDDDDDDDDDDDBBbK.
.KBBbddddddddddddddddddBbbK.
.KBYbDDDDDDDDDDDDDDDDDDBYbK.
.KYBBBBBBBBBBBBBBBBBBBBBBbK.
"""
LATCH = art("KKKKKK\nKYYYBK\nKYKKBK\nKBKKbK\nKBbbbK\n.KKKK.")
closed = blank(28, 24)
blit(closed, art(CHEST_BODY), 0, 12)
blit(closed, art(LID), 0, 6)
blit(closed, LATCH, 11, 10)
opened = blank(28, 24)
blit(opened, art(LID), 0, 1)
for y, tone in ((8, "K"), (9, "d"), (10, "b"), (11, "Y"), (12, "w")):  # vnitřek víka a záře zevnitř
    for x in range(2, 26):
        opened[y][x] = PAL["K" if x in (2, 25) else "b" if x in (3, 24) else tone]
blit(opened, art(CHEST_BODY), 0, 12)
for x in range(4, 24):
    opened[12][x] = PAL["w" if 8 < x < 19 else "Y"]
save("props/chest.png", beside(closed, opened))


# --- Krystaly: broušený dvojjehlan, 4 snímky (odlesk putuje po hraně) a obrys pro vidění skrz zeď ---
def gem(w, h, tones, glint):
    """tones: levá světlá, levá, pravá, pravá tmavá; pás uprostřed oddělí horní a dolní fazety."""
    px, cx, girdle = blank(w, h), (w - 1) / 2.0, h * 0.4
    for y in range(1, h - 1):
        part = (y + 0.5) / girdle if y < girdle else (h - 0.5 - y) / (h - girdle)
        half = (w / 2.0 - 1.2) * min(1.0, part)
        for x in range(w):
            u = x - cx
            if abs(u) > half + 0.2:
                continue
            left = u < -half * 0.15
            side = abs(u) > half * 0.5
            i = (1 if side else 0) if left else (3 if side else 2)
            if y >= girdle:
                i = min(3, i + 1)
            px[y][x] = tones[i]
    if glint is not None:
        y = int(h * (0.22 + 0.17 * glint))
        for dx, dy in ((0, 0), (1, 0), (0, 1), (-1, 1)):
            x = int(cx - w * 0.14) + dx
            if px[y + dy][x] != CLEAR:
                px[y + dy][x] = rgb("#ffffff")
    outline(px)
    return px


def hollow(px, color):
    """Jen obrys tvaru: pohaslý krystal, nebo skrytý při vidění skrz zdi."""
    return [[color if c == PAL["K"] else CLEAR for c in row] for row in px]


def star(px, x, y, color="#ffffff"):
    for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
        if 0 <= y + dy < len(px) and 0 <= x + dx < len(px[0]):
            px[y + dy][x + dx] = rgb(color)


BLUE = [rgb(c) for c in ("#d8fbff", "#5fe4f8", "#2bb4e0", "#1b6fae")]
GOLD = [rgb(c) for c in ("#fff6cf", "#ffd45e", "#e69a2e", "#9a5a1c")]
MINT = [rgb(c) for c in ("#e2fff2", "#6ff0c0", "#2cc095", "#167360")]


def big_gem(glint):
    """Velký krystal kapitoly: tři zlaté krystaly v mosazné objímce."""
    px = blank(23, 27)
    blit(px, gem(9, 15, GOLD, None), 0, 9)
    blit(px, gem(9, 15, GOLD, None), 14, 9)
    blit(px, gem(13, 23, GOLD, glint), 5, 0)
    blit(px, art(".KKKKKKKKKKK.\nKYBBBTTTBBBbK\n.KbBBTaTBBbK.\n..KKKKKKKKK.."), 5, 19)
    return px


for name, make in (("crystal", lambda g: gem(13, 17, BLUE, g)), ("crystal_grand", big_gem)):
    frames = [make(g) for g in (None, 0, 1, 2)]
    star(frames[2], len(frames[2][0]) - 4, 4)
    save("props/%s.png" % name, beside(*frames, hollow(frames[0], rgb("#ffffff"))))
save("props/crystal_icon.png", gem(9, 11, BLUE, 1))
# křídlo okřídleného krystalu: nahoru, dolů (pravé, levé se zrcadlí)
save("props/wing.png", beside(art("""
......KKK.
....KKYYK.
..KKYYBK..
.KYYBBKK..
KBBBBBBK..
KbbBBKK...
.KKbbK....
...KK.....
"""), art("""
..........
.KKK......
KYYYKKK...
KBBBYYYKK.
KbBBBBBYYK
.KbbBBKKK.
..KKbbBK..
....KKK...
""")))

# --- Krystal dashe 13x15: mátová hvězdice se šipkou, vedle pohaslá objímka ---
SHARD = """
......K......
.....KlK.....
.....KlK.....
....KlmmK....
.KKKKlmmKKKK.
.KllllmmnnnK.
..KllmmmnnK..
...KlwwwnK...
..KllmwwnnK..
.KllllwnnnoK.
.KKKKmmnKKKK.
....KmnoK....
.....KnK.....
.....KoK.....
......K......
"""
shard = art(SHARD, {"l": MINT[0], "m": MINT[1], "n": MINT[2], "o": MINT[3]})
save("props/dash_shard.png", beside(shard, hollow(shard, rgb("#6ff0c0"))))

# --- Parní tryska 18x9 (klid, varování, výron) a obláčky páry 12x12 (4 velikosti) ---
VENT = """
..KKKKKKKKKKKKKK..
.KYBhKhhKhhKhhKbK.
.KBBhKhhKhhKhhKbK.
KKKKKKKKKKKKKKKKKK
KLssBBBBBBBBBBssSK
KsYSbbbbbbbbbbSYSK
KKKKKKKKKKKKKKKKKK
"""
save("props/vent.png", beside(*(art(VENT, {"h": rgb(c)}) for c in ("#2a1c1c", "#ff7a3c", "#ffe0a0"))))
frames = []
for i, r in enumerate((2.2, 3.4, 4.6, 5.4)):
    px = blank(12, 12)
    for bx, by, br in ((0, 0, 1.0), (-0.45, 0.3, 0.62), (0.5, 0.25, 0.6), (0.15, -0.45, 0.6)):
        for y in range(12):
            for x in range(12):
                dx, dy = x + 0.5 - 6 - bx * r, y + 0.5 - 6 - by * r
                if dx * dx + dy * dy <= (br * r * 0.85) ** 2:
                    lit = (dx + dy) / (br * r)
                    px[y][x] = rgb("#ffffff" if lit < -0.25 else "#dfe6ee" if lit < 0.55 else "#a9b4c4")
    frames.append(px)
save("props/steam.png", beside(*frames))

# --- Pružina 18x18, 3 stupně stlačení; pata na spodním okraji ---
frames = []
for top in (2, 6, 9):
    px = blank(18, 18)
    n = 15 - (top + 4)  # výška vinutí
    for k in range(n):
        y, turn = top + 4 + k, k * 9 // n
        for x in range(4, 14):
            if (turn % 3) == 0:
                px[y][x] = PAL["Y" if x < 7 else "B" if x < 11 else "b"]
            elif (turn % 3) == 1:
                px[y][x] = PAL["b"] if x > 9 else px[y][x]
            elif x < 8:
                px[y][x] = PAL["b"]
    outline(px)
    blit(px, art(".KKKKKKKKKKKKKKKK.\nKaaaaaaaaaaaaaaTTK\nKTTTTTTTTTTTTTTttK\n.KKKKKKKKKKKKKKKK."), 0, top)
    blit(px, art("KKKKKKKKKKKKKKKKKK\nKYBBBBBBBBBBBBBBbK\nKbbKbbbbbbbbbbKbbK"), 0, 15)
    frames.append(px)
save("props/spring.png", beside(*frames))


# --- Kotva pro hák 19x19: ozubené kolo s okem; normální a zaměřená, křehká a praskající ---
def anchor(rim, eye, crack=None):
    px, c = blank(19, 19), 9
    for y in range(19):
        for x in range(19):
            dx, dy = x - c, y - c
            d = (dx * dx + dy * dy) ** 0.5
            tooth = d <= 8.6 and (abs(dx) <= 1 or abs(dy) <= 1 or abs(abs(dx) - abs(dy)) <= 1)
            if d <= 6.6 or tooth:
                light = 0 if dx + dy < -4 else 1 if dx + dy < 5 else 2
                px[y][x] = rim[light]
            if d <= 4.6:
                px[y][x] = PAL["K"]
            if d <= 3.3:
                px[y][x] = eye[0 if dx + dy < -1 else 1]
            if d <= 1.2:
                px[y][x] = PAL["K"]
    outline(px)
    if crack:
        for x, y in ((3, 5), (4, 6), (5, 6), (6, 5), (13, 4), (13, 5), (14, 6), (12, 13), (13, 14), (13, 15), (5, 13), (4, 14), (6, 12)):
            px[y][x] = crack
    return px


BRASS, BRIGHT = [PAL[c] for c in "YBb"], [PAL[c] for c in "wYB"]
RUST = [rgb(c) for c in ("#b98a78", "#8a5648", "#563430")]
TEAL, LIT = [PAL["T"], PAL["t"]], [PAL["a"], PAL["T"]]
save("props/anchor.png", beside(anchor(BRASS, TEAL), anchor(BRIGHT, LIT), anchor(RUST, TEAL, PAL["K"]), anchor(RUST, [PAL["O"], PAL["R"]], PAL["R"])))

# --- Mířidla 17x17: hasák mimo dosah, v dosahu, na nepřítele (i hák); hák mimo dosah, na kotvu ---
CROSS = """
.................
.................
.................
........o........
........o........
........o........
.................
.................
...ooo..o..ooo...
.................
.................
........o........
........o........
........o........
.................
.................
.................
"""
RING = """
.................
.................
........o........
........o........
.....ooo.ooo.....
....o.......o....
....o.......o....
....o.......o....
..oo....o....oo..
....o.......o....
....o.......o....
....o.......o....
.....ooo.ooo.....
........o........
........o........
.................
.................
"""
CORNERS = """
.................
.oooo.......oooo.
.o.............o.
.o.............o.
.o.............o.
.................
........o........
........o........
......oo.oo......
........o........
........o........
.................
.o.............o.
.o.............o.
.o.............o.
.oooo.......oooo.
.................
"""
frames = []
for shape, color in ((CROSS, "#c4b8a4"), (RING, "#ecc878"), (CORNERS, "#ff4a2c"), (CROSS, "#b98a3e"), (RING, "#6ff0d0")):
    px = art(shape, {"o": rgb(color)})
    outline(px)
    frames.append(px)
save("props/reticle.png", beside(*frames))

# --- Lis: těleso 32x18 (levý kraj 8, střed 16, pravý kraj 8), hlava 32x12, píst 8x8, kontrolka 8x8 (klid, výstraha) ---
px = blank(32, 16)
for y in range(16):
    for x in range(32):
        n = noise(x, y, 71)
        c = "Y" if y == 1 else "b" if y == 14 else "B" if y in (2, 13) else "s" if n > 0.1 else "S"
        if y in (3, 12): c = "K"
        if y in (0, 15) or x in (0, 31): c = "K"
        elif x in (1, 2, 29, 30): c = "Y" if x == 1 else "b" if x == 30 else "B"
        px[y][x] = PAL[c]
for x in (5, 26, 12, 19):
    px[5][x] = px[10][x] = PAL["L"]
    px[6][x] = px[11][x] = PAL["S"]
save("props/crusher_body.png", px)
px = blank(32, 12)
for y in range(12):
    for x in range(32):
        tooth = abs((x % 8) - 3.5)  # zuby dole, 4 na dlaždici a půl
        if y < 7:
            c = "K" if y == 0 or x in (0, 31) else "O" if y == 1 else "r" if y == 6 else "R"
            if 1 < y < 6 and (x + y) % 8 < 3: c = "K"  # výstražné pruhy
        else:
            half = 4.0 - (y - 7) * 0.9
            c = "." if tooth > half else "K" if tooth > half - 1.0 or y == 11 else "W" if x % 8 < 4 else "L"
        px[y][x] = PAL[c]
save("props/crusher_head.png", px)
save("props/crusher_rod.png", art("KWLLssSK\n" * 6 + "KLsssSSK\nKSSSSSSK"))
save("props/crusher_lamp.png", beside(art("..KKKK..\n.KYBBbK.\nKYrrrrbK\nKBrORrbK\nKBrRrrbK\nKBrrrrbK\n.KbbbbK.\n..KKKK.."), art("..KKKK..\n.KYBBbK.\nKYRRRRbK\nKBRwwRbK\nKBRwORbK\nKBRRRRbK\n.KbbbbK.\n..KKKK..")))

# --- Pás: rám 32x16 (levý kraj 8, střed 16, pravý kraj 8) a posuvný vzor 32x16 (řádek 0 doprava, 1 doleva) ---
px = blank(32, 16)
for y in range(16):
    for x in range(32):
        c = "K" if y in (0, 4, 15) or x in (0, 31) else "S" if y < 4 else "Y" if y == 5 else "b" if y == 14 else "S"
        if y in (6, 13): c = "B"
        px[y][x] = PAL[c]
save("props/belt.png", px)
right = blank(32, 16)
for x in range(32):
    for y in (1, 2, 3):
        right[y][x] = PAL["K" if x % 4 == 0 else "L" if y == 1 else "s"]
CHEVRON = art("Tt...\n.TTt.\n..aTt\n..aTt\n.TTt.\nTt...")
for x in (1, 9, 17, 25):
    blit(right, CHEVRON, x, 7)
save("props/belt_move.png", right + [r[::-1] for r in right])
WHEEL = "..KKKK..\n.KYYBBK.\nKYBBBBbK\nKYBxyBbK\nKBByxBbK\nKBBBBbbK\n.KbbbbK.\n..KKKK.."
save("props/belt_wheel.png", beside(art(WHEEL, {"x": PAL["K"], "y": PAL["W"]}), art(WHEEL, {"x": PAL["W"], "y": PAL["K"]})))

# --- Zámek: deska 24x24 na okraje (9 dílů), štítek 14x14 (klid, záře) a létající klíč 18x11 (2 snímky) ---
px = blank(24, 24)
for y in range(24):
    for x in range(24):
        edge = min(x, y, 23 - x, 23 - y)
        c = "K" if edge in (0, 3) else ("Y" if x < 3 or y < 3 else "b") if edge == 1 else "B" if edge == 2 else "s" if noise(x, y, 81) > 0.1 else "S"
        px[y][x] = PAL[c]
save("props/lock_plate.png", px)
LOCK = """
..KKKKKKKKKK..
.KYYYYYYYYYBK.
KYBBBBBBBBBBbK
KYBBBhhhhBBBbK
KYBBhKKKKhBBbK
KYBBhKKKKhBBbK
KYBBhKKKKhBBbK
KYBBBhKKhBBBbK
KYBBBhKKhBBBbK
KYBBhKKKKhBBbK
KYBBhhhhhhBBbK
KBbbbbbbbbbbbK
.KbbbbbbbbbbK.
..KKKKKKKKKK..
"""
save("props/lock.png", beside(art(LOCK, {"h": PAL["b"]}), art(LOCK, {"h": PAL["w"]})))
KEY = """
..KKKKK...........
.KYYYYBK..........
KYwKKKYBKKKKKKKKK.
KYKKTKKBYYwYYYYYYK
KYKTaTKBBBBBBBBBBK
KYKKTKKBKKKKBKBBKK
KBBKKKBBK..KBKBbK.
.KBBBBbK...KbKBbK.
..KKKKK.....K.KK..
"""
save("props/key.png", art(KEY))

# --- Oheň 26x34 (hořící trosky, jen dekorace): 8 snímků, jazyky se vlní dokola, dole ohořelé trámy ---
FRAMES, HEAT = 8, [rgb(c) for c in ("#8e1f22", "#d8402a", "#ff7a2c", "#ffb84a", "#fff0b0")]
TONGUES = ((12.5, 25, 6.4, 0.0), (7.0, 16, 4.4, 2.1), (18.5, 18, 4.6, 4.0), (15.5, 21, 3.4, 5.2))  # osa, výška, šířka, fáze
DEBRIS = art("""
......................KK..
..KK................KKeK..
.KeeKKK....KKKK...KKCeK...
.KKCeeCKKKKeeCRKKKCeCKKK..
KeKKKCeeRCeCCKKKCeCKKKeCK.
KCCRKKKCOeCKKCeRCKKKCRCCKK
KKKKKKKKKKKKKKKKKKKKKKKKKK
""")
frames = []
for f in range(FRAMES):
    px, turn = blank(26, 34), 2 * math.pi * f / FRAMES
    for k in range(31):
        for x in range(26):
            heat = 0.0
            for axis, tall, wide, phase in TONGUES:
                tall *= 1 + 0.14 * math.sin(turn * 2 + phase)
                if k < tall:
                    up = k / tall
                    lean = 3.4 * up * math.sin(turn + phase - k * 0.32)
                    half = wide * min(1.0, 0.75 + up) * (1 - up) ** 0.7
                    heat = max(heat, (1 - abs(x + 0.5 - axis - lean) / max(half, 0.6)) * (1.15 - 0.75 * up) + 0.12)
            if heat > 0.12:
                px[31 - k][x] = HEAT[min(4, int(heat * 4.6))]
    for tip in ((9 + f % 3, 3 + (8 - f) % 8), (17 - f % 2, 6 + (4 - f) % 8)):  # odtržené plamínky
        px[tip[1]][tip[0]] = px[tip[1] + 1][tip[0]] = HEAT[2]
    blit(px, DEBRIS, 0, 27)
    frames.append(px)
save("props/fire.png", beside(*frames))

# --- Láva: 8 snímků 32x44, vodorovně navazuje. Řádky 0-11 hladina (povrch na řádku 6), 12-43 hloubka (navazuje i svisle) ---
MELT = [rgb(c) for c in ("#3a1418", "#6a1c1c", "#a82a1c", "#e2501e", "#ff8e2e", "#ffd060", "#fff4c0")]
CELLS = [(4, 5), (15, 2), (26, 7), (9, 14), (21, 15), (31, 20), (3, 25), (14, 25), (25, 28)]  # středy ztuhlých ker


def melt(x, y, turn):
    """Kry krouží kolem svých středů, mezi nimi prosvítají žhavé praskliny; vzdálenost se měří přes okraj dlaždice."""
    near = []
    for i, (cx, cy) in enumerate(CELLS):
        dx = abs(x - cx - 1.6 * math.sin(turn + i * 2.4)) % 32
        dy = abs(y - cy - 1.2 * math.cos(turn + i * 1.7)) % 32
        near.append(math.hypot(min(dx, 32 - dx), 1.35 * min(dy, 32 - dy)))
    a, b = sorted(near)[:2]
    return 5 if b - a < 0.7 else 4 if b - a < 1.5 else 3 if b - a < 2.5 else 2 if a > 2.6 else 1


frames = []
for f in range(8):
    px, turn = blank(32, 44), 2 * math.pi * f / 8
    for x in range(32):
        for y in range(32):
            px[12 + y][x] = MELT[melt(x, y, turn)]
        top = 6 + round(1.1 * math.sin(2 * math.pi * x / 32 + turn) + 0.7 * math.sin(4 * math.pi * x / 32 - turn))
        for y in range(top, 12):
            deep = y - top
            px[y][x] = MELT[6 if deep == 0 else 5 if deep == 1 else 4 if deep == 2 or (deep == 3 and (x + y) % 2) else max(3, melt(x, y + 20, turn))]
    frames.append(px)
save("props/lava.png", beside(*frames))
save("props/lava_bubble.png", beside(  # roste, praská
    art(".......\n.......\n.......\n...O...\n..OwO..\n..ROR..\n..RRR.."),
    art(".......\n..OOO..\n.OwwOO.\n.OwOOR.\n.OOOOR.\n.ROORR.\n..RRR.."),
    art("w..O..w\n.O...O.\nO.....O\n.......\n.O...O.\nROO.OOR\n.RRRRR.")))

finish()
