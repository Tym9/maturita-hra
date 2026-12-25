"""Hráč do assets/player ve stylu Celeste: 1 pixel kresby = 1 pixel hry, dva odstíny na materiál, tmavý obrys,
dlouhé vlasy složené z kruhů. Snímek 32x32, střed je střed hitboxu 14x18, chodidla na řádku 24. Matějovy originály
v assets/aseprite nemění. Spuštění: python tools/create_player_art.py [náhled.png]"""
from make_room_tiles import rgb
from pixel_art import art, beside, blank, blit, finish, outline, save

PAL = {
    "h": rgb("#8a4a36"), "H": rgb("#5e2f2c"),  # vlasy
    "f": rgb("#f2c9a0"), "F": rgb("#cf9474"), "k": rgb("#2a1a2c"),  # pleť, oko
    "r": rgb("#d8432f"), "R": rgb("#982a34"),  # košile
    "b": rgb("#3f68b4"), "B": rgb("#2a437e"),  # kalhoty
    "o": rgb("#6a4030"), "O": rgb("#452a28"),  # boty
    "y": rgb("#e0b458"), "Y": rgb("#9a6a30"), "s": rgb("#a4a8b8"), "S": rgb("#62667a"),  # mosaz, ocel
}

HEAD = """
...hhhh...
.hhhhhhhh.
hhhhhhhhhh
hhhhhhhhhh
hhhhhffhfh
hhhhfkffkf
hhhhfkffkf
HhhhFfffff
.HHhhFfff.
"""
HURT = HEAD.replace("hhhhfkffkf\nhhhhfkffkf", "hhhhffffff\nhhhhkkffkk")
TORSO = """
.rrrr.
rrrrrr
rrrrrR
rrrrrR
.rrrR.
"""
SWAP = str.maketrans("bBoO", "BbOo")  # druhá půlka kroku: prohozená bližší a vzdálenější noha
STAND = """
...bbbbBB...
...bbb.BB...
...bb..BB...
...ooo.OOO..
"""
WALK = ("""
...bbbbB....
..BBB.bbb...
.OBB...bbo..
.OO.....oo..
""", """
...bbbbB....
..BBbbb.....
OBB.bb......
OO..ooo.....
""", """
....bbbb....
....bbBB....
..OBbb......
..O.ooo.....
""", """
...bbbBBB...
...bb..BB...
..bbb..BOO..
..ooo.......
""")
CLIMB = """
...bbbbb....
...bbbBBBB..
...bb...BO..
..oo.....O..
"""
TUCK = """
...bbbbbb...
...BBBbbb...
...OO.bbo...
.......oo...
"""
HANG = """
...bbbbBB...
...bbb.BB...
..obb..BO...
..oo...OO...
"""
SQUAT = """
...bbbbbbB..
..bbbbbBBB..
..ooo..OOO..
"""
DASH = """
....bbbbb...
..bbbbBB....
.oobb.BB....
.o...OO.....
"""
LUNGE = """
...bbbbBB...
..bbb..BBB..
.bbb....BB..
.ooo....OOO.
"""
ARM = {  # bližší ruka: posun od levého horního rohu trupu a kresba
    "down": (2, 1, "RR\nRR\nRR\nff"), "back": (0, 1, ".RR\nRR.\nRR.\nff."), "front": (2, 1, "RR..\n.RRf\n..Rf"),
    "ahead": (2, 1, "RRRR\nRRRRff\n....ff"), "up": (3, -4, ".....ff\n.....ff\n....RR\n..RRR\nRRRR"), "reach": (3, -1, ".....ff\n...RRff\nRRRRR"),
    "grip": (3, 1, "RRRRff\n.RRRff"), "fling": (3, 0, "....ff\n.RRRR\nRRR"), "tail": (-3, 2, "..RR\n.RRR\nff.."),
}
FAR = {k: (x + 1, y, t.replace("r", "R").replace("f", "F")) for k, (x, y, t) in ARM.items()}
HAIR = {  # kruhy od temene ke konečkům: x, y vůči levému hornímu rohu hlavy, poloměr
    "rest": ((3, 7, 3.2), (2, 10, 2.8), (1.6, 12.5, 2.3), (1.4, 14.4, 1.4)),
    "sway": ((3, 7, 3.2), (1.6, 10, 2.8), (0.8, 12.2, 2.3), (0.2, 14, 1.4)),
    "run": ((3, 6.5, 3.2), (1, 9, 2.8), (-1, 11, 2.3), (-2.6, 12.4, 1.4)),
    "lift": ((3, 5.5, 3.2), (0.6, 7, 2.8), (-1.6, 7.6, 2.3), (-3.4, 7, 1.4)),
    "fly": ((2, 4.5, 3.2), (-1, 5.2, 2.8), (-4, 6, 2.3), (-6.6, 6.2, 1.5)),
    "fall": ((3, 5, 3.2), (0, 5.4, 2.8), (-2.6, 4.2, 2.3), (-4.4, 2.6, 1.5)),
}
WRENCH = "ss.ss\nsssSS\n.sSS.\n..sS.\n..sS.\n..sS."
WRENCH_FLAT = ".....ss\nsssss..\nSSSSS..\n.....SS"
LAUNCHER = "yyyysss\nYYYYSS."


def drill(phase):
    """Brusný kužel přes půl postavy, šikmé pruhy se posouvají dopředu."""
    half = (4, 4, 4, 3, 3, 2, 2, 1, 1, 0)
    rows = ["".join("sSs"[(x * 2 + y + phase) % 3] if -half[x] <= y < max(1, half[x]) else "." for x in range(10)) for y in range(-4, 4)]
    return "\n".join(("yyY" if y < 5 else "YYY") + r for y, r in enumerate(rows))


def frame(legs=STAND, dx=0, dy=0, arm="down", far=None, hair="rest", head=HEAD, hx=0, hy=0, low=21, lx=0, tool=None):
    """dx, dy posune trup s hlavou, hx, hy jen hlavu; low je první řádek nohou, lx jejich posun; tool = (kresba, x, y)."""
    px = blank(32, 32)
    tx, ty = 13 + dx, 16 + dy
    x0, y0 = tx - 2 + hx, ty - 9 + hy
    for color, off, less in (("H", 0, 0), ("h", 0.6, 0.35)):
        for cx, cy, r in HAIR[hair]:
            for y in range(32):
                for x in range(32):
                    if (x - x0 - cx + off) ** 2 + (y - y0 - cy + off) ** 2 <= (r - less) ** 2 and (off == 0 or px[y][x][3]): px[y][x] = PAL[color]
    put = lambda text, x, y: blit(px, art(text, PAL), x, y)
    if far: put(FAR[far][2], tx + FAR[far][0], ty + FAR[far][1])
    if low == 21: put(legs, 10 + lx, 21)
    if dy < 0: put(TORSO, tx, ty + 1)  # protažený pas, ať mezi trupem a nohama není díra
    put(TORSO if low == 21 else ".rrrr.\nrrrrrr\nrrrrrR", tx, ty)
    if low > 21: put(legs, 10 + lx, low)  # v podřepu jsou kolena před trupem
    put(head, x0, y0)
    if tool: put(*tool)
    if arm: put(ARM[arm][2], tx + ARM[arm][0], ty + ARM[arm][1])
    outline(px)
    return px


walk = [frame(legs, 0, dy, arm, far, hair) for legs, dy, arm, far, hair in (
    (WALK[0], 0, "back", "front", "run"), (WALK[1], 1, "back", "front", "sway"), (WALK[2], 0, "down", None, "sway"), (WALK[3], -1, "down", None, "run"),
    (WALK[0].translate(SWAP), 0, "front", None, "run"), (WALK[1].translate(SWAP), 1, "front", None, "sway"),
    (WALK[2].translate(SWAP), 0, "down", None, "sway"), (WALK[3].translate(SWAP), -1, "down", None, "run"))]
climb = [frame(CLIMB, 1, 0, "up", "grip", lx=1), frame(HANG, 1, -1, "reach", None, "sway", lx=1),
         frame(CLIMB.translate(SWAP), 1, 0, "grip", "up", lx=1), frame(HANG.translate(SWAP), 1, -1, "reach", None, "sway", lx=1)]
jump = [frame(STAND, 0, 1, "back"), frame(HANG, 0, -1, "back"), frame(HANG, 0, -1, "back"), frame(TUCK, 0, -1, "front", None, "sway"),
        frame(TUCK, 0, -1, "front", None, "run"), frame(TUCK, 0, -1, "front", None, "lift"), frame(HANG, 0, -1, "fling", None, "lift"),
        frame(HANG, 0, -1, "fling", None, "fall"), frame(HANG, 0, -1, "fling", None, "fall")]
for name, frames in {
    "postava": [frame(), frame(dy=1), frame(dy=1, hair="sway")],
    "chuze": walk, "lezeni": climb, "skok": jump,
    "skrceni": [frame(SQUAT, 0, 3, "", low=22), frame(SQUAT, 0, 5, "", hair="run", low=22)],
    "zed": [frame(CLIMB, 1, 0, "reach", "grip", lx=1)],
    "hasak": [frame(STAND, 0, 0, "up", tool=(WRENCH, 19, 6)), frame(LUNGE, 1, 1, "ahead", hair="lift", tool=(WRENCH_FLAT, 21, 17)),
              frame(LUNGE, 1, 1, "front", hair="run", tool=(WRENCH_FLAT, 20, 19))],
    "vrtak": [frame(LUNGE, -2, 1, "ahead", hair="run", tool=(drill(p), 17, 15)) for p in (0, 1, 2)],
    "hak": [frame(STAND, 0, 0, "ahead", tool=(LAUNCHER, 19, 17)), frame(DASH, 0, -1, "up", hair="lift", tool=(LAUNCHER, 21, 11))],
    "dash": [frame(DASH, 2, 1, "tail", None, "fly", hx=1, hy=1, lx=1)],
    "zasah": [frame(HANG, -1, -1, "fling", "ahead", "fall", HURT, hx=-1)],
}.items():
    save("player/%s.png" % name, beside(*frames))
finish()
