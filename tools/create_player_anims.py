"""Nové animace hráče ve stylu Matějových spritů z Aseprite (pixel art 32×32, export ve 4×).

Snímky jsou nakreslené po pixelech níže (jedno písmeno = jedna barva palety, tečka = průhledno), hlava,
vlasy a trup převzaté ze snímků chuze.png / lezeni.png. Postava se dívá doprava (ve hře se zrcadlí).
Výstup: assets/aseprite/<animace>.png (snímky vedle sebe, 128×128) + náhled všech animací vedle původních.
Spuštění: python tools/create_player_anims.py [cesta_k_náhledu.png]
"""
import os, sys
from make_room_tiles import read_png, write_png

ROOT = os.path.join(os.path.dirname(__file__), "..")
OUT = os.path.join(ROOT, "assets", "aseprite")
SCALE = 4

PAL = {
    "A": "#71413b", "B": "#060608", "C": "#df3e23", "D": "#fef3c0", "E": "#422433", "F": "#143464",
    "G": "#e4d2aa", "H": "#b4202a", "I": "#285cc4", "J": "#fa6a0a", "K": "#f4d29c", "L": "#242234",
    # nástroje: ocel a mosaz (mosaz = barva UI hry)
    "M": "#8b9bb4", "N": "#5a6988", "O": "#c0cbdc", "P": "#e0a848", "Q": "#9c6a2c",
}

HEAD = [
    "..............BBBBBB",
    ".............BBAAAAAB",
    "............BAAAAAAAAB",
    "...........BAAAAAADBB",
    "..........BAAAAAADDB",
    ".........BAAAAAADDDB",
    "........BAAAAAADDDDDB",
    "........BAAAAAADDDDB",
    "........BAAAAADDDDB",
]
LEGS = [
    ".......BAAB.BFFFFIB",
    "........BB..BFFFFIB",
    "............BFFFFIB",
    "............BFFFFIB",
    "............BFFFFIB",
    "............BFFFFIBB",
    "............BBAAAAAB",
    ".............BBBBBBB",
]
LUNGE = [  # výpad: přední noha vpředu, zadní vzadu
    ".......BAAB.BFFFFIB",
    "........BB.BFFFFFFIB",
    "..........BFFFBBFFIB",
    ".........BFFFB.BFFIB",
    "........BFFFB...BFFIB",
    ".......BFFIB....BFFIB",
    "......BAAAAB....BAAAAB",
    "......BBBBBB....BBBBBB",
]


def frame(top, rows):
    """Snímek 32×32: řádky od `top` dolů, kratší doplní průhlednem."""
    grid = ["." * 32 for _ in range(32)]
    for i, r in enumerate(rows):
        assert len(r) <= 32, (top + i, r)
        grid[top + i] = r.ljust(32, ".")
    return grid


ANIMS = {}

# --- Skrčení: polodřep, dřep (ruka na koleni) ---
ANIMS["skrceni"] = [
    frame(8, HEAD + [
        ".......BAAAAAAACCBB",
        ".......BAAAAAAABBCB",
        ".......BAAAAAAHHBCCB",
        "......BAAAAAABHHBCCB",
        "......BAAAAAABHHBCCB",
        "......BAAAAABBHHBCCB",
        "......BAAAAABBKKBCBB",
        "......BAAAABBCBBCFFB",
        ".......BAAB.BFFFFFFIB",
        "........BB..BFFFFFFIB",
        "............BBBFFFFIB",
        "..............BFFFIB",
        ".............BFFFIBB",
        ".............BBAAAAAB",
        "..............BBBBBBB",
    ]),
    frame(11, HEAD + [
        ".......BAAAAAAACCBB",
        ".......BAAAAAAHHBCCB",
        "......BAAAAAABHHBCCB",
        "......BAAAAAABHHBCCB",
        "......BAAAAABBKKBCCB",
        "......BAAAABBCBBCCFFB",
        ".......BAAB.BFFFFFFFFB",
        "........BB..BFFFFFFFFIB",
        ".............BBBBBBFFIB",
        "................BBFFIB",
        "..............BBAAAAAB",
        "..............BBBBBBB",
    ]),
]

# --- Visení na zdi: ruka nahoře na zdi, noha opřená ---
ANIMS["zed"] = [
    frame(6, [
        "............BBBBBB",
        "...........BAAAAAAB",
        "..........BAAAAAAAAB",
        ".........BAAAAADDDBKB",
        ".........BAAAAADDBBHB",
        "........BAAAAADDBHHB",
        "........BAAAADDBHHBB",
        "........BAAAACBHHBB",
        ".......BAAAAABHHHB",
        ".......BAAAAABHHBCB",
        ".......BAAAAAABBCCB",
        ".......BAAAAACCCCCB",
        ".......BAAAAACCCCCB",
        ".......BAAAAACCCCCB",
        "........BAAABCCCCCB",
        "........BBABBCCCCB",
        ".........BB.BFFFIBB",
        "............BFFFFIBB",
        "............BFFFFFIB",
        "............BFFBBFFIB",
        "............BFFB.BFFAB",
        "............BFFB..BAAB",
        "............BFFIB..BB",
        "............BFFAB",
        "............BAAAAAB",
        "............BBBBBBB",
    ]),
]

TORSO_FREE = [  # trup bez ruky vpředu (ruka je zvednutá / natažená)
    "......BAAAAAABCCCCCB",
    "......BAAAAAABCCCCCB",
    "......BAAAAAABCCCCCB",
    "......BAAAAABBCCCCCB",
    "......BAAAAABBCCCCBB",
    "......BAAAABBCBBCFB",
]

# --- Hasák: nápřah, úder, dokončení ---
ANIMS["hasak"] = [
    frame(1, [
        "......................B.B",
        ".....................BOBOB",
        ".....................BB.BB",
        "......................BMB",
        "..............BBBBBB..BMB",
        ".............BBAAAAAB.BMB",
        "............BAAAAAAAAB.BMB",
        "...........BAAAAAADBB.BKKB",
        "..........BAAAAAADDB.BHHB",
        ".........BAAAAAADDDB.BHB",
        "........BAAAAAADDDDDBHHB",
        "........BAAAAAADDDDBHHB",
        "........BAAAAADDDDBHHB",
        ".......BAAAAAAACCBHHB",
        ".......BAAAAAAABBCHB",
        ".......BAAAAAAACCCCB",
        ".......BAAAAAAACCCCB",
    ] + TORSO_FREE + LEGS),
    frame(5, HEAD + [
        ".......BAAAAAAACCBBBBBB.....BB.",
        ".......BAAAAAAABHHHHHKBBBBBBOB.",
        ".......BAAAAAAHHHHHHHKMMMMB....",
        ".......BAAAAAAABHHHHHKBBBBBBOB.",
        "......BAAAAAABCCBBBBBB.....BB..",
        "......BAAAAAABCCCCCB",
        "......BAAAAAABCCCCCB",
        "......BAAAAABBCCCCCB",
        "......BAAAAABBCCCCBB",
        "......BAAAABBCBBCFB",
    ] + LUNGE),
    frame(5, HEAD + [
        ".......BAAAAAAACCBB",
        ".......BAAAAAAABBCHB",
        ".......BAAAAAAACCBHHB",
        ".......BAAAAAAACCCBHHB",
        "......BAAAAAABCCCCBHHB",
        "......BAAAAAABCCCCCBBKKKB",
        "......BAAAAAABCCCCCB.BMB",
        "......BAAAAABBCCCCCB.BMB",
        "......BAAAAABBCCCCBB.BMB",
        "......BAAAABBCBBCFB.BB.BB",
        ".......BAAB.BFFFFIB.BOBOB",
        "........BB..BFFFFIB..B.B",
    ] + LEGS[2:]),
]

# --- Vrták: obě ruce drží vrták před sebou, hrot se točí (dva snímky + jiskry) ---
MOTOR = [  # mosazný motor s okem krystalu, před tělem; rukáv a ruka drží madlo
    "....BBBB",
    "...BKPPQ",
    "...BPPPQ",
    "...BPPPQ",
    "BBBBPPPQ",
    "HHHKKPPQ",
    "HHHKKPQQ",
    "BBBBPPPQ",
    "...BPPPQ",
    "...BPPPQ",
    "...BPPQQ",
    "....BBBB",
]


def drill(turn, sparks):
    """Vrták přes půl postavy (14 px): motor u těla, kužel až k okraji snímku; `turn` posouvá závit (0-2)."""
    rows = HEAD + [
        ".......BAAAAAAACCBB",
        ".......BAAAAAAABBCB",
        ".......BAAAAAAACCCB",
        ".......BAAAAAAACCCB",
        "......BAAAAAAAACCCB",
        "......BAAAAAABCCCCB",
        "......BAAAAAABCCCCCB",
        "......BAAAAABBCCCCCB",
        "......BAAAAABBCCCCBB",
        "......BAAAABBCBBCFB",
    ] + LUNGE
    grid = [list(r) for r in frame(5, rows)]
    for x in range(20, 32):  # kužel: osa y = 18.5, u motoru 7 px na každou stranu
        half = 7.0 * (1.0 - (x - 20) / 12.0) ** 0.85
        for y in range(11, 27):
            off = abs(y - 18.5)
            if off <= half:
                grid[y][x] = "OMNNL"[min(4, (x * 2 + y + turn * 2) % 6)] if off < half - 1.0 or x > 29 else "B"
    for i, r in enumerate(MOTOR):
        for k, c in enumerate(r):
            if c != ".":
                grid[13 + i][13 + k] = c
    for x, y in sparks:
        grid[y][x] = "J" if (x + y) % 2 else "D"
    return ["".join(r) for r in grid]


ANIMS["vrtak"] = [
    drill(0, [(30, 14), (28, 24)]),
    drill(1, [(31, 12), (30, 22), (27, 11)]),
    drill(2, [(29, 26), (31, 24), (30, 11)]),
]

# --- Hák: výstřel (ruka s vystřelovačem vpřed), přitahování (ruka nahoru, nohy za tělem) ---
ANIMS["hak"] = [
    frame(5, HEAD + [
        ".......BAAAAAAACCBB",
        ".......BAAAAAAABHHHHKBBBBBBB",
        ".......BAAAAAAHHHHHHKPPPQNMB",
        ".......BAAAAAAABHHHHKBBBBBBB",
    ] + TORSO_FREE + LEGS),
    frame(3, [
        "......................B",
        ".....................BMB",
        ".....................BNB",
        "..............BBBBBB.BQB",
        ".............BBAAAAABBPB",
        "............BAAAAAAAABKB",
        "...........BAAAAAADBBBHB",
        "..........BAAAAAADDB.BHB",
        ".........BAAAAAADDDBBHB",
        "........BAAAAAADDDDDBHB",
        "........BAAAAAADDDDBHHB",
        "........BAAAAADDDDBHHB",
        ".......BAAAAAAACCBHHB",
        ".......BAAAAAAABBCHB",
        ".......BAAAAAAACCCCB",
        ".......BAAAAAAACCCCB",
        "......BAAAAAABCCCCCB",
        "......BAAAAAABCCCCCB",
        "......BAAAAABBCCCCCB",
        "......BAAAAABBCCCCBB",
        "......BAAAABBCBBCFB",
        ".......BAAB.BFFFFIB",
        "........BB..BFFFFFB",
        "..........BBFFFFFB",
        ".........BFFFFBBB",
        "........BFFFBB",
        ".......BAAAB",
        ".......BAAB",
        "........BB",
    ]),
]

# --- Dash: snímek chůze nakloněný dopředu (horní řádky posunuté víc doprava) + čáry rychlosti ---
def walk_frame(i):
    px = read_png(os.path.join(OUT, "chuze.png"))
    inv = {v: k for k, v in PAL.items()}
    return ["".join(inv.get("#%02x%02x%02x" % px[y][(i * 32 + x) * 4][:3], ".") if px[y][(i * 32 + x) * 4][3] else "." for x in range(32))
            for y in range(0, 128, 4)]


def lean(f, k, left=0):
    """Náklon dopředu: řádek y se posune o (31 − y)·k doprava, celé o `left` doleva (ať se vejde do 32 px)."""
    out = []
    for y, row in enumerate(f):
        sh = int((31 - y) * k) - left
        row = "." * sh + row if sh >= 0 else row[-sh:] + "." * -sh
        assert row[32:].strip(".") == "", ("náklon přetekl doprava", y)
        out.append(row[:32])
    return out


def dash():
    f = lean([r.replace("L", ".") for r in walk_frame(2)], 0.5, 6)
    for y, n in [(15, 5), (18, 7), (21, 4)]: # čáry rychlosti za zády
        f[y] = "L" * n + f[y][n:] if f[y][:n].strip(".") == "" else f[y]
    return f

ANIMS["dash"] = [dash()]

# --- Zásah: hlava a trup dozadu, ruka vyhozená vpřed ---
ANIMS["zasah"] = [
    frame(5, [
        ".............BBBBBB",
        "............BBAAAAAB",
        "...........BAAAAAAAAB....BB",
        "..........BAAAAAADBB....BKB",
        ".........BAAAAAADDB....BHB",
        "........BAAAAAADDDB...BHB",
        ".......BAAAAAADDDDDB.BHB",
        ".......BAAAAAADDDDBBBHB",
        ".......BAAAAADDDDBHHHB",
        "......BAAAAAAACCBHHB",
        "......BAAAAAAABBCB",
        "......BAAAAAAACCCCB",
        "......BAAAAAAACCCCB",
        ".....BAAAAAABCCCCCB",
        ".....BAAAAAABCCCCCB",
        ".....BAAAAAABCCCCCB",
        ".....BAAAAABBCCCCCB",
        ".....BAAAAABBCCCCBB",
        ".....BAAAABBCBBCFB",
        "......BAAB.BFFFFFIB",
        ".......BB.BFFFFFFFIB",
        "..........BFFFBBBFFIB",
        "..........BFFIB..BFFB",
        "..........BFFIB...BAAB",
        ".........BAAAAB...BBB",
        ".........BBBBBB",
    ]),
]


def rgba(h):
    return (int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16), 255)


def sheet(frames, scale=SCALE):
    w, h = 32 * len(frames), 32
    px = [[(0, 0, 0, 0)] * (w * scale) for _ in range(h * scale)]
    for i, f in enumerate(frames):
        for y in range(32):
            for x in range(32):
                ch = f[y][x]
                if ch == ".":
                    continue
                c = rgba(PAL[ch])
                for dy in range(scale):
                    row = px[y * scale + dy]
                    for dx in range(scale):
                        row[(i * 32 + x) * scale + dx] = c
    return px


def preview(path):
    """Náhled: nahoře původní snímky (stání, chůze, lezení), pod nimi každá nová animace na řádku."""
    orig = []
    for name, idx in [("postava", 0), ("chuze", 1), ("chuze", 5), ("lezeni", 0), ("lezeni", 2)]:
        px = read_png(os.path.join(OUT, name + ".png"))
        orig.append([px[y][(idx * 32) * 4:(idx * 32 + 32) * 4:4] for y in range(0, 128, 4)])
    rows = [orig] + [[[ [None] * 32 ] * 0] for _ in ()]
    s = 3  # zvětšení náhledu
    cols = 5
    names = list(ANIMS)
    H = (1 + len(names)) * (32 + 4) * s
    W = cols * (32 + 4) * s
    bg = (40, 36, 52, 255)
    out = [[bg] * W for _ in range(H)]

    def put(cell_x, cell_y, getpx):
        ox, oy = cell_x * (32 + 4) * s + 2 * s, cell_y * (32 + 4) * s + 2 * s
        for y in range(32):
            for x in range(32):
                c = getpx(x, y)
                if c is None:
                    continue
                for dy in range(s):
                    for dx in range(s):
                        out[oy + y * s + dy][ox + x * s + dx] = c

    for i, f in enumerate(orig):
        put(i, 0, lambda x, y, f=f: f[y][x] if f[y][x][3] > 0 else None)
    for r, name in enumerate(names):
        for i, f in enumerate(ANIMS[name]):
            put(i, r + 1, lambda x, y, f=f: rgba(PAL[f[y][x]]) if f[y][x] != "." else None)
    write_png(path, out)


def main():
    for name, frames in ANIMS.items():
        write_png(os.path.join(OUT, name + ".png"), sheet(frames))
        print(name, len(frames), "snímků")
    if len(sys.argv) > 1:
        preview(sys.argv[1])
        print("náhled", sys.argv[1])


if __name__ == "__main__":
    main()
