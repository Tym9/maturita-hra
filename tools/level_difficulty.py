"""Obtížnost místností: šance, že člověk projde z respawnu do další místnosti bez smrti.

  python tools/level_difficulty.py LEVEL_c1.md [místnost ...]

Hledá nejbezpečnější cestu (Dijkstra) přes stejné pohyby jako level_check.py. Každý skok zkusí i s lidskou nepřesností
(postoj o pár px a odraz, délka stisku, otočka a dvojskok o několik snímků vedle) a spočítá, jak často skončí smrtí místo na cíli.
100 % = opatrný hráč nemusí umřít, 50 % = v průměru jedna smrt na průchod.
Druhé číslo = kolik procent všech skoků, které se v místnosti dají udělat, zabije (jak draho stojí chyba).
shortcut: umí jen skoky, zdi a pružiny (c0-c4) a nevidí nepřátele, páru, kameny, lisy ani krystalové bodce; dash a hák doplnit, až se budou ladit c5-c7."""
import heapq, random, re, sys, time
from multiprocessing import Pool
import level_check as L

TRIES = 8         # pokusů s nepřesností na jeden skok
SLIP = 4          # o kolik snímků (1/60 s) se člověk splete, nejvýš
SPOT = 6          # o kolik px stojí / visí jinde, než chtěl
LIMIT = 45.0      # s na místnost, pak se vypíše „?“


def moves(k, p, w):
    """Pohyby ze stavu: funkce(nepřesnost) -> (výchozí stav, plán pro simulate)."""
    j = lambda e: random.randint(-SLIP, SLIP) if e else 0
    late = lambda v, e: None if v is None else max(v + j(e), 1)
    out = []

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
    else:
        for vx in (-L.SPEED, 0.0, L.SPEED):
            for a1, sw, dj in L.air_plans((-1, 0, 1)):
                def spring(e, vx=vx, a1=a1, sw=sw, dj=dj):
                    q, s2, d2 = p.copy(), sw and (late(sw[0], e), sw[1]), late(dj, e)
                    L.launch(q, w.springs[k[1]], vx)
                    return q, lambda f: (a1 if s2 is None or f < s2[0] else s2[1], d2 is not None and d2 <= f < d2 + 30)
                out.append(spring)
    return out


def room_chance(md, rid, nxt, spawn=0):
    random.seed(1)
    datas, layout = L.parse_doc(open(md, encoding="utf-8").read())
    pos = {r: (x, y) for r, x, y in layout["rooms"]}
    rooms = [L.Room(r, datas[r], *pos[r]) for r in (rid, nxt) if r]
    w, room = L.World(rooms), rooms[0]
    w.goals, w.hooked, w.near_goals = [], set(), {}
    start = L.P(*room.respawns[spawn])
    total = deaths = 0
    danger = lambda: deaths / max(total, 1)
    best, done, heap, n, t0 = {}, set(), [(-1.0, 0, L.key_of("floor", start), start)], 0, time.time()
    while heap:
        chance, _, k, p = heapq.heappop(heap)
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
        if k[0] == "W":  # lezení po zdi
            for dy in (-6, 6):
                c = p.copy()
                c.y += dy
                side = c.x - L.HW - 1 if c.normal == 1 else c.x + L.HW + 1
                if not w.hits(c.x, c.y) and any(w.solid(side, c.y + o) for o in (2 - L.HH, 0, L.HH - 2)) and not w.deadly(c.x, c.y, c.room):
                    found.append((1.0, "wall", c, -1))
        for i, move in enumerate(moves(k, p, w)):
            q, plan = move(False)
            res = L.simulate(w, q, plan, set())
            total += 1
            if res is None:
                deaths += w.deadly(q.x, q.y, q.room)
                continue
            kind, s, si = res
            nk = L.key_of(kind, s, si)
            if nk in done or best.get(nk, 0.0) >= -chance:
                continue
            hit = dead = 0
            for _ in range(0 if k[0] == "F" and i < 2 else TRIES):
                q, plan = move(True)
                r = L.simulate(w, q, plan, set())
                if r is None:
                    dead += w.deadly(q.x, q.y, q.room)
                elif r[0] == kind and abs(r[1].x - s.x) < 40 and abs(r[1].y - s.y) < 20:
                    hit += 1  # jinam, ale živý = zkusí to znovu, nepočítá se
            found.append((1.0 if not dead else hit / (hit + dead), kind, s, si))
        for c, kind, s, si in found:
            nk = L.key_of(kind, s, si)
            if nk not in done and -chance * c > best.get(nk, 0.0):
                best[nk], n = -chance * c, n + 1
                heapq.heappush(heap, (chance * c, n, nk, s))
    return 0.0, danger()


def job(a):
    """Místnost s víc respawny (vchody): počítá se ten nejtěžší."""
    n = len(L.Room(a[1], L.parse_doc(open(a[0], encoding="utf-8").read())[0][a[1]]).respawns)
    return a[1], min((room_chance(*a, i) for i in range(n)), key=lambda r: (r[0] is not None, r[0] or 0.0, -r[1]))


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    md, only = sys.argv[1], sys.argv[2:]
    _, layout = L.parse_doc(open(md, encoding="utf-8").read())
    order = [r for r, _, _ in layout["rooms"] if not re.search(r"\d[a-z]$", r)]
    jobs = [(md, r, order[i + 1] if i + 1 < len(order) else None) for i, r in enumerate(order) if not only or r in only]
    with Pool(3) as pool:
        for rid, (c, d) in pool.imap(job, jobs):
            print(f"{rid}  projde {'?' if c is None else f'{c * 100:.0f} %':>5}  smrtících skoků {d * 100:3.0f} %", flush=True)


if __name__ == "__main__":
    main()
