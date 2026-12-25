"""Vystínovaná verze hráče: vezme snímky z assets/aseprite (Matějovy kresby i create_player_anims.py) a uloží je
do assets/player. Pózy a obrys zůstávají, plochy dostanou odstíny, vlasy prameny, obličej oči, kalhoty opasek.
Originály nemění. Po změně create_player_anims.py spustit znovu. Spuštění: python tools/create_player_art.py [náhled.png]"""
import os
import sys

from create_player_anims import PAL as SOURCE
from make_room_tiles import read_png, rgb, write_png

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
SHEETS = {"postava": 3, "chuze": 8, "lezeni": 4, "SKOK": 9, "skrceni": 2, "zed": 1, "hasak": 3, "vrtak": 3, "hak": 2, "dash": 1, "zasah": 1}
LETTER = {v: k for k, v in SOURCE.items()}

# Odstíny od světla do stínu, poslední je obrys
HAIR = ("#b87850", "#8e5440", "#6c3c34", "#4a2830", "#24121a")
SKIN = ("#fff6d8", "#fde4b8", "#eebf92", "#c98a6c", "#5a2c30")
COAT = ("#ff8a50", "#e84a2a", "#bc2c2a", "#861c2c", "#380c1a")
JEANS = ("#5a90e0", "#2f62b8", "#1f4688", "#16305e", "#0a1530")
BOOT = ("#a8683e", "#7e4a30", "#5c3426", "#40241e", "#1c0e12")
BELT = ("#e8c070", "#8a5a30")
GROUPS = {"hair": ("A", HAIR), "inner": ("E", HAIR), "skin": ("DGK", SKIN), "coat": ("CJ", COAT), "sleeve": ("H", COAT), "jeans": ("FI", JEANS), "boot": ("", BOOT)}


def load(name):
    """Snímky listu jako mřížky 32x32 písmen palety (export je ve 4x)."""
    px = read_png(os.path.join(ROOT, "aseprite", name + ".png"))
    get = lambda x, y: tuple(px[y * 4][x * 4])
    return [[[LETTER.get("#%02x%02x%02x" % get(i * 32 + x, y)[:3], "B") if get(i * 32 + x, y)[3] else "." for x in range(32)]
             for y in range(32)] for i in range(SHEETS[name])]


def islands(cells):
    """Souvislé ostrovy buněk (4 směry)."""
    left, out = set(cells), []
    while left:
        stack, island = [left.pop()], set()
        while stack:
            x, y = stack.pop()
            island.add((x, y))
            for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if n in left:
                    left.remove(n)
                    stack.append(n)
        out.append(island)
    return out


def shade(frame):
    at = lambda letters: {(x, y) for y in range(32) for x in range(32) if frame[y][x] in letters}
    part = {k: at(v[0]) for k, v in GROUPS.items()}
    jeans, coat = part["jeans"], part["coat"]
    waist = max([y for _, y in coat], default=20)
    for island in islands(part["hair"]):  # hnědá pod pasem bez spojení s hlavou jsou boty
        if min(y for _, y in island) > waist:
            part["boot"] |= island
    part["hair"] -= part["boot"]
    out = {}

    def tone(kind, p, k):
        out[p] = rgb(GROUPS[kind][1][max(0, min(3, k))])

    for kind, cells in part.items():
        for island in islands(cells):
            top = min(y for _, y in island)
            for x, y in island:
                run = lambda dx, dy: next(n for n in range(33) if (x + dx * (n + 1), y + dy * (n + 1)) not in island)
                l, r, u, d = run(-1, 0), run(1, 0), run(0, -1), run(0, 1)
                wide = l + r + 1
                side = l / max(1, wide - 1) if wide > 1 else 0.5  # 0 = levý kraj (světlo), 1 = pravý
                if kind == "hair":
                    strand = (0, 1, 1, 2, 1, 1, 2, 1, 2, 2)[(l + (y - top) // 5) % 10]
                    k = strand + (1 if r == 0 and wide > 2 else 0) + (1 if d < 2 and y > top + 8 else 0)
                    if wide < 4: k = max(k, 2)
                    if y - top in (2, 3) and 0.15 < side < 0.7: k = 0 if (x + y) % 3 else 1  # lesk na temeni
                    elif u == 0 and y - top < 8: k = min(k, 1)
                elif kind == "inner":
                    k = 3 if (x + y // 2) % 4 else 2
                elif kind == "skin":
                    k = 0 if l == 0 and u == 0 and wide > 2 else 2 if (r == 0 and wide > 2) or (d == 0 and wide > 2) else 1
                    if frame[y][x] == "G": k = 3 if d else 2
                elif kind == "coat":
                    k = 0 if (u == 0 or l == 0) and side < 0.5 and wide > 3 else 1 if side < 0.62 else 2
                    if d == 0 or (r == 0 and wide > 3): k = max(k, 2) + (d == 0 and side > 0.5)
                    if wide > 9 and d in (2, 3) and x % 5 == (y % 2) + 1: k += 1  # záhyby nad pasem
                elif kind == "sleeve":
                    k = 1 if l == 0 and wide > 1 else 2 if r or wide == 1 else 3
                elif kind == "jeans":
                    k = 1 if frame[y][x] == "I" or (l == 0 and wide > 3) else 3 if (r == 0 and wide > 3) or (d == 0 and wide > 6) else 2
                    if frame[y][x] == "I" and u < 2: k = 0
                else:
                    k = 0 if u == 0 and l < 2 else 3 if d == 0 else 2 if side > 0.6 else 1
                tone(kind, (x, y), k)
    for x, y in at("J"):  # knoflíky a jiskry
        out[x, y] = rgb("#ffd070" if (x, y - 1) in coat or (x, y + 1) in coat else SOURCE["J"])
    # opasek: první řádek kalhot, kde je jich víc vedle sebe
    rows = [y for y in range(32) if sum((x, y) in jeans for x in range(32)) >= 4]
    if rows:
        xs = [x for x in range(32) if (x, rows[0]) in jeans]
        for x in xs: out[x, rows[0]] = rgb(BELT[1])
        mid = xs[len(xs) // 2]
        for x in (mid - 1, mid): out[x, rows[0]] = rgb(BELT[0])
    face(frame, part, out)
    far = [i for i in islands(at("L"))  # závit vrtáku a čáry rychlosti nejsou končetina
           if len({y for _, y in i}) > 1 and not any((x + a, y) in at("MNO") for x, y in i for a in (-1, 1))]
    for x, y in at("L"): out[x, y] = rgb(SOURCE["N"] if len(at("MNO")) < 9 else SOURCE["L"])
    low = max((y for i in far for _, y in i), default=0)
    for x, y in set().union(*far):  # vzdálená ruka a noha ve stínu
        out[x, y] = rgb("#3e1420" if y <= waist - 3 else "#24161a" if y >= low - 1 and y > 27 else "#14264a" if (x + 1, y) in at("L") else "#0e1b38")
    for x, y in at("MNOPQ"): out[x, y] = rgb(SOURCE[frame[y][x]])
    for x, y in at("B"):  # obrys v nejtmavším odstínu sousední plochy
        near = [k for a, b in ((x, y + 1), (x + 1, y), (x - 1, y), (x, y - 1)) for k in part if (a, b) in part[k]]
        out[x, y] = rgb(GROUPS[near[0]][1][4]) if near else rgb("#0c0a10")
    return out


def face(frame, part, out):
    """Oči, tvář a pusa. Zepředu je kolem obličeje stín vlasů (E), z boku je nos na nejširším řádku."""
    heads = [i for i in islands(part["skin"]) if len(i) >= 12]
    if not heads: return
    skin = min(heads, key=lambda i: min(y for _, y in i))
    x0, x1, y0 = min(x for x, _ in skin), max(x for x, _ in skin), min(y for _, y in skin)
    eye, lash, blush, lip = rgb("#2a1a2c"), rgb("#6a3c3a"), rgb("#f4a07c"), rgb("#b4604e")
    if part["inner"]:
        for x in (x0 + 3, x1 - 3):
            out[x, y0 + 2] = out[x, y0 + 3] = eye
        out[x0 + 2, y0 + 2] = out[x1 - 2, y0 + 2] = lash
        out[(x0 + x1) // 2, y0 + 5] = out[(x0 + x1) // 2 + 1, y0 + 5] = lip
        out[x0 + 1, y0 + 4] = out[x0 + 2, y0 + 4] = out[x1 - 1, y0 + 4] = out[x1 - 2, y0 + 4] = blush
    else:
        wide = max(range(y0, y0 + 6), key=lambda y: sum((x, y) in skin for x in range(32)))
        nose = (max(x for x in range(32) if (x, wide) in skin), wide)
        for y in (nose[1] - 1, nose[1]):
            if (nose[0] - 2, y) in skin: out[nose[0] - 2, y] = eye
        if (nose[0] - 3, nose[1] + 1) in skin: out[nose[0] - 3, nose[1] + 1] = blush
        if (nose[0] - 1, nose[1] + 2) in skin: out[nose[0] - 1, nose[1] + 2] = lip


def main():
    os.makedirs(os.path.join(ROOT, "player"), exist_ok=True)
    rows = []
    for name, count in SHEETS.items():
        frames = load(name)
        done = [shade(f) for f in frames]
        for f, d in zip(frames, done):  # obrys postavy se nesmí změnit, sedí na něj hitbox
            assert set(d) == {(x, y) for y in range(32) for x in range(32) if f[y][x] != "."}, name
        px = [[done[x // 128].get((x % 128 // 4, y // 4), (0, 0, 0, 0)) for x in range(128 * count)] for y in range(128)]
        write_png(os.path.join(ROOT, "player", name.lower() + ".png"), px)
        rows.append((frames, done))
    if len(sys.argv) > 1:  # náhled: originál, pod ním nová verze
        z, bg, cells = 6, rgb("#4a4048"), []
        for frames, done in rows:
            for f, d in zip(frames, done):
                cells.append(({(x, y): rgb(SOURCE[f[y][x]]) for y in range(32) for x in range(32) if f[y][x] != "."}, d))
        out = []
        for i in range(0, len(cells), 10):
            for k in (0, 1):
                for y in range(1, 32):
                    line = [c[k].get((x, y), bg) for c in cells[i:i + 10] for x in range(3, 32)]
                    line = [c for c in line + [bg] * (290 - len(line)) for _ in range(z)]
                    out += [line] * z
        write_png(sys.argv[1], out)
    print("Hotovo: assets/player,", sum(SHEETS.values()), "snímků")


if __name__ == "__main__":
    main()
