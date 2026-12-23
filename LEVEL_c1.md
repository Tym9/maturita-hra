# LEVEL c1 — Outpost (Základna odboje)

After the surface prologue the hero (Robin) reaches the resistance outpost: a camp of DIY houses from scrap metal and planks, tarps, antennas, string lights and teal banners, hidden in a blighted ravine. Section a crosses its scrap wall, b is the camp itself, c is the corp raid that burns it and sends the hero on to Smallville.

- **Kit:** run, jump, double jump (DJ), wall climb/jump. Wrench from the chest in a03 (melee only). No dash, no hook.
- **New here:** springs (a02), guards (a04), steam vents (b03), conveyor (b04), falling debris (c01), steam turret (c02).
- **Open air (2026-12-23):** the outpost lies outdoors, so no room has a frame: no solid top row or full side wall just to close it; edges without a neighbour are invisible walls (LEVEL_DESIGN §5). Every plank, beam and catwalk stands on something (timber legs `w`). Only cellars and the arena wall are closed.
- **Look:** walls/floors `Z` scrap, `W` planks, `_` dead-grass ground, `%` blight soil; houses = back facades `w z o b d t` with solid `R` roofs and `W` floors; decor `l f a` in the camp, damage `y x p` everywhere. Every room shows the damage (blight, dead trees, pylons, boarded windows).
- **Rules:** LEVEL_DESIGN §1–2, §5, ASCII format §6. Crystals: 7, route types never repeat back to back.

## Dialogue (place via props, text verbatim)

- **a01** `!` speaker_name `"Základna odboje"`, dialogue_pages `Array[String](["Stezka z hor končí na dně rokle. Za skalní hradbou z rezavého plechu bliká pár lamp — tady někde se skrývá odboj.", "Půda pod nohama je popraskaná a v puklinách fialově žhne krystalová nákaza."])`
- **a03** `X` initial_items `Array[String](["wrench", "health_pack"])`
- **a08** `1` Otis dialogue_pages `Array[String](["Robin! Povrch máš za sebou. Vítej na Základně — poslední místo, kam korporace ještě nedosáhla.", "Ten hasák z kůlny se ti bude hodit. Seknutím [LMB / F] rozbiješ hodinový strojek každé stráže.", "Velitelka Mira tě čeká na náměstí za branou."])`, repeat_dialogue_pages `Array[String](["Mira je na náměstí. Jdi dál do tábora."])`
- **b02** `2` Mira dialogue_pages `Array[String](["Tak ty jsi Robin. Vím, proč tu jsi. Tvoje sestra Nela sjela se směnou 3 do dolů a korporace celou směnu odepsala. Žádné pátrání, žádná jména.", "Rozhlédni se — vrty korporace vysávají gravitační krystaly z jádra planety a země praská.", "Smallville, vesnice na svahu nad námi, umírá jako první. Studny jsou otrávené a korporátní stráže vyhánějí poslední rodiny.", "Nad vesnicí, výš na hoře, leží Parní město, sídlo korporace. Odtud vrtají do nitra hory až k jádru planety. Když zničíme jejich reaktor, těžba skončí.", "Brann ti v ošetřovně doplní síly. Pak se hlas na hlídkové věži."])`, repeat_dialogue_pages `Array[String](["Hlídková věž je na konci tábora. Dej vědět, co vidíš."])`
- **b05** `3` Brann dialogue_pages `Array[String](["Hasák od Otise? Ten starý blázen ti dal svůj nejlepší kus. Opatruj ho.", "Vezmi si lékárničku. A drž se dál od fialových prasklin — co vyroste z nákazy, řeže jako sklo."])`, repeat_dialogue_pages `Array[String](["Drž se. A Nelu přiveď domů."])`
- **b06** `!` at the tower top, speaker_name `"Hlídková věž"`, dialogue_pages `Array[String](["Na obzoru se zvedá prach. Kolona korporátních strojů míří přímo k táboru!", "Stráže už jsou u brány. Někdo nás prozradil..."])`
- **c01** `!` speaker_name `"Mira (vysílačka)"`, dialogue_pages `Array[String](["Robin! Prorazili bránu. Nečekej na nás — utíkej po střechách k cestě do Smallville!"])`
- **c04** `3` Brann: lines in the c1_c04 props (warns about the Captain: shield only in front, stunned after hitting a wall).
- **c05** `E` next_level `"res://levels/c2/chapter2.tscn"`, stage_title `"KAPITOLA 1: ZÁKLADNA ODBOJE"`, stage_index `1`, max_stage_crystals `7`
- **a01, b01, c01**: `room checkpoint = true`

## Layout

```layout
chapter res://levels/c1/chapter1.tscn
c1_a01 0 0
c1_a02 1 0
c1_a03 1 -1
c1_a04 2 -1
c1_a05 3 -1
c1_a06 4 -2
c1_a07 4 -3
c1_a08 6 -3
c1_b01 7 -3
c1_b02 9 -3
c1_b02b 10 -4
c1_b03 11 -3
c1_b04 12 -3
c1_b05 14 -3
c1_b06 15 -4
c1_b06h 16 -3
c1_c01 16 -4
c1_c02 18 -4
c1_c02b 18 -5
c1_c02c 18 -3
c1_c03 19 -4
c1_c04 21 -4
c1_c05 22 -4
```

## Rooms

| id | size | from → to | challenge | elements | diff | crystal | CP |
|---|---|---|---|---|---|---|---|
| c1_a01 | 1×1 | start (L, h2) → a02 (R, h0) | Arrival at the scrap wall: hop a 4-wide, 2-deep ditch on a grate, climb or DJ a 5-tall block, drop to the exit. | grate, climb, `!` | 1 | — | ✔ |
| c1_a02 | 1×1 | a01 (L, h0) → a03 (ceiling hole) | Spring on the walking line: 5.6 up, DJ onto a floating h7 catwalk, jump + DJ through the hole. | **spring** | 1 | — | — |
| c1_a03 | 1×1 | a02 (floor hole) → a04 (R, h6) | Wrench chest in the armorer's shed, then spring at the lip of a 4-wide spike pit and DJ to the exit block. | chest, spring, spikes | 2 | **Skill detour**: crystal 1 tile above the spikes; drop to it after the spring, DJ late, grab the wall, climb. | — |
| c1_a04 | 1×1 | a03 (L, h6) → a05 (R, h2) | A corp guard that slipped in patrols a hazard-free yard; hop, stomp or wrench it. | **guard** | 1 | — | — |
| c1_a05 | 1×1 | a04 (L, h2) → a06 (R, h2) | Over spikes: grate → h3 platform with a guard → grate → exit; read the guard from the entry ledge. | grates, guard, spikes | 3 | **Secret passage**: cracked off-tone plate above the exit arch → FakeWall pocket. | — |
| c1_a06 | 1×2 | a05 (L bottom, h2) → a07 (ceiling hole) | Spiked shaft of the wall tower: spring → grate → guard ledge → spring → grate → hole. | springs, grates, guard, spikes | 3 | — | — |
| c1_a07 | 2×1 | a06 (floor hole) → a08 (R, h6) | Top of the wall: guard between curbs, grate + pillar over spikes, spring to a guarded ledge. | guards ×2, grate, spring, spikes | 3 | **Key/backtrack**: caged crystal on a shelf; key over the last gap. | — |
| c1_a08 | 1×1 | a07 (L, h6) → b01 (R, h2) | Breather at the camp gate: Otis (dialogue 2), health pack, view of the camp. | Otis `1`, `H` | 1 | — | — |
| c1_b01 | 2×1 | a08 (L, h2) → b02 (R) | Into the camp: up onto a row of DIY houses, roof-to-roof running jumps (gaps 2–5), a roof spring up to a plank walkway, down to the square. | houses, spring, grates | 2 | — | ✔ |
| c1_b02 | 2×1 | b01 (L) → b03 (R) | Camp square breather: Mira's briefing (dialogue 3) by the meeting-hall tent; easy hops over market stalls. | Mira `2`, tents, banners | 1 | — | — |
| c1_b03 | 1×1 | b02 (L) → b04 (R) | **Steam vent** intro in a boiler alley: vents blast up between houses (1 HP + knockback, not deadly); cross in the idle window. | vents, houses | 2 | **Mechanic trick**: a sideways spring (`S direction = Vector2(1, 0)`) on a chimney flings you across to a hidden roof nook. | — |
| c1_b04 | 2×1 | b03 (L) → b05 (R) | Freight yard: scrap conveyors carry you toward gaps; jump with/against them, springs between belts, a vent under a grate. | conveyors, springs, grates, vents, spikes | 3 | — | — |
| c1_b05 | 1×1 | b04 (L) → b06 (R, bottom) | Infirmary breather: Brann (dialogue 4), health pack. | Brann `3`, `H` | 1 | **Secret passage**: fake wall at the loft's end (looks like the wall) → FakeWall room with the crystal. | — |
| c1_b06 | 1×2 | b05 (L bottom) → c01 (R top) | Watchtower climb: springs and grate landings up a spiked shaft (no free climbing), vents on the side; lookout event at the top (`!`). | springs, grates, vents, spikes, `!` | 3 | — | — |
| c1_c01 | 2×1 | b06 (L) → c02 (R) | The raid starts: down from the tower over burning roofs; **falling debris** first appears over open roof (safe: watch it fall, then pass); fire gaps = spikes. | falling debris, spikes, grates, `!` | 2 | — | ✔ |
| c1_c02 | 1×1 | c01 (L) → c03 (R); branch up to c02b | **Steam turret** intro: a corp turret on a pole covers the square; move between cover (house walls, crates). A guard below. | turret, guard | 2 | — | — |
| c1_c02b | 1×1 | c02 (floor hole) ↔ c02 | Side gauntlet: burning attic above the square — debris, fire spikes, grates; crystal at the end, drop back to c02. | debris, spikes, grates | 4 | **Side gauntlet** | — |
| c1_c03 | 2×1 | c02 (L) → c04 (R) | Collapsing scaffolds: grates fall under you, debris from above, two guards on the planks, springs to the high scaffold. | grates, debris, guards ×2, springs | 3 | — | — |
| c1_c04 | 1×1 | c03 (L) → c05 (R) | Breather in the ashes: Brann again (dialogue), health pack; then the **miniboss Kapitán hlídky** (`9`) in the burnt hall, arena gates `|`. | Brann `3`, `H`, miniboss | 1 | — | — |
| c1_c05 | 3×1 | c04 (L) → E (R) | Escape run over the outer roofs: springs, grates, debris, a turret, two guards, vents; the cliff road and `E` at the end. | everything | 3 | **Skill detour**: high roof line with the crystal (harder jumps). | — |

Enemies: guards a04, a05, a06, a07 ×2, c02, c03 ×2, c05 ×2 = 10; turrets c02, c05.

## Sketches

### c1_a01 — arrival at the scrap wall
```
   01234567890123456789
10 ....................
 9 ....................
 8 ............a.......
 7 ZZ.........WWW......
 6 ZZzz.......ZZZ......
 5 Z.oz.......ZZZ......
 4 Z..........ZZZ......
 3 Z.@.!y....xZZZ......
 2 Z_____.==._ZZZ......
 1 ZZZZZZ....ZZZZx.pl..
 0 ZZZZZZ%%%%ZZZZ______
```
```props
room checkpoint = true
! speaker_name = "Základna odboje"
! dialogue_pages = Array[String](["Stezka z hor končí na dně rokle. Za skalní hradbou z rezavého plechu bliká pár lamp — tady někde se skrývá odboj.", "Půda pod nohama je popraskaná a v puklinách fialově žhne krystalová nákaza."])
```
- Ditch 4 wide / 2 deep: grate at h2 in the middle, falling in is safe (climb out). Block h7: 5 up = jump + DJ 5.5, or climb. Drop to h0.

### c1_a02 — spring intro
```
   01234567890123456789
10 ZZZZZZZZ...ZZZZZZZZZ
 9 ZZZZ..........ZZZZZZ
 8 ZZ.......a.l....ZZZZ
 7 Z......WWWWW.....ZZZ
 6 .......z...z.....ZZZ
 5 .......z...z......ZZ
 4 .......z...z......ZZ
 3 .......z...z.....zZZ
 2 .......z...z.....bZZ
 1 ..@x.S.z..xz..y.p.ZZ
 0 ____________________
```
- Spring -> 5.6, DJ (capped 7.9) and drift 2 right onto the h7 catwalk.
- Catwalk is 6/7 tiles from the walls.
- Catwalk -> hole: need 4, jump + DJ 5.5.

### c1_a03 — armorer's shed
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 .................pl.
 6 ...a.............WWW
 5 ..RRR............ZZZ
 4 .RRRRR...........ZZZ
 3 .wwww............ZZZ
 2 Zwowb..........C.ZZZ
 1 ZwXdw.@x....S^^^^ZZZ
 0 ________...__%%%%ZZZ
```
```props
X initial_items = Array[String](["wrench", "health_pack"])
```
- Hole cols 8-10 = a02's ceiling hole. Landing cols 5-7 (@ col 6). Spring (S, col 12) on the lip of the 4-wide spike pit cols 13-16.
- Main: spring (5.6) + DJ -> capped 7.9 over the h6 exit block, margin 1.9. Crystal at col 15 h2 (1 tile above spikes): spring, drop toward it, DJ late, grab the block wall, climb.

### c1_a04 — scrap yard
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 .@.a................
 6 WWWW................
 5 ZZZZ................
 4 ZZZZ................
 3 ZZZZ...zzzz.....f.l.
 2 ZZZZ...zozb.....WWWW
 1 ZZZZ.p.zzGd..xy.ZZZZ
 0 ZZZZ____________ZZZZ
```
- Drop 6 from the ledge into a hazard-free yard (3 HP, no spikes). Guard patrols cols 4-15 between the ledge wall and the exit step: hop it, stomp it, or wrench it.

### c1_a05 — spike run
```
   01234567890123456789
10 ..............ZZZZZZ
 9 ................ZZZZ
 8 .................FFZ
 7 .................FcZ
 6 .................ZZZ
 5 ....................
 4 .........G..........
 3 .@y.....BBBB......l.
 2 WWW.==..z..z..==.WWW
 1 ZZZ^^^^^^^^^^^^^^ZZZ
 0 ZZZ%%%%%%%%%%%%%%ZZZ
```
- Ledge -> grate: gap 1, level. Grate -> platform (h3, guard): gap 2, +1. Platform -> grate 2: gap 2, -1. Grate -> exit ledge: gap 1, level.
- Secret: the F pocket cols 17-18 rows 7-8 looks like the scrap wall (crystal `c` inside); from grate 2 jump + DJ up-right (need 6, have 5.5 from h2 -> feet 7.5).

### c1_a06 — wall tower shaft
```
   01234567890123456789
21 ZZZZZZZZZ...ZZZZZZZZ
20 ZZZ...............ZZ
19 Z..................Z
18 ..........==........
17 ..........w..w......
16 ..........w..w......
15 ..........wobw......
14 ..........wwww......
13 ............w...S...
12 ............p.GxW...
11 ............WWWWZ...
10 ZZZZ........w...w...
 9 ZZ......==..w...w...
 8 ZZ......w...w...w...
 7 Z.......w...w...w...
 6 Z.......w...wwwww...
 5 ........w...w...w...
 4 ........w...w...w...
 3 ..@x..ySw...w...w...
 2 ____..__....w...w...
 1 ZZZZ^^ZZ^^^^^^^^^^^^
 0 ZZZZ__ZZ____________
```
- Ledge -> pillar: gap 2. Wait at col 6 for the guard (4-tile patrol, 0.4 s wind-up at each turn).
- S1 (h2): 7.6 + DJ = 10.1 -> h9 grate, 1 right. Grate -> ledge: gap 2, +2, inside 0.5 s.
- S2 (h12; pedestal turns the guard): DJ, capped 18.9 -> h18 grate, 5 left. Grate -> hole: need 4, have 5.5.
- The tower stands in open air: nothing to climb beside it, only the scrap overhang on the left (h6-h10) and the spikes below.

### c1_a07 — top of the wall
```
   0123456789012345678901234567890123456789
10 ......................BBB...............
 9 ZZ....................B.L...............
 8 ZZZ...............a...BCL.f..........K..
 7 ZZZ...................ZWWWWW.....G..l...
 6 ZZZZ......................w....WWWWW..WZ
 5 ZZZZ......................w....w...w..ZZ
 4 ZZZZZ.....................w..S.w...w..ZZ
 3 ZZZZZ.....................w.WW.w...w..ZZ
 2 ZZZZZZ..................==..ZZ.w...w..ZZ
 1 ZZZZZZ.yx....@._..G.._^^^^^^ZZ^^^^^^^^ZZ
 0 ZZZZZZ___...___Z_____Z______ZZ________ZZ
```
- Guard A patrols cols 16-20 between bump and curb, away from the landing.
- Curb -> grate: gap 2, +1. Grate -> pillar: gap 2, +1; a low hop avoids the shelf above.
- Spring (h3): capped 7.9 -> guard B's h6 ledge, 2 right, no DJ. Time guard B from col 28.
- Ledge -> exit: gap 2, through the key.
- Key route: ledge -> shelf, gap 3, +1 (capped 7.9, need 7). Unlock L (brass cage), take C, drop to the pillar, spring again.

### c1_a08 — camp gate
```
   01234567890123456789
10 ....................
 9 ............a.......
 8 ...........RRR......
 7 .@.a.....RRRRRRR....
 6 WWWW.....zzzzzzzBBBB
 5 ZZZZ.x...wowwwowz..z
 4 ZZZZWWW..zzzzzzzz..z
 3 ZZZZZZZ.Hwww1dwwzlfz
 2 ZZZZZZZ_____________
 1 ZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZ
```
```props
1 dialogue_pages = Array[String](["Robin! Povrch máš za sebou. Vítej na Základně — poslední místo, kam korporace ještě nedosáhla.", "Ten hasák z kůlny se ti bude hodit. Seknutím [LMB / F] rozbiješ hodinový strojek každé stráže.", "Velitelka Mira tě čeká na náměstí za branou."])
1 repeat_dialogue_pages = Array[String](["Mira je na náměstí. Jdi dál do tábora."])
```
- Breather: no hazards. Steps h6 -> h4 -> h2, Otis in front of his hut, health pack, brass lintel gate.

### c1_b01 — rooftop crossing
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ........................................
 8 ........................................
 7 .........................la..........pl.
 6 .................f.l....RRRRR.......WWWW
 5 ..........a....RRRRRR...ZZZZZ...S...ZZZZ
 4 ........RRRRR..ZZZZZZ...ZZbZZ..RRR..ZZZZ
 3 ..@y.$..ZZZZZ..ZbZoZZ...ZZoZZ..ZZZ..ZZZZ
 2 ______..ZZoZZ..ZZZZZZ...ZZZZZ..ZZZ..ZZZZ
 1 ZZZZZZ.xZZdZZx.ZZZZZZ^^^ZZZZZ^^ZZZ^^ZZZZ
 0 ZZZZZZ%%ZZZZZ%%ZZZZZZ%%%ZZZZZ%%ZZZ%%ZZZZ
```
```props
room checkpoint = true
$ dialogue_pages = Array[String](["Hej, ty z odboje! Jsem Kvido, potulný kramář. Kam jdeš ty, tam už obvykle stojím já.", "Za krystaly ti prodám lékárničku. Platíš jen z toho, co máš k utracení; co jsi našel, ti v záznamech zůstane.", "Kolik vás tu v táboře vlastně je? Ptám se jen kvůli zásobám."])
```
- Ledge -> H1: gap 2, +2. H1 -> H2: gap 2, +1. H2 -> H3: gap 3, +1 (spikes below). H3 -> H4: gap 2 +, -2. H4 spring (col 32) or jump -> walkway h6 (gap 2, +2).
- Pits between safe houses are 4-5 deep (climb out); spikes only under the longer gaps.

### c1_b02 — camp square
```
   0123456789012345678901234567890123456789
10 ....................RRRRRR...WWWWWWWWWWW
 9 ....................RRRR........w.....w.
 8 ..................RRRRRRRR......w.....w.
 7 .@.p............RRRRRRRRRRRR....w.....w.
 6 WWWW.............tttttttttt.....w.....w.
 5 ZZZZ......tttt...tottttttot.ttttw.....w.
 4 ZZZZWW....tttt...zbzzzzzzzz.ttttw.....w.
 3 ZZZZZZ.xl..WW..f.tttdt2tttt..WW.wf.l.yw.
 2 ZZZZZZ__________________________________
 1 ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ
```
```props
2 dialogue_pages = Array[String](["Tak ty jsi Robin. Vím, proč tu jsi. Tvoje sestra Nela sjela se směnou 3 do dolů a korporace celou směnu odepsala. Žádné pátrání, žádná jména.", "Rozhlédni se — vrty korporace vysávají gravitační krystaly z jádra planety a země praská.", "Smallville, vesnice na svahu nad námi, umírá jako první. Studny jsou otrávené a korporátní stráže vyhánějí poslední rodiny.", "Nad vesnicí, výš na hoře, leží Parní město, sídlo korporace. Odtud vrtají do nitra hory až k jádru planety. Když zničíme jejich reaktor, těžba skončí.", "Brann ti v ošetřovně doplní síly. Pak se hlas na hlídkové věži."])
2 repeat_dialogue_pages = Array[String](["Hlídková věž je na konci tábora. Dej vědět, co vidíš."])
```
- Breather. Walk-in from the walkway (h6), two steps down to the square (h2), stalls 1 high, meeting-hall tent with Mira.

### c1_b02b — over the camp roofs
```
   012345678901234567890123456789012345678901234567890123456789
10 ............................................................
 9 ............................................................
 8 ............................................................
 7 ............................................................
 6 ............................................................
 5 ............................................................
 4 ............f....==.....==..................................
 3 ...........RR................V..G........................f..
 2 ..........RRRR......WW.....RRRRRRRR....................RRRR.
 1 .@l......RRRRRR^^^^^WW^^^^^RRRRRRRR^^^.@.....l.a..H...RRRRRR
 0 ZZZZZZ...ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ...ZZZZZZZZZZZZZZZZ
```
- Second way b02 -> b04 over the roofs: from the house roof through the hole in the ceiling, down behind the boiler alley. Birds, open sky.

### c1_b03 — boiler alley
```
   01234567890123456789
10 WWWWWWWWWWWWWWWWRRRR
 9 ..w.......w.....RRRR
 8 ..w.......w......kkR
 7 ..w..qS...w.....l.CR
 6 ..w.RRR...w......WWW
 5 ..w.www...w.........
 4 ..w.wob...w.........
 3 .@w.www.V.WW..Vx.yp.
 2 ____________________
 1 ZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZ
```
```props
S direction = Vector2(1, 0)
V idle_time = 1.4
V2 offset = 0.7
```
- Vents cols 8, 14: 1 s blast / 1 s idle, 0.5 s hiss; 1 HP, not deadly. Crate refuge cols 10-11 between them.
- Crystal: double jump from the floor -> roof cols 4-6 (h6) -> sideways spring at col 6 flings right across 10 tiles to the nook cols 17-19 (h6).

### c1_b04 — freight yard
```
   0123456789012345678901234567890123456789
10 R...WWWWWWWWWWWWWWWW....................
 9 R.....w.........w.......................
 8 R.....w.........w.......................
 7 R.....w.........w......a.l..............
 6 W.....w.........w.....WWWW..............
 5 ......w.........w......w.w..............
 4 ......w.........w......w.w.==...V.......
 3 .@y...w.........wf.Sx..w.w....~~~~....l.
 2 ____~~~~~...~~~~~____..w.w...........___
 1 ZZZZZZZZZ.x.ZZZZZZZZZ..w.w.^^^^^^^^^^ZZZ
 0 ZZZZZZZZZ%%%ZZZZZZZZZ%%%%%%%%%%%%%%%%ZZZ
```
```props
~1 speed = 60.0
~2 speed = 90.0
~3 speed = -90.0
```
- Belts (row-major): ~1 = high belt cols 30-33 (+60, carries toward the spike gap), ~2 = cols 4-8 (+90), ~3 = cols 12-16 (-90, pushes back toward the safe pit).
- Spring (col 19) -> plank platform h6 cols 22-25. Platform -> grate (cols 27-28, h4): gap 1, -2. Grate -> belt h3: gap 1. Vent on the belt (col 32). Belt -> ledge: gap 3 over spikes, -1.

### c1_b05 — infirmary
```
   01234567890123456789
10 ...RRRRRRRRRRR......
 9 RRRRRRRRRRRRRRRRR...
 8 WFFFwwwowbwwwwww....
 7 WcFFwwwwwwwwwwww....
 6 WWWWWWWWWWwwwwww....
 5 ..wwwwwwwwwwwwwww...
 4 ..wwwwwowwwwwwwww...
 3 .@www3wwHwwWWwwfdyx.
 2 ____________________
 1 ZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZ
```
```props
3 dialogue_pages = Array[String](["Hasák od Otise? Ten starý blázen ti dal svůj nejlepší kus. Opatruj ho.", "Vezmi si lékárničku. A drž se dál od fialových prasklin — co vyroste z nákazy, řeže jako sklo."])
3 repeat_dialogue_pages = Array[String](["Drž se. A Nelu přiveď domů."])
```
- Breather: Brann + health pack on the ground floor. Attic: hop the crate (cols 11-12, h3), then jump + DJ (need 3 more, have 5.5) onto the loft h6; the loft's left end (cols 1-3, h7-h8) is fake wall that looks like the rest; the crystal `c` hides inside.

### c1_b06 — watchtower climb
```
   01234567890123456789
21 ....................
20 ....z...............
19 ....z...............
18 ....z.......a.!.fl..
17 ....z....WWWWWWWWWWW
16 ....z....ZZZZZZZZZZZ
15 ....z....ZZZZZZZZZZZ
14 ....z..wwww......ZZZ
13 ....z..wwww.......<Z
12 ...SzV.wwww.......<Z
11 ..WWWWWwwww.......<Z
10 ..w...wwwww.......<Z
 9 ..w...wwwww==.....<Z
 8 ..w...wwobw.......<Z
 7 ..w...wwwww.......<Z
 6 ..w...wwwww.......<Z
 5 ..w...wwwww........Z
 4 ..w...wwwww........Z
 3 ..@.....S..........Z
 2 ____...___.........F
 1 ZZZZ^^^ZZZ^^^^^^^^.F
 0 ZZZZ%%%ZZZ%%%%%%%%ZZ
```
```props
! speaker_name = "Hlídková věž"
! dialogue_pages = Array[String](["Na obzoru se zvedá prach. Kolona korporátních strojů míří přímo k táboru!", "Stráže už jsou u brány. Někdo nás prozradil..."])
```
- Ledge -> pillar: gap 3. S1 (h2, col 8): 7.6 + DJ = 10.1 -> grate h9 cols 11-12, 3 right. Grate -> ledge L2 (h11, cols 2-6): gap 4, +2, within 0.5 s.
- L2: vent col 5 between the landing (col 6) and S2 (col 3): cross in the idle window. S2: 16.6 + DJ, capped 18.9 -> tower top h17 (cols 9-19), 5.5 right. Open sky on the left, spiked wall on the right: no free climbing.
- Exit labels 18-20 at col 19 = c1_c01's left opening rows 7-9.
- Big crystal: the spike row stops one tile short of the right wall (col 18 is safe) and the wall there (col 19, h1-h2) is fake. It leads to `c1_b06h`.

### c1_b06h — smugglers' cellar (big crystal)
```
   01234567890123456789
10 ZZZZZZZZZZZZZZZZZZZZ
 9 ZzCzzzzzzvzzzzzzzz<Z
 8 Zzzzzzzzzzzzzzzzzz<Z
 7 Zzzzzlz^zzz^zzlzzz<Z
 6 Z>zz<ZZZZZZZZZZzzz<Z
 5 Z>zz<ZZZZZZZZvvzzz<Z
 4 Zzzzzzzzzzzzzzzzzz<Z
 3 Zzzzzzzzzzzzzzzzzz<Z
 2 zzzzzzzzzzzzzzzzzzzZ
 1 z@zlzzz==zzz==zzzSzZ
 0 ZZZZ^^^^^^^^^^^^ZZZZ
```
```props
C variant = 3
C message = Array[String](["Zkouška, zkouška. Tady Nela, směna 3. Rusty tvrdí, že si velké krystaly pamatují hlas.", "Robin, až se vrátím, pustím ti to k večeři. Nesměj se."])
```
- Loop: two grates over the spikes, spring (col 17) up to the upper deck, back left over the spikes on the deck without touching the ones on the ceiling, then leap at the crystal hanging over the hole (cols 2-3) and fall home to the entry. The hole's sides are spiked, so nobody climbs up it from below.

### c1_c01 — the raid begins
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ........................................
 8 .............WWW............WWW.........
 7 .@!a.........wO.............wO..........
 6 WWWW...x.....w..............w...........
 5 ZZZZ..RRRR..hw..yh.........hw...........
 4 ZZZZ..ZZZZ..RRRRRR.==.hx...RRRR.........
 3 ZZZZ..ZZoZ..ZZZZZZ....RRR..ZZZZ...l.ph..
 2 ZZZZ..ZZZZ..ZZbZZZ....ZZZ..ZbZZ.._______
 1 ZZZZ..ZZZZ..ZZZZZZ^^^^ZZZ^^ZZZZ^^ZZZZZZZ
 0 Z%%%%%ZZZZ%%ZZZZZZ%%%%ZZZ%%ZZZZ%%ZZZZZZZ
```
```props
decor burning = true
! portrait_texture = "res://assets/npc/mira_portrait.png"
room checkpoint = true
! speaker_name = "Mira (vysílačka)"
! dialogue_pages = Array[String](["Robin! Prorazili bránu. Nečekej na nás — utíkej po střechách k cestě do Smallville!"])
```
- Debris O (cols 14, 29): hangs under a burnt beam above open roof; walk on, it falls behind you. Fire gaps = spikes (2-4 wide, grate cols 19-20 over the widest).
- Ledge -> roof A: gap 2, -1. A -> B: gap 2, -1. B -> grate: gap 1; grate -> C: gap 1, -1. C -> D: gap 2, +1. D -> ground: gap 2, -2.

### c1_c02 — the turret square
```
   01234567890123456789
10 WWWWWWWW...WWWWWWWWW
 9 ..w..........w......
 8 ..w..........w...T..
 7 ..w..........w..BBBB
 6 ..w......S...w......
 5 ..w.....WW......zzz.
 4 ..w.WW..ZZ....WWbbb.
 3 .@wyZZxhZZ.GhxZZzzz.
 2 ________________..._
 1 ZZZZZZZZZZZZZZZZ...Z
 0 ZZZZZZZZZZZZZZZZ...Z
```
```props
decor burning = true
```
- Turret on the gantry arm (cols 16-18, h7): bolts need line of sight; cover = crate A (h4), pillar B (h5), crate E (h4). Guard patrols cols 10-13 between B and E.
- Branch up: spring on pillar B (col 9, h5) -> 5.6 + DJ through the ceiling hole cols 8-10 into c1_c02b (its floor top = h11 here).

### c1_c02b — burning attic (side gauntlet)
```
   01234567890123456789
10 ....RRRRR......RRR..
 9 ..RRRR..........RRR.
 8 .RR............WWWRR
 7 ZZ..............O.ZZ
 6 Z..................Z
 5 z.................CZ
 4 z.................WW
 3 Z.................ZZ
 2 ZZ.............==.ZZ
 1 ZZxy..@.....x.^^^^ZZ
 0 Z_______...___%%%%%Z
```
```props
decor burning = true
```
- Floor hole cols 8-10 = c1_c02's ceiling hole; falling back through it is the way home. Landing cols 5-7 (@ col 6).
- Hole (3) -> floor -> grate cols 15-16 (h2, gap 1, +2) over fire spikes; the debris O drops after ~0.85 s, keep moving. Grate -> crystal plank (h4, cols 18-19): gap 1, +2, inside 0.5 s.

### c1_c02c — cellars under the fire
```
   012345678901234567890123456789012345678901234567890123456789
10 ZZZZZZZZZZZZZZZZ...ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ...ZZZZ
 9 ZZkkZZZZZkkkkkkkkkkkkkZZZZkkkkkkkZZkkkOkkkkkOkkkkkkkkkkZZZZZ
 8 ZkkkkkkkWkkkkkkkkkkkkkkWkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkZZZ
 7 ZkkkkkkkwkkkkkkkkkkkkkkwkkkkkkkkkwkkkkkkkkkkkkkkkkSkkkkkkkkZ
 6 ZkkkkkkkwkkkbkkkkbkkkkkwkkkkkkkkkwkkkbkkkkbkkkkkWWWkkkkkkkkZ
 5 ZkkwwwwkwkkkkkkkkkkkkkkwkkkkkWWWkwkkkkkkkkkkkkkkWWWkkkkkkkkZ
 4 ZkkwbbwkwkkkkkkkkkkkkkWWkkkkkWWWkwkkkkkkkkkkkWWkWWWkkkkkkkZZ
 3 ZkkHkklkwkkkkkkkk@kkkkWWkkVkkWWWkwkkGkkkkkl@kWWkWWWkkkkkkZZZ
 2 ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ~~~~~~~~~ZZZZZZZZZZZZZZZZZZ
 1 ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ
```
- Second way c02 -> c03: fall (or jump) into the hole in the street and walk under the burning scaffolds.

### c1_c03 — collapsing scaffolds
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ...................WWW..................
 8 ....................O.....h..G.h........
 7 ....................w.....WWWWWW........
 6 ....................w......w...w........
 5 ....................w.hS...w...w........
 4 .......h.G..h......WWWWW...w...w........
 3 .@yl...WWWWWW..==...w.w....w...w.....xp.
 2 _____...w..w........w.w....w...w....____
 1 ZZZZZ^^^^^^^^^^^^^^^^^^^^^^^^^^^Z...ZZZZ
 0 ZZZZZ%%%%%%%%%%%%%%%%%%%%%%%%%%%Z...ZZZZ
```
```props
decor burning = true
```
- Ledge -> scaffold 1 (h3, guard): gap 2, +1. Scaffold -> grate cols 15-16: gap 2. Grate -> scaffold 2 (h4): gap 2, +1; debris O over cols 19-21.
- Spring (col 23): 4+5.6, capped 7.9 -> high scaffold h7 (guard), 3 right. High scaffold -> ground ledge: gap 3, -5.

### c1_c04 — ashes (miniboss arena: Kapitán hlídky)
```
   01234567890123456789
10 ....|..............Z
 9 ....|..............Z
 8 ....|..............Z
 7 ....|.WWW.....WWW..Z
 6 ....|.qqqqqqqqqqq..Z
 5 ....|.qqqqqqqqqqq..|
 4 ....|.qbqqkqqqbqq..|
 3 .@3H|.qqqq9qqqqyax.|
 2 ____________________
 1 ZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZ
```
```props
decor burning = true
3 dialogue_pages = Array[String](["Tábor je ztracený... ale lidi stihli utéct do skal.", "Jenže v síni za mnou čeká Kapitán hlídky. Štít drží jen vepředu: přeskoč ho a vraž mu hasák do zad.", "A když se rozběhne a narazí do zdi, je chvíli omráčený. Pak ho klidně mlať, i shora.", "Pak jdi do Smallville. Starostka Elda ví, kudy do Parního města. Řekni jí, že tě posílá odboj."])
3 repeat_dialogue_pages = Array[String](["Štít má jen vepředu. Do zad, nebo když narazí do zdi!"])
```
- Breather in the ashes, then the c1 miniboss: Brann + health pack by the entry (`@` col 1), arena gates `|` at col 4 (floor to ceiling) and col 19 (the right exit, rows 3-5). Crossing past col 5 closes both; beating the Captain opens them for good (flag `boss_c1`, +5 crystals).
- Arena cols 5-18 (14 tiles), floor h2, ceiling row 10: lunges cross it in under a second, so jump over (3 tiles is enough) or get onto the plank ledges (cols 6-8 and 14-16, top row 7: climb the gate / right wall, or a double jump right at the apex).
- The planks sit one row higher than at first (2026-12-05): at row 6 a jump under them hit its head at y 89, below the Captain's helmet (hitbox from y 96), so Brann's "jump over him" only worked in the middle; now a plain jump clears him everywhere.

### c1_c05 — escape over the roofs
```
   012345678901234567890123456789012345678901234567890123456789
10 Z...........................................................
 9 Z..........................WWW..............................
 8 Z..........................wO...h.......a......hC...........
 7 Z..........................w....WWW....WWW....WWW.........T.
 6 Z..........................h..S..w......w......w..G.x.....ZZ
 5 ....................G.h...RRRRR..w...hV.w......wRRRRRR....ZZ
 4 .......haV........RRRRR...ZZZZZ..w.RRRRRRR...==wZZZZZZ....ZZ
 3 .@y.l..RRRRR...==.ZZZZZ...ZZoZZ..w.ZZZZZZZ.....wZZoZZZ.lE.ZZ
 2 _____..ZZZoZ......ZZbZZ...ZZZZZ..w.ZZZbZZZ.....wZZZZZZ_____Z
 1 ZZZZZ..ZZZZZ^^^^^^ZZZZZ^^^ZZZZZ^^^^ZZZZZZZ^^^^^^ZZZZZZZZZZZZ
 0 ZZZZZ%%ZZZZZ%%%%%%ZZZZZ%%%ZZZZZ%%%%ZZZZZZZ%%%%%%ZZZZZZZZZZZZ
```
```props
decor burning = true
E next_level = "res://levels/c2/chapter2.tscn"
E stage_title = "KAPITOLA 1: ZÁKLADNA ODBOJE"
E stage_index = 1
E max_stage_crystals = 7
```
- Main: ledge -> H1 (h3, vent) gap 2; -> grate (gap 3) -> H2 (h4, guard) gap 1; -> H3 (h5, debris) gap 3; -> H4 (h4, vent) gap 4; -> grate (gap 3) -> H5 (h5, guard) gap 1; drop to the cliff road, turret on the pole, E at the end.
- Crystal: spring on H3 (col 30) or jump -> high planks h7 cols 32-34 / 39-41 / 46-48 (gaps 4, 3-wide landings), crystal at col 48.

**Open item:** check which RespawnPoint a06 uses when the player falls back in from a07. If needed, add one on the h11 ledge.
