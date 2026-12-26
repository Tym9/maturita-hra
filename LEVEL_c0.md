# LEVEL c0 — Prolog: Stará horská cesta

The tutorial (2026-12-26, replaces `tutorial_level.tscn`). Robin comes over the old mountain road down to the ravine where the resistance hides. Ten small rooms, one lesson each, in the same room system as the chapters: up over the ridge, across a gorge, down into the ravine (→ c1).

- **Kit:** run, jump, double jump, wall climb/jump, crouch. No tools.
- **Teaching:** every lesson = one sign `Č` with the key + a place where the natural move is the lesson and a miss costs nothing; the next room uses it with stakes. No text beyond the signs and one short thought in the breather.
- **Look:** natural rock `j` with a dead-grass cap (`_` tile), open sky, uneven overhangs, no frames, no spike carpets: a pit is a pit. Backdrop `STYLE_SURFACE`; the last room already shows the camp (`decor style = 0`).
- **Crystals:** 3 (`c0_a04` skill, `c0_a06` crawl, `c0_a09` skill), all visible from the main path.

## Layout

```layout
chapter res://levels/c0/chapter0.tscn
c0_a01 0 0
c0_a02 2 0
c0_a03 3 0
c0_a04 4 -1
c0_a05 4 -3
c0_a06 5 -3
c0_a07 6 -3
c0_a08 8 -3
c0_a09 9 -3
c0_a10 11 -3
```

## Rooms

| id | size | from → to | lesson | crystal | CP |
|---|---|---|---|---|---|
| c0_a01 | 2×1 | start → a02 (R) | run, jump, hold = higher; a safe hollow | — | ✔ |
| c0_a02 | 1×1 | a01 (L) → a03 (R) | first pit and first spikes, both jumpable at a run | — | — |
| c0_a03 | 1×1 | a02 (L) → a04 (R) | double jump over a wide safe hollow | — | — |
| c0_a04 | 1×2 | a03 (L bottom) → a05 (top) | climbing: a face too tall to jump | skill: ledge across the cleft | — |
| c0_a05 | 1×2 | a04 (floor hole) → a06 (R, top) | wall jumps up a 3-wide chimney | — | — |
| c0_a06 | 1×1 | a05 (L) → a07 (R) | crouch under the hanging rock | crawl further down | — |
| c0_a07 | 2×1 | a06 (L) → a08 (R) | crumbling bridge over the gorge | — | — |
| c0_a08 | 1×1 | a07 (L) → a09 (R) | breather: wayfarers' cave, chest, backpack | — | ✔ |
| c0_a09 | 2×1 | a08 (L) → a10 (R) | the exam: pit, climb, crumbling stones | skill: above the stones | — |
| c0_a10 | 1×3 | a09 (L, top) → `E` (bottom right) | down the old scaffold into the ravine | — | — |

### c0_a01 — the old road
```
   0123456789012345678901234567890123456789
10 jjj.....................................
 9 jj......................................
 8 jj......................................
 7 j.......................................
 6 ........................................
 5 ...................................y.l..
 4 ..............................jjjjjjjjjj
 3 ..................y.......Č...jjjjjjjjjj
 2 ...@.Č....jjjjjjjjj...jjjjjjjjjjjjjjjjjj
 1 jjjjjjjjjjjjjjjjjjj...jjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj
```
```props
room checkpoint = true
Č2 key_text = "A D"
Č2 text = "A / D : běh\nW : skok"
Č2 pad_key = "A"
Č2 pad_text = "Levá páčka : běh\n[A] : skok"
Č1 key_text = "W"
Č1 text = "Drž W : skočíš výš"
Č1 pad_key = "A"
Č1 pad_text = "Drž [A] : skočíš výš"
```
- One step, a safe hollow, then a 2-high wall right behind the sign: hold jump.

### c0_a02 — the first gap
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 ....................
 6 ...............y..l.
 5 .@.Č..........jjjjjj
 4 jjjjj...jjj...jjjjjj
 3 jjjjj...jjj^^^jjjjjj
 2 jjjjj...jjjjjjjjjjjj
 1 jjjj.....jjjjjjjjjjj
 0 jjj......jjjjjjjjjjj
```
```props
Č key_text = "!"
Č text = "Propast i BODÁKY zabíjejí.\nZačneš znovu na kraji místnosti."
Č pad_key = "!"
Č pad_text = "Propast i BODÁKY zabíjejí.\nZačneš znovu na kraji místnosti."
```
- Pit 3 wide, a stump, spikes 3 wide with a step up. Death costs one second.

### c0_a03 — the wide hollow
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 ....................
 6 .@.Č..........y...l.
 5 jjjjj........jjjjjjj
 4 jjjjj.......jjjjjjjj
 3 jjjjjj......jjjjjjjj
 2 jjjjjj.......jjjjjjj
 1 jjjjjjjj..x...jjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
Č key_text = "W W"
Č text = "DVOJSKOK:\nve vzduchu stiskni W znovu"
Č pad_key = "A A"
Č pad_text = "DVOJSKOK:\nve vzduchu stiskni [A] znovu"
```
- 8 wide: a single jump falls into the hollow (steps back up on the left, the right wall takes a double jump).

### c0_a04 — the tall face
```
   01234567890123456789
21 jjjjj....jjjjjjjjjjj
20 jjjjj.....jjjjjjjjjj
19 jjjjj......jjjjjjjjj
18 jjjjj.......jjj..jjj
17 jjjjj.............jj
16 jjjjj..............j
15 jjjjjjjj.........C.j
14 jjjjjjj.........jjjj
13 jjjjjj.........jjjjj
12 jjjj......l.....jjjj
11 jjj......jjjj...jjjj
10 jj.......jjjj...jjjj
 9 .........jjjj...jjjj
 8 ........jjjjj...jjjj
 7 ........jjjjj..jjjjj
 6 .@..Č...jjjjj..jjjjj
 5 jjjjjjjjjjjjj..jjjjj
 4 jjjjjjjjjjjjj..jjjjj
 3 jjjjjjjjjjjjj..jjjjj
 2 jjjjjjjjjjjjj..jjjjj
 1 jjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
Č key_text = "Shift"
Č text = "ŠPLHÁNÍ: u stěny drž [Shift],\nW / S nahoru / dolů, hlídej výdrž.\n(lezení bez Shiftu: menu Esc)"
Č pad_key = "LT"
Č pad_text = "ŠPLHÁNÍ: u stěny drž [LT],\npáčka nahoru / dolů, hlídej výdrž.\n(lezení bez LT: menu Start)"
```
- Face 6 high with a step in it, rest ledge h11, ledge h15 on the left, then up the left wall through the hole (cols 5-8).
- Crystal on the ledge across the cleft: double jump from either ledge; the cleft is safe, climb out.

### c0_a05 — the chimney
```
   01234567890123456789
21 ....................
20 ....................
19 ....................
18 ....................
17 ....................
16 ...............y..l.
15 jj............jjjjjj
14 jjj...........jjjjjj
13 jjjj.........jjjjjjj
12 jjjjj........jjjjjjj
11 jjjjjjjjjj...jjjjjjj
10 jjjjjjjjjj...jjjjjjj
 9 jjjjjjjjjj...jjjjjjj
 8 jjjjjjjjj....jjjjjjj
 7 jjjjjjjjj....jjjjjjj
 6 jjjjjjj......jjjjjjj
 5 jjjjj........jjjjjjj
 4 jjjj.........jjjjjjj
 3 jjj..........jjjjjjj
 2 jjj..........jjjjjjj
 1 jjjj.....@.Č.jjjjjjj
 0 jjjjj....jjjjjjjjjjj
```
```props
Č key_text = "W"
Č text = "ODRAZ OD STĚNY:\nu stěny W a směr OD ní,\nz jedné stěny na druhou"
Č pad_key = "A"
Č pad_text = "ODRAZ OD STĚNY:\nu stěny [A] a směr OD ní,\nz jedné stěny na druhou"
```
- Chimney cols 10-12, the top of the left block h11 is the rest before the ridge h14.

### c0_a06 — under the hanging rock
```
   01234567890123456789
10 jjjjjjjjjjjjjjjjjj..
 9 jjjjjjjjjjjjjjjjj...
 8 ....jjjjjjjjjjj.....
 7 .....jjjjjjjjj......
 6 .....jjjjjjjj.......
 5 .@.Č..............l.
 4 jjjjjjjjjjjjj...jjjj
 3 jjjjjjjjjjjjj...jjjj
 2 jjjj...jjjjjj...jjjj
 1 jjjj.C..........jjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
Č key_text = "S"
Č text = "Drž S : skrčení a plazení"
Č pad_key = "↓"
Č pad_text = "Páčka dolů : skrčení a plazení"
```
- Crawl cols 5-12 (1 high). Behind it a safe pit with the same crawl going back under your feet: the crystal is visible from the start.

### c0_a07 — the broken bridge
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ...................Zww..................
 8 ...................Zwww.................
 7 ..................ZZwwww................
 6 ..................Zw..ww................
 5 .@.Č..............zw..wz.............y.l
 4 jjjjjj==.==.......jjjjjj..........jjjjjj
 3 jjjjj.......==....jjjjj...==.....jjjjjjj
 2 jjjjj..............jjjj.....==..jjjjjjjj
 1 jjjj...............jjj..........jjjjjjjj
 0 jjj.................jj...........jjjjjjj
```
```props
Č key_text = "!"
Č text = "ZCHÁTRALÝ MOST:\npo došlapu se rozpadne, nestůj!"
Č pad_key = "!"
Č pad_text = "ZCHÁTRALÝ MOST:\npo došlapu se rozpadne, nestůj!"
```
- Planks fall 0.5 s after landing. The pillar in the middle (ruined toll hut) is the breath between the two halves.

### c0_a08 — the wayfarers' cave
```
   01234567890123456789
10 jjjjjjjjjjjjjj......
 9 jjjjjjjjjjjjj.......
 8 ...jjjjjjjjj........
 7 ...jkkkkkkjj........
 6 ....kkkkkkkkk.......
 5 .@..kkXkČkhkk..!..l.
 4 jjjjjjjjjjjjjjjjjjjj
 3 jjjjjjjjjjjjjjjjjjj.
 2 jjjjjjjjjjjjjjjjjj..
 1 jjjjjjjjjjjjjjjjjj..
 0 jjjjjjjjjjjjjjjjj...
```
```props
room checkpoint = true
X initial_items = Array[String](["health_pack"])
Č key_text = "E"
Č text = "[E] : otevřít truhlu, klik = do batohu\n[Tab] : batoh a dva sloty nástrojů\n[Q] : lékárnička z batohu\n[Esc] : zavřít / pauza"
Č pad_key = "Y"
Č pad_text = "[Y] : otevřít truhlu, [A] = vzít a položit\n[View] : batoh a dva sloty nástrojů\n[křížek nahoru] : lékárnička z batohu\n[B] : zavřít, [Start] : pauza"
! speaker_name = "Okraj rokle"
! dialogue_pages = Array[String](["Nelina směna se z dolů nevrátila a korporace o tom mlčí.", "Tam dole v rokli prý přežívá odboj. Jestli o směně 3 někdo něco ví, tak oni."])
```
- Breather: overhang with a fire and the wayfarers' chest (health pack), then the view into the ravine.

### c0_a09 — the last ridge
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ........................................
 8 ..............jj.......C................
 7 .............jjjj.......................
 6 .............jjjj.....................l.
 5 .@...........jjjj....==....==...jjjjjjjj
 4 jjjjj....jj..jjjj..............jjjjjjjjj
 3 jjjjj....jj..jjj...............jjjjjjjjj
 2 jjjj.....jj..jjj................jjjjjjjj
 1 jjjj.....j...jjj................jjjjjjjj
 0 jjj......j...jj..................jjjjjjj
```
- Pit, stump, rock tooth to climb or wall-jump, two crumbling stones, the edge of the ravine. Crystal hangs above the stones: one double jump from the first, land on the second.

### c0_a10 — down into the ravine
```
   01234567890123456789
32 ....................
31 ....................
30 ....................
29 ....................
28 .@.y..l.............
27 jjjjjjjj............
26 jjjjjjjjj...........
25 jjjjjjj.........jjjj
24 jjjjj.........jjjjjj
23 jjjj.........jjjjjjj
22 jjjj..........jjjjjj
21 jjjj............jjjj
20 jjj..............jjj
19 jjj.l.............jj
18 jjjWWWWWW.........jj
17 jjj.w..w..........jj
16 jjj.w..w.........jjj
15 jjj.w..w....WWWWWjjj
14 jj..w..w.....w..wjjj
13 jj..w..w.....w..wjjj
12 jj..w..w.....w..wjjj
11 jj..w..w.....w..jjjj
10 jjj.wf.w.....w..jjjj
 9 jjjjjjjjj....w..jjjj
 8 jjjjjjj......w...jjj
 7 jjjjj........w...jjj
 6 jjjj.........w....jj
 5 jjjj.........w......
 4 jjj..........w......
 3 jjj..........w......
 2 jjj...^^^....w..l.E.
 1 jjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
decor style = 0
E next_level = "res://levels/c1/chapter1.tscn"
E stage_title = "PROLOG: NA POVRCHU"
E stage_index = 0
E max_stage_crystals = 3
```
- Ledge, rock shelf, scaffold, shelf, floor: every drop shows the next landing. The only spikes stand where a careless leap from the last shelf ends.
