"""Společné kreslení pixel artu bez externích knihoven pro create_enemy_assets.py a create_boss_assets.py."""
import os
import sys

from make_room_tiles import rgb, write_png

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


def art(text, extra={}):
    """Obrázek z textu, znak = barva z PAL (extra ji doplní nebo přebije); kratší řádky doplní průhledná."""
    rows, pal = text.strip("\n").split("\n"), {**PAL, **extra}
    return [[pal[c] for c in r.ljust(max(map(len, rows)), ".")] for r in rows]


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


def finish():
    """Vypíše hotové soubory; s argumentem uloží náhled: všechno pod sebou 6x zvětšené na šedohnědém pozadí."""
    if len(sys.argv) > 1:
        out, bg, zoom = [], rgb("#4a4048"), 6
        for px in sheets.values():
            for row in px:
                line = [(c if c[3] else bg) for c in (row + [CLEAR] * 288)[:288] for _ in range(zoom)]
                out += [line] * zoom
            out += [[bg] * 288 * zoom] * zoom * 2
        write_png(sys.argv[1], out)
    print("Hotovo:", ", ".join(sheets))
