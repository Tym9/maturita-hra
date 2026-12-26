# LEVEL c2 — Smallville (the climb)

The mountain begins above the resistance ravine. Smallville clings to its lower slopes: terraced fields held up by dry-stone walls, half-timbered cottages stacked up the hillside (some cracked, roofs caved in, windows boarded), a church with a tall bell tower, cliffs above it. Violet blight crystals burst through terraces and streets, corp pylons and eviction notices everywhere. The corp drill bores under the village. The hero **climbs** — up the terraces, over and through the stacked houses, up the bell tower and the cliffs — and when the drill breaks through and the slope starts to slide, up the collapsing mountain trail toward Steam City, which glows in the smog far above.

- **Kit:** run, jump, double jump (DJ), wall climb/jump (8 s stamina), wrench. No dash, no hook.
- **New here:** crystal spikes (a03), drone (d02). Develops: grates (hay bales, crumbling roofs, beams), falling rocks (cliffs, chimneys), steam vents (chimneys), guards, turrets, springs (rare: a DIY hay-cart catapult at most).
- **Signature:** **the climb.** Travel is ↑ and →: rooms are entered from the bottom or the left and left through the top or the right. Wall climbing and wall jumps are the core verb, then roof-to-roof jumps and beams.
- **Precision pass (2026-12-26, after the playtest):** 14 rooms ask for an exact jump now (level pads, barbed lips, spiked chimneys: LEVEL_DESIGN "Precision"); ids, exits, dialogue and crystals unchanged.
- **Redrawn (2026-12-26, user request):** same rooms, exits, story and crystals, new shapes in the c4+ style: natural rock `j` with overhangs instead of stone slabs, open sky, houses cut open (back walls inside, solid roof and front wall) instead of solid plank blocks, `k` back rock in every cellar.
- **Look:** terraces and cliffs `j` natural rock (`#` only for dry-stone walls and gravestones), `%` blight soil; houses `W` planks, `R` roofs, `&` brick (chimneys, church), back facades `w q o b d` (`b` boarded often), `k` dark rock behind cliffs. Decor `y` dead trees, `x` blight crystals, `p` corp pylons, `l` lanterns (few, dim). Leave air `.` where the sky should show — the backdrop sinks as you climb (altitude), so high rooms are mostly sky. Every room shows the damage.
- **Rules:** LEVEL_DESIGN §1–2, §5, ASCII format §6. Crystals: 12, route types never repeat back to back.

## Celeste rules for this chapter (read before drawing)

- **One idea per room**, small rooms: mostly 1×1, climbs 1×2, one 1×3 (the bell tower). Death is cheap (respawn at the room entry in <1 s), so rooms may be tight and spiky — but the main path stays 2–3/5 and always readable.
- **Teach → test:** a new element first appears where failing is safe (a fall to the terrace below, not spikes); the next room adds stakes.
- **Climbing:** never require more than ~4 s of continuous wall climbing without a ledge to stand on (stamina 8 s); a 1×2 climb gets at least one rest ledge per screen. Falling in a climb room should usually drop you to an earlier ledge, not kill you — spikes and pits are the stakes in the 1×1 rooms.
- **Up-exits:** a top exit is an opening ≥3 tiles wide in the top row; the room above has a matching hole in its bottom row and a ledge with `@` right beside it (the game gives a small upward boost when you jump up through a room edge). Down-falls between rooms only where the room below exists.
- **No plain boxes (2026-12-23):** outdoors there is sky above and beside you; a cliff or a house closes a room, never a frame. Houses have pitched roofs and their own walls (`W`, `R`), caves an uneven ceiling.
- **Pits:** a floor opening with no room below kills (Celeste pits) — use them as stakes only in 1×1 rooms, never under a respawn.
- **Secrets must be invisible.** `F` fake wall cells are drawn with the same tile as the wall around them (the builder copies it), so: fill the whole secret pocket with `F` and put its crystal as `c` (hidden crystal = fake wall + crystal) — nothing of the pocket may show. Hint only with geometry (a ledge that leads into a wall, a dead-end shelf, a gap in a spike row, a lantern standing oddly), never with a different tile or a dark back tile.
- Other crystal types (skill detour, key, gauntlet, trick) stay visible from the main path, like Celeste strawberries.

## Dialogue (place via props, text verbatim)

- **a01** `!` speaker_name `"Úpatí hory"`, dialogue_pages `Array[String](["Stezka z rokle se zvedá do svahů hory. Na terasách nad námi leží Smallville — a ještě výš, schované ve smogu, Parní město korporace.", "Pole jsou šedá a mrtvá. Z prasklin v kamenných zídkách prorůstají fialové krystaly."])`
- **a07** `5` Tobi dialogue_pages `Array[String](["Ty nejsi od korporace? Uf... Táta říkal, ať nikomu neotvírám.", "Ulice jsou zavalené krystaly a hlídají je stráže. Nahoru se dostaneš jen po střechách!", "Babička Elda je úplně nahoře ve zvonici. Ta ví, kudy dál na horu."])`, repeat_dialogue_pages `Array[String](["Po střechách nahoru! A pozor na komíny, ty syčí."])`
- **b04** `!` speaker_name `"Vyhláška Korporace"`, dialogue_pages `Array[String](["Z rozhodnutí Korporace je oblast Smallville určena k těžbě.", "Obyvatelé mají tři dny na vystěhování. Neuposlechnutí bude potrestáno."])`
- **c03** `4` Elda dialogue_pages `Array[String](["Odboj tě posílá? Pak neseš špatné zprávy pozdě. Korporace dnes ráno spustila vrt přímo pod vesnicí.", "Do Parního města vede jen stará horská stezka nad zvonicí. Jestli se svah utrhne, zůstanou jen útesy.", "Lez, dítě. My ostatní... my to tu nějak vydržíme."])`, repeat_dialogue_pages `Array[String](["Stezka nad zvonicí. Lez!"])`
- **c06** `!` speaker_name `"Otřesy"`, dialogue_pages `Array[String](["Hora se otřese. Hluboko pod vesnicí řve korporátní vrták a celý svah se dává do pohybu."])`
- **d04** `5` Tobi dialogue_pages `Array[String](["Ty lezeš taky až sem? Znám zkratku, kudy chodí kozy... Jenže babička zůstala ve zvonici!", "Vrátím se pro ni. Ty lez dál a řekni odboji, že Smallville se nevzdá!"])`, repeat_dialogue_pages `Array[String](["Lez! Já se vrátím pro babičku."])`
- **d07** `E` next_level `"res://levels/c3/chapter3.tscn"`, stage_title `"KAPITOLA 2: SMALLVILLE"`, stage_index `2`, max_stage_crystals `12`
- **a01, b01, c01, d01**: `room checkpoint = true`

## Layout

Fixed positions (screens, top-left; y grows downward, so the climb goes to negative y). Don't move or resize rooms.

```layout
chapter res://levels/c2/chapter2.tscn
start_items wrench
c2_a01 0 0
c2_a02 2 -1
c2_a02b 3 -1
c2_a03 2 -2
c2_a04 3 -3
c2_a05 3 -4
c2_a06 5 -5
c2_a06b 6 -5
c2_a07 5 -6
c2_b01 6 -6
c2_b02 7 -8
c2_b03 8 -8
c2_b04 9 -8
c2_b05 9 -9
c2_b05b 10 -10
c2_b06 11 -10
c2_b07 11 -11
c2_c01 12 -11
c2_c02 13 -13
c2_c03 13 -14
c2_c04 14 -14
c2_c05 15 -15
c2_c05h 16 -15
c2_c06 15 -16
c2_d01 16 -16
c2_d02 18 -16
c2_d03 18 -18
c2_d03b 19 -17
c2_d04 19 -18
c2_d05 20 -19
c2_d06 20 -20
c2_d07 22 -20
```

## Rooms

Fixed section boundaries: **a07 → b01**, **b07 → c01** and **c06 → d01** all open at h1: row 0 solid across the edge, rows 1–4 open on both sides of the edge (rows 5+ may be wall). All other entries/exits are agreed inside a section. "floor hole" = you arrive by jumping up through the bottom row; "top" = you leave through the top row.

| id | size | from → to | challenge | elements | diff | crystal | CP |
|---|---|---|---|---|---|---|---|
| c2_a01 | 2×1 | start (L, h1) → a02 (R) | Mountain foot: the ravine trail meets the first terraces; dry-stone terrace walls 2–3 high, a dead orchard, hops. | terraces, `!` | 1 | — | ✔ |
| c2_a02 | 1×2 | a01 (L bottom) → a03 (top) | Terrace climb: tall terrace walls (4–6) to wall-climb, a rest ledge on each; a fall only drops you a terrace (safe). | wall climb, grates (hay) | 1 | **Skill detour**: crystal on an overhanging terrace lip, wall-jump line off the main climb. | — |
| c2_a03 | 1×1 | a02 (floor hole) → a04 (R) | **Crystal spikes** intro: a blight patch in a furrow, seen from a safe ledge first; bait, step back, pass in the cooldown. | crystal spikes | 2 | — | — |
| c2_a04 | 1×2 | a03 (L bottom) → a05 (top) | Cliff orchard: wall jumps between a terrace wall and a boulder column, falling rocks shaken loose above, a blight patch on a ledge. | wall jumps, falling rocks, crystal spikes | 3 | **Secret passage**: hidden pocket in the terrace wall (`F` + `c`). | — |
| c2_a05 | 2×1 | a04 (floor hole, left screen) → a06 (R) | Windmill terraces: hayloft grates, a corp surveyor guard on a terrace, crystal spikes; the broken windmill sheds debris. | grates, guard, falling rocks, crystal spikes | 3 | — | — |
| c2_a06 | 1×2 | a05 (L bottom) → a07 (top) | Dry well and the village fence: climb the fence posts and the well wall, grates. | grates, climb, spikes | 3 | **Key/backtrack**: key down in a side pit of the well, caged crystal (`L`) on the fence top. | — |
| c2_a07 | 1×1 | a06 (floor hole) → b01 (R, h1 fixed) | Breather at the village edge: Tobi, first cottages. | Tobi `5` | 1 | — | — |
| c2_b01 | 2×1 | a07 (L, h1 fixed) → b02 (top, right screen) | Lowest street, blocked by a wall of blight (`%`) and a corp barricade with a guard: climb the first houses to the roofs. | houses, guard | 3 | — | ✔ |
| c2_b02 | 1×2 | b01 (floor hole) → b03 (R, top screen) | The gap between two tall houses: wall-jump up the narrow "chimney" between them; spikes on part of one face. Left wall of the top screen closed. | wall jumps, spikes | 4 | — | — |
| c2_b03 | 1×1 | b02 (L) → b04 (R) | Crumbling roofs over a street of crystal spikes; keep moving. | grates, crystal spikes | 3 | **Mechanic trick**: let a crumbling roof drop you into an attic with the crystal, climb back out. | — |
| c2_b04 | 1×1 | b03 (L) → b05 (top) | Breather attic: the eviction notice (`!`), beams up to the roof hatch. | `!` | 1 | — | — |
| c2_b05 | 2×1 | b04 (floor hole, left screen) → b06 (R); branch up to b05b | Market roofs on the slope: two guards on flat roofs, debris from a tall chimney, grates; a hole in the ceiling of the right screen leads up to b05b. | guards ×2, falling rocks, grates | 3 | — | — |
| c2_b05b | 1×1 | b05 (floor hole) ↔ b05 | Side gauntlet: the leaning clock attic — wall jumps, spikes, crystal spikes; crystal at the end; drop back down the hole. Left, right and top walls closed. | wall jumps, spikes, crystal spikes | 4 | **Side gauntlet** | — |
| c2_b06 | 1×2 | b05 (L bottom) → b07 (top) | Chimney stack climb: chimneys vent steam upward (time the climb), wall jumps between stacks. Left wall of the top screen closed (b05b is there). | vents, wall jumps | 4 | **Secret passage**: hidden attic in a chimney (`F` + `c`). | — |
| c2_b07 | 1×1 | b06 (floor hole) → c01 (R, h1 fixed) | Churchyard: a turret on the church roof covers the yard; gravestones and a wall as cover. | turret | 2 | — | — |
| c2_c01 | 1×1 | b07 (L, h1 fixed) → c02 (R) | Church nave: pews, a grate up to the tower door; **miniboss Matka dronů** (`0`) under the vault, arena gates `|`. | grates, miniboss | 1 | — | ✔ |
| c2_c02 | 1×3 | c01 (L bottom) → c03 (top) | Bell tower: climb the inside on beams (grates) and wall-jump ladders; a rest floor every screen; a fall lands on the floor below. Left walls of the two upper screens closed. | grates, wall jumps | 3 | **Skill detour**: crystal off the beams near the top, guarded by spikes. | — |
| c2_c03 | 1×1 | c02 (floor hole) → c04 (R) | Bell platform: Elda (dialogue); open arches show the mountain and the city lights above. | Elda `4` | 1 | — | — |
| c2_c04 | 2×1 | c03 (L) → c05 (top, right screen) | Out of the belfry onto the roof ridge, crumbling slates, then a leap to the cliff; the void below kills (no room under it). | grates, pits | 4 | **Key/backtrack**: key on the spire, caged crystal on the cliff ledge. | — |
| c2_c05 | 1×1 | c04 (floor hole) → c06 (top) | Cliff face above the village: wall climb with rest ledges, crystal spikes in the rock, falling rocks. | climb, crystal spikes, falling rocks | 4 | **Secret passage**: hidden cave behind fake rock (`F` + `c`). | — |
| c2_c06 | 1×1 | c05 (floor hole) → d01 (R, h1 fixed) | Lookout ledge: `!` Otřesy — the drill breaks through far below; short and safe. | `!` | 1 | — | — |
| c2_d01 | 2×1 | c06 (L, h1 fixed) → d02 (R) | The mountain trail as the slope starts to slide: debris falling, crystal spikes erupting, crumbling ground. | falling rocks, crystal spikes, grates | 3 | — | ✔ |
| c2_d02 | 1×1 | d01 (L) → d03 (top) | **Drone** intro: a corp survey drone over a ledge; cover nearby; bait it into the rock face, stomp it. | drone | 2 | — | — |
| c2_d03 | 1×2 | d02 (floor hole) → d04 (R, top screen) | Collapsing switchbacks: grates, debris, a guard on a switchback. | grates, falling rocks, guard | 4 | **Skill detour** | — |
| c2_d04 | 1×1 | d03 (L) → d05 (R) | Breather in a shepherd's hut: Tobi (dialogue). | Tobi `5` | 1 | — | — |
| c2_d05 | 1×2 | d04 (L bottom) → d06 (top) | The scree chute: climb while rocks fall, crystal spikes, a drone. Left wall of the top screen closed. | falling rocks, crystal spikes, drone | 4 | **Mechanic trick**: stomp-bounce off the drone (bounce + refill) to reach a high crystal. | — |
| c2_d06 | 2×1 | d05 (floor hole, left screen) → d07 (R) | Corp checkpoint on the mountain road: turret, guard, barricade, a steam pump venting. | turret, guard, vents | 4 | **Key/backtrack** | — |
| c2_d07 | 1×1 | d06 (L) → E (R) | The old mountain road: Steam City's walls glow above; `E` at the right. | `E` | 1 | — | — |

Crystal route order: skill (a02) → secret (a04) → key (a06) → trick (b03) → gauntlet (b05b) → secret (b06) → skill (c02) → key (c04) → secret (c05) → skill (d03) → trick (d05) → key (d06).
Enemies: guards a05, b01, b05 ×2, d03, d06 = 6; turrets b07, d06; drones d02, d05 = 10.
Travel: ↑ and → only; the chapter climbs 20 screens.

## Sketches

### c2_a01 — foot of the mountain
```
   0123456789012345678901234567890123456789
10 jjj............................jjjjjjjjj
 9 jjj..............................jjjjjjj
 8 jj................................jjjjjj
 7 j....................................jjj
 6 ........................................
 5 .........................y..............
 4 ........................jjjjj...........
 3 .............y........jjjjjjjjj.........
 2 ...........#jjjj#....jjjjjjjjjjj........
 1 .l@.y.!....#jjjj#..x.jjjjjjjjjjjj..xl.p.
 0 jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj%%%jjj
```
```props
room checkpoint = true
! speaker_name = "Úpatí hory"
! dialogue_pages = Array[String](["Stezka z rokle se zvedá do svahů hory. Na terasách nad námi leží Smallville — a ještě výš, schované ve smogu, Parní město korporace.", "Pole jsou šedá a mrtvá. Z prasklin v kamenných zídkách prorůstají fialové krystaly."])
```
- First terraces: a dry-stone field, then the first real rock; every rise is 1-2. Exit R at h1.

### c2_a02 — terrace climb
```
   01234567890123456789
21 jjj...jjjjjjjjjjjjjj
20 jj......jjjjjjjjjjjj
19 jj................jj
18 j................C.j
17 j...............jjjj
16 jj.l...........jjjjj
15 jjjjjjj.........jjjj
14 jjjjjj..............
13 jjjjjj..............
12 jjjjjj.......p...x..
11 jjjjjj.....jjjj%%%%%
10 jjjjj......jjjjjjjjj
 9 jjjj........jjjjjjjj
 8 jjjj.........jjjjjjj
 7 jjj....y......jjjjjj
 6 jjj...jjjjjjjjjjjjjj
 5 .......jjjjjjjjjjjjj
 4 ........jjjjjjjjjjjj
 3 ..........jjjjjjjjjj
 2 ...jjj......jjjjjjjj
 1 .@.jjj..l...jjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
- Rock step h3, hanging ledge h7, terrace h12, leap left to the ledge h16 under the hole (cols 3-5). Every fall lands on an earlier ledge, never on spikes.
- Skill crystal: the lip over the terrace (h18): double-jump at its nose, grab and climb, or leap from the last ledge.
- Exit R at h12 = second way `c2_a02b`.

### c2_a02b — root cellar
```
   01234567890123456789
10 jjjjkkkjjjjjjjjjjjjj
 9 jjjkkkkkkkOkkkjjjjjj
 8 jjkkkkkkkkkkkkkkjjjj
 7 jkkkkkkkkkkkkkkkkjjj
 6 jkkkkkkkjjjjkkkkkkjj
 5 jjkkkkkkkjjjkkkkkkjj
 4 jkkkkkkkkkkk==kkkkkj
 3 kkkkkkkkkkkkkkkkkkkj
 2 kkkkkkkkkkkkkkkkjjjj
 1 k@lkkIIIkkkIIIkjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
- Second way a02 -> a04 (skips the furrow): rock steps, grate, ledge, hole.

### c2_a03 — the furrow
```
   01234567890123456789
10 .................jjj
 9 .................jjj
 8 j.................jj
 7 j.................jj
 6 jj.................j
 5 jj..................
 4 jjj.................
 3 jjj........jjj......
 2 jj.......l.jjj......
 1 jjy...@!jjjjjj.IIIx.
 0 jjj...jjjjjjjj%%%%%%
```
```props
! speaker_name = "Zpěv krystalů"
! dialogue_pages = Array[String](["Z praskliny zní tichá melodie. Je slabá, jako by šla z velké hloubky.", "Tu písničku znáš. Zpívala ti ji Nela."])
```
- The rock h4 is the safe vantage over the furrow; `III` (cols 15-17) three tiles below it.
- Teach: drop to col 14 (safe), spikes burst after 0.4 s, wait them out, cross in the 1 s cooldown. Exit R at h1.

### c2_a04 — cliff orchard
```
   01234567890123456789
21 jjjjjjjjjjjjjjjj...j
20 jjjjjj....O..O.....j
19 jjjj...............j
18 jjj................j
17 jj...........x.II.pj
16 jj..........jj%%%%jj
15 jjj.........jjjjjjjj
14 jjjj........jjjjjjjj
13 jjjjj.....jjjjjjjjjj
12 jjjj.......jjjjjjjjj
11 jjjj........jjjjjjjj
10 jjjj....y...jjjjjjjj
 9 jjjj>..jjj..jjjjjjjj
 8 jjjj...jjj...jjjjjjj
 7 jjjj...jjj...jjjjjjj
 6 jjjj..<jjjj..jjjjjjj
 5 jjjj...jjj...jjjjjjj
 4 ......jjjj...jjjjjjj
 3 .......jjj...FFFjjjj
 2 .......jjj...FFcFjjj
 1 .@y....jjj..lFFFFjjj
 0 jjjj...jjjjjjjjjjjjj
```
- First **spiked chimney**: wall jumps up the 3-wide cleft, right face spiked h5-h6, left face h8-h9, so you change sides when the wall tells you. Then the nose h14 (spiked from below) and the terrace h17; two rocks shake loose above, blight patch `II` before the hole (cols 16-18).
- Secret: the floor of the second cleft runs straight into the terrace wall (`F` + `c`); a lone lantern is the only hint, return by wall jumps.

### c2_a05 — windmill terraces
```
   0123456789012345678901234567890123456789
10 ...............................RRRRRRR..
 9 jj.........................WWWWwwwwww...
 8 jjj..........................O..wwoww...
 7 jjj.............................wwwww...
 6 jj..............................wwdwG...
 5 j............................<jjjjjjj...
 4 j.p..y..x................==..<jjjjjjj...
 3 jjjjjjjjj....................<jjjjjjj...
 2 jjjjjjjjjj...........^^^jj^^^^jjjjjjj...
 1 jjjjjjjjjjl@.......jj%%%jj%%%%jjjjjjj...
 0 jjjjjjjjjjjjjjjj...jj%%%jj%%%%jjjjjjjjjj
```
- Hole cols 16-18, then a field of blight: one two-tile stone level with the spikes, the hay grate h4 above it, a leap to the spiked hill under the broken sail that sheds a rock, a guard in front of the windmill, drop to the exit R at h1.

### c2_a06 — dry well and fence
```
   01234567890123456789
21 jjj...jjjjjjjjjjjjjj
20 jj.........jjjjjjjjj
19 j..............jjjjj
18 ...l...x............
17 jjjjjjjj>...........
16 jjjjjjjj>...........
15 jjjjjjjj>........WWW
14 jjjjjjjj>.==.....WWW
13 jjjjjjjj>........L.j
12 jjjjjjj.......px.LCj
11 jjjjjjj.......jjjjjj
10 jjjjjjjj......jjjjjj
 9 jjjjjjj......<jjjjjj
 8 jj...........<jjjjjj
 7 j.............jjjjjj
 6 .....x........jjjjjj
 5 .....jjj...<jjjjjjjj
 4 .....jjj...<jjjjjjjj
 3 .....jjj....jjjjjjjj
 2 .....jjj....jjjjjjjj
 1 .y@l.jjj^^.Kjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
- Over the well drum (h6) to the spiked right rim, up the cliff face past a spiked patch (jump off, grab again above it) to T2 (h12), then the hay grate h15 and a committed double jump over the spiked face to T3 (h18) under the hole (cols 3-5).
- Key/backtrack: key at the bottom of the well (spikes only on its left half), cage under the plank fence on T2.
- Exit R at h16 over the fence = second way `c2_a06b`.

### c2_a06b — under the street
```
   01234567890123456789
10 jjjkkkjjjjjjjjjjjjjj
 9 jjkkkkkkOkOkkkkkjjjj
 8 jkkkkkkkkkkkkkkkkkjj
 7 kkjjjjjkkkkkkkkkkkkj
 6 kkkkkkkkkkkkkkkkkkkj
 5 k@lkkkkkkkkkIIkkkkkj
 4 jjjkkkjjjkkjjjjkkkkj
 3 jjjkkkjjjkkjjjjkkkjj
 2 jjjkkkjjjkkjjjjkkkjj
 1 jjj^^^jjj^^jjjj^^^jj
 0 jjjjjjjjjjjjjjjjjjjj
```
- Second way a06 -> b01: from the fence into the cellar, back over the entrance and up into the street.

### c2_a07 — village edge
```
   01234567890123456789
10 ....................
 9 ....................
 8 ................&...
 7 ............RRR.&...
 6 j..........RRRRR&...
 5 jj.......RRRRRRRRR..
 4 jj........wwwwwww...
 3 j.........wwbwwow...
 2 j.........wbwwwww...
 1 jjy....@5xwwwwdww.l.
 0 jjj...jjjjjjjjj%%%jj
```
```props
5 dialogue_pages = Array[String](["Ty nejsi od korporace? Uf... Táta říkal, ať nikomu neotvírám.", "Ulice jsou zavalené krystaly a hlídají je stráže. Nahoru se dostaneš jen po střechách!", "Babička Elda je úplně nahoře ve zvonici. Ta ví, kudy dál na horu."])
5 repeat_dialogue_pages = Array[String](["Po střechách nahoru! A pozor na komíny, ty syčí."])
```
- Breather: Tobi, a boarded cottage, blight under the roof edge. Exit R at h1.

### c2_b01 — lowest street
```
   0123456789012345678901234567890123456789
10 .......................jjjjj...jjjjjjjjj
 9 .........................jjj.....jjjjjjj
 8 ......RRRRRRRR....................jjjjjj
 7 .....RRRRRRRRRR................l..jjjjjj
 6 .......wwwwww...G...........jjjjjjjjjjjj
 5 .......wowwbw.<jjj^^^^jj^^^^jjjjjjjjjjjj
 4 .......wwwwww.<jjj%%%%jj%%%%jjjjjjjjjjjj
 3 .......wwwwdw...jj%%%%jj%%%%jjjjjkkkjjjj
 2 ......%jjjjjj...jjjjkkkkkkkjjjjjkkkkkjjj
 1 ..@...%jjjjjj^^jjjjjjkxkkjjjjjjjjkkkjjjj
 0 jjj...%%jjjjjjjjjjjjjjjjjjjjjjjjjjjjjjjj
```
```props
room checkpoint = true
```
- The street is torn open (cols 3-5 = up from `c2_a06b`). Through the open house, over the spiked gap to the terrace the guard owns, then across the blight bed: one two-tile stone level with the spikes, four tiles each way. A lantern marks the hole cols 28-30.

### c2_b02 — between the houses
```
   01234567890123456789
21 ....................
20 ....................
19 ...&................
18 ...&.p..............
17 RRRRRRRR............
16 WWWWWWWW............
15 wwwwwwWW............
14 wwowwwWW............
13 wwwwwwWW>...........
12 wwwwwwWW>.....y..l..
11 WWWWWWWW...RRRRRRRRR
10 WWWWWWWW...WWWWWWWWW
 9 wwwwwwWW..<WWwwwwwww
 8 wwwwwWWW..<WWwwowwww
 7 wwowwWWW...WWWwwwwbw
 6 wwwwwWWW...WWWwwwwww
 5 WWWWWWWW>..WWWWWWWWW
 4 jjjjjjjj>...........
 3 jjjjjjj.............
 2 jjjjjjj............j
 1 jjjjjjjj...l.@.x..jj
 0 jjjjjjjj...jjjjjjjjj
```
- Two houses cut open like a doll's house; wall jumps up the gap between them. The spikes swap sides three times (left h4-h6, right h7-h9, left h11-h13), so every wall jump has a deadline; a fall drops back to b01.
- Roof of the right house (h12) is the exit R into b03.

### c2_b03 — crumbling roofs
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 ....................
 6 ....................
 5 .........<R====R....
 4 .........<Wwbwo.....
 3 .....==..<WwCww...p.
 2 .........<WWWWWW..jj
 1 .@.j^^^^^^WWWWWW^^jj
 0 jjjjj%%%%jjjjjjj%%jj
```
- Rock h2 -> one hay grate h4 over the blight -> double jump over the spiked gable to the attic roof grates h6 -> over the spiked pit to the ledge h3. Keep moving, both landings crumble.
- Crystal in the attic: stop on the roof grates and drop in; the broken gable is the way out.

### c2_b04 - eviction attic
```
   01234567890123456789
10 WWWWWWWWWWWW....WWWW
 9 WWWwwwwwwwwwwwwwwWWW
 8 WWwowwwbwwwwwwwwwwWW
 7 WwwwwwwwwwwwwwwwwbwW
 6 .wwwwwwww==wwwwwwwwW
 5 .wwwwwwwwwwwwwbwwwwW
 4 .wwwww==wwwowwwwwwwW
 3 .@w!wwwwwwwwwwwwwwwW
 2 WWWWWwwlwwxwwwwwwwxW
 1 WWWWWWWWWWWWWWWWWWWW
 0 WWWWWWWWWWWWWWWWWWWW
```
```props
! speaker_name = "Vyhláška Korporace"
! dialogue_pages = Array[String](["Z rozhodnutí Korporace je oblast Smallville určena k těžbě.", "Obyvatelé mají tři dny na vystěhování. Neuposlechnutí bude potrestáno."])
```
- Entry ledge h3 (cols 0-4, @, notice), attic floor h2; two crumbling beams (h5, h7) to the roof hatch cols 12-15. Falling is harmless.

### c2_b05 — market roofs
```
   0123456789012345678901234567890123456789
10 ..RRRRRRR................jj....jjjjjjjjj
 9 .RRRRRRRRR...............j......O..jjjj.
 8 ..wwwwwww...............................
 7 ..wowwwbw......................&&.......
 6 ..wwwwwww.................l..G.&&.......
 5 ..wwwwwww..............<RRRRRRRRR....p..
 4 ..wwwwwww........G......wwwwwwwww<jjjjjj
 3 j.wwwwwww......<RRR>....wowwbwwww<jjjjjj
 2 j.wwwwwww.......www.....wwwwwwwww.jjjjjj
 1 jjwpwd@ww.l.....wbw.^^^^jjjjjjjjj^jjjjjj
 0 jjjjjjjjjjjj....jjjjjjjjjjjjjjjjjjjjjjjj
```
- Hole cols 12-15. A three-tile stall roof with a guard on it, then four tiles and two up to the market hall, all eaves barbed (guard, lantern by the ceiling hole cols 27-30 up to b05b), over the chimney under a loose rock, exit R at h5.

### c2_b05b - clock attic
```
   01234567890123456789
10 ...RRRRRRRRRRRRRR...
 9 .RRRwwwwwwwwwwwwRRR.
 8 RRwwwwwbwwwwwwwwwbRR
 7 WwooowwwwwwCIIwwwwwW
 6 WwooowwwwbwWWWWwww<W
 5 WwooowwwwwwWWWWwww<W
 4 WwwwwwwwwwwWWWW>wwwW
 3 WwwwwwwwwwwWWWW>wwwW
 2 WwwwwwwwwwwwwwwwwwwW
 1 Www@wlwwwwwwIIwwxwwW
 0 WWWWWWW....WWWWWWWWW
```
- Side gauntlet 4/5: hole cols 7-10 up from b05, ledge cols 1-6 (@). Low passage under the leaning block (crystal spikes), shaft cols 15-18 with spiked faces (left rows 3-4, right rows 5-6) - wall-jump up, then crystal spikes before the crystal (col 11, h8). Return: step left into the hole. Outer walls closed.

### c2_b06 — chimney stack
```
   01234567890123456789
21 jj....jjjjjjjjjjjjjj
20 j.............jjjjjj
19 ................jjjj
18 ...p....V..x.....jjj
17 jjjjjjj&&&jjjj...&&&
16 jjjjjjj&&&jjjj>..&&&
15 jjjjjjjjjjjjjj...&&&
14 jjjjjjjjjjjjjj...FF&
13 jjjjjjjjjjjjjj..lFc&
12 jjjjjjjjjjjjjj.WW&&&
11 ..jjjjjjjjjj.....&&&
10 .....jjjj........&&&
 9 ............V....&&&
 8 ...........&&....&&&
 7 .......V...&&....&&&
 6 .....<&&>..&&....&&&
 5 ..@..<&&>..&&....&&&
 4 RRRR..&&...&&....&&&
 3 wwww..&&...&&....&&&
 2 wwow..&&...&&....&&&
 1 wwww^^&&^^^&&^^^^&&&
 0 jjjjjjjjjjjjjjjjjjjj
```
- Vent-topped stacks, two tiles wide with barbed rims (h7, h9: land on the cold half or in the idle window), then wall jumps between the overhanging rock and the great chimney up to h18 past two spiked patches, one more vent, hole cols 2-5. Between the stacks there is no floor to stand on.
- Secret: `F` pocket in the great chimney, reached from the dead-end plank (h13) with a lone lantern facing a blank wall.

### c2_b07 — churchyard
```
   01234567890123456789
10 .................&&.
 9 .................&&.
 8 ..............T..&&.
 7 .............RRRRRRR
 6 ..............&&&&&&
 5 ..........p...&&&&&&
 4 .........jj...qqbqq.
 3 j........jjj..oqqoq.
 2 jj.......jj.#.qdqqq.
 1 jj.....@.jjx#.lqdqq.
 0 jj....jjjjjjjjjjjjjj
```
- The rock (h5) hides `@` from the turret on the church eaves; gravestone as cover, the portico is safe. Exit R at h1.

### c2_c01 — church nave (miniboss arena: Matka dronů)
```
   01234567890123456789
10 &&&&&&&&&&&&&&&&&&&&
 9 &qq|qqqqqqqqqqqqqqq&
 8 &qq|qqqqqoqqqqqoqqq|
 7 &qq|qqqqq0qqqqqoqqq|
 6 &qq|qqqqqqqqqqqqqqq|
 5 &qq|qqqqqqqqqqqqqqq|
 4 .qq|qqqqqqqqqqq&&&&&
 3 .qq|qqqq====qqq&&&&&
 2 .qq|qqqqqqqqqqq&&d&&
 1 .l@|qWWWqqlqqxq&&&&&
 0 &&&&&&&&&&&%%%&&&&&&
```
```props
room checkpoint = true
```
- Enter L at h1 (cols 0-2 flat, `@` col 2, lamp), pew h2 (cols 5-7), grate h4 (cols 8-11), gap 3 to the gallery h5 (cols 15-19) = the tower door; exit R at h5 (rows 5-8 open). Blight bursts through the nave floor (cols 11-13); a fall just lands on the floor.
- **Miniboss Matka dronů** (`0`, hovers at row 7 under the vault): arena gates `|` at col 3 (floor to ceiling, the checkpoint `@` stays outside) and col 19 (the exit, rows 5-8). She launches two small drones every other cycle, then locks on (red beam) and rams: dodge so she hits the wall, floor, gallery block or a gate, then hit her while she lies stunned (1.5 s); she rises harmless for the first 0.4 s (grey eye), so a player hitting her up close can step away. Beating her opens both gates (flag `boss_c2`, +5 crystals).

### c2_c02 — bell tower
```
   01234567890123456789
32 &&&&&&&&&....&&&&&&&
31 &&.BB.............&&
30 &&BBBB............&&
29 &&BBBB............&&
28 &&.......====..^^C&&
27 &&............&&&&&&
26 ..................&&
25 ...&&WWWW...........
24 ....................
23 &&..l.....x.x.....&&
22 &&&&&&&&&&&&&&....&&
21 &&qqqqqqqqqqqqqqqq&&
20 &&qqqqqqqlqqqqoqqq&&
19 &&qbqWWWWWWWWWqqqq&&
18 &&qqq&&&qqqqqqqqqq&&
17 &&qqq&&&qqqqqqqbqq&&
16 &&qqq&&&qqqqqqqqqq&&
15 &&qqq&&&qoqqqqqqqq&&
14 &&qqq&&&qqqqqqqqoq&&
13 &&qqq&&&qqqqqqqqqq&&
12 &&lqq&&&qxqqqqqqqq&&
11 &&&&&&&&&&&&....&&&&
10 &&qqqqqqqqqqqqqqqq&&
 9 &&qqqqqqqqqqqqqqqq&&
 8 qqqqqqqqqqqqWWWWqq&&
 7 qqqqqqqqqqbqqqqqqq&&
 6 qqqqqq====qqqqqqqq&&
 5 qq@qqqqqqqqqqqqqqq&&
 4 &&&&&qqoqqqqqqqqqq&&
 3 &&&&&qqqqqqqqqqqbq&&
 2 &&&&&qqqqqqqqqqqqq&&
 1 &&&&&qlqqqxqxqqqqq&&
 0 &&&&&&&&&&&&&&&&&&&&
```
- Enter L at h5 (rows 5-8 open, gallery ledge cols 0-4 with `@`). Screen 1: grate h7 (cols 6-9, one-tile gap), plank h9 (cols 12-15), then straight up through the floor hole (cols 12-15) to the rest floor h12 (cols 2-11 / 16-17). Screen 2: wall-jump ladder in the 3-wide shaft (cols 2-4, left wall vs the pillar) up to the beam h20, ~2 s of climbing and a fall lands on the rest floor; hole in the next floor at cols 14-17 right beside the beam end. Screen 3 = open bell chamber (sky shows): rest floor h23 (cols 2-13), plank h26, grate h29, exit through the top at cols 9-12. Left walls of the two upper screens are closed.
- Skill crystal: ledge h28 (cols 14-17) with two spikes (cols 15-16) in front of the crystal (col 17): land on col 14, hop the spikes, hop back; reached from the grate/plank line with a double jump.

### c2_c03 — bell platform
```
   01234567890123456789
10 RRRRRRRRRRRRRRRRRRRR
 9 &&..RR..RR..RR..RR&&
 8 &..............BB..&
 7 ..............BBBB..
 6 ..............BBBB..
 5 ....................
 4 ....................
 3 &&qqqqqqq....qqqqq..
 2 &&qqqbqqq....qbqqq..
 1 &&lq@qqqq....qq4qx..
 0 &&&&&&&&&....&&&&%%&
```
```props
4 dialogue_pages = Array[String](["Odboj tě posílá? Pak neseš špatné zprávy pozdě. Korporace dnes ráno spustila vrt přímo pod vesnicí.", "Do Parního města vede jen stará horská stezka nad zvonicí. Jestli se svah utrhne, zůstanou jen útesy.", "Lez, dítě. My ostatní... my to tu nějak vydržíme."])
4 repeat_dialogue_pages = Array[String](["Stezka nad zvonicí. Lez!"])
```
- Arrive from below through the floor hole (cols 9-12); ledges on both sides (left h1 cols 2-8 with `@`, right cols 13-19 with Elda). Open arches (back wall only up to h3) show the sky; bell hangs from the roof. Exit R at h1 (rows 1-4 open), blight crystals in the floor corner.

### c2_c04 — roof ridge and spire
```
   0123456789012345678901234567890123456789
10 ....................jjjjjjjjjj....jjjjjj
 9 ......................jjj...........L.jj
 8 .......................j........x...LC.j
 7 ................K............jjjjjjjjjjj
 6 ...............WWW..........<jjjjjjjjjjj
 5 ...............w.w..........<jjjjjjjjjjj
 4 ...............w.w...<&&>...<jjjjjjjjjjj
 3 ...............w.w...<&&>...<jjjjjjjjjjj
 2 ...............w.x.....&....<jjjjjjjjjjj
 1 ..@.l.........<RRRR>...&.....jjjjjjjjjjj
 0 RRRRR....==...<RRRR>...&.....jjjjjjjjjjj
```
- Four tiles to the crumbling slates and three more to a short ridge, then the barbed chimney h5 (two tiles) and the leap to the spiked cliff h8: every jump is over the void and every landing is earned; hole cols 30-33.
- Key detour: weathervane plank h7 from the ridge; one key block `L` closes the nook with the crystal.

### c2_c05 — cliff face
```
   01234567890123456789
10 jj....jjjjjjjjjjjjjj
 9 j.......O.......jjjj
 8 ................<jjj
 7 jjjjj............<jj
 6 jjjjjjII..........jj
 5 jjjjjjjjjj>......jjj
 4 jjjjjjjjjj>.....jjjj
 3 jjjjjjjjjj>......jjj
 2 jjjjjjjjjj.......FFF
 1 jjjjjjjjjj....x@lFcF
 0 jjjjjjjjjj....jjjjjj
```
- Hole cols 10-13. The left face is spiked h3-h5: climb the right one, then leap across to the ledge h6 (crystal spikes, a loose rock over col 8), h8, out at cols 2-5.
- Secret: the ledge by the hole runs into the rock with a lone lantern (`F` + `c`); col 19 is fake too = big crystal `c2_c05h`.

### c2_c05h — the singing well (big crystal)
```
   01234567890123456789
21 jjjjjjjjjjjjjjjjjjjj
20 jjjjjjjjjjjjjjjjjjjj
19 jjjjjjjjjjjjjjjjjjjj
18 jjjjjjjjjjjjjjjjjjjj
17 jjjjjjjjkkkkkkkkjjjj
16 jjjjjkkkkkkkkkkkkkjj
15 jjkkkkkkkkkkkkkkkkkj
14 jkkkkkkkkkkkkkkkkkkj
13 kkkkkkkkkkkkkkkkkkkj
12 k@klkkkIIkkkkkkkkkkj
11 jjjjjjjjjjjjkkkkkkkj
10 jjjjjjjjjjjjkkkkkkkj
 9 jjjjjjjjjjjjkkkkkkkj
 8 jjjjjjjjjjjj^^kkkk<j
 7 jjjjjjjjjjjjjjkkkk<j
 6 jjjjjjjjjjjjkkkkkkkj
 5 jjjjjjjjjjjjkkkkkkkj
 4 jjjjjjjjjjjjkkkk^^^j
 3 jkkkkkkkkkkkkkkkjjjj
 2 jkkkkkkkkkkkkkkkkkkj
 1 jxkCkkkIIkkkk@klkkkj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
C variant = 3
C message = Array[String](["Dneska jsme zpívali celou šichtu. Krystaly to po nás opakovaly, jen o půl tónu níž.", "Rusty říká, že ladí líp než já. Urazila jsem se."])
```
- Dive, then climb: fall down the well past the spiked slab (keep right) and the spiked shelf (keep left), bait the crystal spikes on the bottom, take the crystal, then climb the same well back out. `@2` at the bottom is only there so the checker proves the way back.

### c2_c06 — lookout ledge
```
   01234567890123456789
10 .............jjjjjjj
 9 ...............jjjjj
 8 ................jjjj
 7 .................jjj
 6 ..................jj
 5 ...................j
 4 ....................
 3 j...................
 2 jj..................
 1 jj.....@.!.yx.p..l..
 0 jj....jjjjjjjjjjjjjj
```
```props
! speaker_name = "Otřesy"
! dialogue_pages = Array[String](["Hora se otřese. Hluboko pod vesnicí řve korporátní vrták a celý svah se dává do pohybu."])
```
- Breather with the view: `!` Otřesy, dead tree, blight, corp pylon under the overhang. Exit R at h1.

### c2_d01 — rockfall trail
```
   0123456789012345678901234567890123456789
10 ..jjjjjjjjjjjjj.........jjjjjjjj........
 9 ...jjjjjjjjjjjj.........jjjjjjj.........
 8 ....jjjjjjjjjj...........jjjjjj.........
 7 .....jjjjjjjjj.............jjjj.........
 6 ......jjjjjjj................O..........
 5 .......O...O............................
 4 ........................................
 3 ...............jj..............jj.III.l.
 2 ...............jj^^^==^^jj^^^^^jjjjjjjjj
 1 ..@.py..$.....jjj%%%%%%%jj%%%%%jjjjjjjjj
 0 jjjjjjj%%%%jjjjjj%%%%%%%jj%%%%%jjjjjjjjj
```
```props
room checkpoint = true
$ dialogue_pages = Array[String](["Zase já! O vašem táboře jsem slyšel. Taková škoda, byli to dobří zákazníci.", "Než se ta suť sesype úplně, vezmi si něco na cestu.", "Nově vedu parní stimulant od odboje: [R] a pár vteřin běžíš jako vítr. Po účinku přijde dojezd, chvíli budeš pomalejší a na zdi vydržíš míň.", "A pozor, je to jed. Každá pilulka přidá toxicitu: nad polovinou ti ubírá životy, plná tě zabije. Jedna je v pohodě, tři ne."])
$ stock = Array[String](["health_pack", "stim_pill"])
```
- Beat 1: two loose rocks under the overhang, keep moving. Beat 2: the blight has eaten the trail: a crumbling slab, one two-tile stone level with the spikes, then five tiles to the far side under one more rock. Beat 3: a blight patch on the trail. Exit R at h3.

### c2_d02 — survey drone
```
   01234567890123456789
10 jjjjjjjjjjjjj.....jj
 9 jjjjjjj..........ljj
 8 jjj.............jjjj
 7 .........D....jjjjjj
 6 ....jjj......jjjjjjj
 5 ...jjjjj....jjjjjjjj
 4 ....jjj...jjjjjjjjjj
 3 .@y.jjj...x.jjjjjjjj
 2 jjjjjjj..jjjjjjjjjjj
 1 jjjjjj.x.jjjjjjjjjjj
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
D patrol_distance = 24.0
```
- The boulder (h7) hides the entry from the drone. Climb it, the eye locks (0.5 s), drop back: the charge flies into the boulder (stun 1 s), stomp it or run past. A fall only reaches the gully.
- Rock stairs h5-h9 to the 5-wide hole (cols 13-17).

### c2_d03 — collapsing switchbacks
```
   01234567890123456789
21 ...jjjjjjjj...jjjjjj
20 ....jjjjO......Ojjjj
19 ..................jj
18 .....C..............
17 ...jjjjj............
16 ....jjjj............
15 ....jjj..........l..
14 .....jj........<jjjj
13 ....jjj........<jjjj
12 ...jjjj........<jjjj
11 ....jjj...y.G..<jjjj
10 ........<jjjjjjjjjjj
 9 .........<jjjjjjjjjj
 8 ....==......jjjjjjjj
 7 .x............jjjjjj
 6 jjjj>...........jjjj
 5 jjjjj>............jj
 4 jjjjjjj>............
 3 jjjjjjjj^...........
 2 jjjjjjjjjj..........
 1 jjjjjjjjjj.@......jj
 0 jjjjjjjjjjjjj.....jj
```
- Hole cols 13-17. The switchback on the left is spiked along its lips (h4-h6): double-jump onto h7, back right over one crumbling grate h9 to the barbed guard shelf h11, then a committed jump to the exit R at h15.
- Skill crystal on top of the hanging rock (h18): from the shelf's left end grab its face and climb; a rock shakes loose beside it.
- Exit R at h2 = second way `c2_d03b`.

### c2_d03b — shepherd's cellar
```
   01234567890123456789
10 jjjjjjjjjjjjjjkkkjjj
 9 jjjjkkkkkkkkkkkkkkjj
 8 jjkkkkkkkkkkkkkkkkkj
 7 jkkkkkkkkkkkkkSkkkkj
 6 jjkkkkkkkkkjjjjkkkkj
 5 jkkkkk==kkkjjjjkkkkj
 4 kkkkkkkkkkkjjjjkkkkj
 3 kkkkjjkkkkkkjjjkkkkj
 2 k@lkjjkIIkkjjjjHxpkj
 1 jjjjjj%%%%%jjjj%%%%j
 0 jjjjjjjjjjjjjjjjjjjj
```
- Second way d03 -> d04: up through the floor of the hut. Health pack in the pit behind the spring.

### c2_d04 — shepherd's hut
```
   01234567890123456789
10 ....................
 9 ..RRRRRR..RRRRR.....
 8 ...wwwwwwwwwww......
 7 ...wwwwwwwwwww......
 6 ...wwbwwwwwoww......
 5 ...wwwwdwwwwww......
 4 .@.wwwwdw5wwww...p..
 3 jjjjjjjjjjjjjj...%jj
 2 jjjjjjjjjjjjj....jjj
 1 jjjjjjjjjjjjj....jjj
 0 jjjjjjjjjjjjjj...jjj
```
```props
5 dialogue_pages = Array[String](["Ty lezeš taky až sem? Znám zkratku, kudy chodí kozy... Jenže babička zůstala ve zvonici!", "Vrátím se pro ni. Ty lez dál a řekni odboji, že Smallville se nevzdá!"])
5 repeat_dialogue_pages = Array[String](["Lez! Já se vrátím pro babičku."])
```
- Breather: Tobi in the caved-in hut on the ridge. Exit R at h4.

### c2_d05 — scree chute
```
   01234567890123456789
21 jjjjjjjj...jjjjjjjjj
20 jjjj............jjjj
19 jjj........l.....jjj
18 jjj...<jjjjjj.....jj
17 jjjj....jjO.......jj
16 jjjjjjj>..........jj
15 jjjjj............jjj
14 jjjj....<jjjj...jjjj
13 jjjj......jj...<jjjj
12 jjjjjjj>......C<jjjj
11 jjjjj........D.<jjjj
10 jjjj....<jjj...<jjjj
 9 jjj.......j....<jjjj
 8 ....jjj.........jjjj
 7 .....O...x.II.l..jjj
 6 ........jjjjjjjjjjjj
 5 .........jjjjjjjjjjj
 4 ..@.....jjjjjjjjjjjj
 3 jjjjj..jjjjjjjjjjjjj
 2 jjjjj...jjjjjjjjjjjj
 1 jjjjj.IIjjjjjjjjjjjj
 0 jjjjj%%%jjjjjjjjjjjj
```
```props
D patrol_distance = 12.0
```
- Zigzag over rocks stuck in the chute, rises 2, every rock has a spiked lip on the side you come from: heap h7, h9, h11, h13, h15, h17, slab h19 under the hole (cols 8-10). Two of them shed a rock when you stand below.
- Trick crystal: the drone hovers in front of it; stomp it for a bounce + refill, or a long double jump. The right wall is spiked.

### c2_d06 — corp checkpoint
```
   0123456789012345678901234567890123456789
10 ..............jjjjjjjjjjjjj.............
 9 ................jjjjjjjjj...............
 8 ..................jjjj..................
 7 ........................................
 6 .................................T......
 5 ................................BBBBBBB.
 4 ZZZ......................jj.....z.....z.
 3 Z.L.....................<jjj....z.....z.
 2 ZCL...........<ZZ>...G..<jjj....z.....z.
 1 Z.L.l@......gp<ZZ>^^^ZZ^^jjjjj.Vz..V.Kz.
 0 jjjjjjjj...jjjjjjjjjjjjjjjjjjjjjjjjjjjjj
```
```props
V2 offset = 1.0
```
- Hole cols 8-10. Barbed barricade, a two-tile crate among the spikes with a guard on it (stomp him), the spiked rock hump = cover from the turret on the brass catwalk; past the vent you are under it, out of its sight.
- Key/backtrack: key under the catwalk behind the second vent, container with the crystal back at the start. Exit R at h1.

### c2_d07 — old mountain road
```
   01234567890123456789
10 .........RRRRRRRRRRR
 9 ..........qqqqqqqqq&
 8 ..........qqqqqqqoq&
 7 ..........qqqqqqqqq&
 6 ..........qqoqqoqqq&
 5 ..........qqqqqqqqq&
 4 ..........qqqbqqqqq&
 3 ..........x........&
 2 .........jjj.......&
 1 ..@.p.jjjjjjj.gl.El&
 0 jjjjjjjjjjjjjjjjjjjj
```
```props
E next_level = "res://levels/c3/chapter3.tscn"
E stage_title = "KAPITOLA 2: SMALLVILLE"
E stage_index = 2
E max_stage_crystals = 12
```
- Rubble steps, then the road; Steam City's lit walls fill the back, lanterns frame `E`.
