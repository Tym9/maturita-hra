"""Textury běžných nepřátel (assets/enemies) a pastí (assets/hazards): pixel art bez externích knihoven.
Korporace = tmavá ocel, mosaz a rudé oko; smrtící = rudá a oranžová; dřevo a rez jako v room_tiles.png.
Spuštění: python tools/create_enemy_assets.py [zvětšený náhled.png], potom godot --headless --import"""
import os
import sys

from make_room_tiles import noise, rgb, write_png

ASSETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
CLEAR = (0, 0, 0, 0)
PAL = {
    ".": CLEAR, "K": rgb("#16111a"),
    "S": rgb("#35333f"), "s": rgb("#54525f"), "L": rgb("#8b8894"), "W": rgb("#c9c4c8"),  # ocel
    "b": rgb("#7a5226"), "B": rgb("#b98a3e"), "Y": rgb("#ecc878"),  # mosaz
    "p": rgb("#5b3f96"), "P": rgb("#9a72e8"), "q": rgb("#d9c4ff"),  # krystal
    "C": rgb("#33232a"), "c": rgb("#56343a"), "e": rgb("#74484a"),  # kabát
    "r": rgb("#8e1f22"), "R": rgb("#ff4a2c"), "O": rgb("#ffb35c"), "w": rgb("#fff0cc"),  # rudé oko, žár
}
sheets = {}


def art(text):
    rows = text.strip("\n").split("\n")
    assert len({len(r) for r in rows}) == 1, [(i, len(r)) for i, r in enumerate(rows)]
    return [[PAL[c] for c in r] for r in rows]


def blank(w, h):
    return [[CLEAR] * w for _ in range(h)]


def blit(dst, src, ox, oy):
    for y, row in enumerate(src):
        for x, c in enumerate(row):
            if c[3] and 0 <= oy + y < len(dst) and 0 <= ox + x < len(dst[0]):
                dst[oy + y][ox + x] = c


def beside(*frames):
    return [sum((f[y] for f in frames), []) for y in range(len(frames[0]))]


def outline(px, color=PAL["K"]):
    src = [row[:] for row in px]
    for y in range(len(px)):
        for x in range(len(px[0])):
            if src[y][x] == CLEAR and any(0 <= y + b < len(px) and 0 <= x + a < len(px[0]) and src[y + b][x + a] != CLEAR for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                px[y][x] = color


def save(name, px):
    path = os.path.join(ASSETS, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    write_png(path, px)
    sheets[name] = px


def ball(px, cx, cy, r, tones, outline=PAL["K"]):
    """Koule se světlem zleva shora: tones od nejsvětlejšího po nejtmavší."""
    for y in range(len(px)):
        for x in range(len(px[0])):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            d = (dx * dx + dy * dy) ** 0.5
            if d <= r:
                light = (dx * 0.6 + dy * 0.8) / r  # -1 (světlo) .. 1 (stín)
                px[y][x] = tones[min(len(tones) - 1, max(0, int((light + 1.0) / 2.0 * len(tones))))]
            elif d <= r + 1.0:
                px[y][x] = outline


# --- Hlídka: hodinový voják s obuškem, kouká doleva (klíček na zádech kreslí patrol_guard.gd) ---
GUARD_TOP = art("""
........KKKKKKK.........
.......KYYBBBBbK........
......KYBBBBBBBbK.......
......KBBBBBBBBbK.......
.....KKKKKKKKKKKKK......
......KRwRKSsssSK.......
......KrRrKSsssSK.......
......KKKKKSSSSSK.......
.....KYBBBBBBBBBbK......
....KLLsssssssssSSK.....
..K.KLsseeeeeeesSSK.....
.KRKKLseYccccYcCsSKKK...
.KOKKsseeccccccCsSKbK...
.KRKbBseYccccYcCsSKKK...
..KKKKseeccccccCSSK.....
..KBKKbbbbbYBbbbbbK.....
..KbK.KcccccccCCCK......
""")
LEG = art("""
KSsK.
KSsK.
KbbBK
KKKKK
""")


def guard(front, back, bob):
    px = blank(24, 24)
    for x in (6 + front, 12 + back):
        blit(px, LEG[:1] + LEG, x, 19)
    blit(px, GUARD_TOP, 0, 3 + bob)
    return px


for i, pose in enumerate([(0, 0, 0), (-2, 2, 0), (2, -1, -1)]):
    save("enemies/patrol_%d.png" % i, guard(*pose))

# --- Dron: ocelová koule s mosazným prstencem a rudým okem (malá Matka dronů) ---
for i, blade in enumerate([7, 3, 5]):
    px = blank(24, 24)
    for side in (-1, 1):
        cx = 12 + side * 8
        for k in range(4):  # rameno rotoru
            for w in (0, 1):
                px[7 + k // 2 + w][int(cx - side * (k + 1) - (side < 0))] = PAL["b" if w else "B"]
        for y in (5, 6):
            px[y][cx - (side < 0)] = PAL["B"]
        for x in range(-(blade // 2), blade // 2 + 1):
            px[4][cx - (side < 0) + x] = PAL["W" if abs(x) < 2 else "L"]
    ball(px, 12, 12, 6.5, [PAL["L"], PAL["s"], PAL["s"], PAL["S"]])
    for x in range(5, 19):  # prstenec
        if px[14][x] != PAL["K"]:
            px[14][x], px[15][x] = PAL["Y" if x < 10 else "B"], PAL["b"]
    blit(px, art(".KKKK.\nKrRRrK\nKRwORK\nKRORRK\nKrRRrK\n.KKKK."), 9, 8)
    for x, y in ((10, 19), (13, 19)):  # drapáky
        px[y][x] = px[y + 1][x + (1 if x > 11 else -1) * (i == 1)] = PAL["s"]
    save("enemies/drone_%d.png" % i, px)

# --- Střelec: kouká doprava, kotel na zádech, plynová maska, parní puška; druhý snímek je výstřel ---
SHOOTER = art("""
........KKKKKK..........
.......KssLLLsK.........
......KSssssLLsK........
......KSSsssssssK.......
.....KKKKKKKKKKKKK......
.......KCcKRwRK.........
..KKKK.KCcKrRrK.........
.KYBbK.KCccKKKKK........
.KBBbKKKCccKBbBbK.......
.KBrbKsKKKKKKKKK........
.KRObKscccceeK..........
.KBrbKccccceeK..........
.KBBbKccccceKK..........
.KYBbKCcccesLK..........
.KBBbKCccccKK...........
..KKKKbbbbYBbK..........
.....KCcccccCK..........
.....KCCcccCCK..........
.....KCCKKKCCK..........
.....KSsK.KSsK..........
....KKbbKKKbbBK.........
....KKKKK.KKKKK.........
""")
RIFLE = art("""
....KKKKKK......
KKKKBYBBBbKKKKKK
KbbBBBBBBBLLLLsK
KbbKKsLKKKSSSSSK
KKK.KKKK..KKKKKK
""")
FLASH = art("..O\n.Ow\nOww\n.Ow\n..O")


def shooter(fire):
    px = blank(24, 24)
    blit(px, SHOOTER, 0, 2)
    blit(px, RIFLE, 8 - 2 * fire, 11)
    if fire:
        blit(px, [r[::-1] for r in FLASH], 21, 11)
    return px


save("enemies/shooter.png", beside(shooter(0), shooter(1)))

# --- Střela: žhavé jádro letí doprava, za ním kouř ---
save("enemies/steam_bullet.png", art("""
............
............
............
.....KKKKK..
...rrRRRRRK.
.ss.rROOwwRK
s..ssROwwwRK
.ss.rROOwwRK
...rrRRRRRK.
.....KKKKK..
............
............
"""))

# --- Lezec: krunýř s krystalem na zádech, kouká doprava, 2 snímky nohou ---
CRAWLER = art("""
......KK........
.....KqPK.KK....
..KK.KPpKKqPK...
.KqPKKPpKKPpKK..
.KPpeeeeeeeeeKK.
KeeccecceccecRwK
KccCccCccCccCRRK
.KCCCCCCCCCCCKK.
""")
STEPS = [art("..e..e...e......\n.e..e....e......"), art("...e..e...e.....\n...e...e..e.....")]
frames = []
for step in STEPS:
    px = blank(16, 10)
    blit(px, step, 0, 8)
    blit(px, CRAWLER, 0, 0)
    frames.append(px)
save("enemies/crawler.png", beside(*frames))

# --- Tlaková mina 32x32: 3 velikosti (nafukování), dole totéž rozžhavené ---
rows = []
for tones, band in ((["L", "s", "S", "S"], "BbR"), (["O", "R", "R", "r"], "wOw")):
    frames = []
    for r in (7, 9, 11):
        px = blank(32, 32)
        for sx, sy in ((0, -1), (0, 1), (-1, 0), (1, 0), (-1, -1), (1, -1), (-1, 1), (1, 1)):  # trny
            for k in range(r - 1, r + 4):
                d = round(k * 0.72) if sx and sy else k
                at = {1: (15 + d, 14 + d), -1: (16 - d, 17 - d), 0: (15, 16)}
                for x in at[sx]:
                    for y in at[sy]:
                        px[y][x] = PAL["L" if k == r + 3 else "b"]
        outline(px)
        ball(px, 16, 16, r - 0.5, [PAL[t] for t in tones])
        for x in range(32):  # mosazný pás s nýty
            if px[16][x] != CLEAR and px[16][x] != PAL["K"] and abs(x + 0.5 - 16) < r - 0.5:
                px[15][x] = PAL[band[0]] if (x - 16) % 4 else PAL["Y"]
                px[16][x] = PAL[band[1]]
        blit(px, art(".KK.\nKROK\nKRRK\n.KK.") if band[2] == "R" else art(".KK.\nKwwK\nKwOK\n.KK."), 14, 14)
        frames.append(px)
    rows += beside(*frames)
save("enemies/mine.png", rows)


# --- Bodáky 16x16, hrot nahoru, 4 varianty: kované železo, k hrotu rozžhavené do ruda ---
def spike(px, x0, w, h, seed):
    """Jeden trn: šířka w u paty, výška h, pata na spodním okraji; vlevo světlo, vpravo stín."""
    base = len(px)
    for k in range(h):
        side = max(0, round(w / 2.0 * (1.0 - k / (h - 1.0)) - 0.4))  # pixelů na každou stranu od osy
        mid = x0 + w // 2
        heat = k / float(h)
        ramp = ("#4a2a30", "#2c1a22") if heat < 0.15 else ("#b82e2c", "#701c24") if heat < 0.35 else ("#ee4234", "#a82428") if heat < 0.75 else ("#ffd08a", "#ff7a3c")
        for x in range(mid - side, mid + side + 1):
            if 0 <= x < len(px[0]):
                px[base - 1 - k][x] = rgb(ramp[0] if x <= mid else ramp[1])
    for k in range(2, h, 5):  # zářezy z kování
        x = x0 + w // 2 - (noise(k, seed, 5) > 0.5)
        if noise(k, seed, 9) > 0.45 and px[base - 1 - k][x] != CLEAR:
            px[base - 1 - k][x] = rgb("#5a1820")


variants = []
for v, (h1, h2) in enumerate(((14, 12), (12, 14), (14, 13), (13, 14))):
    px = blank(16, 16)
    spike(px, 0, 7, h1, v)
    spike(px, 8, 7, h2, v + 10)
    tips = [row[:] for row in px[:6]]
    outline(px)
    px[:3] = tips[:3]  # špičky bez obrysu, jinak vypadají tupě
    for x in range(16):  # železná lišta s nýty
        px[14][x] = PAL["s"] if noise(x, v, 3) > 0.3 else PAL["b"]
        px[15][x] = PAL["S"]
    px[14][0] = px[14][8] = PAL["L"]
    variants.append(px)
save("hazards/spikes.png", beside(*variants))

# --- Krystalové bodce 16x48 (vysouvají se ze země) a zárodky 16x8: klid, žhnutí ---
SHARD = [("#ff9a78", "#d8383a", "#7c1c34"), ("#d8544c", "#9c2838", "#561a32"), ("#b0444c", "#7c2436", "#4a182c")]  # shora dolů


def shard(px, mid, w, h):
    for k in range(h):
        y = len(px) - 1 - k
        tones = SHARD[0 if k > h * 0.6 else 1 if k > h * 0.25 else 2]
        half = max(0.5, w / 2.0 * min(1.0, 1.25 * (1.0 - k / float(h))))
        for x in range(round(mid - half), max(round(mid - half) + 1, round(mid + half))):
            if 0 <= x < len(px[0]):
                t = (x + 0.5 - (mid - half)) / (2 * half)
                px[y][x] = rgb(tones[0 if t < 0.34 else 1 if t < 0.67 else 2])
    px[len(px) - h][int(mid)] = rgb("#ffe6d8")


variants = []
for v, (a, b) in enumerate(((46, 36), (38, 46), (45, 40))):
    px = blank(16, 48)
    shard(px, 4.5 if a > b else 3.5, 9 if a > b else 7, a)
    shard(px, 12.5 if a > b else 11.5, 7 if a > b else 9, b)
    outline(px, rgb("#3a0f1e"))
    variants.append(px)
save("hazards/crystal_spikes.png", beside(*variants))
frames = []
for tones in (("#8a5a86", "#5c3a62", "#38243f"), ("#ffd9a8", "#ff5a3c", "#a3243a")):
    px = blank(16, 8)
    for mid, h, w in ((3, 3, 4), (7, 5, 4), (10, 4, 3), (13, 3, 4)):
        for k in range(h):
            half = w / 2.0 * (1.0 - k / float(h + 1))
            for x in range(int(mid - half), int(mid + half) + 1):
                if 0 <= x < 16:
                    px[7 - k][x] = rgb(tones[0 if x < mid else 1 if x == mid else 2])
    outline(px)
    frames.append(px)
save("hazards/crystal_seeds.png", beside(*frames))


# --- Drolící plošina 48x16 (levý kraj, střed, pravý kraj): nahoře shnilá prkna, dole rezavý rošt ---
def planks(x, y, n):
    end = 2 + int(noise(x // 3, 1, 31) * 5)  # ulámaný spodek
    if y >= 6 + end or (x in (11, 27, 38) and y > 1):
        return CLEAR
    if y == 0: return rgb("#b98a5a") if n > 0.25 else rgb("#8a5c36")
    if y in (4, 5) and y == 4: return rgb("#2e1c12")
    if (x, y) in ((4, 2), (20, 2), (33, 2), (43, 2)): return rgb("#c9a050")
    if y > 4: return rgb("#4a2e1c") if n > 0.4 else rgb("#3a2414")
    if noise(x // 4, y, 17) > 0.8: return rgb("#4a2e1c")  # shnilá místa
    return rgb("#7a4c2b") if (y + x // 16) % 2 else rgb("#6b4226")


def grate(x, y, n):
    if y == 0: return rgb("#a8988a") if n > 0.3 else rgb("#b0683a")
    if y in (1, 2): return rgb("#8a4a24") if noise(x // 3, y, 13) > 0.5 else rgb("#6e6258")
    if y == 3: return rgb("#33261f")
    drop = 8 + int(noise(x // 4, 2, 37) * 4)
    if y < drop and x % 4 in (1, 2):  # příčky, některé uražené
        return rgb("#6a3a20") if x % 4 == 1 else rgb("#3e2a22")
    if y == 7 and noise(x // 8, 5, 41) > 0.25: return rgb("#5a4a40") if n > 0.4 else rgb("#7a4022")
    return CLEAR


rows = []
for fn, seed in ((planks, 3), (grate, 4)):
    px = blank(48, 16)
    for y in range(1, 15):
        for x in range(1, 47):
            px[y][x] = fn(x, y - 1, noise(x, y, seed))
    outline(px)
    rows += px
save("hazards/crumble.png", rows)


# --- Hodinový blok 24x24 na okraje (9 dílů) + 9x9 kolečko: vlevo mosaz (sada A), vpravo tyrkys (sada B) ---
def clock_plate(light, mid, dark, deep):
    px = blank(24, 24)
    for y in range(24):
        for x in range(24):
            edge = min(x, y, 23 - x, 23 - y)
            n = noise(x, y, 51)
            c = mid if n > 0.12 else dark
            if edge == 0: c = "#16111a"
            elif edge == 1: c = light if y == 1 or x == 1 else deep
            elif edge == 3 and not (x in (3, 20) and y in (3, 20)): c = dark
            elif edge > 3: c = dark if n > 0.15 else deep
            px[y][x] = rgb(c)
    for x, y in ((4, 4), (19, 4), (4, 19), (19, 19)):
        px[y][x] = rgb(light)
    return px


save("hazards/clock_block.png", beside(clock_plate("#ffe09a", "#c99a48", "#8f682e", "#5e421f"), clock_plate("#a8f5e0", "#46b8a0", "#2a7f72", "#1a544e")))
GEAR = """
...KKK...
.KKKlKKK.
.KlllllK.
KKllKllKK
KllK.KllK
KKllKllKK
.KlllllK.
.KKKlKKK.
...KKK...
"""
frames = []
for color in ("#ffe09a", "#a8f5e0"):
    PAL["l"] = rgb(color)
    frames.append(art(GEAR))
save("hazards/clock_gear.png", beside(*frames))

if len(sys.argv) > 1:  # náhled: všechno pod sebou 6x zvětšené na šedohnědém pozadí
    out, bg, zoom = [], rgb("#4a4048"), 6
    for px in sheets.values():
        for row in px:
            line = [(c if c[3] else bg) for c in (row + [CLEAR] * 160)[:160] for _ in range(zoom)]
            out += [line] * zoom
        out += [[bg] * 160 * zoom] * zoom * 2
    write_png(sys.argv[1], out)
print("Hotovo:", ", ".join(sheets))
