"""Pixelová pozadí kapitol (assets/backgrounds), vrstvy pro paralaxu; kreslí je mechanics/panorama.gd.
Venku: <styl>_sky / _far / _mid / _near, široké 640 px, vodorovně navazují; obzor je 56 px nad spodním okrajem.
Uvnitř hory: <styl>_wall / _front, 480x352 px, navazují vodorovně i svisle.
Barvy: tlumené, žádné jasné plochy v úrovni plošin; oranžová a rudá jen jako malá světla, ať si je hráč neplete s pastmi.
Spuštění: python tools/create_backgrounds.py [styl...], potom godot --headless --import"""
import math, os, random, sys

from make_room_tiles import ASSETS, CLEAR, noise, rgb, shade, write_png

W, GROUND = 640, 56
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
LAMP, LAMP2, RED, TEAL = rgb("#e9b765"), rgb("#a8743c"), rgb("#b83a34"), rgb("#4fa89a")


def bayer(x, y):
    return (BAYER[y % 4][x % 4] + 0.5) / 16


def mix(a, b, t):
    return tuple(int(p + (q - p) * t) for p, q in zip(a[:3], b[:3])) + (255,)


def vnoise(x, y, cx, cy, nx, ny, s):
    """Plynulý šum s buňkou cx x cy, opakuje se po nx x ny buňkách."""
    gx, gy = x / cx, y / cy
    x0, y0 = math.floor(gx), math.floor(gy)
    fx, fy = (t * t * (3 - 2 * t) for t in (gx - x0, gy - y0))
    v = lambda a, b: noise(a % nx, b % ny, s)
    return (v(x0, y0) * (1 - fx) + v(x0 + 1, y0) * fx) * (1 - fy) + (v(x0, y0 + 1) * (1 - fx) + v(x0 + 1, y0 + 1) * fx) * fy


class Layer:
    """Plátno, které vodorovně (a s wrap i svisle) pokračuje na druhé straně. Venku je y = 0 obzor a kladné y je nad ním."""

    def __init__(self, h, w=W, wrap=False):
        self.w, self.h, self.wrap = w, h, wrap
        self.px = [[CLEAR] * w for _ in range(h)]

    def row(self, y):
        return int(math.floor(y)) if self.wrap else self.h - GROUND - 1 - int(math.floor(y))

    def dot(self, x, y, c):
        y = self.row(y)
        if self.wrap: y %= self.h
        if not 0 <= y < self.h: return
        x = int(math.floor(x)) % self.w
        old = self.px[y][x]
        if c[3] < 255 and old[3] == 255: c = mix(old, c, c[3] / 255.0)
        elif c[3] < old[3] < 255: c = old
        self.px[y][x] = c

    def get(self, x, y):
        y = self.row(y)
        if self.wrap: y %= self.h
        return self.px[y][int(math.floor(x)) % self.w] if 0 <= y < self.h else CLEAR

    def rect(self, x, y, w, h, c):
        for b in range(int(h)):
            for a in range(int(w)):
                self.dot(x + a, y + b, c)

    def box(self, x, y, w, h, c, k=1.0):
        """Plocha se světlou levou a horní hranou a stínem vpravo."""
        up = -1 if self.wrap else 1
        self.rect(x, y, w, h, c)
        self.rect(x + w - max(1, w // 4), y, max(1, w // 4), h, shade(c, 1 - 0.18 * k))
        self.rect(x, y, 1, h, shade(c, 1 + 0.25 * k))
        self.rect(x, y if up < 0 else y + h - 1, w, 1, shade(c, 1 + 0.35 * k))

    def poly(self, pts, c):
        ys = [p[1] for p in pts]
        for y in range(math.floor(min(ys)), math.ceil(max(ys)) + 1):
            cut = sorted(a[0] + (y + 0.5 - a[1]) * (b[0] - a[0]) / (b[1] - a[1]) for a, b in zip(pts, pts[1:] + pts[:1]) if (a[1] <= y + 0.5) != (b[1] <= y + 0.5))
            for a, b in zip(cut[::2], cut[1::2]):
                for x in range(round(a), max(round(a) + 1, round(b))):
                    self.dot(x, y, c)

    def line(self, x0, y0, x1, y1, c, t=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0), 1))
        for i in range(n + 1):
            self.rect(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), t, t, c)

    def disc(self, cx, cy, r, c, density=1.0):
        for y in range(int(-r) - 1, int(r) + 2):
            for x in range(int(-r) - 1, int(r) + 2):
                if x * x + y * y <= r * r: self.dot(cx + x, cy + y, c if density >= 1 else c[:3] + (int(255 * density),))

    def ring(self, cx, cy, r, t, c):
        for y in range(int(-r) - 1, int(r) + 2):
            for x in range(int(-r) - 1, int(r) + 2):
                if (r - t) ** 2 < x * x + y * y <= r * r: self.dot(cx + x, cy + y, c)

    def gear(self, cx, cy, r, c, hub):
        for k in range(int(r * 0.9)):
            a = k * math.tau / int(r * 0.9)
            self.rect(round(cx + math.cos(a) * (r + 1)) - 1, round(cy + math.sin(a) * (r + 1)) - 1, 3, 3, c)
        self.ring(cx, cy, r, max(2, r * 0.25), c)
        for k in range(3):
            a = k * math.pi / 3 + 0.3
            self.line(cx - math.cos(a) * r * 0.8, cy - math.sin(a) * r * 0.8, cx + math.cos(a) * r * 0.8, cy + math.sin(a) * r * 0.8, c, 2)
        self.disc(cx, cy, r * 0.28, c)
        self.disc(cx, cy, r * 0.12, hub)

    def plume(self, x, y, n, dx, c, seed):
        """Kouř nebo pára: chomáče se větrem kloní a řídnou."""
        for k in range(n):
            self.disc(x + k * dx + noise(k, 0, seed) * 4, y + k * 6 + noise(k, 1, seed) * 3, 3 + k * 1.5, c, round((0.85 - 0.75 * k / n) * 6) / 6.0)

    def rim(self, k):
        """Světlo od obzoru na horních hranách siluet."""
        src = [r[:] for r in self.px]
        for y in range(1, self.h):
            for x in range(self.w):
                if src[y][x][3] == 255 and src[y - 1][x][3] < 255: self.px[y][x] = shade(src[y][x], k)

    def haze(self, c, y0, y1, k):
        """Opar: k obzoru (y0) siluety přecházejí do barvy oblohy, nad y1 už ne."""
        for y in range(self.h):
            up = self.h - GROUND - 1 - y
            t = max(0.0, min(1.0, (y1 - up) / float(y1 - y0))) * k
            for x in range(self.w):
                if self.px[y][x][3] == 255: self.px[y][x] = mix(self.px[y][x], c, int(t * 6 + bayer(x, y)) / 6.0)

    def save(self, name):
        os.makedirs(os.path.join(ASSETS, "backgrounds"), exist_ok=True)
        write_png(os.path.join(ASSETS, "backgrounds", name + ".png"), self.px)


def sky(h, stops, sun, clouds, seed, power=1.6, stars=0):
    """Obloha v pruzích s ditheringem, slunce za mlhou, protáhlé mraky. stops shora k obzoru."""
    L, cols, top = Layer(h), [rgb(c) for c in stops], h - GROUND
    cols = [mix(cols[i // 3], cols[min(i // 3 + 1, len(cols) - 1)], i % 3 / 3.0) for i in range(len(cols) * 3 - 2)]  # jemnější stupně: dithering neruší
    for y in range(h):
        t = min(1.0, y / float(top)) ** power * (len(cols) - 1)
        for x in range(W):
            L.px[y][x] = cols[min(len(cols) - 1, int(t + bayer(x, y) * 0.9))]
    r = random.Random(seed)
    for _ in range(stars):
        x, y = r.randrange(W), int(r.random() ** 1.5 * top * 0.8)
        L.px[y][x] = mix(L.px[y][x], rgb("#dfe6ff"), r.choice((0.25, 0.4, 0.75)))
    if sun:
        x, up, size, core, glow = sun
        for k, d in ((3.0, 0.12), (2.3, 0.16), (1.7, 0.24), (1.3, 0.35)): L.disc(x, up, size * k, rgb(glow), d)
        L.disc(x, up, size, rgb(core))
        for k in range(3): L.rect(x - size, up - size * 0.25 - k * 4, size * 2 + 1, 1 + (k > 0), rgb(glow)) if k else None
    for up, thick, cover, col in clouds:
        for y in range(up - thick, up + thick):
            for x in range(W):
                n = vnoise(x, y, 80, 7, 8, 999, seed + up) * 0.65 + vnoise(x, y, 20, 4, 32, 999, seed + up + 1) * 0.35
                edge = 1 - abs(y - up) / float(thick)
                if n * (0.55 + 0.45 * edge) > 1 - cover and bayer(x, y) < (n - 1 + cover) * 9: L.dot(x, y, rgb(col))
    return L


def ridge(L, base, waves, c, seed=0, rough=0):
    """Zvlněný hřeben až ke spodnímu okraji; waves = (výška, počet vln na šířku, fáze). Vrátí výšku podle x."""
    f = lambda x: base + sum(a * math.sin(x * math.tau * n / L.w + p) for a, n, p in waves) + (noise(int(x) % L.w // 3, 0, seed) * rough)
    for x in range(L.w):
        L.rect(x, -GROUND, 1, int(f(x)) + GROUND, c)
    return f


def windows(L, x, y, w, h, r, share, step=(6, 8), size=(2, 3)):
    for b in range(int((h - 5) // step[1])):
        for a in range(int((w - 4) // step[0])):
            if r.random() < share: L.rect(x + 3 + a * step[0], y + 4 + b * step[1], size[0], size[1], LAMP if r.random() < 0.6 else LAMP2)


def lattice(L, x, g, h, w, c, light=RED):
    """Příhradová těžní věž."""
    for s in (0, w - 1): L.line(x + s, g, x + w // 2 + (s > 0) * 2 - 1, g + h, c, 2)
    for k in range(0, h - 6, 9):
        t = k / float(h)
        a, b = x + w / 2.0 * t, x + w - w / 2.0 * t
        L.line(a, g + k, b, g + k + 8, c)
        L.line(b, g + k, a, g + k + 8, c)
    L.rect(x + w // 2 - 4, g + h, 9, 3, c)
    L.ring(x + w // 2, g + h + 5, 4, 1.5, c)
    if light: L.rect(x + w // 2, g + h + 10, 2, 2, light)


def chimney(L, x, g, h, c, smoke, seed, dx=5, n=9):
    L.plume(x + 4, g + h + 3, n, dx, smoke, seed)
    L.box(x, g, 8, h, c)
    L.rect(x - 1, g + h - 3, 10, 2, shade(c, 1.2))
    L.rect(x, g + h - 9, 8, 1, shade(c, 0.75))


def dead_tree(L, x, g, h, c, r):
    L.line(x, g - 2, x + 1, g + h, c, 2)
    for k in range(5):
        y, s = g + h * (0.35 + 0.14 * k), r.choice((-1, 1)) if k else 1
        n = h * (0.42 - 0.05 * k)
        L.line(x + 1, y, x + 1 + s * n, y + n * 0.7, c)
        L.line(x + 1 + s * n * 0.6, y + n * 0.42, x + 1 + s * n * 0.7, y + n * 1.0, c)


def crystal(L, x, g, h, c, lean=0):
    """Krystalová jehla se světlou a tmavou stěnou."""
    w = max(2, h * 0.16)
    L.poly([(x - w, g), (x + lean, g + h), (x + w, g)], c)
    L.poly([(x, g), (x + lean, g + h), (x + w, g)], shade(c, 0.7))
    L.line(x, g, x + lean, g + h - 1, shade(c, 1.5))


# --- Venku ---
def surface():
    """Prolog: krajina, kterou korporace ještě nesežrala. Hory v západu slunce, lesy, vzducholoď."""
    sky(240, ("#1a2347", "#2c315c", "#4c3f70", "#7b5079", "#ad6875", "#d98b6c", "#efb173"), (430, 30, 17, "#ffe2a2", "#f2a86a"),
        ((104, 14, 0.52, "#6a4a74"), (64, 11, 0.5, "#b87078"), (36, 8, 0.48, "#e6a377")), 11, 1.5, 60).save("surface_sky")
    L, r = Layer(180), random.Random(12)
    for k in range(9):  # vzdálené štíty
        x, h, w = k * 71 + r.randrange(-14, 14), r.randrange(48, 92), r.randrange(60, 88)
        c = rgb("#5a4474")
        L.poly([(x - w, 0), (x - w * 0.35, h * 0.62), (x, h), (x + w * 0.4, h * 0.55), (x + w, 0)], c)
        L.poly([(x, h), (x + w * 0.4, h * 0.55), (x + w, 0), (x + w * 0.15, 0), (x + w * 0.1, h * 0.5)], rgb("#8c5b7a"))
        L.poly([(x, h), (x + w * 0.16, h * 0.78), (x + w * 0.02, h * 0.72), (x - w * 0.1, h * 0.8)], rgb("#e3a58c"))
    ridge(L, 4, ((5, 3, 1), (3, 7, 2)), rgb("#4d3d69"))
    L.haze(rgb("#a3687c"), 0, 60, 0.75)
    L.save("surface_far")
    L, r = Layer(180), random.Random(13)
    f = ridge(L, 4, ((10, 2, 0.4), (5, 5, 2.0)), rgb("#33324f"))
    for x in range(0, W, 5): pine(L, x + r.randrange(3), f(x) - 2, r.randrange(8, 17), rgb("#2c2f4a"))
    airship(L, 120, 62, rgb("#4a3148"))
    for x in (250, 470):  # vesnička s kouřem
        for k in range(4): cottage(L, x + k * 19, f(x + k * 19) - 1, 13, 8, rgb("#2b2540"), r, 0.8)
    L.rim(1.3)
    L.haze(rgb("#7a5670"), -10, 26, 0.45)
    L.save("surface_mid")
    L, r = Layer(180), random.Random(14)
    f = ridge(L, -18, ((7, 3, 2.2), (3, 8, 0.5)), rgb("#152029"))
    for k in range(64): pine(L, k * 10 + r.randrange(6), f(k * 10) - 3, r.randrange(16, 40), rgb("#17252c") if k % 3 else rgb("#1c2e33"))
    L.rim(1.5)
    L.save("surface_near")


def airship(L, x, up, c):
    L.poly([(x - 30, up), (x - 22, up + 7), (x - 6, up + 10), (x + 14, up + 9), (x + 28, up), (x + 14, up - 7), (x - 8, up - 9), (x - 23, up - 6)], c)
    L.poly([(x - 28, up + 1), (x - 22, up + 7), (x - 6, up + 10), (x + 14, up + 9), (x + 26, up + 1)], shade(c, 1.4))
    for s in (-14, 0, 13): L.line(x + s, up - 8, x + s, up + 9, shade(c, 0.8))
    L.rect(x - 8, up - 15, 16, 5, shade(c, 0.8)), L.rect(x - 34, up - 5, 6, 11, c)
    L.rect(x - 5, up - 13, 2, 2, LAMP), L.rect(x + 1, up - 13, 2, 2, LAMP)


def floating(L, c, r, n):
    """Levitující trosky: kusy země utržené gravitační anomálií, s fialovou žílou a drobnými úlomky."""
    for k in range(n):
        x, up, q = k * W // n + r.randrange(50), r.randrange(80, 116), r.randrange(8, 16)
        for a in range(-q, q + 1):
            deep = (1 - abs(a) / float(q)) * q * 0.8 + r.randrange(3)
            L.rect(x + a, up - deep, 1, deep + 1, c if a < q * 0.3 else shade(c, 0.8))
            L.dot(x + a, up + (abs(a) < q * 0.6), shade(c, 1.45))
        for a in range(-q // 3, q // 3): L.dot(x + a, up - 3 - abs(a) % 3, rgb("#6b52a8"))
        for _ in range(4): L.rect(x + r.randrange(-q - 6, q + 6), up - r.randrange(q // 2, q + 8), r.choice((1, 2)), r.choice((1, 2)), c)


def pine(L, x, g, h, c):
    L.rect(x, g, 1, h, shade(c, 0.8))
    for k in range(int(h * 0.85)):
        w = (h * 0.85 - k) * 0.3 * (1.15 if k % 4 < 2 else 0.75)
        y = g + h * 0.15 + k
        for a in range(-int(w), int(w) + 1): L.dot(x + a, y, shade(c, 1.22) if a < -w * 0.3 and k % 4 == 1 else c)


def cottage(L, x, g, w, h, c, r, lit, broken=False):
    L.box(x, g, w, h, c, 0.6)
    if broken: L.poly([(x - 2, g + h), (x + w * 0.4, g + h + w * 0.55), (x + w * 0.55, g + h + 2), (x + w * 0.7, g + h)], shade(c, 0.85))
    else:
        L.poly([(x - 2, g + h), (x + w / 2.0, g + h + w * 0.55), (x + w + 2, g + h)], shade(c, 0.85))
        L.line(x - 2, g + h, x + w // 2, g + h + w * 0.55, shade(c, 1.35))
        L.rect(x + w * 0.7, g + h + 2, 3, w * 0.45, c)
    if r.random() < lit and not broken: L.rect(x + 3, g + h * 0.35, 3, 3, LAMP)
    elif not broken: L.rect(x + 3, g + h * 0.35, 3, 3, shade(c, 0.6))
    L.rect(x + w - 6, g, 3, h * 0.6, shade(c, 0.6))


def outpost():
    """Kap. 1: soumrak nad táborem odboje, za ním rypadla a komíny korporace."""
    sky(240, ("#15111d", "#1f1725", "#2f1f2d", "#472a32", "#653836", "#84493a", "#9c5b40"), (400, 34, 15, "#e2a266", "#a45f42"),
        ((112, 16, 0.55, "#261b28"), (76, 12, 0.5, "#4f2f35"), (44, 9, 0.5, "#8a4d3c")), 21).save("outpost_sky")
    L, r = Layer(200), random.Random(22)
    c = rgb("#3b2530")
    ridge(L, 2, ((4, 2, 0.3), (2, 9, 1.0)), c)
    for x in (30, 214, 356, 520): lattice(L, x, 2, r.randrange(58, 92), 18, c)
    for x in (96, 118, 286, 452, 590): chimney(L, x, 0, r.randrange(38, 70), c, rgb("#33212c"), x)
    for x in (150, 398):  # kolesové rypadlo
        L.poly([(x, 4), (x + 8, 24), (x + 26, 24), (x + 34, 4)], c)
        L.line(x + 20, 24, x - 26, 42, c, 3), L.line(x + 20, 24, x + 52, 36, c, 2), L.line(x + 18, 24, x + 18, 52, c, 2)
        L.line(x + 18, 52, x - 26, 42, c), L.line(x + 18, 52, x + 52, 36, c)
        L.gear(x - 30, 40, 11, c, rgb("#5c3a3a"))
        L.rect(x + 12, 16, 3, 3, LAMP2), L.rect(x + 18, 54, 2, 2, RED)
    L.haze(rgb("#7a4338"), -2, 46, 0.6)
    floating(L, rgb("#4a343d"), r, 5)
    L.save("outpost_far")
    L, r = Layer(200), random.Random(23)
    c, x, lamps = rgb("#271923"), 0, []
    f = ridge(L, -2, ((7, 2, 1.1), (4, 5, 0.2)), c, 3, 2)
    while x < W - 30:
        w, h, g = r.randrange(20, 40), r.randrange(12, 26), f(x + 10) - 3
        body = shade(c, r.choice((1.0, 1.12, 1.25)))
        L.box(x, g, w, h, body, 0.7)
        for a in range(2, w - 2, 3): L.rect(x + a, g, 1, h - 2, shade(body, 0.86))  # vlnitý plech
        L.poly([(x - 2, g + h), (x - 2, g + h + 2), (x + w + 2, g + h + 6), (x + w + 2, g + h)], shade(body, 0.8))
        if r.random() < 0.5: L.box(x + 4, g + h + 4, w * 0.55, 9, shade(body, 0.92), 0.7), L.rect(x + 7, g + h + 7, 3, 3, LAMP2)
        if r.random() < 0.8: L.rect(x + 5, g + h * 0.4, 4, 4, LAMP), L.rect(x + 7, g + h * 0.4, 1, 4, LAMP2)
        L.rect(x + w - 8, g, 4, h * 0.6, shade(body, 0.6))
        if r.random() < 0.45:  # anténa odboje
            L.line(x + w - 4, g + h, x + w - 4, g + h + 22, c), L.line(x + w - 7, g + h + 16, x + w - 1, g + h + 16, c), L.line(x + w - 6, g + h + 19, x + w - 2, g + h + 19, c)
            L.rect(x + w - 4, g + h + 23, 1, 2, TEAL)
        lamps.append((x + w * 0.4, g + h + 5))
        x += w + r.randrange(3, 16)
    for (x0, y0), (x1, y1) in zip(lamps, lamps[1:]):  # řetězy světýlek
        n = int((x1 - x0) / 2)
        for k in range(n + 1):
            t = k / float(n)
            L.dot(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - math.sin(t * math.pi) * 5, LAMP if k % 4 == 2 else shade(c, 1.4))
    L.rim(1.3)
    L.haze(rgb("#5c3432"), -6, 22, 0.3)
    L.save("outpost_mid")
    L, r = Layer(200), random.Random(24)
    c = rgb("#150f17")
    f = ridge(L, -22, ((6, 3, 0.8), (3, 7, 2.0)), c, 5, 3)
    for x in (40, 190, 330, 505): dead_tree(L, x, f(x), r.randrange(24, 40), c, r)
    for x in (95, 265, 430, 580):  # hromady šrotu
        for k in range(7): L.box(x + r.randrange(-16, 12), f(x) - 3 + r.randrange(0, 7), r.randrange(5, 13), r.randrange(4, 9), shade(c, r.choice((1.0, 1.25, 1.45))))
        L.gear(x + 4, f(x) + 9, 7, shade(c, 1.35), rgb("#3a2a2e"))
    blight_cracks(L, f, r, 7)
    L.rim(1.6)
    L.save("outpost_near")
    # Nálet na tábor: žár u obzoru, dým a žhavý popel
    L, r = Layer(200), random.Random(25)
    for y in range(-GROUND, 60):
        for x in range(W):
            if bayer(x, y) < (0.62 - max(y, 0) / 85.0) * (0.65 + 0.35 * vnoise(x, 0, 40, 9, 16, 1, 7)) - 0.05: L.dot(x, y, rgb("#8a3a1c") if y < 22 else rgb("#5c2a20"))
    for k in range(8): L.plume(k * 80 + r.randrange(40), 6, 16, 3 + r.random() * 3, rgb("#120d12"), k)
    for _ in range(90): L.dot(r.randrange(W), r.randrange(0, 100), rgb(r.choice(("#e07a34", "#b85424", "#f0b060"))))
    L.save("outpost_fire")


def blight_cracks(L, f, r, n):
    """Krystalová nákaza v zemi: fialové pukliny s jehlami."""
    for k in range(n):
        x = k * W // n + r.randrange(40)
        y = f(x) - 5
        for i in range(16):
            L.dot(x, y, rgb("#4e3780") if i % 5 else rgb("#6a4da3"))
            L.dot(x + 1, y, rgb("#2a1e42"))
            x, y = x + r.choice((-1, 1, 1)), y - r.choice((0, 1, 1))
        for i in range(r.randrange(2, 5)): crystal(L, x + i * 4 - 14, f(x) - 2, r.randrange(6, 15), rgb("#453070"), r.randrange(-3, 4))


def village():
    """Kap. 2: Smallville po těžbě. Mrtvé pole, prázdné chalupy, krystaly prorůstají zemí."""
    sky(240, ("#11111b", "#1a1a28", "#282738", "#3b384a", "#53495a", "#6d5b66", "#83706f"), (180, 40, 14, "#cbbfb4", "#7f6f76"),
        ((108, 17, 0.58, "#20202e"), (72, 13, 0.55, "#3e3a4c"), (40, 9, 0.5, "#6b5b67")), 31).save("village_sky")
    L, r = Layer(200), random.Random(32)
    c = rgb("#2c2a3b")
    ridge(L, 4, ((6, 2, 0.0), (3, 5, 1.3)), c)
    for x in (60, 330, 548): lattice(L, x, 4, r.randrange(66, 96), 20, c)
    for x in (150, 214, 420, 604):  # obří krystaly na obzoru
        for k in range(4): crystal(L, x + k * 8 - 12, 2, r.randrange(24, 66), rgb("#4b3f70"), r.randrange(-6, 7))
    for x in (270, 480): chimney(L, x, 2, r.randrange(44, 60), c, rgb("#2a2838"), x)
    L.haze(rgb("#5f5261"), -2, 50, 0.55)
    floating(L, rgb("#403d52"), r, 7)
    L.save("village_far")
    L, r = Layer(200), random.Random(33)
    c = rgb("#1e1b28")
    f, x = ridge(L, -2, ((6, 2, 0.8), (3, 6, 2.1)), c, 3, 2), 6
    while x < W - 34:
        w = r.randrange(20, 32)
        if 260 < x < 300:  # kostel
            g = f(x + 12) - 2
            L.box(x, g, 34, 20, shade(c, 1.15), 0.6), L.poly([(x - 2, g + 20), (x + 17, g + 34), (x + 36, g + 20)], c)
            L.box(x + 34, g, 13, 40, shade(c, 1.2), 0.6), L.poly([(x + 32, g + 40), (x + 40, g + 62), (x + 49, g + 40)], c)
            L.rect(x + 40, g + 62, 1, 7, c), L.rect(x + 38, g + 66, 5, 1, c), L.rect(x + 39, g + 29, 3, 6, LAMP2), L.disc(x + 16, g + 12, 3, LAMP2)
            x += 62
            continue
        cottage(L, x, f(x + 10) - 3, w, r.randrange(11, 17), shade(c, r.choice((1.0, 1.15, 1.3))), r, 0.45, r.random() < 0.3)
        x += w + r.randrange(8, 24)
        if r.random() < 0.5: crystal(L, x - 5, f(x) - 2, r.randrange(12, 26), rgb("#5a4590"), r.randrange(-3, 4))
    for x in (110, 370):  # větrný mlýn bez plachet
        g = f(x) - 2
        L.poly([(x - 9, g), (x - 5, g + 34), (x + 5, g + 34), (x + 9, g)], shade(c, 1.1))
        L.poly([(x - 7, g + 34), (x, g + 43), (x + 7, g + 34)], c)
        for a in (0.5, 2.07, 3.64, 5.21): L.line(x, g + 36, x + math.cos(a) * 21, g + 36 + math.sin(a) * 21, c, 2)
    L.rim(1.35)
    L.haze(rgb("#4a4252"), -6, 20, 0.3)
    L.save("village_mid")
    L, r = Layer(200), random.Random(34)
    c = rgb("#111019")
    f = ridge(L, -22, ((5, 3, 2.8), (3, 7, 0.4)), c, 5, 3)
    for x in range(0, W, 9):  # polámaný plot
        if noise(x, 1, 9) > 0.3: L.line(x, f(x) - 2, x + r.randrange(-1, 2), f(x) + r.randrange(6, 12), c, 2)
        if noise(x, 2, 9) > 0.35: L.line(x, f(x) + 6, x + 9, f(x + 9) + 5 + r.randrange(-2, 2), c)
    for x in (70, 236, 402, 560): dead_tree(L, x, f(x), r.randrange(28, 46), c, r)
    for x in (150, 162, 176, 470, 484): L.box(x, f(x) - 2, 6, 9, shade(c, 1.5)), L.rect(x + 1, f(x) + 7, 4, 1, shade(c, 1.7))
    blight_cracks(L, f, r, 9)
    L.rim(1.7)
    L.save("village_near")


def factory(L, x, g, w, h, c, r, roof):
    L.box(x, g, w, h, c, 0.7)
    windows(L, x, g, w, h, r, 0.34)
    for a in range(0, w, 12): L.rect(x + a, g, 1, h, shade(c, 0.82))
    L.rect(x, g + h - 3, w, 1, shade(c, 1.25))
    if roof == 0:  # pilová střecha
        for a in range(0, w - 9, 10): L.poly([(x + a, g + h), (x + a, g + h + 8), (x + a + 10, g + h)], shade(c, 0.9)), L.line(x + a, g + h, x + a, g + h + 8, shade(c, 1.3))
    elif roof == 1:  # kopule
        q = w * 0.34
        for y in range(int(q)):
            half = math.sqrt(q * q - y * y)
            L.rect(x + w / 2.0 - half, g + h + y, half * 2, 1, rgb("#5b4824"))
            L.rect(x + w / 2.0 - half, g + h + y, half * 0.5, 1, rgb("#7d6434"))
        L.rect(x + w // 2, g + h + q, 1, 8, c)
    else:  # vodojem
        for a in (4, 12): L.rect(x + a, g + h, 1, 9, shade(c, 0.8))
        L.box(x + 2, g + h + 8, 13, 9, shade(c, 1.1)), L.poly([(x + 1, g + h + 17), (x + 8, g + h + 22), (x + 16, g + h + 17)], shade(c, 0.85))


def city():
    """Kap. 3: Parní město pod žlutým smogem, továrny v několika plánech a věž korporace."""
    sky(240, ("#12120f", "#1c1a14", "#2c2719", "#40381f", "#5a4c27", "#76622e", "#8d7638"), (250, 46, 16, "#d9bf70", "#8b7236"),
        ((112, 16, 0.6, "#1f1c15"), (78, 13, 0.56, "#3d351e"), (48, 10, 0.55, "#6f5c2d")), 41).save("city_sky")
    L, r = Layer(220), random.Random(42)
    c, x = rgb("#3a3322"), 0
    while x < W:
        w, h = r.randrange(20, 44), r.randrange(30, 74)
        L.box(x, -8, w, h + 8, shade(c, r.choice((0.92, 1.0, 1.08))), 0.4)
        windows(L, x, 0, w, h, r, 0.12, (5, 7), (1, 2))
        if r.random() < 0.55: chimney(L, x + r.randrange(2, max(3, w - 9)), h - 1, r.randrange(12, 28), c, rgb("#383122"), x, 4, 8)
        x += w - 2
    x = 420  # hodinová věž korporace
    L.box(x, 0, 24, 90, shade(c, 0.9), 0.5), L.box(x - 3, 62, 30, 30, shade(c, 0.95), 0.5)
    L.poly([(x - 5, 92), (x + 12, 110), (x + 29, 92)], shade(c, 0.8)), L.rect(x + 12, 110, 1, 6, c), L.rect(x + 11, 116, 3, 2, RED)
    L.disc(x + 12, 77, 11, rgb("#2a2418")), L.disc(x + 12, 77, 9, rgb("#b08f4c")), L.line(x + 12, 77, x + 12, 84, rgb("#2a2418"), 1), L.line(x + 12, 77, x + 17, 75, rgb("#2a2418"), 1)
    L.haze(rgb("#6a582c"), -4, 74, 0.62)
    airship(L, 160, 100, rgb("#2c2519"))
    L.save("city_far")
    L, r = Layer(220), random.Random(43)
    c, x, k = rgb("#262019"), 0, 0
    while x < W - 20:
        w, h = min(r.randrange(34, 66), W - x), r.randrange(24, 58)
        factory(L, x, -30, w, h + 30, shade(c, r.choice((0.95, 1.05, 1.18))), r, k % 3)
        if r.random() < 0.6: chimney(L, x + w - 12, h - 2, r.randrange(18, 34), shade(c, 0.95), rgb("#40382a"), x + 3, 5, 9)
        x += w + r.randrange(0, 8)
        k += 1
    for a in range(W):  # potrubí mezi továrnami
        L.dot(a, 14, rgb("#6b5328")), L.dot(a, 13, rgb("#4d3b1e")), L.dot(a, 12, rgb("#33281a"))
        if a % 40 < 3: L.rect(a, 11, 1, 5, rgb("#7b6032"))
    L.rim(1.3)
    L.haze(rgb("#54482a"), -20, 30, 0.35)
    L.save("city_mid")
    L, r = Layer(220), random.Random(44)
    c, x = rgb("#14110f"), 0
    while x < W:  # střechy zblízka
        w, h = min(r.randrange(50, 96), W - x), r.randrange(-30, -8)
        L.box(x, -GROUND, w, h + GROUND, shade(c, r.choice((1.0, 1.2))), 0.8)
        L.rect(x, h - 4, w, 1, shade(c, 1.7))
        kind = r.randrange(4)
        if kind == 0: L.gear(x + w // 2, h + 8, 12, shade(c, 1.6), rgb("#3a2f20"))
        elif kind == 1:
            for a in range(4, w - 6, 8): L.rect(x + a, h, 1, 7, shade(c, 1.4))
            L.rect(x + 4, h + 7, w - 10, 1, shade(c, 1.5))
        elif kind == 2: L.box(x + 8, h, 18, 16, shade(c, 1.3)), L.rect(x + 11, h + 5, 5, 5, LAMP2), L.poly([(x + 6, h + 16), (x + 17, h + 23), (x + 28, h + 16)], c)
        else: L.line(x + 12, h, x + 12, h + 26, shade(c, 1.4), 2), L.line(x + 12, h + 26, x + 26, h + 26, shade(c, 1.4), 2), L.rect(x + 25, h + 20, 4, 5, shade(c, 1.6)), L.plume(x + 28, h + 28, 5, 4, rgb("#4a4230"), x)
        x += w
    L.save("city_near")


def mountain():
    """Kap. 4: noc nad mraky. Čím výš hráč je, tím víc hvězd a polární záře anomálií."""
    L = sky(360, ("#080a18", "#0a0e1f", "#0d1328", "#121a35", "#1b2747", "#2b3a5f", "#45557d", "#62719a"), (500, 96, 11, "#e8edf8", "#56668e"),
            ((56, 10, 0.5, "#2c3a5e"), (30, 8, 0.5, "#4a5a82")), 51, 1.8, 420)
    for x in range(W):  # polární záře: svislé závoje
        for band, col in ((0, "#3f4f9a"), (1, "#5a3f94")):
            mid = 190 + band * 34 + 22 * math.sin(x * math.tau * 2 / W + band * 2.0) + 9 * math.sin(x * math.tau * 7 / W + band)
            tall = 26 + 26 * vnoise(x, 0, 16, 9, 40, 1, 52 + band)
            for k in range(int(tall)):
                t = 0.75 * (1 - k / tall) * (0.4 + 0.6 * vnoise(x, 0, 40, 9, 16, 1, 60 + band)) * (1.0 if k > 2 else 0.5)
                L.dot(x, mid + k, mix(L.get(x, mid + k), rgb(col), int(t * 8 + bayer(x, int(mid) + k)) / 8.0))
    L.save("mountain_sky")
    for name, seed, count, lo, hi, dark, light, snow, haze, k in (
            ("far", 53, 9, 58, 104, "#2f3b60", "#455480", "#93a2c8", "#4f5f8a", 0.7), ("mid", 54, 7, 34, 72, "#1c2440", "#2b3658", "#aab8da", "#35436b", 0.5)):
        L, r = Layer(200), random.Random(seed)
        for i in range(count):
            peak(L, i * W // count + r.randrange(-16, 16), -6, r.randrange(lo, hi), r.randrange(56, 84) * (1 if name == "far" else 1.1), rgb(dark), rgb(light), rgb(snow), r)
        ridge(L, 0, ((5, 3, seed), (3, 8, 1)), rgb(dark))
        if name == "mid":
            for x, up, w, h in ((145, -6, 32, 32), (148, 26, 14, 14), (155, 36, 13, 13), (163, 24, 11, 12), (160, 49, 2, 6)): L.box(x, up, w, h, rgb("#141a30"))
            for x, up in ((150, 26), (158, 31), (153, 36), (166, 24), (171, 30), (163, 38)): L.rect(x, up, 2, 3, LAMP)  # sídlo korporace ve skále
            L.rect(160, 55, 2, 2, RED)
            for i in range(2):  # lanovka
                x0, x1 = i * 320, i * 320 + 320
                for a in (0, 1): L.line(x0 + 20 - 6 + a * 12, 2, x0 + 20, 50, rgb("#141a30"), 2)
                L.rect(x0 + 12, 50, 18, 2, rgb("#141a30")), L.rect(x0 + 20, 53, 2, 2, RED)
                for x in range(321): L.dot(x0 + 20 + x, 50 - math.sin(x / 320.0 * math.pi) * 16, rgb("#141a30"))
                g = 50 - math.sin(0.4 * math.pi) * 16
                L.rect(x0 + 148, g - 7, 1, 7, rgb("#141a30")), L.box(x0 + 140, g - 17, 17, 10, rgb("#4a3a34")), L.rect(x0 + 143, g - 13, 4, 3, LAMP2), L.rect(x0 + 150, g - 13, 4, 3, LAMP2)
        L.haze(rgb(haze), -4, 40, k)
        L.save("mountain_" + name)
    L = Layer(200)  # moře mraků
    for band, base, amp, col in ((0, 2, 9, "#36426a"), (1, -10, 11, "#414e7a"), (2, -26, 12, "#4d5b88")):
        for x in range(W):
            top = base + amp * vnoise(x, 0, 32, 9, 20, 1, 55 + band) + 7 * abs(math.sin(x * math.pi * 11 / W + band)) + 3 * abs(math.sin(x * math.pi * 29 / W + band * 2))
            for y in range(-GROUND, int(top)):
                deep = (top - y) / 16.0
                c = rgb(col) if bayer(x, y) > deep * 0.9 else shade(rgb(col), 0.84)
                L.dot(x, y, shade(rgb(col), 1.18) if top - y <= 1.5 else c)
    L.save("mountain_near")


def peak(L, x, g, h, w, dark, light, snow, r):
    """Štít: levá stěna ve světle, pravá ve stínu, zubatá sněhová čepice a skalní žebra."""
    left, right = (x - w, g), (x + w * 0.9, g)
    bend = [(x - w * 0.45, g + h * 0.5), (x - w * 0.22, g + h * 0.8)]
    bend2 = [(x + w * 0.2, g + h * 0.76), (x + w * 0.5, g + h * 0.42)]
    L.poly([left] + bend + [(x, g + h)] + bend2 + [right], dark)
    spine = [(x, g + h), (x - w * 0.05, g + h * 0.7), (x + w * 0.06, g + h * 0.45), (x - w * 0.04, g)]
    L.poly([left] + bend + spine, light)
    for k in range(5):  # žebra
        a = x - w * (0.75 - k * 0.15)
        y = g + h * (0.25 + 0.13 * k)
        L.line(a, y, a + w * 0.12, g + y * 0.1, dark)
    line = h * 0.62
    cap = [(x - w * 0.36, g + line)]
    for k in range(9): cap.append((x - w * 0.36 + w * 0.085 * (k + 0.5), g + line + (7 if k % 2 else -7) + r.randrange(-3, 4)))
    for b in range(int(line) - 9, int(h) + 1):
        for a in range(int(-w * 0.45), int(w * 0.45)):
            i = max(0.0, min(7.99, (a + w * 0.36) / (w * 0.085)))
            edge = cap[int(i) + 1][1] + (cap[int(i) + 2][1] - cap[int(i) + 1][1]) * (i % 1) if i < 8 else cap[-1][1]
            c = L.get(x + a, g + b)
            if b > edge - g and c in (dark, light): L.dot(x + a, g + b, snow if c == light else shade(snow, 0.66))


# --- Uvnitř hory ---
IW, IH = 480, 352


def wall_of(ramp, seed, bw, bh):
    """Zeď z velkých kvádrů s jemnými skvrnami."""
    L = Layer(IH, IW, True)
    cols = [rgb(c) for c in ramp]
    for y in range(IH):
        for x in range(IW):
            row = y // bh
            xx = (x + (bw // 2 if row % 2 else 0)) % IW
            i = 1.1 + vnoise(x, y, 48, 44, 10, 8, seed) * 1.6 + (noise(xx // bw, row, seed + 1) - 0.5) * 0.9
            if y % bh == bh - 1 or xx % bw == bw - 1: i = 0
            elif y % bh == 0 or xx % bw == 0: i += 0.7
            L.px[y][x] = cols[max(0, min(len(cols) - 1, int(i + bayer(x, y) * 0.5)))]
    return L


def arch(L, x, base, w, h, frame, inside):
    """Klenutý výklenek; base = y podlahy (dolů roste)."""
    for y in range(h):
        half = w / 2.0 if y < h - w / 2 else math.sqrt(max(0.0, (w / 2.0) ** 2 - (y - (h - w / 2.0)) ** 2))
        for a in range(int(-half) - 4, int(half) + 5):
            L.dot(x + a, base - y, inside if abs(a) <= half else shade(frame, 0.8 if (y // 6) % 2 else 1.1) if abs(a) < half + 4 else frame)
    for k in range(18):
        t = math.pi * k / 17
        L.rect(round(x + math.cos(t) * (w / 2.0 + 2)) - 1, round(base - (h - w / 2.0) - math.sin(t) * (w / 2.0 + 2)) - 1, 3, 3, shade(frame, 1.15 if k % 2 else 0.85))


def pipe(L, pts, t, c):
    """Potrubí s odleskem a přírubami."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        for k in range(t):
            tone = shade(c, (1.45, 1.15, 1.0, 0.8, 0.62)[min(4, k * 5 // t)])
            if x0 == x1: L.rect(x0 + k, min(y0, y1), 1, abs(y1 - y0) + (t if y0 != 0 else 0), tone)
            else: L.rect(min(x0, x1), y0 + k, abs(x1 - x0), 1, tone)
        n = max(abs(x1 - x0), abs(y1 - y0))
        for d in range(12, n, 44):
            if x0 == x1: L.rect(x0 - 1, min(y0, y1) + d, t + 2, 3, shade(c, 1.2)), L.rect(x0 - 1, min(y0, y1) + d + 3, t + 2, 1, shade(c, 0.5))
            else: L.rect(min(x0, x1) + d, y0 - 1, 3, t + 2, shade(c, 1.2))


def chain(L, x, c, y0=0, y1=IH):
    for y in range(y0, y1, 8):
        L.ring(x, y + 2, 2.4, 1.2, c), L.rect(x, y + 5, 1, 4, shade(c, 1.3))


def girder(L, y, c, x0=0, x1=IW):
    L.rect(x0, y, x1 - x0, 2, shade(c, 1.5)), L.rect(x0, y + 2, x1 - x0, 1, shade(c, 0.7)), L.rect(x0, y + 13, x1 - x0, 2, c)
    for x in range(x0, x1, 16): L.line(x, y + 2, x + 8, y + 13, c), L.line(x + 8, y + 13, x + 16, y + 2, c)


def foundry():
    """Kap. 5: vzdálená stěna velké šachty: zdivo, ústí pecí, potrubí a ozubená kola."""
    L, r = wall_of(("#0b090c", "#130f13", "#1a1418", "#221a1d", "#2b2124"), 61, 32, 16), random.Random(62)
    for x, y, w, h in ((70, 120, 44, 56), (250, 96, 34, 44), (390, 150, 48, 60), (150, 296, 46, 58), (330, 318, 36, 46)):
        arch(L, x, y, w, h, rgb("#2e2325"), rgb("#0d0809"))
        for a in range(-w // 2 + 1, w // 2):  # žár na dně pece
            top = 5 + 9 * vnoise(x + a, 0, 6, 9, 80, 1, x)
            for k in range(int(top * 2.2)):
                if bayer(x + a, y - k) < 1.25 - k / (top * 1.5): L.dot(x + a, y - k, rgb("#8f4a24") if k < top * 0.5 else rgb("#592917") if k < top else rgb("#3a1a14"))
        for a in range(-w // 2 + 4, w // 2 - 2, 7): L.rect(x + a, y - int(h * 0.42), 2, int(h * 0.42), rgb("#140e10"))
        L.rect(x - w // 2 - 6, y + 1, w + 12, 4, rgb("#33272a")), L.rect(x - w // 2 - 6, y + 1, w + 12, 1, rgb("#4d3a3a"))
    pipe(L, [(196, 0), (196, IH)], 8, rgb("#2b2022")), pipe(L, [(452, 0), (452, IH)], 6, rgb("#30251f"))
    pipe(L, [(0, 190), (IW, 190)], 7, rgb("#2e2320")), pipe(L, [(0, 20), (IW, 20)], 5, rgb("#261c1f"))
    for x, y, q in ((300, 236, 24), (338, 220, 13), (24, 250, 18), (236, 34, 14)): L.gear(x, y, q, rgb("#2f2426"), rgb("#4a3a34"))
    for x, y in ((110, 40), (124, 40), (380, 52), (394, 52), (40, 330), (54, 330)): L.rect(x - 1, y - 1, 7, 10, rgb("#100b0d")), L.rect(x, y, 5, 8, rgb("#7d5228")), L.rect(x + 2, y, 1, 8, rgb("#2a1c18"))
    L.save("foundry_wall")
    L, c = Layer(IH, IW, True), rgb("#120e12")
    for y, x0, x1 in ((84, 0, 230), (262, 250, 480)): girder(L, y, c, x0, x1)
    for x in (52, 296, 420): chain(L, x, rgb("#1d171b"))
    pipe(L, [(360, 0), (360, IH)], 12, rgb("#171216"))
    for x, y in ((52, 150), (296, 300)):  # licí pánev na řetězu
        L.poly([(x - 14, y), (x + 14, y), (x + 10, y + 20), (x - 10, y + 20)], rgb("#1a1418")), L.rect(x - 16, y - 2, 32, 3, rgb("#2c2326")), L.rect(x - 11, y - 3, 22, 1, rgb("#8a4a28"))
    L.gear(140, 98, 26, c, rgb("#241b20")), L.gear(178, 78, 14, rgb("#171216"), rgb("#241b20"))
    L.save("foundry_front")


def mines():
    """Kap. 6: vytěžená sloj: vrstvy horniny, ústí štol s výdřevou a žíly krystalů."""
    L, r = Layer(IH, IW, True), random.Random(72)
    ramp = [rgb(c) for c in ("#08070d", "#0e0c15", "#14121d", "#1b1826", "#242031")]
    for y in range(IH):
        for x in range(IW):
            bend = y + 14 * math.sin(x * math.tau / IW) + 6 * math.sin(x * math.tau * 3 / IW + 1)
            layer = vnoise(0, bend, 1, 11, 1, 32, 73)
            n = vnoise(x, bend, 24, 8, 20, 44, 74) * 0.6 + vnoise(x, y, 8, 8, 60, 44, 75) * 0.4
            i = layer * 2.4 + n * 2.0
            if vnoise(x, bend, 40, 3, 12, 0x7FFFFFFF, 76) > 0.86: i = 0
            L.px[y][x] = ramp[max(0, min(4, int(i + bayer(x, y) * 0.4)))]
    wood = rgb("#3a2a20")
    for x, y, w, h in ((90, 110, 44, 34), (300, 70, 34, 28), (410, 210, 48, 36), (190, 270, 40, 32), (30, 330, 32, 26)):
        L.rect(x, y - h, w, h, rgb("#050408"))
        for k in range(3): L.rect(x + 4 + k * 3, y - h + 4 + k * 3, w - 8 - k * 6, h - 4 - k * 3, rgb(("#08060c", "#0b0911", "#0e0b15")[k]))
        for s in (x - 3, x + w - 2): L.box(s, y - h, 5, h, wood)
        L.box(x - 6, y - h - 5, w + 12, 6, shade(wood, 1.15))
        L.line(x + 2, y - h + 8, x + 9, y - h + 1, wood, 2), L.line(x + w - 3, y - h + 8, x + w - 10, y - h + 1, wood, 2)
        L.rect(x - 8, y, w + 16, 1, rgb("#2c2220"))
        for a in range(-6, w + 6, 6): L.rect(x + a, y + 1, 3, 1, rgb("#221a1a"))
        cx = x + w // 2
        L.disc(cx, y - h + 10, 9, rgb("#3a2a1c"), 0.4), L.rect(cx, y - h, 1, 7, wood), L.rect(cx - 1, y - h + 7, 3, 4, LAMP2), L.rect(cx, y - h + 8, 1, 2, LAMP)
    for x, y, col in ((210, 120, "#4a3a86"), (380, 120, "#3a4a86"), (140, 210, "#3a4a86"), (330, 300, "#4a3a86"), (460, 40, "#4a3a86"), (250, 12, "#3a4a86"), (16, 190, "#4a3a86")):
        L.disc(x, y, 24, rgb("#1c1a3a"), 0.32), L.disc(x, y, 14, rgb("#252250"), 0.4)
        for k in (0, 4, 1, 3, 2):
            a = -math.pi / 2 + (k - 2) * 0.3 + r.random() * 0.15
            n, bx, by = r.randrange(9, 15) + (2 - abs(k - 2)) * 4, x + (k - 2) * 5, y + 8
            tip = (bx + math.cos(a) * n, by + math.sin(a) * n)
            L.poly([(bx - 3, by), tip, (bx + 4, by)], rgb(col)), L.poly([(bx + 1, by), tip, (bx + 4, by)], shade(rgb(col), 0.65)), L.line(bx - 2, by - 1, tip[0], tip[1], shade(rgb(col), 1.35))
    L.save("mines_wall")
    L, c = Layer(IH, IW, True), rgb("#0b0910")
    for x in (120, 352):  # výdřeva přes celou šachtu
        for s in (0, 58): L.box(x + s, 0, 6, IH, rgb("#17110f"))
        for y in range(20, IH, 88): L.box(x - 4, y, 72, 6, rgb("#1d1512")), L.line(x + 6, y + 80, x + 58, y + 8, rgb("#140f0e"), 2)
    for x in (30, 250, 262, 455): L.rect(x, 0, 1, IH, rgb("#1b1716"))
    for x, y in ((250, 140), (455, 280)): L.box(x - 8, y, 28 if x == 250 else 18, 16, rgb("#1f1715")), L.rect(x - 8, y - 2, 28 if x == 250 else 18, 2, rgb("#2e221d"))
    L.save("mines_front")


def reactor():
    """Kap. 7: těžební komplex: ocelové pláty, energetické trubice s fialovou anomálií, kabely."""
    L, r = wall_of(("#09080f", "#100f18", "#161521", "#1d1b2a", "#252334"), 81, 48, 44), random.Random(82)
    for y in range(4, IH, 44):  # nýty
        for x in range(0, IW, 48):
            off = 24 if (y // 44) % 2 else 0
            for a, b in ((4, 0), (43, 0), (4, 35), (43, 35)): L.rect(x + a - off, y + b, 1, 1, rgb("#3a374c"))
    for x in (60, 300):  # svislé trubice s proudem anomálie
        L.box(x - 5, 0, 28, IH, rgb("#1a1826"))
        for y in range(IH):
            glow = vnoise(0, y, 1, 22, 1, 16, 83 + x)
            for a in range(12):
                edge = min(a, 11 - a)
                c = rgb("#1c1433") if edge == 0 else rgb("#2c1e4e") if edge < 3 else rgb("#45307a") if bayer(a, y) < glow else rgb("#362660")
                L.dot(x + 3 + a, y, c)
        for y in range(10, IH, 44): L.box(x - 7, y, 32, 7, rgb("#262336"))
    for x, y, q in ((180, 90, 24), (420, 226, 28), (190, 270, 17)):  # průzory do jádra
        L.disc(x, y, q + 5, rgb("#24212f")), L.ring(x, y, q + 5, 1.2, rgb("#3a3648")), L.disc(x, y, q, rgb("#0b0914")), L.disc(x, y, q * 0.8, rgb("#1d1438"), 0.7), L.disc(x, y, q * 0.5, rgb("#4a3180"), 0.6), L.disc(x, y, q * 0.25, rgb("#7a57bd"), 0.8)
        for k in range(8): L.rect(round(x + math.cos(k * math.pi / 4) * (q + 2.5)), round(y + math.sin(k * math.pi / 4) * (q + 2.5)), 2, 2, rgb("#4a465c"))
        L.rect(x - 1, y - q, 2, q * 2, rgb("#1a1724")), L.rect(x - q, y - 1, q * 2, 2, rgb("#1a1724"))
    pipe(L, [(0, 158), (IW, 158)], 7, rgb("#211f2d")), pipe(L, [(0, 334), (IW, 334)], 5, rgb("#1f1d2a")), pipe(L, [(390, 0), (390, IH)], 6, rgb("#201e2b"))
    for x, y in ((130, 200), (140, 200), (150, 200), (350, 60), (360, 60), (440, 100), (450, 100)): L.rect(x, y, 6, 4, rgb("#0c0b12")), L.rect(x + 1, y + 1, 2, 2, r.choice((LAMP2, rgb("#6a4bb0"), rgb("#6a4bb0"))))
    L.save("reactor_wall")
    L, c = Layer(IH, IW, True), rgb("#0f0d15")
    girder(L, 210, c, 0, 210), girder(L, 40, c, 230, 480)
    for x, amp in ((100, 8), (108, 10), (270, 7), (440, 9), (447, 6)):  # svazky kabelů
        for y in range(IH): L.rect(round(x + amp * math.sin(y * math.tau * 2 / IH + x)), y, 2, 1, rgb("#17141f"))
    for x, y in ((230, 120), (20, 290)): L.ring(x, y, 34, 5, c), L.ring(x, y, 34, 1.2, rgb("#28243a")), L.ring(x, y, 22, 2, rgb("#171422"))
    L.save("reactor_front")


STYLES = (surface, outpost, village, city, mountain, foundry, mines, reactor)

if __name__ == "__main__":
    for fn in STYLES:
        if len(sys.argv) < 2 or fn.__name__ in sys.argv[1:]:
            fn()
            print("Hotovo:", fn.__name__)
