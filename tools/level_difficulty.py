"""Obtížnost místností: šance, že člověk projde z respawnu do další místnosti bez smrti.

  python tools/level_difficulty.py LEVEL_c1.md [--kit] [místnost ...]

Hledá nejbezpečnější cestu (Dijkstra) přes stejné pohyby jako level_check.py. Každý skok zkusí i s lidskou nepřesností
(postoj o pár px a odraz, délka stisku, otočka a dvojskok o několik snímků vedle) a spočítá, jak často skončí smrtí místo na cíli.
100 % = opatrný hráč nemusí umřít, 50 % = v průměru jedna smrt na průchod.
Druhé číslo = kolik procent všech skoků, které se v místnosti dají udělat, zabije (jak draho stojí chyba).
--kit: u každého vybavení kapitoly zkusí projít místnost bez něj („nutné“ = člověk to skoro nedá, „zbytečné“ = je tam jen na okrasu;
„nic z toho: nutné“ = bez vybavení to nejde, ale stačí jedno z nich).
shortcut: nevidí nepřátele, páru, vítr, kameny, lisy ani krystalové bodce a zachycení háku bere jako jisté (chyba je až v odrazu z lana); doplnit, až budou čísla neodpovídat testerům."""
import heapq, math, random, re, sys, time
from multiprocessing import Pool
import level_check as L

TRIES = 8         # pokusů s nepřesností na jeden skok
SLIP = 4          # o kolik snímků (1/60 s) se člověk splete, nejvýš
SPOT = 6          # o kolik px stojí / visí jinde, než chtěl
LIMIT = 45.0      # s na místnost, pak se vypíše „?“
KIT = ("dash", "hook", "drill")


def moves(k, p, w):
    """Pohyby ze stavu: funkce(nepřesnost) -> (výchozí stav, plán pro simulate)."""
    j = lambda e: random.randint(-SLIP, SLIP) if e else 0
    late = lambda v, e: None if v is None else max(v + j(e), 1)
    out = []

    def drift(e):  # z lana se pustí o pár snímků dřív nebo později
        q = p.copy()
        if e and k[0] == "A":
            t = j(e) * L.DT
            if not w.hits(q.x + q.vx * t, q.y + q.vy * t):
                q.x, q.y = q.x + q.vx * t, q.y + q.vy * t
        return q

    def stand(e, wall=False):
        q = L.rest(p)
        q.wall, q.floor = wall, not wall
        if e:
            d = random.uniform(-SPOT, SPOT)
            x, y = (q.x, q.y + d) if wall else (q.x + d, q.y)
            side = q.x - q.normal * (L.HW + 1)
            held = w.solid(side, y) if wall else w.hits(x, y + 1)
            if held and not w.hits(x, y) and not w.deadly(x, y, q.room):
                q.x, q.y = x, y
        return q
    if k[0] == "F":
        for d in (-1, 1):
            out.append(lambda e, d=d: (L.rest(p), L.walk_plan(d)))
        for rd, rf, hold, (a1, sw, dj) in L.FLOOR_MACROS:
            def floor(e, rd=rd, rf=rf, hold=hold, a1=a1, sw=sw, dj=dj):
                return stand(e), L.floor_plan(rd, max(rf + j(e), 0) if rf else 0, hold + j(e), (a1, sw and (late(sw[0], e), sw[1]), late(dj, e)))
            out.append(floor)
    elif k[0] == "W":
        for d0, a, dj, hold in L.wall_plans(p.normal):
            out.append(lambda e, d0=d0, a=a, dj=dj, hold=hold: (stand(e, True), L.wall_fn(d0, a, late(dj, e), hold)))
    elif k[0] == "S":
        for vx in (-L.SPEED, 0.0, L.SPEED):
            for a1, sw, dj in L.air_plans((-1, 0, 1)):
                def spring(e, vx=vx, a1=a1, sw=sw, dj=dj):
                    q, s2, d2 = p.copy(), sw and (late(sw[0], e), sw[1]), late(dj, e)
                    L.launch(q, w.springs[k[1]], vx)
                    return q, lambda f: (a1 if s2 is None or f < s2[0] else s2[1], d2 is not None and d2 <= f < d2 + 30)
                out.append(spring)
    else:  # krystal dashe, vrták ve vzduchu, odraz z lana: let dál z místa, kde hráč právě je
        for a1, sw, dj in L.air_plans((-1, 0, 1)):
            def air(e, a1=a1, sw=sw, dj=dj):
                s2, d2 = sw and (late(sw[0], e), sw[1]), late(dj, e)
                return drift(e), lambda f: (a1 if s2 is None or f < s2[0] else s2[1], d2 is not None and d2 <= f < d2 + 30)
            out.append(air)
    out += dashes(k, p, w, stand, drift, j, late)
    return out


def dashes(k, p, w, stand, drift, j, late):
    """Tytéž pohyby s dashem jako level_check.search()."""
    if not w.kit_dash and k[0] != "D":
        return []
    out = []
    if k[0] == "F":
        for rd, rf, t, d, dj in L.DASH_FLOOR:
            out.append(lambda e, rd=rd, rf=rf, t=t, d=d, dj=dj: (stand(e), L.dash_floor_fn(rd, max(rf + j(e), 0) if rf else 0, late(t, e) if t in (8, 20) else t, d, late(dj, e))))
    elif k[0] == "W":
        for kind, d0, t, d, dj in L.dash_wall_plans(p.normal) if p.dash else ():
            out.append(lambda e, kind=kind, d0=d0, t=t, d=d, dj=dj: (stand(e, True), L.dash_wall_fn(kind, d0, late(t, e) if t else 0, d, late(dj, e))))
    else:
        times = {"S": (8, 20), "D": (0,), "R": (0, 12) if p.dash else (), "A": (2, 12) if p.dcool <= 0 else ()}[k[0]]
        for t in times:
            for d in L.DIRS8:
                for dj in (None, 14):
                    def fly(e, t=t, d=d, dj=dj):
                        q = drift(e)
                        if k[0] == "S":
                            L.launch(q, w.springs[k[1]], 0.0)
                        return q, L.dash_air_fn(late(t, e) if t else 0, d, late(dj, e))
                    out.append(fly)
    return out


def room_chance(md, rid, nxt, spawn=0, without=()):
    """(šance, podíl smrtících skoků); without = vybavení, které hráč nemá (n-tice)."""
    random.seed(1)
    datas, layout = L.parse_doc(open(md, encoding="utf-8").read())
    pos = {r: (x, y) for r, x, y in layout["rooms"]}
    rooms = [L.Room(r, datas[r], *pos[r]) for r in (rid, nxt) if r]
    w, room = L.World(rooms), rooms[0]
    w.goals, w.hooked, w.near_goals = [], set(), {}
    w.kit_dash, w.kit_hook, w.kit_drill = (i in layout.get("kit", ()) and i not in without for i in KIT)
    key = lambda kind, s, si: L.key_of(kind, s, si) + (s.br, s.side, s.arch)
    dies = lambda q: q.dead or w.deadly(q.x, q.y, q.room)
    start = L.P(*room.respawns[spawn])
    start.side = room.side_at(start.x, start.y)
    total = deaths = 0
    danger = lambda: deaths / max(total, 1)
    # s hákem je stavů mnohonásobně víc: při stejné šanci nejdřív stavy blíž k cíli
    goal = (rooms[1].ox + rooms[1].w * 8, rooms[1].oy + rooms[1].h * 8) if nxt and w.kit_hook and room.anchors else None
    order = lambda s: math.hypot(s.x - goal[0], s.y - goal[1]) if goal else 0
    best, done, heap, n, t0 = {}, set(), [(-1.0, 0, 0, key("floor", start, None), start)], 0, time.time()
    while heap:
        chance, _, _, k, p = heapq.heappop(heap)
        if k in done:
            continue
        done.add(k)
        if rooms[1].contains(p.x, p.y) if nxt else any(p.x - L.HW < e[2] and p.x + L.HW > e[0] for e in room.ends):
            return -chance, danger()
        if time.time() - t0 > LIMIT:
            return None, danger()
        if w.room_at(p.x, p.y) is not room:
            continue
        found = []
        w.broken, w.side = p.br, p.side
        for (a, b, c, _), (dx, dy) in room.carts if k[0] == "F" else ():  # vozík odveze hráče, tam z něj slezl
            if a - L.HW < p.x < c + L.HW and abs(p.y + L.HH - b) < 3:
                q = L.rest(p)
                q.x, q.y = p.x + dx, p.y + dy
                q.floor, q.coyote = False, L.COYOTE
                for m in L.FLOOR_MACROS:
                    res = L.simulate(w, q.copy(), L.floor_plan(*m), set())
                    if res:
                        found.append((1.0, *res))
        if k[0] == "W":  # lezení po zdi
            for dy in (-6, 6):
                c = p.copy()
                c.y += dy
                side = c.x - L.HW - 1 if c.normal == 1 else c.x + L.HW + 1
                if not w.hits(c.x, c.y) and any(w.solid(side, c.y + o) for o in (2 - L.HH, 0, L.HH - 2)) and not w.deadly(c.x, c.y, c.room):
                    found.append((1.0, "wall", c, -1))
        for i, move in enumerate(moves(k, p, w)):
            q, plan = move(False)
            extra = []
            res = L.simulate(w, q, plan, set(), extras=extra)
            total += 1
            found += [(1.0, *x) for x in extra]
            if res is None:
                deaths += dies(q)
                continue
            kind, s, si = res
            nk = key(kind, s, si)
            if nk in done or best.get(nk, 0.0) >= -chance:
                continue
            hit = dead = 0
            for _ in range(0 if k[0] == "F" and i < 2 else TRIES):
                q, plan = move(True)
                r = L.simulate(w, q, plan, set())
                if r is None:
                    dead += dies(q)
                elif r[0] == kind and abs(r[1].x - s.x) < 40 and abs(r[1].y - s.y) < 20:
                    hit += 1  # jinam, ale živý = zkusí to znovu, nepočítá se
            found.append((1.0 if not dead else hit / (hit + dead), kind, s, si))
        for c, kind, s, si in found:
            nk = key(kind, s, si)
            if nk not in done and -chance * c > best.get(nk, 0.0):
                best[nk], n = -chance * c, n + 1
                heapq.heappush(heap, (chance * c, order(s), n, nk, s))
    return 0.0, danger()


def job(a):
    """Místnost s víc respawny (vchody): počítá se ten nejtěžší."""
    datas, layout = L.parse_doc(open(a[0], encoding="utf-8").read())
    kit = a[3]
    room = L.Room(a[1], datas[a[1]])
    n, use, a = len(room.respawns), "", a[:3]
    if kit:
        has = [i for i in KIT if i in layout.get("kit", ()) and {"dash": True, "hook": room.anchors, "drill": room.rocks}[i]]
        for i in has + (["nic z toho"] if len(has) > 1 else []):
            c = room_chance(*a, 0, KIT if i == "nic z toho" else (i,))[0]
            use += f"  {i}: " + ("?" if c is None else "nutné" if c < 0.3 else f"zbytečné (bez něj {c * 100:.0f} %)")
    return a[1], use, min((room_chance(*a, i) for i in range(n)), key=lambda r: (r[0] is not None, r[0] or 0.0, -r[1]))


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    md, only = sys.argv[1], [a for a in sys.argv[2:] if a != "--kit"]
    _, layout = L.parse_doc(open(md, encoding="utf-8").read())
    order = [r for r, _, _ in layout["rooms"] if not re.search(r"\d[a-z]$", r)]
    jobs = [(md, r, order[i + 1] if i + 1 < len(order) else None, "--kit" in sys.argv) for i, r in enumerate(order) if not only or r in only]
    with Pool(3) as pool:
        for rid, use, (c, d) in pool.imap(job, jobs):
            print(f"{rid}  projde {'?' if c is None else f'{c * 100:.0f} %':>5}  smrtících skoků {d * 100:3.0f} %{use}", flush=True)


if __name__ == "__main__":
    main()
