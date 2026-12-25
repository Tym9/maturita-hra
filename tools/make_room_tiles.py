"""Textury bloků, ze kterých jsou postavené místnosti. Zapíše dva obrázky:
- assets/blocks/blocks.png: 16 materiálů (sloupce po 80 px), každý jako navazující vzor 5x5 dlaždic v 16 verzích podle toho,
  které strany dlaždice jsou volné (řádky po 80 px, maska 1 = nahoře, 2 = dole, 4 = vlevo, 8 = vpravo); dole okna, dveře a plachta.
  Tohle je vidět ve hře (mechanics/block_art.gd).
- assets/placeholder/room_tiles.png: atlas TileSetu 8x3 po 16 px (jedna dlaždice z každého materiálu) pro editor a kolize.
Pořadí materiálů = pořadí v atlasu. Spuštění: python tools/make_room_tiles.py, potom godot --headless --import"""
import math, os, struct, zlib

T = 16
N = 80  # perioda vzoru v px
ASSETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
CLEAR = (0, 0, 0, 0)


def read_png(path):
    data = open(path, "rb").read()
    pos, idat, w, h, ctype = 8, b"", 0, 0, 6
    while pos < len(data):
        n, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", body[:10])
            assert depth == 8 and ctype in (2, 6), "jen 8bit RGB/RGBA"
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    bpp = 4 if ctype == 6 else 3
    raw, stride, out, prev = zlib.decompress(idat), w * bpp, [], bytearray(w * bpp)
    for y in range(h):
        f, line = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b, c = prev[i], prev[i - bpp] if i >= bpp else 0
            if f == 1: line[i] = (line[i] + a) & 255
            elif f == 2: line[i] = (line[i] + b) & 255
            elif f == 3: line[i] = (line[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out.append([tuple(line[x * bpp:x * bpp + bpp]) + ((255,) if bpp == 3 else ()) for x in range(w)])
        prev = line
    return out


def write_png(path, px):
    h, w = len(px), len(px[0])
    raw = b"".join(b"\x00" + bytes(c for p in row for c in p) for row in px)
    chunk = lambda k, d: struct.pack(">I", len(d)) + k + d + struct.pack(">I", zlib.crc32(k + d) & 0xFFFFFFFF)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    open(path, "wb").write(png + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def rgb(h, a=255):
    return (int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16), a)


def noise(x, y, s):
    n = (x * 374761393 + y * 668265263 + s * 2246822519) & 0xFFFFFFFF
    n = (n ^ (n >> 13)) * 1274126177 & 0xFFFFFFFF
    return (n & 0xFFFF) / 65535.0


def shade(c, k):
    return tuple(max(0, min(255, int(v * k))) for v in c[:3]) + (c[3],)


def smooth(x, y, s, cell):
    """Plynulý šum s periodou N (cell dělí N)."""
    n, gx, gy = N // cell, x / cell, y / cell
    x0, y0 = int(gx), int(gy)
    fx, fy = (t * t * (3 - 2 * t) for t in (gx - x0, gy - y0))
    v = lambda a, b: noise(a % n, b % n, s)
    top = v(x0, y0) * (1 - fx) + v(x0 + 1, y0) * fx
    return top * (1 - fy) + (v(x0, y0 + 1) * (1 - fx) + v(x0 + 1, y0 + 1) * fx) * fy


def pick(ramp, i):
    return rgb(ramp[max(0, min(len(ramp) - 1, int(i)))])


def paint(fn):
    return [[fn(x, y) for x in range(N)] for y in range(N)]


# --- Vzory materiálů. Paleta každého je řada odstínů od nejtmavšího; světlo jde zleva shora. ---
def boulders(ramp, seed, n, spread=1.5, sy=1.0, crack=1.1):
    """Skála: nepravidelné balvany, každý se světlou hranou nahoře a tmavou spárou kolem."""
    step = N / n
    pts = [((i + 0.12 + 0.76 * noise(i, j, seed)) * step, (j + 0.12 + 0.76 * noise(j, i, seed + 1)) * step, noise(i, j, seed + 2)) for i in range(n) for j in range(n)]

    def f(x, y):
        near = sorted(((dx * dx + dy * dy * sy) ** 0.5, dx, dy, r) for dx, dy, r in (((x - a + N / 2) % N - N / 2, (y - b + N / 2) % N - N / 2, r) for a, b, r in pts))
        d, dx, dy, r = near[0]
        if near[1][0] - d < crack:
            return pick(ramp, 0)
        light = -(dx * 0.5 + dy * 0.9) / (step * 0.6)
        return pick(ramp, 2.5 + light * spread + (r - 0.5) * 1.4 + (0.6 if noise(x, y, seed + 3) > 0.93 else 0))
    return paint(f)


def masonry(ramp, seed, rows, widths):
    """Kvádry v řadách různé výšky, spáry o odstín tmavší než stín."""
    px, y0 = [[None] * N for _ in range(N)], 0
    for r, h in enumerate(rows):
        x0, k, start = int(noise(r, 1, seed) * N), 0, 0
        while start < N:
            w = widths[int(noise(r, k, seed + 1) * len(widths))]
            if N - start - w < min(widths):
                w = N - start
            tone = 2 + (noise(r, k, seed + 2) > 0.45) + (noise(r, k, seed + 4) > 0.85)
            for y in range(h):
                for x in range(w):
                    i = tone
                    if y == h - 1 or x == w - 1: i = 0
                    elif y == 0 or x == 0: i = tone + 1
                    elif y == h - 2 or x == w - 2: i = tone - 1
                    if (x, y) in ((0, 0), (w - 2, 0), (0, h - 2)): i = tone - 1  # otlučené rohy
                    if 1 < x < w - 3 and 1 < y < h - 3 and noise((x0 + start + x) // 2, y0 + y, seed + 3) > 0.92: i = tone - 1
                    px[y0 + y][(x0 + start + x) % N] = pick(ramp, i)
            start += w
            k += 1
        y0 += h
    assert y0 == N
    return px


def bricks(ramp, seed, mortar):
    def f(x, y):
        row = y // 5
        xx = (x + (5 if row % 2 else 0)) % N
        col, bx, by = xx // 10, xx % 10, y % 5
        if by == 4 or bx == 9: return rgb(mortar)
        i = 1.4 + smooth(x, y, seed, 20) * 1.6 + noise(col, row, seed + 1) * 1.3
        if noise(col, row, seed + 2) > 0.95: return pick(ramp, 0 if by == 0 else 1)  # vypadlá cihla
        if by == 0 and bx < 8: i += 1
        if by == 3 or bx == 8: i -= 0.8
        return pick(ramp, i)
    return paint(f)


def planks(ramp, seed):
    def f(x, y):
        row, by = y // 8, y % 8
        joint = int(noise(row, 0, seed) * N)
        bx = (x - joint) % N
        board, bx = bx // 40, bx % 40
        if by == 7 or bx == 39: return pick(ramp, 0)
        i = 2.3 + noise(row, board, seed + 1) * 1.5
        if by == 0: i += 1
        if by == 6: i -= 1
        if noise((bx + board * 40) // 7, y, seed + 2) > 0.72 and 0 < by < 6: i -= 1  # léta
        kx, ky = 10 + int(noise(row, board, seed + 3) * 20), 3
        if noise(row, board, seed + 4) > 0.6 and abs(bx - kx) < 2 and abs(by - ky) < 2: i = 1 if (bx, by) != (kx, ky) else 0  # suk
        if by in (2, 3) and bx in (2, 36): return rgb("#c8b48a") if by == 2 else rgb("#2a1a14")  # hřebík
        return pick(ramp, i)
    return paint(f)


def plates(ramp, seed, patina):
    """Nýtované pláty 40x20 v posunutých řadách; tu a tam větrací mřížka a zašlá místa."""
    def f(x, y):
        row, by = y // 20, y % 20
        xx = (x + (20 if row % 2 else 0)) % N
        col, bx = xx // 40, xx % 40
        if by == 19 or bx == 39: return pick(ramp, 0)
        i = 2.6 + (noise(col, row, seed) > 0.5) * 0.7
        if by == 0 or bx == 0: i += 1.6
        elif by == 18 or bx == 38: i -= 1.2
        rx, ry = min(bx, 38 - bx), min(by, 18 - by)
        if rx in (3, 4) and ry in (3, 4): return pick(ramp, 5 if (bx in (3, 34)) and by in (3, 14) else 1 if (bx in (4, 35)) and by in (4, 15) else 3)
        if noise(col, row, seed + 1) > 0.7 and 9 < bx < 30 and 4 < by < 15: return pick(ramp, 0 if by % 3 == 0 else 4 if by % 3 == 1 else 2)
        if 8 < (bx + by) % 40 < 13: i += 0.7  # odlesk
        n = smooth(x, y, seed + 2, 8) + by * 0.012 - (bx % 38 > 4) * 0.12  # zašlé hlavně u spodních spár
        if n > 0.86: return rgb(patina[n > 0.95])
        return pick(ramp, i)
    return paint(f)


def sheets_of_scrap(families, seed):
    """Vlnitý plech slátaný z tabulí různé barvy a rzi."""
    def f(x, y):
        row, by = y // 16, y % 16
        off = int(noise(row, 3, seed) * 5) * 4
        xx = (x + off) % N
        col, bx = xx // 20, xx % 20
        fam = families[int(noise(col, row, seed + 1) * len(families))]
        if by == 15: return pick(fam, 0)
        i = (3, 2, 1, 2)[bx % 4]
        if by == 0: i += 1
        if by == 1 and row: i += 0.5
        if bx == 0: i = 0
        if by in (2, 3) and bx in (2, 17): return rgb("#b9b2ac") if by == 2 else rgb("#231c20")
        rust = smooth(x, y, seed + 2, 16) + 0.25 * noise(x // 2, y // 5, seed + 3)
        if rust > 0.82: fam = families[0]
        return pick(fam, i)
    return paint(f)


def shingles(ramp, seed):
    def f(x, y):
        row, by = y // 5, y % 5
        xx = (x + (4 if row % 2 else 0)) % N
        col, bx = xx // 8, xx % 8
        if by == 4 and bx in (0, 1, 6, 7) or by == 3 and bx in (0, 7): return pick(ramp, 0)
        if bx == 7: return pick(ramp, 1)
        i = 2 + noise(col, row, seed) * 1.6 + smooth(x, y, seed + 1, 20)
        if by == 0: i -= 1.6  # stín řady nad ní
        if by == 4: i += 0.8
        return pick(ramp, i)
    return paint(f)


def soil(ramp, seed, stones):
    """Hlína: vodorovné vrstvy, zrna a zarostlé kameny."""
    rock = [(int(noise(k, 0, seed) * N), int(noise(k, 1, seed) * N), 2.2 + noise(k, 2, seed) * 2.6) for k in range(13)]

    def f(x, y):
        for a, b, r in rock:
            dx, dy = (x - a + N / 2) % N - N / 2, ((y - b + N / 2) % N - N / 2) * 1.35
            d = (dx * dx + dy * dy) ** 0.5
            if d < r: return pick(stones, 1.6 - (dx + dy * 1.4) / r * 1.3 + 0.4)
            if d < r + 1: return pick(ramp, 0)
        i = 1.2 + smooth(x, (y + int(3 * smooth(x, 0, seed + 5, 20))) % N, seed + 1, 8) * 2.4
        if noise(x // 2, y, seed + 2) > 0.9: i -= 1.2
        elif noise(x, y, seed + 3) > 0.96: i += 1.4
        return pick(ramp, i)
    return paint(f)


def veins(px, seed, count, core, halo):
    """Krystalová nákaza: klikaté žíly, které přecházejí přes okraj vzoru."""
    for k in range(count):
        x, y = noise(k, 0, seed) * N, noise(k, 1, seed) * N
        ang = noise(k, 2, seed) * 6.28
        for i in range(70):
            ang += (noise(k, i, seed + 1) - 0.5) * 0.9
            x, y = x + math.cos(ang), y + math.sin(ang)
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = px[int(y + b) % N]
                if q[int(x + a) % N] not in core: q[int(x + a) % N] = halo
            px[int(y) % N][int(x) % N] = core[i % 7 == 0]
    return px


def columns(ramp, seed):
    """Čedič: svislé sloupce ulámané v různé výšce."""
    def f(x, y):
        col, bx = x // 8, x % 8
        off = int(noise(col, 0, seed) * 40)
        seg, by = ((y + off) % N) // 20, ((y + off) % N) % 20
        h = 13 + int(noise(col, seg, seed + 1) * 7)
        if bx == 7: return pick(ramp, 0)
        tone = noise(col, seg if by < h else seg + 9, seed + 2) * 1.4
        edge = by if by < h else by - h
        if edge == 0: return pick(ramp, 3.4 + tone)
        if by in (h - 1, 19): return pick(ramp, 0)
        i = (3, 2.6, 2, 2, 1.6, 1.2, 1)[bx] + tone - 0.3
        if noise(x, y // 3, seed + 3) > 0.9: i -= 1
        return pick(ramp, i)
    return paint(f)


def boards(ramp, seed):
    """Zadní dřevěná stěna: svislá prkna s mezerami."""
    def f(x, y):
        col, bx = x // 8, x % 8
        if bx == 7: return pick(ramp, 0)
        i = 1.6 + noise(col, 0, seed) * 1.6
        if bx == 0: i += 0.8
        if noise(x, y // 9, seed + 1) > 0.78: i -= 1
        if (y + col * 24) % N in (0,): return pick(ramp, 0)
        if (y + col * 24) % N in (3, 77) and bx in (2, 4): return pick(ramp, 4)
        return pick(ramp, i)
    return paint(f)


def panels(ramp, seed, rust):
    """Zadní plechová stěna: velké tabule s výztuhami a stékající rzí."""
    def f(x, y):
        row, by = y // 40, y % 40
        xx = (x + (20 if row else 0)) % N
        bx = xx % 40
        if by == 39 or bx == 39: return pick(ramp, 0)
        i = 2
        if by == 0 or bx == 0: i = 3
        if by in (19, 20) : i = 3 if by == 19 else 1
        if bx in (13, 26): i = 1
        if bx in (14, 27): i = 3
        if bx in (3, 36) and by % 9 == 3: return pick(ramp, 4)
        if noise(xx // 2, row, seed) > 0.8 and by < 8 + noise(xx // 2, 5, seed) * 26: return rgb(rust[1 if noise(x, y, seed) > 0.4 else 0])
        if smooth(x, y, seed + 1, 16) > 0.72: i -= 1
        return pick(ramp, i)
    return paint(f)


# --- Okraje podle volných stran ---
def edged(base, mask, e, seed):
    """e: top = barvy horní hrany shora dolů (proměnná hloubka), out = obrys, end = barva čela na bocích, rough = ulámaný okraj."""
    up, down, left, right = (mask & b for b in (1, 2, 4, 8))
    out = [row[:] for row in base]
    for y in range(N):
        for x in range(N):
            tx, ty = x % T, y % T
            c = base[y][x]
            du, dd, dl, dr = ty if up else 99, 15 - ty if down else 99, tx if left else 99, 15 - tx if right else 99
            if min(du, dd) + min(dl, dr) == 0 or e.get("rough") and min(dd, dl, dr, du) == 0 and noise(x // 2, y // 2, seed) > 0.55:
                out[y][x] = CLEAR
                continue
            if dd < 4: c = shade(c, (0.4, 0.55, 0.72, 0.88)[dd])
            if dl in (1, 2): c = rgb(e["end"]) if "end" in e and ty % 8 != 7 else shade(c, 1.28 if dl == 1 else 1.1)
            if dr in (1, 2): c = shade(rgb(e["end"]), 0.8) if "end" in e and ty % 8 != 7 else shade(c, 0.66 if dr == 1 else 0.85)
            top = e.get("top", ())
            deep = len(top) - (noise(x // 2, 0, seed + 1) > 0.6) - (e.get("drip", 0) and int(noise(x // 3, 0, seed + 2) * e["drip"]))
            if du < deep: c = rgb(top[du])
            elif du < len(top) + 2: c = shade(c, 0.72)
            if min(dd, dl, dr) == 0 or min(dl, dr) + du == 1 or min(dl, dr) + dd == 1: c = rgb(e["out"]) if du else c
            out[y][x] = c
    return out


STONE = ("#1b1d28", "#2b2e3b", "#3b3f4e", "#4c5162", "#616779", "#7f8698")
BRICK = ("#2c1518", "#4a2220", "#642f29", "#7d3e32", "#96513e", "#b06a50")
ROCK = ("#22202c", "#353242", "#484456", "#5c586b", "#757184", "#928ea0")
BASALT = ("#131116", "#211e25", "#2e2a32", "#3c3740", "#4e4852", "#67606a")
BRASS = ("#2c1d12", "#4c3319", "#6e4c24", "#8d6531", "#ab8042", "#d8b066")
WOOD = ("#22130f", "#3f2519", "#573522", "#6e462d", "#88593a", "#a5734c")
RUST = ("#2a1612", "#4b2519", "#6b3620", "#8a4a2a", "#a5613a")
STEEL = ("#1e1d24", "#35343c", "#4b4a52", "#63626a", "#7f7d82")
OCHRE = ("#2a2118", "#4a3b26", "#665234", "#816a45", "#9c855c")
EARTH = ("#1c1310", "#30211b", "#432f25", "#574031", "#6d5341")
SNOW_TOP = ("#f4f8ff", "#e6edf8", "#d6e0f0", "#b9c8e0", "#93a4c4")


def dim(ramp, k, cold=0.0):
    """Zadní stěna: tmavší a studenější, aby nesplývala s plošinami."""
    return tuple("#%02x%02x%02x" % tuple(int(v * k * (1 + cold * t)) for v, t in zip(rgb(c), (-1, 0, 1.5))) for c in ramp)


def materials():
    """(vzor, okraje) v pořadí sloupců blocks.png."""
    rock = boulders(ROCK, 60, 5)
    earth = soil(EARTH, 50, STONE)
    hot = boulders(("#ff9a3c",) + ("#2b1c1c", "#3a2523", "#4a2e29", "#5c3a31", "#704a3d"), 90, 5, 1.2, 1.0, 1.3)
    cool = rgb("#1a0f10")
    for y in range(N):  # žár jen doutná v některých puklinách (skála je bezpečná)
        for x in range(N):
            if hot[y][x] == rgb("#ff9a3c"):
                k = smooth(x, y, 95, 16)
                hot[y][x] = rgb("#b5602c") if k > 0.8 else rgb("#74331c") if k > 0.66 else cool
    back = {"out": "#0c0a10", "rough": True}
    return [
        (masonry(STONE, 10, (12, 8, 12, 8, 12, 8, 12, 8), (10, 13, 16, 20)), {"top": ("#a3abbd", "#737a8d"), "out": "#12131b"}),
        (plates(BRASS, 20, ("#5e4a28", "#565236")), {"top": ("#ffe3a0", "#d8ac5c", "#5a3d1e"), "out": "#1d120b"}),
        (planks(WOOD, 30), {"top": ("#d0a06c", "#a5734c"), "out": "#1a0e0b", "end": "#9a7048"}),
        (sheets_of_scrap((RUST, STEEL, STEEL, OCHRE, STEEL), 40), {"top": ("#c9c4c4", "#8b8890", "#3a3840"), "out": "#17131a"}),
        (shingles(("#241014", "#43201f", "#5c2d28", "#743b32", "#8d4d3e", "#a5634e"), 45), {"top": ("#c98a6c", "#9a5a48"), "out": "#1a0c10"}),
        (veins(soil(("#17121c", "#241d2a", "#322838", "#413447", "#544559"), 55, ("#241d2a", "#4a3d55", "#63536e", "#7d6b88")), 56, 5, (rgb("#a578f0"), rgb("#e4d0ff")), rgb("#53358a")), {"top": ("#8a7a58", "#5f5342"), "out": "#110c16"}),
        (earth, {"top": ("#8f8a5a", "#75704a", "#585238", "#453b2c"), "out": "#140d0b", "drip": 3}),
        (bricks(BRICK, 70, "#2a1a1c"), {"top": ("#cf8d70", "#a3634c"), "out": "#170c10"}),
        (rock, {"top": ("#aba7b8", "#827e92"), "out": "#17151f"}),
        (rock, {"top": SNOW_TOP + ("#7383a8",), "out": "#17151f", "drip": 3}),
        (columns(BASALT, 80), {"top": ("#8a8088", "#5d565f"), "out": "#0d0b10"}),
        (hot, {"top": ("#a8806c", "#7a5648"), "out": "#120a0b"}),
        (boards(dim(WOOD, 0.5, 0.1), 100), back),
        (panels(dim(STEEL, 0.52, 0.05), 110, ("#2c1a18", "#38211b")), back),
        (bricks(dim(BRICK, 0.5, 0.12), 120, "#130d12"), back),
        (boulders(dim(ROCK, 0.45, 0.1), 130, 4, 1.1), back),
    ]


WINDOW = """
.....OOOOOO.....
...OOFFFFFFOO...
..OFFFFFFFFFFO..
..OFLLLFFLLlFO..
.OFLLLlFFLllmFO.
.OFLLLlFFLllmFO.
.OFLLllFFlllmFO.
.OFFFFFFFFFFFFO.
.OFFFFFFFFFFFFO.
.OFLLllFFllmmFO.
.OFLlllFFllmmFO.
.OFllllFFlmmmFO.
.OFFFFFFFFFFFFO.
OSSSSSSSSSSSSSSO
OssssssssssssssO
.OOOOOOOOOOOOOO.
"""
DOOR = """
................
.OOOOOOOOOOOOOO.
.OFFFFFFFFFFFFO.
.OFDddDddDddDFO.
.OFDddDddDddDFO.
.OFIIIIIIIIIIFO.
.OFDddDddDddDFO.
.OFDddDddDddDFO.
.OFDddDddDdHDFO.
.OFDddDddDdHDFO.
.OFDddDddDddDFO.
.OFIIIIIIIIIIFO.
.OFDddDddDddDFO.
.OFDddDddDddDFO.
.OFDddDddDddDFO.
OSSSSSSSSSSSSSSO
"""
OPENING = {"O": "#0e0a0f", "F": "#3f2a20", "S": "#5c4334", "s": "#2c1d18", "L": "#ffd98a", "l": "#f0b254", "m": "#c47f36",
           "D": "#2a1a16", "d": "#4a2f22", "I": "#4b4a52", "H": "#d8b066"}


def openings():
    """Okno, zatlučené okno, dveře, plachta: průhledné kolem, zeď pod nimi zůstane."""
    draw = lambda text, pal: [[CLEAR if c == "." else rgb(pal[c]) for c in r] for r in text.strip("\n").split("\n")]
    lit = draw(WINDOW, OPENING)
    nailed = draw(WINDOW, {**OPENING, "L": "#1c1a24", "l": "#16141c", "m": "#110f16"})
    for x in range(1, 15):  # dvě prkna křížem
        for y, c in ((4 + x // 5, 0), (11 - x // 4, 1)):
            for k, tone in enumerate(("#8a6444", "#6b4a32", "#2a1a14")):
                nailed[y + k][x] = rgb(tone)
    def tarp(x, y):
        if y == 0: return rgb("#c9a050") if x % 5 == 2 else rgb("#1d3a3a")
        if 9 <= x <= 13 and 4 <= y <= 9: return rgb("#5c4a2c") if x in (9, 13) or y in (4, 9) else rgb("#8a6e40")
        fold = (x + (y // 5)) % 6
        return rgb(("#2f6a66", "#28595a", "#1f484a", "#28595a", "#347470", "#3b807a")[fold])
    return [lit, nailed, draw(DOOR, OPENING), [[tarp(x, y) for x in range(T)] for y in range(T)]]


def main():
    mats, doors = materials(), openings()
    sheet = [[CLEAR] * (len(mats) * N) for _ in range(16 * N + T)]
    atlas = [[CLEAR] * (8 * T) for _ in range(3 * T)]
    def put(dst, src, ox, oy, w, h, sx=0, sy=0):
        for y in range(h):
            dst[oy + y][ox:ox + w] = src[sy + y][sx:sx + w]
    for m, (base, e) in enumerate(mats):
        for mask in range(16):
            put(sheet, edged(base, mask, e, 200 + m), m * N, mask * N, N, N)
    for k, d in enumerate(doors):
        put(sheet, d, k * T, 16 * N, T, T)
    # řádek 0 a 2 = pevné materiály, řádek 1 = zadní stěny (dřevo, plech, okna, dveře, plachta, cihly, skála)
    where = [(m, (m, 0)) for m in range(8)] + [(8, (0, 2)), (9, (1, 2)), (10, (2, 2)), (11, (3, 2)), (12, (0, 1)), (13, (1, 1)), (14, (6, 1)), (15, (7, 1))]
    for m, (ax, ay) in where:
        put(atlas, edged(mats[m][0], 1, mats[m][1], 200 + m) if m == 9 else mats[m][0], ax * T, ay * T, T, T, T, T)
    for k, d in enumerate(doors):
        put(atlas, [[c if c[3] else mats[12][0][y][x] for x, c in enumerate(row)] for y, row in enumerate(d)], (2 + k) * T, T, T, T)
    os.makedirs(os.path.join(ASSETS, "blocks"), exist_ok=True)
    write_png(os.path.join(ASSETS, "blocks", "blocks.png"), sheet)
    write_png(os.path.join(ASSETS, "placeholder", "room_tiles.png"), atlas)
    print("Hotovo: blocks/blocks.png, placeholder/room_tiles.png")


if __name__ == "__main__":
    main()
