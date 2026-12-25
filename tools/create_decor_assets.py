"""Dekorace do assets/props: lampy, vlajky, anténa, kamera, strom, krystalová nákaza, hodiny, cedule, vozík a světlo u cíle.
Jednoduchý styl jako postavy: dva odstíny na materiál a tmavý obrys, 1 pixel = 1 pixel hry. Počátek dole uprostřed.
Spuštění: python tools/create_decor_assets.py [náhled.png], potom godot --headless --import"""
import math

from make_room_tiles import rgb
from pixel_art import PAL, art, beside, blank, blit, finish, outline, save

PAL.update({
    "t": rgb("#1f7a72"), "T": rgb("#2fae97"), "a": rgb("#a8f5e0"),  # tyrkys odboje
    "x": rgb("#a8262c"), "X": rgb("#701a28"),  # rudá korporace
    "g": rgb("#ffcf6a"), "G": rgb("#e8963a"),  # rozsvícené sklo
    "d": rgb("#4a3226"), "D": rgb("#6e4a32"), "f": rgb("#9a6c44"),  # dřevo
})


def tall(top, middle, count, bottom):
    """Předmět na sloupku: vršek, opakovaný řádek sloupku a pata."""
    return "%s\n%s%s" % (top.strip("\n"), (middle + "\n") * count, bottom.strip("\n"))


# --- Lampy: lucerna na sloupku (zhasnutá, svítí), pouliční lampa s ramenem a tečkovaná záře ---
LANTERN = tall("""
....KK....
...KYBK...
..KYBBbK..
.KKKKKKKK.
..KghhGK..
..KghhGK..
..KgggGK..
..KKKKKK..
...KBbK...
""", "...KsSK...", 16, """
..KsssSK..
..KKKKKK..
""")
save("props/lantern.png", beside(art(LANTERN, {"g": PAL["S"], "h": PAL["s"], "G": PAL["S"]}), art(LANTERN, {"h": PAL["w"]})))
save("props/street_lamp.png", art(tall("""
..KKKKKKKKKK...
.KsssssssssSK..
.KsSKKKKKKsSK..
.KsSK....KBK...
.KsSK...KYBbK..
.KsSK..KYBBBbK.
.KsSK..KKKKKKK.
.KsSK..KgwwgGK.
.KsSK..KgwwgGK.
.KsSK..KgwggGK.
.KsSK..KggggGK.
.KsSK..KKKKKKK.
.KsSK...KYBbK..
.KsSK....KKK...
KYBBbK.........
""", ".KsSK..........", 22, """
KYBBbK.........
KssSSK.........
KKKKKK.........
""")))


def glow(name, size, color, strength):
    """Kruhová záře z teček, ať nemá ostrý okraj."""
    px = blank(size, size)
    for y in range(size):
        for x in range(size):
            near = 1 - math.hypot(x - size / 2 + 0.5, y - size / 2 + 0.5) / (size / 2)
            step = int(max(0, near) * 6 + ((x + y) % 2) * 0.5)
            if step: px[y][x] = rgb(color, step * strength)
    save("props/%s.png" % name, px)


glow("glow_warm", 56, "#ffb45a", 11)
glow("glow_blight", 40, "#a06aff", 13)

# --- Vlajky (6 snímků vlnění): odboj = tyrkys s ozubeným kolem, korporace = rudá s kruhem a svislou čarou ---
COG = ".Y.Y.Y.\nYYYYYYY\n.YY.YY.\nYY...YY\n.YY.YY.\nYYYYYYY\n.Y.Y.Y."
SEAL = "..YYY..\n.Y.Y.Y.\nY..Y..Y\nY..Y..Y\nY..Y..Y\n.Y.Y.Y.\n..YYY.."
frames = []
for k in range(6):
    px, turn = blank(24, 36), 2 * math.pi * k / 6
    flag = [[PAL["T"] if x < 17 - (3 - abs(y - 6) // 2 if abs(y - 6) < 6 else 0) else PAL["."] for x in range(17)] for y in range(13)]
    blit(flag, art(COG), 3, 3)
    for x in range(17):  # sloupce se vlní, směrem k cípu víc; odvrácená strana vlny je tmavší
        phase = turn - x * 0.55
        shift = round(math.sin(phase) * min(1.0, x / 8) * 1.5)
        for y in range(13):
            c = flag[y][x]
            if c[3]: px[3 + y + shift][5 + x] = PAL["t"] if c == PAL["T"] and math.cos(phase) > 0.45 else c
    outline(px)
    blit(px, art(".KKK.\nKYBbK\n" + ".KKK.\n" + ".KsK.\n" * 31 + "KsSSK\nKKKKK"), 1, 0)
    frames.append(px)
save("props/flag.png", beside(*frames))
frames = []
for k in range(6):
    px, turn = blank(22, 38), 2 * math.pi * k / 6
    cloth = [[PAL["x"] if y < 20 - abs(x - 6) * 0.7 + 3 else PAL["."] for x in range(13)] for y in range(24)]
    for y in range(24):
        for x in (0, 12):
            if cloth[y][x][3]: cloth[y][x] = PAL["B"]
    blit(cloth, art(SEAL), 3, 5)
    for y in range(24):  # řádky se houpou, dole nejvíc
        phase = turn - y * 0.28
        shift = round(math.sin(phase) * y / 23 * 1.6)
        for x in range(13):
            c = cloth[y][x]
            if c[3]: px[4 + y][4 + x + shift] = PAL["X"] if c == PAL["x"] and (x > 8 or math.cos(phase) > 0.8) else c
    outline(px)
    blit(px, art("KKKKKKKKKKKKKKKKKKK\nKYBBBBBBBBBBBBBBBbK\nKKKKKKKKKKKKKKKKKKK"), 1, 1)
    post = blank(22, 38)
    blit(post, art("KKKKK\n" + ".KsK.\n" * 35 + "KsSSK\nKKKKK"), 8, 0)
    blit(post, px, 0, 0)
    frames.append(post)
save("props/corp_flag.png", beside(*frames))

# --- Anténa odboje: talíř na stožáru, světélko zhasnuté a rozsvícené ---
ANTENNA = """
...........KKK......
..........KllmK.....
..........KmmmK.....
...........KKK......
....KKK....KsK......
...KYBK....KsK......
..KYBbK....KsK......
KKKYBbKKKKKKsK......
KLKYBbKsssssSK......
KKKYBbKKKKKKsK......
..KYBbK....KsK......
...KYBK....KsK......
....KKK....KsK......
...........KsK......
...........KsK......
.........KKKsKKK....
.........KYBBBbK....
.........KKKsKKK....
..........KsKsK.....
..........KsKsK.....
.........KsKKKsK....
.........KsSSSsK....
.........KsKKKsK....
........KsK...KsK...
........KsK...KsK...
.......KsKKKKKKKsK..
.......KsSSSSSSSsK..
.......KsKKKKKKKsK..
......KsK.......KsK.
......KsK.......KsK.
.....KsK.........KsK
.....KKK.........KKK
"""
save("props/antenna.png", beside(art(ANTENNA, {"l": PAL["t"], "m": PAL["t"]}), art(ANTENNA, {"l": PAL["a"], "m": PAL["T"]})))

# --- Kamera korporace na sloupku: dívá se do strany, šikmo dolů, na diváka (doleva se překlopí) ---
POST = tall("", "......KsSK.......", 15, """
......KxXK.......
......KxXK.......
......KsSK.......
......KsSK.......
.....KssSSK......
.....KKKKKK......
""").lstrip("\n")
VIEWS = ("""
.................
.................
..KKKKKKKKKK.....
.KsssssssssSKKK..
.KsLLLsssssSKrRK.
.KsssssssssSKRwK.
.KSSSSSSSSSSKrRK.
..KKKKKKKKKKKKK..
......KsSK.......
""", """
.................
..KKKKK..........
.KsssssKKK.......
.KsLLLssssKKK....
.KSssssssssSKKK..
..KKSSsssssKrRRK.
....KKKSSSSKRwRK.
.......KKKKKrRK..
......KsSK.KKK...
""", """
...KKKKKKKKK.....
..KsssssssssK....
..KsKKKKKKKSK....
..KsKrRRRrKSK....
..KsKRwRRRKSK....
..KsKrRRRrKSK....
..KsKKKKKKKSK....
..KSSSSSSSSSK....
...KKKKKKKKK.....
""")
save("props/camera.png", beside(*(art(v.strip("\n") + "\n" + POST) for v in VIEWS)))


# --- Uschlý strom ---
def limb(px, pts, width):
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        n = int(max(abs(bx - ax), abs(by - ay)) * 2) + 1
        for i in range(n + 1):
            x, y = ax + (bx - ax) * i / n, ay + (by - ay) * i / n
            for w in range(width): px[round(y)][round(x) + w] = PAL["D"] if w == 0 and width > 1 else PAL["d"]


px = blank(28, 36)
limb(px, ((12, 34), (12, 24), (13, 12)), 3)
limb(px, ((10, 34), (12, 30)), 2)
limb(px, ((16, 34), (14, 31)), 1)
limb(px, ((12, 23), (7, 17), (5, 10)), 2)
limb(px, ((7, 17), (3, 16)), 1)
limb(px, ((14, 17), (19, 12), (22, 5)), 2)
limb(px, ((19, 12), (24, 12)), 1)
limb(px, ((13, 12), (11, 3)), 1)
limb(px, ((14, 12), (16, 4)), 1)
outline(px)
save("props/dead_tree.png", px)


# --- Krystalová nákaza: 3 trsy, levá stěna světlá, pravá tmavá ---
def shard(px, x, half, height, lean, tones):
    base = len(px) - 1
    for k in range(height):
        up = k / height
        w = half * (1.0 if up < 0.6 else (1 - up) / 0.4)
        mid = x + lean * up
        for i in range(math.ceil(mid - w), math.floor(mid + w) + 1):
            px[base - k][i] = tones[0] if i < mid - 0.2 else tones[1]


LIGHT, MID, BACK = [(rgb(a), rgb(b)) for a, b in (("#d3b0ff", "#9a62f0"), ("#a878f0", "#6c3cc0"), ("#6c44b0", "#46287e"))]
clusters = []
for shards in (((5, 2, 11, -3, BACK), (16, 2, 9, 3, BACK), (11, 3, 20, 1, LIGHT), (7, 2, 8, -1, MID), (15, 2, 6, 1, MID)),
               ((15, 2.5, 14, 3, BACK), (8, 3, 17, -2, LIGHT), (13, 2, 10, 1, MID), (4, 1.6, 6, -1, MID)),
               ((7, 2, 10, -3, BACK), (13, 2.6, 12, 2, LIGHT), (8, 2, 7, -1, MID), (17, 1.6, 6, 2, BACK))):
    px = blank(22, 24)
    for s in shards:
        layer = blank(22, 24)
        shard(layer, *s)
        outline(layer, rgb("#1e1230"))
        blit(px, layer, 0, 0)
    clusters.append(px)
save("props/blight.png", beside(*clusters))

# --- Ciferník věžních hodin (ručičky kreslí kód) ---
px = blank(58, 58)
for y in range(58):
    for x in range(58):
        d = math.hypot(x - 28.5, y - 28.5)
        lit = x + y < 57
        c = "K" if d > 27.6 else ("Y" if lit else "B") if d > 26 else ("B" if lit else "b") if d > 24.4 else "K" if d > 23.4 else None
        if d <= 28.6: px[y][x] = PAL[c] if c else rgb("#e8d6a8" if d < 19 or lit else "#c8b080")
for k in range(12):
    a = k * math.pi / 6
    for r in range(18 if k % 3 == 0 else 20, 23):
        for w in ((0, 0), (1, 0), (0, 1), (1, 1)) if k % 3 == 0 else ((0, 0),):
            px[round(28 + r * math.sin(a)) + w[1]][round(28 + r * math.cos(a)) + w[0]] = PAL["d"]
save("props/clock.png", px)

# --- Rozcestník: deska (roztažitelná), kůl, pergamen; odznak s klávesou nad postavou a truhlou ---
save("props/sign.png", art("""
.KKKKKKKKKKKKKK.
KffffffffffffffK
KfYDDDDDDDDDDYDK
KDDDDDDDDDDDDDDK
KDDDDDDDDDDDDDDK
KDDDDDDDDDDDDDDK
KDDDDDDDDDDDDDDK
KDDDDDDDDDDDDDDK
KDDDDDDDDDDDDDDK
KDYDDDDDDDDDDYdK
KddddddddddddddK
.KKKKKKKKKKKKKK.
"""))
save("props/sign_post.png", art("KfDdK\n" * 18 + "KKKKK"))
save("props/paper.png", art("""
.KKKKKKKKKK.
KppppppppppK
KpqqqqqqqqpK
KqqqqqqqqqqK
KqqqqqqqqqqK
KqqqqqqqqqqK
KqqqqqqqqqqK
KqqqqqqqqqqK
KqqqqqqqqqqK
KrqqqqqqqqrK
KrrrrrrrrrrK
.KKKKKKKKKK.
""", {"p": rgb("#fff4d0"), "q": rgb("#eedcaa"), "r": rgb("#c8a870")}))
save("hud/prompt.png", art("""
.KKKKKKKKKK.
KYYYYYYYYYBK
KYKKKKKKKKBK
KYKiiiiiiKBK
KYKiiiiiiKBK
KYKiiiiiiKBK
KYKiiiiiiKBK
KYKiiiiiiKBK
KYKiiiiiiKBK
KYKKKKKKKKBK
KBBBBBBBBBbK
.KKKKKKKKKK.
""", {"i": rgb("#241e2c")}))

# --- Cíl úrovně: sloup světla z teček, ke krajům a nahoru mizí ---
px = blank(50, 200)
for y in range(200):
    for x in range(50):
        power = (1 - abs(x - 24.5) / 25) * min(1.0, y / 120) * 6
        step = int(power + ((x + y) % 2) * 0.5)
        if step: px[y][x] = rgb("#7ff0d8", step * 16)
save("props/exit_light.png", px)

# --- Lis: plný teleskopický sloup (roztažitelný), kterým se nedá projít ---
save("props/crusher_shaft.png", art("""
KLsssssssssssSSK
KLsssssssssssSSK
KLsKssssssssKSSK
KLsssssssssssSSK
KLsssssssssssSSK
KLsssssssssssSSK
KSSSSSSSSSSSSSSK
KKKKKKKKKKKKKKKK
"""))

# --- Důlní vozík: korba (kraje 8, střed se opakuje), krystaly v nákladu, kolo (2 polohy), kolejnice 16x8 (klid, jede) ---
save("props/cart.png", art("""
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLsK
KsssssssssssssssssssssssssssssSK
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
KBYKfffffffffffffffffffffffKYBbK
KBBKDDDDDDDDDDDDDDDDDDDDDDDKBBbK
KBBKDDDDDDDDDDDDDDDDDDDDDDDKBBbK
KBBKddddddddddddddddddddddddKBbK
KBBKfffffffffffffffffffffffKBBbK
KBBKDDDDDDDDDDDDDDDDDDDDDDDKBBbK
KBBKDDDDDDDDDDDDDDDDDDDDDDDKBBbK
KBYKdddddddddddddddddddddddKYBbK
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
.KsssssssssssssssssssssssssssSK.
.KSSSSSSSSSSSSSSSSSSSSSSSSSSSSK.
..KKKKKKKKKKKKKKKKKKKKKKKKKKKK..
""".replace("ddddddddddddddddddddddddKBbK", "dddddddddddddddddddddddKBBbK")))
save("props/cart_cargo.png", art("""
....K......K....
...KaK....KaK...
..KaTtK.KKaTtK..
.KKaTtKKaKaTtKK.
KaKaTtKaTtaTtKaK
"""))
WHEEL = "..KKKKK..\n.KLLxLsK.\nKLKKxKKsK\nKLKKxKKsK\nKyyyYyyyK\nKsKKxKKSK\nKsKKxKKSK\n.KssxSSK.\n..KKKKK.."
save("props/cart_wheel.png", beside(art(WHEEL, {"x": PAL["L"], "y": PAL["K"]}), art(WHEEL, {"x": PAL["K"], "y": PAL["L"]})))
RAIL = "KKKKKKKKKKKKKKKK\nLLLLLLLLLLLLLLLL\nSSSSSSSSSSSSSSSS\nKKKKKKKKKKKKKKKK\n....KDffDK......\n....KdhgdK......\n....KddddK......\n....KKKKKK......"
save("props/cart_rail.png", beside(art(RAIL, {"h": PAL["b"], "g": PAL["b"]}), art(RAIL, {"h": PAL["w"]})))
finish()
