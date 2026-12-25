"""Textury minibossů a Správce (assets/bosses): archy dílů, které skripty v enemies/ skládají podle stavu (BossArt).
Díly jsou v archu vedle sebe zarovnané nahoru; výřezy (Rect2) vypíše skript a patří do konstant bosse.
Spuštění: python tools/create_boss_assets.py [zvětšený náhled.png], potom godot --headless --import"""
from make_room_tiles import noise, rgb
from pixel_art import CLEAR, PAL, art, ball, blank, blit, finish, outline, save

TEAL = {"t": rgb("#1f6a66"), "T": rgb("#46d8c4"), "v": rgb("#dcfff6")}  # odkryté slabé místo
SHADE = {PAL[a]: PAL[b] for a, b in ("YB", "Bb", "WL", "Ls", "sS")}


def sheet(name, parts):
    px, x, rects = blank(sum(len(p[0]) + 1 for p in parts.values()) - 1, max(map(len, parts.values()))), 0, []
    for key, p in parts.items():
        blit(px, p, x, 0)
        rects.append("%s (%d, 0, %d, %d)" % (key, x, len(p[0]), len(p)))
        x += len(p[0]) + 1
    save("bosses/%s.png" % name, px)
    print(name + ":", "; ".join(rects))


def recolor(px, table):
    return [[table.get(c, c) for c in row] for row in px]


def mirror(half):
    """Souměrný díl z levé poloviny, pravá je o odstín tmavší (světlo zleva)."""
    return [row + [SHADE.get(c, c) for c in reversed(row)] for row in half]


def disc(size, r, tones):
    px = blank(size, size)
    ball(px, size / 2.0, size / 2.0, r, tones)
    return px


# --- Společné: obláček páry (3 velikosti) a jiskra ---
sheet("fx", {
    "puff0": art(".WW.\nWWWL\nWWLL\n.LL."),
    "puff1": art("..WWW..\n.WWWWL.\nWWWWWLL\nWWWWLLL\nWWWLLLL\n.LLLLL.\n..LLL.."),
    "puff2": art("..WW...\n.WWWWL.\nWWW.WLL\nWW...LL\nWLL.LLL\n.LLLLL.\n...LL.."),
    "spark": art("..Y..\n..w..\nYwwwY\n..w..\n..Y.."),
})

# --- c1 Kapitán hlídky: kouká doprava ---
sheet("captain", {
    "body": art("""
......KKKKKKK
....KKrRRRRRrKK
...KrRRRRrrrRRrK
..KrRRrrKKKKKrrK
..KrRrKKYYYBBKKK
.KrRrKKYYBBBBBbK
.KrRrKKYBBBBBBbK
.KrrKKKKKKKKKKKKKK
.KrK..KSsLssKKKKK
.KrK..KSsLssKRwwRK
..K...KSsssSKrRRrK
......KSSsSSSKKKK
.KKKKKKKSSSSSSKKKKK
KYYYBBBbKKKKKKKYBBBbK
KYBBBBBbKSsLLsKYBBBbK
KbBBBBbKsKYYYYKKbBbbK
.KKKKKKssKBKKBKsKKKKK
..KSssssKBKRRKbKssSSK
..KSssLsKBKKKKbKssSSK
..KSsssssKbbbbKsssSSK
..KSSsssssKKKKssssSSK
...KKKKKKKKKKKKKKKKK
...KbBBBYKYYYYKBBbbK
...KKKKKKKbKKbKKKKKK
...KcceecKKbbKcceeCK
...KccecccKKKccecCCK
...KCccCccCCCccCccCK
....KKKKKKKKKKKKKKK
"""),
    "leg": art("KSsLK\nKSssK\nKSssK\nKbBBYK\nKbbbBBK\nKKKKKKK"),
    "key": art("""
.KKKK
KYYBbK
KYKKBK
KBKKbK
KYBBbKKKKKK
KBBBBYYBBBBK
KYBBbKKKKKK
KBKKbK
KBKKbK
KBbbbK
.KKKK
"""),
    "shield": art("""
.KKKKK
KYYYBBK
KYBBBBBK
KYBKKKBbK
KYKsssKbK
KYKsLsKbK
KBKsLsKbK
KBKsLsKbK
KBKsssKbK
KBBKKKBbK
KYBBBBBbK
KYBKKKBbK
KYKRRRKbK
KYKRwRKbK
KYKRwRKbK
KYKrRrKbK
KBBKKKBbK
KBBBBBBbK
KBBKKKBbK
KBKsssKbK
KBKsLsKbK
KBKsLsKbK
KBKssSKbK
KBKSSSKbK
KBBKKKBbK
KbBBBBbK
KbbbbbK
.KKKKK
"""),
})

# --- c2 Matka dronů: tělo bez oka (to se hýbe za hráčem), vrtule, oko, poklop ---
px = blank(48, 40)
for side in (-1, 1):
    hub = 24 + side * 16 - (side < 0)
    for k in range(8):  # rameno rotoru
        for w, tone in enumerate("BBb"):
            px[9 + k // 2 + w][hub - side * (k + 1)] = PAL[tone]
    for y in range(6, 13):
        for x in (-1, 0, 1):
            px[y][hub + x] = PAL["YBb"[x + 1] if y < 11 else "s"]
    for k in range(7):  # drápy dole
        px[30 + k][24 + side * (7 + (k if k < 4 else 6 - k)) - (side < 0)] = PAL["L" if k < 5 else "W"]
        px[30 + k][24 + side * (8 + (k if k < 4 else 6 - k)) - (side < 0)] = PAL["s"]
outline(px)
ball(px, 24, 20, 12, [PAL["L"], PAL["s"], PAL["s"], PAL["S"], PAL["S"]])
for y in range(40):
    for x in range(48):
        dx, dy = x + 0.5 - 24, y + 0.5 - 20
        d = (dx * dx + dy * dy) ** 0.5
        if d > 11.9:
            continue
        if d <= 7.0:  # důlek na oko
            px[y][x] = PAL["K"] if d > 6 else rgb("#2a1a24") if dy < -1 else rgb("#3a222c")
        elif d <= 8.6:  # mosazná obruba
            px[y][x] = PAL["Y" if dx + dy < -5 else "B" if dx + dy < 6 else "b"]
        elif d <= 9.4:
            px[y][x] = PAL["K"]
        elif abs(dx) < 1 or abs(dy) < 1:  # spáry plátů
            px[y][x] = PAL["K"]
for x, y in ((15, 13), (32, 13), (15, 26), (32, 26)):
    px[y][x] = PAL["Y"]
blit(px, art("....KK....\n..KKYBKK..\n.KYYBBbbK.\nKKKKKKKKKK"), 19, 5)
eye = {}
for key, tones in (("eye", "RRrr"), ("eye_hot", "wwOR"), ("eye_off", "LsSS")):
    eye[key] = disc(9, 3.6, [PAL[t] for t in tones])
    blit(eye[key], art("w.\nww" if key == "eye" else "ww\nww" if key == "eye_hot" else "S.\n.S"), 3, 3)
sheet("drone_mother", {
    "body": px,
    "blade0": art(".KKKKKKKKKKKKKKK.\nKsLLWWWLLLWWWLLsK\n.KKKKKKKKKKKKKKK."),
    "blade1": art("....KKKKKKKKK....\n...KLLWWLWWLLK...\n....KKKKKKKKK...."),
    "blade2": art("......KKKKK......\n.....KWWLWWK.....\n......KKKKK......"),
    **eye,
    "hatch": art("KKKKKKKKKKKK\nKbBBBKKBBBbK\nKbbbbKKbbbbK\n.KKKKKKKKKK."),
    "hatch_open": art("KKKKKKKKKKKK\nKRROOwwOORRK\nKbKROOOORKbK\nKbK.RRRR.KbK\nKK........KK"),
})


# --- c3 Věžní kanonýr: vozík na kolejnici, kotel zavřený / otevřený, hlaveň (míří doprava) ---
def boiler(w, h):
    """Ležatý mosazný válec: světlo nahoře, tma dole, ocelové obruče s nýty."""
    px = blank(w, h)
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            cut = max(0, 4 - min(y, h - 1 - y)) if min(x, w - 1 - x) < 4 else 0
            if min(x, w - 1 - x) < cut:
                continue
            t = y / float(h - 1)
            px[y][x] = PAL["B" if t < 0.12 else "Y" if t < 0.28 else "B" if t < 0.66 else "b"]
            if x in (4, 5, w - 6, w - 5):
                px[y][x] = PAL["L" if t < 0.3 else "s" if t < 0.66 else "S"]
            elif x in (6, w - 7):
                px[y][x] = PAL["b"]
    for x in (4, w - 5):
        px[3][x] = px[h - 4][x] = PAL["W"]
    outline(px)
    return px


body = blank(32, 27)
blit(body, art("""
....KKKKK.............KKKKK
...KLLssSK...........KLLssSK
...KLKKsSK...........KLKKsSK
...KsKKSSK...........KsKKSSK
...KKSSSKKKKKKKKKKKKKKKSSSKK
.KKsLLLLLLLLLLLLLLLLLLLLLLssKK
.KSSssssssssssssssssssssssSSSK
.KKKKKKKKKKKKKKKKKKKKKKKKKKKKK
"""), 1, 0)
blit(body, boiler(30, 19), 1, 7)
blit(body, art(".KKKK.\nKWWWLK\nKWRWLK\nKWWRLK\nKLLLsK\n.KKKK."), 24, 12)  # manometr na boku
closed, opened = [r[:] for r in body], [r[:] for r in body]
blit(closed, art("""
..KKKKKK
.KssLLssK
KssKKKKssK
KsKrRRrKSK
KLKRwwRKSK
KsKrRRrKSK
KSSKKKKSSK
.KSSSSSSK
..KKKKKK
"""), 11, 11)
blit(opened, art("""
KK..KKKKKKKK..KK
KLKKtttTTtttKKsK
KsKtTTTTTTTTtKSK
KsKtTTvvvvTTtKSK
KsKtTvvvvvvTtKSK
KsKtTTvvvvTTtKSK
KsKtTTTTTTTTtKSK
KSKKtttTTtttKKSK
KK..KKKKKKKK..KK
""", TEAL), 8, 11)
barrel = art("""
.KKKK
KsssSKKKKKKKKKKKKK
KsLLLLLLLLLLLKYYbK
KsLssssssssssKBBbK
KSsSSSSSSSSSSKBBbK
KSsSSSSSSSSSSKbbbK
KSSSSKKKKKKKKKKKKK
.KKKK
""")
sheet("gunner", {"closed": closed, "open": opened, "barrel": barrel,
    "barrel_hot": recolor(barrel, {PAL["Y"]: PAL["w"], PAL["B"]: PAL["O"], PAL["b"]: PAL["R"]}),
    "rail": art("KKKKKKKKKKKKKKKK\nSssssssSSssssssS\nSSSKKSSSSSSKKSSS\nKKKKKKKKKKKKKKKK")})

# --- c4 Lanovková hlídka: gondola za jízdy / zakotvená (tyrkysové průduchy ve střeše), dělo, kladka ---
HULL = {"1": rgb("#c4543e"), "2": rgb("#8f2f28"), "3": rgb("#5c1e22"), "g": rgb("#1f2c38"), "G": rgb("#3a5262"), **TEAL}
GONDOLA = """
.............KKKKKKKK
.............KYKKKKbK
....KKKKKKKKKKYBBBBbKKKKKKKKKK
..KKYYYYYYYYYYYYYYYBBBBBBBBBBBKK
.KYYYBBBxxxxBBBBBBBBBBxxxxBBBbbbK
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
.K11111111111111222222222222223K
.K1KKKKKKKKKKK1KK2KKKKKKKKKKK23K
.K1KGGgggggggK1KK2KgggggggGGK23K
.K1KGggKKKKggK1KK2KggKKKKggGK23K
.K1KggKBBBbKgK1KK2KgKBBBbKggK23K
.K1KggKRwKSKgK1KK2KgKSKwRKggK23K
.K1KKKKKKKKKKK1KK2KKKKKKKKKKK23K
.K12222222222222222222222222233K
KKYBBBBBBBBBBBBBBBBBBBBBBBBBbbbKK
KYKbKKbKKbKKbKKbKKbKKbKKbKKbKKbbK
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
.K333333333333333333333333333K
..KKKKKKKKKKKKKKKKKKKKKKKKKKK
"""
hatch = art("KKKKKKKKKK\nKbBBKKBBbK\n.KKKKKKKK.")
hatch_open = art("KKKKKKKKKK\nKROwwwwORK\nKK.ROOR.KK")
sheet("cable_patrol", {
    "ride": art(GONDOLA.replace("x", "b"), HULL),
    "dock": art(GONDOLA.replace("xxxx", "TvvT"), HULL),
    "gun": art(".KKK\nKsLsKKKKKKK\nKsssLLLLKYbK\nKSSssssSKBbK\nKSSSKKKKKKK\n.KKK"),
    "pulley": art("...KKK...\n.KKYYBKK.\n.KYKBKBK.\nKYKKBKKBK\nKYBBKBBbK\nKBKKBKKbK\n.KBKBKbK.\n.KKBbbKK.\n...KKK..."),
    "hatch": hatch, "hatch_open": hatch_open,
})

# --- c5 Struskový golem: žhavý čedič, nebo vychladlý šedý (stejný tvar, jiné barvy) ---
GOLEM = """
.........KKKKKKKKK
.......KK111112223K
......K1111222h2233K
......K112222hH22233K
.....KK1KKKKKKKKKKK3K
.....K12KEEEKKKEEEK3K
.....K12KKEEKKKEEKK3K
.....K1222KKKhKKK2233K
......K222222Hh222333K
......K2KhHhHhHhHhK33K
.......K2KKhKhKhKK233K
...KKKKKK223333333KKKKKK
.KK111122KKKKKKKKK111223KK
K11112222222h22222222222333K
K1122222h222Hh2222222h22233K
K122222hH2222h222222hH2223K
.K22223h22222Hh22222h222233K
.K2233hh2222hEEh2222hh23333K
..K333h2222hEEEEh2222h2333K
..KKK3h222hhEwwEhh222hh33KK
....K2hh222hEEEEh222h2233K
....K22hh222hEEh222hh2233K
....K222hh222Hh2222h22333K
.....K2222h22h222hhh2333K
.....K222233hh22hh23333K
......K33333333h33333KK
.......KKKKKKKKKKKKKKK
"""
ROCK_ARM = """
..KKKKK
.K11223K
K1122233K
K122h233K
K22hH223K
.K2h2233K
.K22h33K
..KKKKKK
..K122K
.K11223K
K11h2233K
K12hH233K
K222h333K
K2K22K33K
K2K23K3K
.KKKKKK
"""
ROCK_LEG = ".K1223K\n.K1223K\n.K12h3K\n.K2hH3K\n.K22h3K\n.K2233K\n.KKKKKKK\nK1122233K\nK122h233K\nK22hH333K\nK222h333K\nK2233333K\nKKKKKKKKK"
parts = {}
for kind, colors in (("hot", ("#6a504a", "#46322f", "#2c1f20", "#ff7a24", "#ffc04a", "#ffe98a")), ("cool", ("#a9a6ab", "#7f7d86", "#5a5964", "#45434e", "#3a3843", "#2f2d38"))):
    pal = dict(zip("123hHE", map(rgb, colors)))
    if kind == "cool":
        pal["w"] = rgb("#46d8c4")  # vychladlé jádro v hrudi: slabé místo
    for key, text in (("body", GOLEM), ("arm", ROCK_ARM), ("leg", ROCK_LEG)):
        px = art(text, pal)
        for y, row in enumerate(px):  # zrnitost kamene
            for x, c in enumerate(row):
                if c == pal["2"] and noise(x, y, 71) > 0.78:
                    row[x] = pal["1" if noise(x, y, 72) > 0.5 else "3"]
        parts[kind + "_" + key] = px
sheet("golem", parts)
sheet("blob", {
    "slag": art("...KKKK\n..KRROOK\n.KROOwOK\nKrROwwwOK\nKrROOwOOK\nKrRROOORK\n.KrRRRRK\n..KrrrK\n...KKK"),
    "rock": art("...KKKK\n.KKLLssK\nKLLssssSK\nKLsssSsSK\nKssSsssSK\n.KssssSSK\n.KsSSSSK\n..KKKKK", {"L": rgb("#a39a92"), "s": rgb("#766c68"), "S": rgb("#4c4446")}),
})

# --- c6 Krystalový červ: hlava zboku doprava (zdravá / prasklý pancíř), 3 články těla, bodce z podlahy ---
WORM = """
.......KK...KK
......KqPKKKqPK
.....KqPPKKqPPKKK
...KKKPPpKKPPpKeeKK
..KeeKKKKKKKKKeeeeeK
.KeecccceeeccccceeccK
.KecccccKcccccKKKKKccKKKK
KeccccccKccccKRwRRKcKYYBBKK
KecccccCKcccCKrRRrKKYBBbbbYK
KccccccCKccCCCKKKKCKBbKKKbBYK
KcccccCCKcCCKKKKKKKKKK..KKbK
KCcccCCCKCCKrrKRRKrrK....KK
KCCCCCCCKCCKKrrrrrKKKK..KKbK
.KCCCCCCKCCCKKKKKKCKBbKKKbBYK
.KKCCCCCKCCCCCCCCCKKYBBbbbYK
...KKCCCKKCCCCCCKK.KBBbbKK
.....KKK..KKKKKK....KKKK
"""
head = art(WORM)
cracked = art(WORM.replace("KRwRRK", "KSsSSK").replace("KrRRrK", "KSSSSK"), TEAL)
blit(cracked, art("T....\nvT...\nTvT..\n.TvvT\n.TvT.\nTvT..\nT....", TEAL), 3, 5)
worm = {"head": head, "head_stuck": cracked}
CRYSTAL = art("""
.....KK
....KqPK
....KqPKKK
.KKKqPPpKqK
KqPKqPPpKPpK
KqPPKPPpKPpK
.KPPpKPpKpK
""")
for i, r in enumerate((7.5, 6.5, 5.2)):  # články těla s krystaly na hřbetě
    seg, body = blank(17, 22), blank(17, 17)
    ball(body, 8.5, 8.5, r, [PAL[t] for t in "eccCC"])
    for row in body:  # spára článku
        if row[11] not in (CLEAR, PAL["K"]):
            row[11] = PAL["K"]
    blit(seg, CRYSTAL, 2, round(8.4 - r))
    blit(seg, body, 0, 5)
    worm["seg%d" % i] = seg
SHARD = [rgb(c) for c in ("#ff9a78", "#d8383a", "#7c1c34")]
for v, tips in enumerate((((4.4, 10), (11.8, 15)), ((4.2, 15), (11.6, 10)))):
    px = blank(16, 16)
    for mid, h in tips:
        for k in range(h):
            half = 4.2 * (1.0 - k / float(h))
            lean = mid + (k * 0.12 if v else -k * 0.12)  # krystal se naklání, hrany proto nejsou schodovité
            for x in range(16):
                t = (x + 0.5 - lean) / max(half, 0.6)
                if abs(t) <= 1.0:
                    px[15 - k][x] = SHARD[0 if t < -0.3 else 1 if t < 0.35 else 2]
    outline(px, rgb("#3a0f1e"))
    worm["spike%d" % v] = px
worm["mound"] = art("""
.......KKKK....KKKK
....KKKeccKKKKKeeccKKK
..KKeecccccKeecccccccCKK
KKeecccCcccccccCccCcccCCKK
KeccCccccCccccccccCcCCCCCCK
""")
sheet("worm", worm)

# --- c7 Správce reaktoru: symetrický mech; tělo fáze 1 (mosaz) a 2 (přetížené, fialové), jádro, písty ---
WARDEN = mirror(art("""
...................KKKKKK
................KKKYYYYYY
..............KKYYYBBBBBB
....KKKK.....KYYBBBBBBBBB
....KLsK....KYYBKKKKKKKKK
....KsSK....KYBKKDDDDDDDD
..KKKKKKKKK.KYBKDDDDDDDDD
.KYYYYYYBBKKKYBKDDDDDDDDD
KYYBBBBBBBbKKYBKDDDDDDDDD
KYBBKKKKKBbKKYBKKDDDDDDDD
KYBKLLssKBbKKBBBKKKKKKKKK
KBBKLssSKBbKKKbBBBBBBBBBB
KBBKssSSKBbKLKKKbbbbbbbbb
KBBBKKKKBBbKLssKKKKKKKKKK
KbBBBBBBBbbKKKKBBBKKssssS
.KbbbbbbbbKKKYYBBKsssssss
..KKKKKKKKKKYYBBKssssssss
...KLssSK..KYBBBKssssssss
...KLssSK..KYBWBKssssssss
...KssSSK..KYBBBKssssssss
..KKKKKKKK.KYBBBKssssssss
..KYBBBBbK.KYBBBBKsssssss
..KBKKKKbK.KYBBBBBKKsssss
..KbKRRKbK.KKYBBBBBBKKKKK
..KKKOOKKK..KKBBBBBBBBBBB
....KKKK.....KKbbbbbbbbbb
..............KKKKKKKKKKK
""", {"D": rgb("#1e1420")}))
PHASE2 = {PAL["Y"]: rgb("#dcb4f4"), PAL["B"]: rgb("#9c64bc"), PAL["b"]: rgb("#5a3878")}
core = disc(17, 6.8, [PAL[t] for t in "LsssS"])
for k in range(17):  # zavřená clona s tyrkysovou štěrbinou
    if core[k][k] != CLEAR and core[k][k] != PAL["K"]:
        core[k][k] = core[k][16 - k] = PAL["K"]
blit(core, art(".KKKKK.\nKtTTTtK\n.KKKKK.", TEAL), 5, 7)
cores = {"core": core}
for i in (0, 1):  # odkryté jádro pulzuje
    px = blank(17, 17)
    for y in range(17):
        for x in range(17):
            d = ((x - 8) ** 2 + (y - 8) ** 2) ** 0.5
            px[y][x] = TEAL["v"] if d < 3.2 + i else TEAL["T"] if d < 5.6 + i * 0.6 else TEAL["t"] if d < 6.8 else PAL["K"] if d < 7.8 else CLEAR
    cores["open%d" % i] = px
sheet("warden", {
    "phase1": WARDEN, "phase2": recolor(WARDEN, PHASE2), **cores,
    "eye": art(".KKKKKK.\nKrRwwRrK\nKrRwwRrK\n.KKKKKK."),
    "rod": art("KLsSK\n" * 14),
    "foot": art("..KKKKKKK\n.KLLsssSSK\nKLsssssSSSK\nKROwOwOwORK\nKKKKKKKKKKK"),
})

finish()
