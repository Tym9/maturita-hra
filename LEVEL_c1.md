# LEVEL c1 — Outpost (Základna odboje)

After the surface prologue the hero (Robin) reaches the resistance outpost: a camp of DIY houses from scrap metal and planks, tarps, antennas, string lights and teal banners, hidden in a blighted ravine. Section a crosses its scrap wall, b is the camp itself, c is the corp raid that burns it and sends the hero on to Smallville.

- **Kit:** run, jump, double jump (DJ), wall climb/jump. Wrench from the chest in a03 (melee only). No dash, no hook.
- **New here:** springs (a01), guards (a03), steam vents (b03), falling debris (c01), steam turret (c02), conveyor (c02c).
- **Shortened (2026-12-26, user request):** 23 → 18 rooms, everything but the wall tower and the watchtower is one or two screens wide. Natural rock and real pits instead of floating planks over spike carpets; one idea per room.
- **Open air (2026-12-23):** the outpost lies outdoors, so no room has a frame: no solid top row or full side wall just to close it; edges without a neighbour are invisible walls (LEVEL_DESIGN §5). Every plank, beam and catwalk stands on something (timber legs `w`). Only cellars and the arena wall are closed.
- **Look:** walls/floors `Z` scrap, `W` planks, `j` natural rock with a dead-grass top, `%` blight soil; houses = back facades `w z o b d t` with solid `R` roofs and `W` floors; decor `l f a` in the camp, damage `y x p` everywhere. Every room shows the damage (blight, dead trees, pylons, boarded windows).
- **Rules:** LEVEL_DESIGN §1–2, §5, ASCII format §6. Crystals: 7, route types never repeat back to back.

## Dialogue (place via props, text verbatim)

- **a01** `!` speaker_name `"Základna odboje"`, dialogue_pages `Array[String](["Stezka z hor končí na dně rokle. Za skalní hradbou z rezavého plechu bliká pár lamp — tady někde se skrývá odboj.", "Půda pod nohama je popraskaná a v puklinách fialově žhne krystalová nákaza."])`
- **a03** `X` initial_items `Array[String](["wrench", "health_pack"])`
- **b01** `1` Otis dialogue_pages `Array[String](["Robin! Povrch máš za sebou. Vítej na Základně — poslední místo, kam korporace ještě nedosáhla.", "Ten hasák z kůlny se ti bude hodit. Seknutím [LMB / F] rozbiješ hodinový strojek každé stráže.", "Velitelka Mira tě čeká na náměstí za branou."])`, repeat_dialogue_pages `Array[String](["Mira je na náměstí. Jdi dál do tábora."])`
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
c1_a03 1 0
c1_a05 3 0
c1_a07 4 -1
c1_b01 5 -1
c1_b02 6 -1
c1_b02b 7 -2
c1_b03 7 -1
c1_b05 8 -1
c1_b06 9 -2
c1_b06h 10 -1
c1_c01 10 -2
c1_c02 12 -2
c1_c02b 12 -3
c1_c02c 12 -1
c1_c03 13 -2
c1_c04 14 -2
c1_c05 15 -2
```

## Rooms

| id | size | from → to | challenge | crystal | CP |
|---|---|---|---|---|---|
| c1_a01 | 1×1 | start (L) → a03 (R) | **Spring** intro at the scrap wall; the hollow before it is safe | — | ✔ |
| c1_a03 | 2×1 | a01 (L) → a05 (R) | Wrench in the shed, first **guard** in a safe sunken yard, then the first level pad: a two-tile rock in the spikes carries the spring | **Skill**: over the spikes, late DJ, climb the wall | — |
| c1_a05 | 1×1 | a03 (L) → a07 (R) | Torn catwalk over the ravine: one grate, then a guard on a two-tile post | **Secret**: hollow scrap box over the gate | — |
| c1_a07 | 1×2 | a05 (L bottom) → b01 (R top) | Wall tower: spring onto a hanging rock (guard), one committed double jump to a gate with a spiked face | **Key/backtrack**: key on the left shelf, cage on the roof | — |
| c1_b01 | 1×1 | a07 (L) → b02 (R) | Breather: Otis, Kvido | — | ✔ |
| c1_b02 | 1×1 | b01 (L) → b03 (R) | Breather: Mira's briefing at the tent | — | — |
| c1_b02b | 2×1 | b03 (ceiling) → b05 (roof hole) | Second way over the camp roofs: guard, grates, spikes between the houses | — | — |
| c1_b03 | 1×1 | b02 (L) → b05 (R), b02b (up) | **Steam vents**: a safe one first, then one on a two-tile boiler level with the spikes | **Trick**: sideways spring into the loft | — |
| c1_b05 | 1×1 | b03 (L) → b06 (R) | Breather: Brann, health pack | **Secret**: fake wall in the loft | — |
| c1_b06 | 1×2 | b05 (L bottom) → c01 (R top) | Watchtower: springs, a three-tile vent floor, every edge barbed, lookout event | big crystal behind the fake wall (`c1_b06h`) | — |
| c1_c01 | 2×1 | b06 (L) → c02 (R) | The raid: **falling debris** over a safe roof, then a barbed two-tile chimney and a collapsing roof over the ravine | — | ✔ |
| c1_c02 | 1×1 | c01 (L) → c03 (R), c02b (up), c02c (down) | **Steam turret** sees the square: two jumps under fire over burning spikes | — | — |
| c1_c02b | 1×1 | c02 ↔ c02 | Burning attic: debris, grate, spikes | **Side gauntlet** | — |
| c1_c02c | 2×1 | c02 (hole) → c03 (up) | Cellars: **conveyor** with a guard, vent, spring; health pack in the store | — | — |
| c1_c03 | 1×1 | c02 (L) → c04 (R) | Two scaffolds, two guards (one owns a two-tile landing), debris; the gap drops into the cellars | — | — |
| c1_c04 | 1×1 | c03 (L) → c05 (R) | Brann, then the **miniboss Kapitán hlídky** (`9`) in the burnt hall, arena gates `|` | — | — |
| c1_c05 | 2×1 | c04 (L) → E (R) | Finale over the roofs, no floor, barbed eaves: vent, guard, debris, one long leap to a grate | **Skill**: high planks and one long jump | — |

Enemies: guards a03, a05, a07, b02b, c02, c02c, c03 ×2, c05 = 9; turret c02.

## Sketches

### c1_a01 — the scrap wall
```
   01234567890123456789
10 jjj.................
 9 jj..................
 8 jj............a.....
 7 j............ZZZ....
 6 j............ZZZ....
 5 ............ZZZZZ...
 4 ............ZZZZZ.l.
 3 .@.!y.....S.ZZZZZZjj
 2 jjjjj...jjjjjjjjjjjj
 1 jjjjj.x.jjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
room checkpoint = true
! speaker_name = "Základna odboje"
! dialogue_pages = Array[String](["Stezka z hor končí na dně rokle. Za skalní hradbou z rezavého plechu bliká pár lamp — tady někde se skrývá odboj.", "Půda pod nohama je popraskaná a v puklinách fialově žhne krystalová nákaza."])
```
- **Spring** intro: the scrap wall is too tall to jump, the spring stands on the walking line right in front of it. The hollow is safe.

### c1_a03 — the armorer's shed
```
   0123456789012345678901234567890123456789
10 ........................................
 9 .......a................................
 8 .....RRRRRR.............................
 7 ....RRRRRRRR............................
 6 .....wwowww..........................l..
 5 .....wwwwww.......................Cjjjjj
 4 .@...wXwwdw.l................S.....jjjjj
 3 jjjjjjjjjjjjj..........jj^^^jj^^^^^jjjjj
 2 jjjjjjjjjjjjjj........jjj%%%jj%%%%%jjjjj
 1 jjjjjjjjjjjjjj..x..G..jjj%%%jj%%%%%jjjjj
 0 jjjjjjjjjjjjjjjjjjjjjjjjj%%%jj%%%%%jjjjj
```
```props
X initial_items = Array[String](["wrench", "health_pack"])
```
- Wrench in the shed, then the first **guard** in a sunken yard with nothing deadly: hop it, stomp it or hit it.
- First precise landing: a two-tile rock level with the spikes carries the spring that throws you to the ledge h5. Crystal: just above the spikes by the far wall; fall toward it, double jump late, climb the wall.

### c1_a05 — the torn catwalk
```
   01234567890123456789
10 ................FFFZ
 9 ................FFcZ
 8 ...............ZZZZZ
 7 ...............zzzz.
 6 .@y............zzzz.
 5 jjj....==......zzzz.
 4 jjj....z....G..zzzlz
 3 jj.....z...BB...jjjj
 2 jj.....z...z....jjjj
 1 jj.....z...z....jjjj
 0 j......z...z.....jjj
```
- Over the ravine, no floor: four tiles to a grate that will not hold, then a two-tile brass post with a guard on it. Stomping him is the bounce that carries you to the gate.
- Secret: the scrap box over the gate is hollow (`F` + `c`).

### c1_a07 — the wall tower
```
   01234567890123456789
21 ................BBBB
20 ................L.CB
19 ................L..B
18 jjj.............L..B
17 jjjj...........BBBBB
16 jjjjK............z.z
15 jjjjjj...........z.z
14 jjjjj............zlz
13 jjjj...........WWWWW
12 jjj...........<ZZZZZ
11 jjj.....G.....<ZZZZZ
10 jj...jjjjj.....<ZZZZ
 9 jj...jjjjj.....<ZZZZ
 8 j.....jjj......<ZZZZ
 7 j......j.......<ZZZZ
 6 ................ZZZZ
 5 ................ZZZZ
 4 .@..S.........p.ZZZZ
 3 jjjjjjj.....jjjjjjjj
 2 jjjjjj.......jjjjjjj
 1 jjjjj........jjjjjjj
 0 jjjjj.........jjjjjj
```
- Spring past the hanging rock onto its back (guard), then one committed double jump to the tower gate h13: the tower face is spiked, so a short jump cannot be saved by climbing.
- Key/backtrack: key on the rock shelf on the left (climb), cage on the tower roof over the gate.

### c1_b01 — the camp gate
```
   01234567890123456789
10 jjjj................
 9 jjj.................
 8 jj..........a.......
 7 ..........RRRRR.....
 6 .........RRRRRRR....
 5 ..........wwwww.....
 4 ....1.l...wowbw.....
 3 .@..jjjj..wwdww$..f.
 2 jjjjjjjjjjjjjjjjjjjj
 1 jjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
room checkpoint = true
1 dialogue_pages = Array[String](["Robin! Povrch máš za sebou. Vítej na Základně — poslední místo, kam korporace ještě nedosáhla.", "Ten hasák z kůlny se ti bude hodit. Seknutím [LMB / F] rozbiješ hodinový strojek každé stráže.", "Velitelka Mira tě čeká na náměstí za branou."])
1 repeat_dialogue_pages = Array[String](["Mira je na náměstí. Jdi dál do tábora."])
$ dialogue_pages = Array[String](["Hej, ty z odboje! Jsem Kvido, potulný kramář. Kam jdeš ty, tam už obvykle stojím já.", "Za krystaly ti prodám lékárničku. Platíš jen z toho, co máš k utracení; co jsi našel, ti v záznamech zůstane.", "Kolik vás tu v táboře vlastně je? Ptám se jen kvůli zásobám."])
```
- Breather: Otis on the rock step, Kvido's stall by the first house.

### c1_b02 — Mira's tent
```
   01234567890123456789
10 ....................
 9 ......RRRRRRRR......
 8 ....RRRRRRRRRRRR....
 7 ...RRRRRRRRRRRRRR...
 6 ....tttttttttttt....
 5 ....totttttttott....
 4 ....tttttttttttt....
 3 .@f.tttwd2wdtttt.l..
 2 jjjjjjjjjjjjjjjjjjjj
 1 jjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
2 dialogue_pages = Array[String](["Tak ty jsi Robin. Vím, proč tu jsi. Tvoje sestra Nela sjela se směnou 3 do dolů a korporace celou směnu odepsala. Žádné pátrání, žádná jména.", "Rozhlédni se — vrty korporace vysávají gravitační krystaly z jádra planety a země praská.", "Smallville, vesnice na svahu nad námi, umírá jako první. Studny jsou otrávené a korporátní stráže vyhánějí poslední rodiny.", "Nad vesnicí, výš na hoře, leží Parní město, sídlo korporace. Odtud vrtají do nitra hory až k jádru planety. Když zničíme jejich reaktor, těžba skončí.", "Brann ti v ošetřovně doplní síly. Pak se hlas na hlídkové věži."])
2 repeat_dialogue_pages = Array[String](["Hlídková věž je na konci tábora. Dej vědět, co vidíš."])
```
- Breather. One landmark: the meeting tent; the briefing stands in the middle of the way.

### c1_b02b — over the camp roofs
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ........................................
 8 ........................................
 7 .....................RRRR...............
 6 ..........a.........RRRRRR..............
 5 .........RRRR.......wwwwww.G............
 4 ........RRRRRR.==...RRRRRRRRRR...==.....
 3 ........wwowww......ZZZZoZZZZZ..........
 2 ........wwwwww......ZZZZZZZZZZ.....f....
 1 ......@.RRRRRR^^^^^^ZZbZZZZZZZ^^^^RR....
 0 RR....ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ....
```
- Second way b03 -> b05 over the roofs: up from the boiler house roof through the gap in the ceiling, down behind the infirmary.

### c1_b03 — boiler alley
```
   01234567890123456789
10 ...............RRRRR
 9 ................kkkR
 8 ................kkCR
 7 ........S.......kkkR
 6 ......RRRRR.....WWWW
 5 ......wwwww.....z..z
 4 ...WW.wbwow..V..z..z
 3 .@.WW.wVww^^^&&^.zlz
 2 jjjjjjjjjj%%%&&%jjjj
 1 jjjjjjjjjj%%%&&%jjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
S direction = Vector2(1, 0)
V idle_time = 1.4
V2 offset = 0.7
```
- **Steam vents**: the first one stands in the house on solid floor and costs only health; the second sits on a two-tile boiler level with the spikes, so you land on its cold half or wait for the pause.
- Split: crate -> boiler house roof -> up through the gap over it to `c1_b02b`.
- Crystal (trick): the sideways spring on the roof flings you across into the loft.

### c1_b05 — infirmary
```
   01234567890123456789
10 ...RRRRRRRRRR.......
 9 ..RRRRRRRRRRRRR.....
 8 ....wwwowbwFFFW.....
 7 ....wwwwwwwFFcW.....
 6 ....wwwWWWWWWWW.....
 5 ....wwwwwwwwwww.....
 4 ....wowwwwwwoww.....
 3 .@..wwd3Hwwwwwwy.fl.
 2 jjjjjjjjjjjjjjjjjjjj
 1 jjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
3 dialogue_pages = Array[String](["Hasák od Otise? Ten starý blázen ti dal svůj nejlepší kus. Opatruj ho.", "Vezmi si lékárničku. A drž se dál od fialových prasklin — co vyroste z nákazy, řeže jako sklo."])
3 repeat_dialogue_pages = Array[String](["Drž se. A Nelu přiveď domů."])
```
- Breather: Brann and the health pack. The loft's right end is fake wall with the crystal. The roof way drops in on the right.

### c1_b06 — the watchtower
```
   01234567890123456789
21 ...........RRRRRR...
20 ..........RRRRRRRR..
19 ...........w....w...
18 ...........w.!..w.l.
17 .........<WWWWWWWWWW
16 .........<ZZ..zZZZZZ
15 ..........z...z.ZZZZ
14 jj........z...z..ZZZ
13 jjj.......z...z..<ZZ
12 jjj.S.....z...z..<ZZ
11 jjjjjj>...z...z..<ZZ
10 jjjjj>....zV..z..<ZZ
 9 jjjj>.....<WWW...<ZZ
 8 jjjj>.....z...z..<ZZ
 7 jjj.......z...z..<ZZ
 6 ..........z...z...ZZ
 5 ..........z...z...ZZ
 4 ..........z...z....Z
 3 .@.y...S..z...z....Z
 2 jjjjj^^jj.z...z....F
 1 jjjjj%%jj^^^^^^^^^.F
 0 jjjjjjjjjjjjjjjjjjZZ
```
```props
! speaker_name = "Hlídková věž"
! dialogue_pages = Array[String](["Na obzoru se zvedá prach. Kolona korporátních strojů míří přímo k táboru!", "Stráže už jsou u brány. Někdo nás prozradil..."])
```
- Two springs, one three-tile floor with a vent, one rock ledge; every edge you jump at is spiked, so you land on top or not at all. The lookout waits under the tower roof.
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
 9 ..............................WWW.......
 8 ...............WWW............wOw.......
 7 .@!.a..........wO.............w.w.......
 6 jjjjj.....h....w......<&&>..<RRRRR......
 5 jjjjj....RRRRRRRRR....<&&>..<ZZZZZ...l..
 4 jjjjjj...ZZoZZbZZZ.....&&....ZZbZZ..jjjj
 3 jjjjjjj..ZZZZZZZZZ.....&&....ZZZZZ..jjjj
 2 jjjjjjj^^ZZZZZdZZZ.....&&....ZZZZZ..jjjj
 1 jjjjjjjjjjjjjjjjjj.....&&....ZZZZZ...jjj
 0 jjjjjjjjjjjjjjjjj......&&....ZZZZZ...jjj
```
```props
decor burning = true
! portrait_texture = "res://assets/npc/mira_portrait.png"
room checkpoint = true
! speaker_name = "Mira (vysílačka)"
! dialogue_pages = Array[String](["Robin! Prorazili bránu. Nečekej na nás — utíkej po střechách k cestě do Smallville!"])
```
- **Falling debris** over a safe roof first; then a barbed chimney two tiles wide, the next roof with barbed eaves and debris over it, and off it before it comes down. No floor under any of it.

### c1_c02 — the turret square
```
   01234567890123456789
10 ....................
 9 ....................
 8 ................T...
 7 ...............BBBBB
 6 ...............z....
 5 .@......S......z....
 4 jjj...<ZZ......z....
 3 jjj...<ZZ.....Gz.hl.
 2 jjj^^^^ZZ^....jjjjjj
 1 jjjjjjjjjj....jjjjjj
 0 jjjjjjjjjj....jjjjjj
```
```props
decor burning = true
```
- **Steam turret** on the gantry sees the whole square: two jumps under fire, over burning spikes to a two-tile block and over the torn street into the gantry's shadow.
- Splits: spring on the block up into `c1_c02b`, the hole in the street down into `c1_c02c`.

### c1_c02b — burning attic (side gauntlet)
```
   01234567890123456789
10 ....................
 9 ....................
 8 ..RRRR......WWWW....
 7 .RRRRRR.....wO..w...
 6 .wwwwww.....w...w.C.
 5 .wwbwww.....w...wWWW
 4 .wwwwww........==ZZZ
 3 .wwwwww.........wZZZ
 2 .wwwwww.....ZZZ..ZZZ
 1 .wl@wh.....hZZZ^^ZZZ
 0 ZZZZZZZ...ZZZZZZZZZZ
```
```props
decor burning = true
```
- Side gauntlet: over the hole, up the block while the debris falls, off the grate before it goes. Home = back through the hole.

### c1_c02c — cellars under the fire
```
   0123456789012345678901234567890123456789
10 jjjjjjjjjj....jjjjjjjjjjjjjjj....jjjjjjj
 9 jjjkkkjjj......jjjjjjkkjjjjjk....jjjjjjj
 8 jjkkkkkkkkkkkkkkkjjjjkkkkkkkk....kjjjjjj
 7 jjkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkjjjjj
 6 jkkkkkkkkkkkkkkkkkkkkkkkkkkkkSkkkkkkjjjj
 5 jkkwwwwkkkkkkkkkkkkkkkkkkkkkWWWkkkkkjjjj
 4 jkkwbbwkkkkkkkkjjkkkkkkkkjjkWWWkkkkkkjjj
 3 jkHkwlwk@kkkkkkjjjVkkkGkkjjkWWWkkkkkkjjj
 2 jjjjjjjjjjjjjjjjjjjj~~~~~jjjjjjjjjjjjjjj
 1 jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj
```
- Second way c02 -> c03: under the burning street, belt with a guard, spring up through the scaffolds. Health pack in the forgotten store on the left.

### c1_c03 — collapsing scaffolds
```
   01234567890123456789
10 ....................
 9 ...WWW..............
 8 ...wO...............
 7 ...w..........G.....
 6 ...w.........WW.....
 5 ...w.G.......ww.....
 4 ...WWWW......ww.....
 3 .@.w..w......ww..fl.
 2 jjjw..w......ww.jjjj
 1 jjj^^^^......ww^jjjj
 0 jjjjjjjj....jjjjjjjj
```
```props
decor burning = true
```
- Two scaffolds, two guards, debris over the first. The second one is two tiles wide and the guard owns it (no barbs here: the spring from the cellars throws you up right beside it): stomp him or knock him off first. The gap between them drops into the cellars, not into death.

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
 3 .@3.|.qqqq9qqqqyax.|
 2 ____________________
 1 ZZZZZZZZZZZZZZZZZZZZ
 0 ZZZZZZZZZZZZZZZZZZZZ
```
```props
decor burning = true
3 dialogue_pages = Array[String](["Tábor je ztracený... ale lidi stihli utéct do skal.", "Jenže v síni za mnou čeká Kapitán hlídky. Štít drží jen vepředu: přeskoč ho a vraž mu hasák do zad.", "A když se rozběhne a narazí do zdi, je chvíli omráčený. Pak ho klidně mlať, i shora.", "Pak jdi do Smallville. Starostka Elda ví, kudy do Parního města. Řekni jí, že tě posílá odboj."])
3 repeat_dialogue_pages = Array[String](["Štít má jen vepředu. Do zad, nebo když narazí do zdi!"])
```
- Breather in the ashes, then the c1 miniboss: Brann by the entry (`@` col 1), arena gates `|` at col 4 (floor to ceiling) and col 19 (the right exit, rows 3-5). Crossing past col 5 closes both; beating the Captain opens them for good (flag `boss_c1`, +5 crystals).
- Arena cols 5-18 (14 tiles), floor h2, ceiling row 10: lunges cross it in under a second, so jump over (3 tiles is enough) or get onto the plank ledges (cols 6-8 and 14-16, top row 7: climb the gate / right wall, or a double jump right at the apex).
- The planks sit one row higher than at first (2026-12-05): at row 6 a jump under them hit its head at y 89, below the Captain's helmet (hitbox from y 96), so Brann's "jump over him" only worked in the middle; now a plain jump clears him everywhere.

### c1_c05 — escape over the roofs
```
   0123456789012345678901234567890123456789
10 ........................................
 9 ........................WWW.............
 8 ........................wO..............
 7 ........................w..........C....
 6 .................h......w..WWW....WW....
 5 ..............<RRRR>..<RRRRw.w....w.....
 4 .....V....G...<ZZoZ>...ZZbZw.w....w.....
 3 .@.lRRR.<RRR>..ZZZZ....ZZZZw.w.==.w.l.E.
 2 jjjjZoZ.<ZZZ>..ZZbZ....ZZoZw.w.w..jjjjjj
 1 jjj.ZZZ..ZZZ...ZZZZ....ZZZZ....w...jjjjj
 0 jjj.ZZZ..ZZZ...ZZZZ....ZZZZ....w...jjjjj
```
```props
decor burning = true
E next_level = "res://levels/c2/chapter2.tscn"
E stage_title = "KAPITOLA 1: ZÁKLADNA ODBOJE"
E stage_index = 1
E max_stage_crystals = 7
```
- Finale: vent roof, guard roof, the burning roof two tiles higher, the roof under falling debris, one long leap to a grate and the cliff road. The eaves are barbed: you land on a roof or you fall. No floor, it burns behind you.
- Crystal: from the third roof up the high planks and one long jump.

