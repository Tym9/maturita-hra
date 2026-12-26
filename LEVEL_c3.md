# LEVEL c3 — Steam City (the climb)

High above Smallville the mountain trail ends at the lowest wall of Steam City, the corporation's seat. The city climbs the upper slopes of the mountain tier upon tier: slums and freight yards against the walls, factory tiers of presses and refineries, the Upper City with the Corporate Plaza and the Clock Tower, and at the top the corp citadel under the bare rock of the north face. Brick, brass pipes and domes, gas lamps, corp banners and searchlights, yellow smog. The hero **climbs** the city to the citadel and leaves it through the back workshops onto the mountain (→ c4 The North Face, the climb to the corp HQ in the cliff).

- **Kit:** run, jump, double jump (DJ), wall climb/jump (8 s stamina), wrench. No dash, no hook.
- **New here:** **piston press** (`P`, a05). Develops: conveyor belts (`~`), steam vents, springs (pneumatic lifts), grates, guards, turrets, drones (introduced in Smallville), crystal spikes (refinery spills).
- **Precision pass (2026-12-26, after the playtest):** 14 rooms tightened (lines "Tightened" below, rules in LEVEL_DESIGN "Precision"); shapes, exits, crossroads, dialogue and crystals unchanged.
- **Signature:** **climbing a machine city.** Travel is ↑ and →. Presses slam in rhythm over the landings you climb through, belts and lifts carry you, steam from every pipe joint.
- **Look:** `&` brick (factories, walls, towers), `B` brass (pipes, machinery, catwalks), `#` stone (city walls, plaza, citadel), `Z` scrap (slums, crates), `W` planks (scaffolds, crates), `R` roofs; back walls `q` brick, `o` lit windows (many — the city is awake), `b` boarded, `d` doors, `z` scrap, `k` dark rock/shadow. Decor `l` gas lamps (plenty), `g` corp banners, `p` corp pylons/searchlights, `x` blight spills, `a` antennas and `t` tarps in the slums, `f` resistance banner only at Vesper's hideout. Leave air `.` where the smog sky should show. Every room shows the corp or the blight.
- **Rules:** LEVEL_DESIGN §1–2, §5, ASCII format §6. Crystals: 12, route types never repeat back to back.

## Celeste rules for this chapter (read before drawing)

- **One idea per room**, small rooms: mostly 1×1, climbs 1×2, the Clock Tower 1×3, one 2×2 courtyard. Death is cheap (respawn at the room entry in <1 s), so rooms may be tight — but the main path stays 2–3/5 and always readable.
- **Teach → test:** the press first appears where you only watch it (a05); the next rooms add stakes.
- **Climbing:** never require more than ~4 s of continuous wall climbing without a ledge to stand on (stamina 8 s); a 1×2 climb gets at least one rest ledge per screen.
- **Up-exits:** a top exit is an opening ≥3 tiles wide in the top row; the room above has a matching hole in its bottom row and a ledge with `@` right beside it (the game gives a small upward boost when you jump up through a room edge).
- **No plain boxes (2026-12-23):** edges without a neighbour are invisible walls (LEVEL_DESIGN §5), only the bottom kills. So factory halls have caved-in roofs, broken corners and arched windows with the city behind them (`.` in the brick back wall), never a full brick wallpaper from edge to edge. Floor pits over nothing are allowed as visible stakes in 1×1 rooms, never under a respawn.
- **Secrets must be invisible.** Fill the whole secret pocket with `F` (the builder draws it with the surrounding wall's tile) and put its crystal as `c` — nothing of the pocket may show, and keep a solid tile between the pocket and the room edge. Hint only with geometry (a ledge into a wall, a dead-end shelf, a lone lamp), never with a different tile or dark back tile.
- Other crystal types (skill, key, gauntlet, trick) stay visible from the main path. Key cages: one key opens one `L` block, so make the block the player touches first the one that frees the crystal.

## Element rules

- **Press `P`:** a horizontal run of `P` = the press housing (solid 1 tile, width = run length, 2 is standard). The head strikes **down only**, `reach` tiles = the number of air tiles between the housing and the floor under it: set `P reach = n` (default 4; per press `P2 reach = 3`, numbered in reading order: top row first, then left to right). Cycle (period 2.0 s): 0.4 s red shake (safe) → slam + hold 0.45 s (deadly) → 0.6 s retract + idle (safe). So ~1.55 s safe per 2.0 s. Several presses in a room share the clock: `P2 offset = 0.6` makes a wave you can follow.
  - Never make the player stand or wait under a head. Each press column needs ≥3 safe tiles before and after it on the main path. Period ≥ 1.6. A 2-wide head takes ~0.3 s to run through.
  - Housings are solid: you can stand on top of them.
  - The checker treats `P` as a solid block and ignores the head: write the timing (period, offsets, safe tiles) in the room notes.
- **Belt `~`:** default speed 60 px/s to the right (`~ speed = -60` for left). The checker treats it as plain floor: never *require* the belt's speed, run belts along the travel direction, and keep spikes ≥6 tiles past a belt's end.
- **Vent `V`:** blasts 4 tiles up (idle 2.0 s, warn 0.5 s, blast 1.0 s), 1 HP + knockback, not death. `V2 offset = 1.0` staggers them.
- **Spring `S`:** launches ~5.6 tiles up and refills DJ (`S direction = Vector2(1, -1)` for an angled launch).
- **Turret `T`:** falls with gravity, so it must stand on a floor; needs line of sight; give the player cover (a solid block) on its approach; a perch wider than 1 tile right under it blinds it. **Drone `D`:** hovers, patrols ±50 px around its cell (`D patrol_distance = 24.0`), sees 120 px, charges straight, stuns on walls: give it a wall/boiler to crash into.

## Dialogue (place via props, text verbatim)

- **a01** `!` speaker_name `"Parní město"`, dialogue_pages `Array[String](["Horská stezka končí pod hradbami Parního města. Město šplhá po svahu hory patro nad patrem — továrny, komíny a nahoře citadela korporace. Nad ní už je jen holá skála.", "Brána je zavřená. Dovnitř vedou jen odpadní stoky a nákladní pásy, které svážejí fialové krystaly."])`
- **a07** `7` Vesper dialogue_pages `Array[String](["Pst! Sem, než tě chytí reflektor. Ty jsi Robin z odboje? Mira hlásila, že přijdeš.", "Jsem Vesper. Dřív jsem korporaci stavěla lisy, teď je rozebírám. Krystaly ze Smallville jedou po pásech do rafinerií a odtud nahoru do citadely.", "Hlavní sídlo korporace je vytesané do skály pod vrcholem hory a z něj vede velká šachta až k jádru.", "Lez přes továrny a Horní město, za citadelou začíná horská stezka. Otis tě čeká ve starých dílnách za branou sídla. Já tě najdu dole u reaktoru."])`, repeat_dialogue_pages `Array[String](["Lisy bijí v rytmu. Počkej, až se zvednou, a pak běž."])`
- **b01** `!` speaker_name `"Hlas Korporace"`, dialogue_pages `Array[String](["Pracovníci! Týdenní kvóta byla navýšena o třicet procent. Korporace děkuje za vaši oddanost.", "Hlaste každou podezřelou osobu. Odboj je nemoc. Korporace je lék."])`
- **b04** `8` Hron dialogue_pages `Array[String](["Nová tvář? Neboj, křičet nebudu. Dvanáct hodin u lisu a za to talíř polévky.", "Ty krystaly, co tu lisujeme, v noci svítí. A lidi z rafinerie kašlou fialově.", "Směna 3? Pamatuju. Sjeli dolů a výtah se vrátil prázdný. Nahoře řekli: neptat se.", "Jestli jdeš proti nim, jdi přes rafinerii a výtahovou šachtou nahoru na střechy."])`, repeat_dialogue_pages `Array[String](["Já tě neviděl. Nikdo tě tu neviděl."])`
- **c01** `!` speaker_name `"Poplach"`, dialogue_pages `Array[String](["Sirény! Nad Náměstím Korporace se rozblikaly rudé majáky — někdo tě nahlásil.", "Nahoru k citadele vede jediná cesta: Hodinovou věží a po vnitřní hradbě."])`
- **c04** `!` speaker_name `"Vesper (vysílačka)"`, portrait_texture `"res://assets/npc/vesper_portrait.png"`, dialogue_pages `Array[String](["Vidím tě z rafinerie! Nad tebou je už jen citadela a za ní holá severní stěna.", "Sídlo korporace je vysoko ve skále nad ní. A Robin... v citadele tě korporace nebude jen hledat. Bude tě lovit."])`
- **d04** `!` speaker_name `"Deník vrtu"`, dialogue_pages `Array[String](["Vrt 7: hloubka 11 400 m. Gravitační anomálie v okolí jádra rostou o dvanáct procent denně.", "Rozkaz vedení: těžbu nezastavovat. Evakuaci Smallville urychlit."])`
- **d06** `!` speaker_name `"Nad městem"`, dialogue_pages `Array[String](["Pod tebou leží Parní město v páře, za ním Smallville a rokle. Nad tebou se zvedá holá severní stěna hory.", "Vysoko ve skále blikají rudá světla — Hlavní sídlo korporace. Tam vede cesta dál."])`
- **d07** `E` next_level `"res://levels/c4/chapter4.tscn"`, stage_title `"KAPITOLA 3: PARNÍ MĚSTO"`, stage_index `3`, max_stage_crystals `12`
- **a01, b01, c01, d01**: `room checkpoint = true`

## Layout

Fixed positions (screens, top-left; y grows downward, so the climb goes to negative y). Don't move or resize rooms.

```layout
chapter res://levels/c3/chapter3.tscn
start_items wrench
hint_up_exits
c3_a01 0 0
c3_a02 1 -2
c3_a02b 2 -1
c3_a03 2 -2
c3_a04 3 -4
c3_a05 4 -4
c3_a06 5 -5
c3_a07 5 -6
c3_b01 6 -6
c3_b01b 7 -7
c3_b02 8 -7
c3_b03 8 -8
c3_b04 9 -8
c3_b05 9 -9
c3_b05b 10 -10
c3_b06 11 -10
c3_b07 11 -11
c3_c01 12 -11
c3_c02 13 -12
c3_c03 14 -14
c3_c03h 15 -12
c3_c04 14 -15
c3_c04b 13 -15
c3_c04c 12 -15
c3_c04d 12 -14
c3_c04e 13 -14
c3_c04f 14 -17
c3_c04g 13 -17
c3_c05 15 -15
c3_c06 15 -16
c3_d01 16 -16
c3_d02 18 -17
c3_d03 19 -19
c3_d04 20 -19
c3_d05 20 -21
c3_d06 21 -21
c3_d07 22 -21
```

## Rooms

Fixed section boundaries: **a07 → b01**, **b07 → c01** and **c06 → d01** all open at h1: row 0 solid across the edge, rows 1–4 open on both sides of the edge (rows 5+ may be wall). All other entries/exits are agreed inside a section. "floor hole" = you arrive by jumping up through the bottom row; "top" = you leave through the top row.

| id | size | from → to | challenge | elements | diff | crystal | CP |
|---|---|---|---|---|---|---|---|
| c3_a01 | 2×1 | start (L, h1) → a02 (top, right screen) | The mountain trail ends under the lowest city wall: banners, a searchlight pylon, a rubble ramp and scaffold up to a drain opening high in the wall. | scaffold, `!` | 1 | — | ✔ |
| c3_a02 | 1×2 | a01 (floor hole) → a03 (R, top screen) | Drainage culvert climbing up inside the wall: steam pipes vent upward (time the climb), a turret on the top ledge — approach behind a pipe block (cover). | vents, turret, climb | 3 | — | — |
| c3_a03 | 2×1 | a02 (L) → a04 (top, right screen) | Freight yard terrace: belts carry ore crates; climb crate stacks; a guard on a container roof; the gantry crane. | belts, guard, crates | 2 | **Skill detour**: crystal on top of the crane, a harder wall-jump line up its legs. | — |
| c3_a04 | 1×2 | a03 (floor hole) → a05 (R, top screen) | Pipe wall: wall jumps between giant vertical pipes, grates on brackets, vents out of pipe joints. | wall jumps, grates, vents | 3 | **Secret passage**: hidden pocket in the wall (`F` + `c`). | — |
| c3_a05 | 1×1 | a04 (L) → a06 (R) | **Press** intro in the gate's cargo tunnel: from the entry you watch a demo press slam a crate on a dead-end shelf; then one press over the path (period 2.4, 3+ safe tiles both sides); then two as a wave. | **presses**, belt | 2 | — | — |
| c3_a06 | 1×2 | a05 (L bottom) → a07 (top) | Slum stacks: scrap shacks clinging to the inner wall, stacked up; DIY spring lifts (`S`), grates, tarps. Left wall of the top screen closed. | springs, grates, climb | 3 | **Key/backtrack**: key on a shack roof off the path, caged crystal by the top exit. | — |
| c3_a07 | 1×1 | a06 (floor hole) → b01 (R, h1 fixed) | Breather: Vesper's hideout in a shack under the pipes. | Vesper `7` | 1 | — | — |
| c3_b01 | 2×1 | a07 (L, h1 fixed) → b02 (R) | Factory gate: loudspeaker pylon (`!` Hlas Korporace), banners, a belt line, a guard on the loading dock. | belt, guard, `!` | 2 | — | ✔ |
| c3_b02 | 1×2 | b01 (L bottom) → b03 (top) | Press stairs: a stair of belts and landings climbing up through a column of presses (each press over a belt, stop on the brass plates between them). | presses, belts | 4 | **Mechanic trick**: stand on a press housing (solid) to reach a crystal on a pipe ledge. | — |
| c3_b03 | 1×1 | b02 (floor hole) → b04 (R) | Boiler hall: a drone patrols between boilers, vents on the boiler tops; bait it into a boiler, stomp it or slip past. | drone, vents | 3 | — | — |
| c3_b04 | 1×1 | b03 (L) → b05 (top) | Breather: workers' canteen, Hron; beams up through a hatch. | Hron `8` | 1 | — | — |
| c3_b05 | 2×1 | b04 (floor hole, left screen) → b06 (R); branch up to b05b | Refinery: blight spills burst from the floor (`I`), belts with ore, one press over a belt, a turret on a catwalk; a ceiling hole in the right screen leads up to b05b. | crystal spikes, belt, press, turret | 4 | — | — |
| c3_b05b | 1×1 | b05 (floor hole) ↔ b05 | Side gauntlet, the stamping room: presses over grates, wall jumps, crystal at the end; drop back down the hole. Left, right and top walls closed. | presses, grates, wall jumps | 4 | **Side gauntlet** | — |
| c3_b06 | 1×2 | b05 (L bottom) → b07 (top) | Freight lift shaft: springs (pneumatic lifts), grates, vents. Left wall of the top screen closed (b05b is there). | springs, grates, vents | 3 | **Secret passage**: hidden maintenance niche (`F` + `c`). | — |
| c3_b07 | 1×1 | b06 (floor hole) → c01 (R, h1 fixed) | Refinery roof: belts on the roof, a guard, grates; step down to the street. | belts, guard, grates | 2 | — | — |
| c3_c01 | 2×1 | b07 (L, h1 fixed) → c02 (top, right screen) | Corporate Plaza under alarm (`!`): the CEO statue, plaza steps with 2 guards, a drone over the fountain; climb the grand stair to a balcony hole. | guards ×2, drone, `!` | 2 | — | ✔ |
| c3_c02 | 1×1 | c01 (floor hole) → c03 (R) | Barricade street: a turret standing on a crate behind the barricade, burst pipes venting, crates as cover. | turret, vents | 4 | — | — |
| c3_c03 | 1×3 | c02 (L bottom) → c04 (top) | Clock Tower: climb the inside; the clock's hammer presses strike the beams you climb (time each step), brass gear platforms, grates; a rest floor every screen. Left walls of the two upper screens closed. | presses, grates, wall jumps | 4 | **Skill detour**: crystal off the climb near the clock face. | — |
| c3_c04 | 1×1 | c03 (floor hole) → c05 (R) | Breather on the tower gallery: Vesper on the radio (`!`), the citadel above. | `!` | 1 | — | — |
| c3_c05 | 1×1 | c04 (L) → c06 (top) | Cable gantry over the abyss: belts on narrow gantries, crumbling grates, pits into the void (nothing below). | belts, grates, pits | 4 | **Key/backtrack** | — |
| c3_c06 | 1×1 | c05 (floor hole) → d01 (R, h1 fixed) | Top of the inner wall: a guard on the wall walk, a searchlight pylon; short. | guard | 2 | — | — |
| c3_d01 | 2×1 | c06 (L, h1 fixed) → d02 (R) | Citadel gate under sirens: blast-door presses in the gateway, Kvido; then the **miniboss Věžní kanonýr** (`(`) on a ceiling rail over the inner court, springs, vents; arena gates `|`. | presses, Kvido, miniboss, springs, vents | 3 | — | ✔ |
| c3_d02 | 2×2 | d01 (L, bottom-left screen) → d03 (top, top-right screen) | Security court: climb a two-screen courtyard of pillars and balconies; two drones, a guard, cover pillars to bait the drones into. | drones ×2, guard | 4 | **Secret passage**: hidden pocket behind a balcony wall (`F` + `c`). | — |
| c3_d03 | 1×2 | d02 (floor hole) → d04 (R, top screen) | Press shaft: climb a narrow shaft past presses that slam over every ledge; faster rhythm (period 1.6–1.8), wave offsets. | presses, wall jumps | 4 | **Skill detour** | — |
| c3_d04 | 1×1 | d03 (L) → d05 (top) | Breather: an abandoned control room, the drill log terminal (`!` Deník vrtu). | `!` | 1 | — | — |
| c3_d05 | 1×2 | d04 (floor hole) → d06 (R, top screen) | Steam elevator: springs and vents up the citadel tower, a turret on a balcony. | springs, vents, turret | 4 | **Mechanic trick**: an angled spring or a press housing launches you to a high crystal (must also be reachable by the checker). | — |
| c3_d06 | 1×1 | d05 (L) → d07 (R) | Terrace above the city: the city below, the bare north face and the HQ lights above (`!` Nad městem); short and safe; open air under a solid top row. | `!` | 1 | — | — |
| c3_d07 | 2×1 | d06 (L) → E (R) | The citadel's back workshops: last presses and belts, a guard; `E` at the back gate on the right (→ c4). | presses, belts, guard | 4 | **Key/backtrack** | — |

Crystal route order: skill (a03) → secret (a04) → key (a06) → trick (b02) → gauntlet (b05b) → secret (b06) → skill (c03) → key (c05) → secret (d02) → skill (d03) → trick (d05) → key (d07).
Enemies: guards a03, b01, b07, c01 ×2, c06, d02, d07 = 8; turrets a02, b05, c02, d01, d05 = 5; drones b03, c01, d02 ×2 = 4 → 17.
Travel: ↑ and → only; the chapter climbs 21 screens to the citadel.

## Sketches

### c3_a01 — city wall verge
```
   0123456789012345678901234567890123456789
10 ......................&&&&&&&&&&&&&...&&
 9 ........................&...qqqbqqqqqqq&
 8 ............................qqoqqoqqqoq&
 7 ............................qqlqgqqqqql&
 6 ............................&&&&&&&&&&&&
 5 .....................WWWW...&&&&&&&&&&&&
 4 #..............WWW....W.....&&&&&&&&&&&&
 3 #..............W......W.....&&&&&&&&&&&&
 2 #.........ZZZ..W..WW..W.....&&&&&&&&&&&&
 1 #l@.g.!ZZZZZZ.pW..WWx.W...xl&&&&&&&&&&&&
 0 #________________%%%%_______&&&&&&&&&&&&
```
```props
room checkpoint = true
! speaker_name = "Parní město"
! dialogue_pages = Array[String](["Horská stezka končí pod hradbami Parního města. Město šplhá po svahu hory patro nad patrem — továrny, komíny a nahoře citadela korporace. Nad ní už je jen holá skála.", "Brána je zavřená. Dovnitř vedou jen odpadní stoky a nákladní pásy, které svážejí fialové krystaly."])
```
- Start ledge cols 1-5 h1 (`@` col 2). Rubble ramp h2 (cols 7-9) and h3 (cols 10-12), scaffold h5 (cols 15-17) and h6 (cols 21-24), wall-walk ledge h7 (cols 28-38): every rise is 1-2, every gap 2-3, a fall only drops to the ground.
- Exit: top-row hole cols 35-37 above the h7 ledge (a02 floor hole cols 15-17), flanked by lamps; corp banners and pylon on the verge, blight patches in the ground.

### c3_a02 — drainage culvert
```
   01234567890123456789
21 ..........&&&&&&&&&&
20 ............qqqq&&&&
19 ...........qqqq.qq&&
18 .........qqqoq...qq&
17 .......qqqqqqq...qq&
16 &....oqqqqqqqq...qq&
15 &...qqqqqqbqqqqqqqq.
14 &qqqoqqqqqqqqqqqqqq.
13 &qqqqqqqqqqqqBBoqqq.
12 &qqqqqbqqqqlqBBqqTq.
11 &qqqqqqqqq<BBBBBBBB&
10 &qqqqoqqqqqqqqqqqqq&
 9 &qlq^qqqqVqq.qoq.qq&
 8 &BBBBBBB>Bq...q...q&
 7 &qqqqqqqqqq...q...q&
 6 &qqqo.qqqVq...^..lq&
 5 &qqq...qqB<BBBBBBBB&
 4 &qqq...qqqqqqqqqqqq&
 3 &qlq...qqVqqqqqqqqqq
 2 &BBBBBBBqBqqqqqqqqqq
 1 &qlxqqgqqqq@qqqqqqqq
 0 BBBBBBBBBBBBBBB...BB
```
```props
V idle_time = 2.0
V2 offset = 1.0
V3 offset = 2.0
```
- Entry: floor hole cols 15-17 (a01 cols 35-37), ledge cols 3-14 h1 (`@` col 11). Slabs h3 (cols 1-7), h6 (cols 11-18), h9 (cols 1-7), h12 (cols 11-18): rises 2/3/3/3 across 3-wide gaps (cols 8-10) that each hold a pipe stub with a vent (idle 2.0 / warn 0.5 / blast 1.0 s, offsets 0 / 1.0 / 2.0): jump in the quiet window; a hit is 1 HP + knockback, never death.
- Top slab h12: 2-high pipe block (cols 13-14) is the cover from the turret (col 17); hop it, then jump or stomp the turret to the exit R at h12-h15 (a03 h1-h4). A fall always lands on a lower slab or the entry floor.
- **Tightened:** slabs h6, h9 and h12 have barbed lips, two single spikes on the slabs break a blind run.

### c3_a02b — overflow chamber
```
   01234567890123456789
10 &&&&&&&&&&...&&&&&&&
 9 &qqqqqqqqqqqqqqqqqq&
 8 &qqqoqqqqqqqqqqoqqq&
 7 &qqqqqqqq==qqqqqqqq&
 6 &qqqqqqqqqqqqqqqqHq&
 5 &qqoqqqqqqqqqqBBBBB&
 4 &qqqqqqqqqqqqqqqqqq&
 3 qqqqqqqqqqqqqqqqqqq&
 2 qqqqqqqqqqqqqqqqBBB&
 1 q@lqqVqqqVqqqqqqBBB&
 0 BBBBBBBBBBBBBBBBBBB&
```
```props
V2 offset = 1.0
```
- Second way a02 -> a03: skips the upper culvert with the turret.

### c3_a03 — freight yard
```
   0123456789012345678901234567890123456789
10 &&&&.............&&&&&&&&&&&&...&&&&&&&B
 9 &qq...............qqqqqqqqq............B
 8 &qqq.............qqqq.qqqqq............B
 7 &qbqq..........qqqqq...qqqq...........CB
 6 &qqqqq........qqqqqq...oqqq..l..g....BBB
 5 &q..qqqq.....qqqqbqq...qqqq.&&&&&....BBB
 4 .q..qqqqqqqqoqqqqqqqqGqqqqq.&&&&&....BBB
 3 .qqqoqqqqqqqqqqqqZZZoZZZZZq.&&&&&....BBB
 2 .qqqqqqqqqqqqWWqqZZZZZZZZZq.&&&&&....BBB
 1 .l@gqqqqqWqqqWWlqZZZZZZZZZx.&&&&&xl.gBBB
 0 &ZZZZ~~~~~...ZZZZZZZZZZZZZ%%&&&&&ZZZZBBB
```
- Entry ledge cols 1-4 h1, belt cols 5-11 (along the travel direction; a crate at col 9 to hop), crate stack h3 (cols 13-14), container roof h4 (cols 17-25) with the guard (hop or stomp), gap 2, terrace h6 (cols 28-32) under the top hole cols 29-31 (a04 floor hole cols 9-11). Falls land on the yard floor.
- Skill crystal: crane tower (cols 37-39, top h7, crystal col 38) is visible from the whole yard; reach it with a running jump from the terrace edge (4-tile gap, +1) or climb the tower face from the yard floor.

### c3_a04 — pipe wall
```
   01234567890123456789
21 &&&........&&&&&&&&&
20 ............qqqqqqq&
19 ...........qoqqq.qq&
18 ..........qqqqq...q&
17 .........qqqqVq...q&
16 .......qqqqqBBB...q&
15 &&&..qqqqqoqBBBqqqq.
14 &qqqVqqqqqqqBBBqqqq.
13 &&&BBBBBB>qqBBBqqqq.
12 &&&BFFFFFqqqBBBlqVq.
11 &&&BFcFFFqqqBBBBBBB&
10 &&&BBBBBBqqBBBBBBBB&
 9 &&&BBBBBBqq<BBBBBBB&
 8 &&&BBBBBBqq<BBBBBBB&
 7 &&&BBBBBBq==BBBBBBB&
 6 &&&BBBBBBqqqBBBBBBB&
 5 &&&BBBBBBqqqBBBBBBB&
 4 &qq.qqqqqqqqq.qq.qq&
 3 &q...qqqqqqq......q&
 2 &q...qqqqqqq......q&
 1 &qg..@qlqqqq..x.l.q&
 0 BBBBBBBBB...BBBBBBBB
```
```props
V idle_time = 1.6
V2 offset = 0.8
V3 offset = 1.6
```
- Entry: floor hole cols 9-11 (a03 cols 29-31), ledges cols 1-8 and 12-18 h1 (`@` col 5), pipes hang 4 above them. Chimney cols 9-11 between two giant pipes (wall jumps / climbing, grate bracket h8 cols 10-11), rest on the left pipe top h14 (cols 3-8, vent col 4), then climb the tall right pipe face to its top h17 (cols 12-14, vent col 13) and step off onto the exit ledge h12 (cols 15-18, vent col 17) to exit R (rows 12-15). Vents idle 1.6 s, offsets 0 / 0.8 / 1.6.
- Secret: the brass stub on the right face (col 11, standing h11) points into the left pipe; the whole pocket (cols 4-8, h11-h12, crystal col 5) is `F`, solid pipe cols 1-3 between it and the room edge.
- **Tightened:** the right pipe is spiked h8-h9 behind the bracket, the left pipe has a barbed top: change walls in time, land on top.

### c3_a05 — cargo tunnel presses
```
   01234567890123456789
10 &........&&&&&&&&&&&
 9 ..........qPP&&&&&&&
 8 .........qqqq&&&&&&&
 7 .......qqbqqq&&&&&&&
 6 &....qqqqqqqW&&&&&&&
 5 &qqqqB~~~~~~~&&&&&&&
 4 .qqqqPPqqqPPqqqPPqq.
 3 .qqoqqqq.qqqqo.qqqq.
 2 .qqqqqq...qqq...qqq.
 1 .l@gqqq.l.qqq...qlq.
 0 &BBBBBBBBBBB~~~BBBBB
```
```props
P reach = 3
P1 reach = 2
P period = 2.4
P3 offset = 0.6
P4 offset = 1.2
```
- Entry hall cols 1-4 h1 (`@` col 2). P1 = demo press on the dead-end shelf (h6, belt cols 6-12 into the wall at col 13; housing cols 11-12 at h9, reach 3) slams the crate; it is in view from the entry and off the walking line. Shelf reached by a 5-high jump, never needed.
- Walking tunnel 4 tall (3 under heads): P2 cols 5-6 alone (period 2.4: 0.4 s shake, 0.45 s slam, rest safe; 3 safe tiles before cols 2-4, 3 after cols 7-9), then the wave P3 cols 10-11 (offset 0.6) and P4 cols 15-16 (offset 1.2) with 3 safe tiles between (cols 12-14, floor belt there) and 3 after (cols 17-19). All reach 3.

### c3_a06 — slum stacks
```
   01234567890123456789
21 ........&&&&&&...&&&
20 ...........zzzzzzzz&
19 ........zzzzzzzzzWW&
18 .........zzzzzzzzLz&
17 .........zzzzzlzzLC&
16 ......zzzzzz<RRRRRR&
15 .......tzzzz<WWWWWW&
14 ....zzzzzzzzzWWoWWW&
13 .....zzzzz==zWWWWoW&
12 ..zzzzzzzzzzzWWWWWW&
11 ZzzSzzlzzzzzzzzzzzz&
10 ZRRRRRRR>zzzzzzzzzz&
 9 ZWWWWWWWz....z....z&
 8 ZWWWoWWWz....z....z&
 7 ZWWWWWWbz....z....z&
 6 ZWWWWWWWzzzzSzlzzzz&
 5 Zzzzzzzzzz<RRRRRzzz&
 4 .....tzzzzzoWWWWzKz&
 3 ....zzzzzzWWWWWWRRR&
 2 .zzzzzzzzzWWWbWWWWW&
 1 .lz@zgzzSzWWWWWWWWW&
 0 ZZZZZZZZZZZZZZZZZZZ&
```
- Entry L at h1 (rows 1-4), ledge cols 1-7 (`@` col 3). Spring 1 (col 8) lifts onto shack roof h6 (cols 10-15); spring 2 (col 12) onto the left shack roof h11 (cols 1-7); then spring 3 (col 3) or the grate step h14 (cols 10-11) up to the top shack roof h17 (cols 13-18) under the exit hole cols 14-16 (a07 floor hole cols 14-16). Left wall of the top screen closed.
- Key/backtrack: key `K` on the low side-shack roof (h4, cols 16-18, a 2-drop from the first roof); the caged crystal sits at col 18 on the top roof behind key block `L` (col 17) under a plank slab, next to the exit hole.
- **Tightened:** every shack roof a spring throws you at has a barbed eave.

### c3_a07 — Vesper's hideout
```
   01234567890123456789
10 ...&&&&&&&&&&&&&....
 9 &BBBBBBBBBBBBBBBB...
 8 &qqqqq.qqq.qqqq.....
 7 &qoqq...q...qqqo...&
 6 &qqqq...q...qqqqq..&
 5 &qqZZZZZZZZZZqqqqqq&
 4 &qqWqqqqqqqqqqqqqqq.
 3 &qqWqqoqqqbqqqqqqqq.
 2 &qqWqqqqqqqqqqqqqqq.
 1 &qxWqqfq7qqqqlqqqg@.
 0 &ZZZZZZZZZZZZZ...ZZZ
```
```props
7 dialogue_pages = Array[String](["Pst! Sem, než tě chytí reflektor. Ty jsi Robin z odboje? Mira hlásila, že přijdeš.", "Jsem Vesper. Dřív jsem korporaci stavěla lisy, teď je rozebírám. Krystaly ze Smallville jedou po pásech do rafinerií a odtud nahoru do citadely.", "Hlavní sídlo korporace je vytesané do skály pod vrcholem hory a z něj vede velká šachta až k jádru.", "Lez přes továrny a Horní město, za citadelou začíná horská stezka. Otis tě čeká ve starých dílnách za branou sídla. Já tě najdu dole u reaktoru."])
7 repeat_dialogue_pages = Array[String](["Lisy bijí v rytmu. Počkej, až se zvednou, a pak běž."])
```
- Entry: floor hole cols 14-16 (a06 cols 14-16), ledge cols 17-19 h1 (`@` col 18) and floor cols 1-13. Vesper (col 8) in the tarp shack (roof h6, cols 3-12), resistance banner col 6, blight col 2, corp banner col 17, lit windows, pipes under the ceiling. No hazards.
- Exit R at h1: row 0 solid across the edge, rows 1-4 open at col 19 (b01 fixed boundary); top row solid.

### c3_b01 — factory gate
```
   0123456789012345678901234567890123456789
10 &&&&............&&&&&&&&&&&&&&&&&...&&&&
 9 &qq.............qqBBBBBBBBBBBBBBqqqqqqq&
 8 &qqq...........qqqqqqqq.qqq.qqqqqqqqqqq&
 7 &qqoq........qqqoqqqqq...q...qoqqqoqq.q&
 6 &qqqqqq....qqqqqqqqqqq...q...qqqqqqq...&
 5 &q.qqqq.qoq.qqq.qqqqqq...q...qqqoqqq...&
 4 ....qq...q...q...qqqqqlqqGqqgqqqqqqq....
 3 ....qq...q...q...qqqBBBBBBBBBBqqqqSq....
 2 ....qq...q...q...qWWZZZZZZZZZZqqqqWqqqq.
 1 .g@q!pqqqqqqqlqxqqWWZZZZZZZZZZqqgqWqlql.
 0 &BBBBBB~~~~~~~BBBBBBBBBBBBBBBBBBBBBBBBB&
```
```props
room checkpoint = true
! speaker_name = "Hlas Korporace"
! dialogue_pages = Array[String](["Pracovníci! Týdenní kvóta byla navýšena o třicet procent. Korporace děkuje za vaši oddanost.", "Hlaste každou podezřelou osobu. Odboj je nemoc. Korporace je lék."])
```
- Entry h1 (col 0, rows 1-4 open, row 0 solid), safe plate cols 0-6 with `@`, the loudspeaker pylon and a corp banner; exit h1 at col 39 (rows 1-4 open) into the bottom screen of b02. Belt cols 7-13 (optional, runs right).
- Loading dock: crate stairs h2 -> h3, steel deck h4 (cols 20-29, 10 wide) with a guard patrolling it (hop or stomp), then a 3-tile drop to the street plate cols 30-39.

### c3_b01b — factory roof
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 .....\..............
 6 ....................
 5 .................l..
 4 ................&&&&
 3 ................&&&&
 2 ................&&&&
 1 ..g..G...&.@....&&&&
 0 &&&&&&&&&&&&&...&&&&
```
- Second way b01 -> b02: spring through the skylight; the first tower clock, long before the clock roofs.

### c3_b02 — press stairs
```
   01234567890123456789
21 &&&&&&&&&&&&&....&&&
20 &&&.qqqqPPqqqqq.qq&&
19 &&...qqqqqqoqq...qq&
18 qq...qqqqqqqqq...qq&
17 qq...qqqqqqqqWWWWqq&
16 qq...lqqqqqqqWWWWql&
15 &qqqqB~~~~~~BBBBBBB&
14 &qqqqqqqqqqqqqqCBq<&
13 &q@qqqqqqqqqqqqqBq<&
12 &WWWWqqqqqqqqqqqqq<&
11 &WWWWqqq.qqq.qqqqq<&
10 &WWWWqq...PP..qqoq<&
 9 &WWWWqq...q...qqqq<&
 8 &WWWWWW...q...qqqq<&
 7 &WWWWWWqlqqqqqlqqq<&
 6 &BBBBBBBB~~~~~Bqqqq&
 5 &qqPPqqPPqqqqqqqqpq&
 4 .qqq.qqqqqq.qqqqWWW&
 3 .qo...qqqq...qqqWWW&
 2 .qq...qqqq...WWqWWW&
 1 .@qgqqqqqq..lWWqWWW&
 0 &BBBB~~~~~~BBBBBBBB&
```
```props
P1 offset = 1.2
P2 reach = 3
P2 offset = 0.6
P3 offset = 0.5
~2 speed = -60
```
- Press stairs, three switchbacks (right, left, right), each 7-8 tiles above the last: tier 1 floor h1, tier 2 floor h7, tier 3 floor h16. Every tier = brass plate, belt under ONE press (housing 2 wide), brass plate, then a crate stack under the next ceiling gap that you jump up through (gap cols 15-18, cols 1-4, exit hole cols 13-16). Belts run with you (right / left / right).
- Timing (period 2.0 s: 0.4 s red shake, slam + hold to 0.85 s, then retract; safe 0.85-2.0 s): P4 housing cols 7-8 (reach 4), P2 cols 10-11 (reach 3, offset 0.6), P1 cols 8-9 (reach 4, offset 1.2). Each head has >=3 free tiles before and after (belt tiles count, the head only covers its 2 columns): stop on the plate, watch the head fall, run on retract. You never have to stand under a head.
- Trick crystal (col 15, h14, hanging beside a pipe over the shaft): too high from the floor (h7 + DJ) and too far from the steps, spikes on the shaft wall (col 18) stop wall-climbing, so run to the belt, jump onto the press housing (cols 10-11, top h11, solid, 4 free tiles above it) and leap from it across the shaft. Standing on the housing is safe.
- **Tightened:** a second press on tier 1 (P3, cols 3-4) two belt tiles before the old one (P4), which falls half a second later: run both in one go, the belt pushes you out of the gap.

### c3_b03 — boiler hall
```
   01234567890123456789
10 &......&&&&&&.....&&
 9 &......qqqqqq.......
 8 &.....qqoqqDqo....q.
 7 BBB...qqVqqqqqqqqqV.
 6 BBBqqqBBBBBBBqqq<BBB
 5 BBBqqqqqq.qqq.qq<BBB
 4 BBBqqoqq...q...oqBBB
 3 BBBlqqqq...q...qqBBB
 2 BBBWWWqq...q...qqBBB
 1 BBBWWWxlq@qglqqqqBBB
 0 BBBBBBBBBBBBB....BBB
```
```props
V2 offset = 1.0
D patrol_distance = 24.0
```
- Arrive through the floor hole (cols 13-16) onto the ledge cols 6-12 (`@`). Climb: crate stack (cols 3-5, h3), jump up through the gap in the catwalk (cols 3-5), cross the catwalk (cols 6-12, h7), running jump over the hole (4 tiles) onto boiler 2 (cols 17-19, top h7) and out through the right wall (rows 7-9, h7). A miss drops you back into b02.
- Drone hovers above the catwalk (col 11, sees 7.5 tiles): when it locks onto you on the crates or the gap it charges into boiler 1 / the catwalk (stun, stomp it) - or slip across the catwalk while it recovers. Vents on the catwalk (col 8) and boiler 2 (col 18): 1 HP, not death; second one offset 1.0 s.
- **Tightened:** boiler 2 has a barbed lip, the running jump over the hole has to land on top.

### c3_b04 — workers' canteen
```
   01234567890123456789
10 &&&&&&&&&&&&&&&....&
 9 .qqqqqqqqqqq...qqoq&
 8 .qqqqqqqqqq.........
 7 .g@lqqoqqoqqoqqWWWW.
 6 BBBBBqqqqqqqq.......
 5 &&&&&qqqq.qoqql.....
 4 &&&&&qqo...qqWW.....
 3 &&&&&qoq...qqqqq....
 2 &&&&&.qq...WWqqqqqq&
 1 &&&&&WWlq8qqgqqqqxq&
 0 &&&&&BBBBBBBBBBBBBB&
```
```props
8 dialogue_pages = Array[String](["Nová tvář? Neboj, křičet nebudu. Dvanáct hodin u lisu a za to talíř polévky.", "Ty krystaly, co tu lisujeme, v noci svítí. A lidi z rafinerie kašlou fialově.", "Směna 3? Pamatuju. Sjeli dolů a výtah se vrátil prázdný. Nahoře řekli: neptat se.", "Jestli jdeš proti nim, jdi přes rafinerii a výtahovou šachtou nahoru na střechy."])
8 repeat_dialogue_pages = Array[String](["Já tě neviděl. Nikdo tě tu neviděl."])
```
- Breather, no hazards. Enter left at h7 (rows 7-9 open) on the brass mezzanine cols 0-4 (`@`), drop to the canteen floor, Hron at col 9. Then up the plank beams (h3, h5, h8) to the hatch in the ceiling (cols 15-18).
- A corp banner and a blight crack in the corner show the corp and the damage.

### c3_b05 — refinery
```
   0123456789012345678901234567890123456789
10 &&&&&&&&&&&&&........&&&&&&&&&&&&&....&&
 9 &BBBBBBBBBBBB.........qqqqqqqqqoqqqqoqq&
 8 &...qqqqqqqqq........qqqqoqqqqqqqqqllqq&
 7 ...qoqqqqqgqqqq.....qqqqgqqqqBBBBBBBBBq&
 6 ...oqqqqoqqqqoqqqqqqqqqo.qqqqqqqqBBqqTq&
 5 ...qqq.qqqqqqq.qqqqqqqo...qqqqqqqPPqqBB&
 4 .qqqq...qqqqq...qqqqqqq...qBBqqqqqqqqqq.
 3 &qqqo...qoqqq...qqqqqWW...qqqqqqqqqqqqq.
 2 &qqqq...qqqqq...qqqqqWWqqqqqqZqqqqqqqqq.
 1 &qgqqpqlqqq@qlqqqqqqlWW^^^BB^Zqlqqqqqqq.
 0 &BBBBBBBBBBBBBB....BBBBBBBBBBB~~~~~~~~B&
```
```props
P reach = 4
```
- Arrive through the floor hole (cols 15-18) onto the ledge cols 5-14 (`@`), cross it (4 tiles), plate cols 19-20, then the crate stack (cols 21-22, h4) - cover from the turret - and the blight spills (`I`, cols 24-26) in their 2 s cycle; belt cols 30-37 (runs right) with ONE press (housing cols 33-34, reach 4, period 2.0, slam 0.4-0.85 s): 3 free tiles before (30-32), 3 after (35-37). Exit h1 at col 39. Cover stub col 29 (h3) hides you from the turret on the shelf (cols 37-38, h6, turret at the left end of the perch so it sees the floor); the pipe above the press blocks its line to the catwalk.
- Branch (optional): crate stack h4 -> bracket h5 (cols 27-28) -> catwalk h8 (cols 29-37, lamps frame the hole), then jump + DJ through the ceiling hole (cols 34-37) up to b05b.
- **Tightened:** the blight spills are gone: spikes with one two-tile brass pad between the crates and the cover stub.

### c3_b05b — stamping floor
```
   01234567890123456789
10 ...&&&&&&&&&&&&&&&&&
 9 ....PPqqqPPqqq.qoqq&
 8 ....qqqqqqqqq...qqq&
 7 .C...qqqoqqqq...qoq&
 6 &BBqqqqqqqqqq...qqq&
 5 &BB=========qqqgqqq&
 4 &BB<q.qqqqqqqqq.qqq&
 3 &BB<...qqqqqlq...qq&
 2 &BB<...qqqoqWW...qq&
 1 &BB<...lq@qqWW...lq&
 0 &BBBBBBBBBBBBB....B&
```
```props
P reach = 3
```
- Side gauntlet (4/5), walls closed. You pop up out of the b05 hole (cols 14-17) next to the ledge cols 4-13 (`@`, floor tunnel under the bridge). Crate step (cols 12-13, h3) -> grate bridge (cols 3-11, h6, 2-tile grates fall 0.5 s after landing, so keep running) under TWO presses (housings cols 9-10 and 4-5, reach 3, period 2.0, same offset). Free tiles: crate + col 11 before P2, cols 6-8 between, cols 1-3 after.
- You run left, so P2 comes first: cross it in its safe window (>= 0.85 s into its cycle) and you reach P1 ~0.6 s later, still inside its safe 0.85-2.0 s. Crystal on the pillar (cols 1-2, h7); spikes on its face under the bridge stop you from wall-climbing it from the floor. Return: jump off the pillar, walk right along the floor and drop into the hole.

### c3_b06 — freight lift shaft
```
   01234567890123456789
21 &&&&&&&....&&.......
20 &qqqoqqqqqqq........
19 &qq.qqqqqqqqq.......
18 &q...qqqqqqqoq......
17 &q...qqqqqqqqqq.....
16 &q...qqqqSqgqVqqg...
15 &q...q<BBBBBBBBqq...
14 &qqqqqqqqqqqqqqqq&&&
13 &qqoqqqqqqqqqqoqq&&&
12 &qqqqqqqq.qqq.qoq&&&
11 &qqSqqqq..lq.l.qq&&&
10 &======q...q...qqFF&
 9 &qqqqqqq...o...lqFc&
 8 &qqoqqqqqqqqqBBBB&&&
 7 &qqqqqoqqqqqqqqqq&&&
 6 &qqqqqqqlSqVqqqqq&&&
 5 &qqq.qq<BBBBBBB.qqq&
 4 .qq...qqqqqqqq...qq&
 3 .qq...qqqqoqqq...qq&
 2 .qq...qqqqqqqq...qq&
 1 .@qlqSqg^^^^^^^^^^^&
 0 &BBBBBBBBBBBBBBBBBB&
```
```props
V2 offset = 1.0
```
- Enter left h1 (rows 1-4 open), `@` on the entry ledge. Pneumatic lifts: spring 1 (col 5) -> platform A (h6, cols 8-14, vent col 11) -> spring 2 (col 9) -> grate ledge (h11, cols 1-6) -> spring 3 (col 3) -> platform C (h16, cols 7-14, vent col 13) -> spring 4 (col 9) straight up through the exit hole (cols 7-10), DJ off the spring to land on b07. Rest ledge on each platform; a miss drops you to the one below.
- Secret (2x2 `F` pocket, crystal `c` at col 18 row 9): in the thick right wall past the dead-end shelf (cols 13-16, h9, a lone lamp) - jump from platform A to the shelf and walk into the wall; col 19 stays solid next to the edge. Nothing else marks it.
- **Tightened:** platforms A and C have barbed lips, spikes on the floor under the lifts.

### c3_b07 — refinery roof
```
   01234567890123456789
10 &&&.................
 9 &...................
 8 &qqqq.....q.........
 7 &qqqqqq...q.........
 6 &qqoqqoq..q.........
 5 &qq.qqq.qqq.........
 4 &q...q...qq..l..G...
 3 &q...q...oq..RR~~~=.
 2 &q...q...qq..WW.....
 1 &xqqpqgqaqql@WW.....
 0 &BBBBBB....BBBBBBBB&
```
- Arrive through the floor hole (cols 7-10) onto the ledge cols 11-13 (`@`) or the left ledge cols 1-6. Hop the crates (cols 13-14, h3) onto the roof deck (h4): belt cols 15-17 (runs right) with a guard patrolling it, then a rotten grate (col 18) and a 3-tile drop to the street at the right wall (exit h1, rows 1-4 open, row 0 solid).
- Open smog sky above the roof, refinery facade behind, a corp pylon and a blight crack on the left ledge.

### c3_c01 — Plaza under alarm
```
   0123456789012345678901234567890123456789
10 ###..............######.....############
 9 #.................qqqqqqqqqqqqqqqq###qq#
 8 #qoqq............qqqqqgqqqoqGqlqqq###qo#
 7 #qqqqqq........qqqqqqq#########gpq###ql#
 6 #q.qqqqoq....qqqqqq#####################
 5 #...qqqqqqqqqqqqqqq#####################
 4 ....qqBBBqq.Dqqq########################
 3 ....qqBBBq...qGq########################
 2 ....qBBBBB...###########################
 1 .@q!gBBBBBlp.###########################
 0 ########################################
```
```props
room checkpoint = true
! speaker_name = "Poplach"
! dialogue_pages = Array[String](["Sirény! Nad Náměstím Korporace se rozblikaly rudé majáky — někdo tě nahlásil.", "Nahoru k citadele vede jediná cesta: Hodinovou věží a po vnitřní hradbě."])
D patrol_distance = 24.0
```
- Entry h1 (cols 0-4, `@` col 1, rows 1-4 open at col 0, row 0 solid). Fountain tiers h2/h4 (cols 5-9), the drone hovers behind it (col 12, out of sight of the entry ledge): step onto the fountain, it locks and charges into the stone, stunned 1 s - stomp it or slip by. Grand stair: landings h2 (cols 13-15, guard), h4 (16-18), h6 (19-21), balcony h7 (22-30, guard); every rise is 2 or less, stomp-bounce the guards.
- Exit: hole in the top row (cols 23-27) above the balcony - jump up through it (c3_c02 floor hole cols 3-7). Right of the balcony the CEO statue on its pedestal (cols 31-38) fills the corner; the whole facade is lit windows, banners and a searchlight pylon.

### c3_c02 — Barricade street
```
   01234567890123456789
10 ..............######
 9 ...............qqqq#
 8 .............qqo.qq#
 7 ...........qqqq...q#
 6 .........bqqoqq...q#
 5 .......qqqqqqqq...q#
 4 .....qqqqqqqqqqqqqq.
 3 ...oqqqqqoqqVq<WWqq.
 2 #qqqqqqqqqqWWqqWWqT.
 1 #gqqqqqql@qWW^^WWqW.
 0 &&&.....&&&&&&&&&&&&
```
```props
V idle_time = 2.0
T detection_range = 160.0
```
- Arrive through the floor hole (cols 3-7); safe ledge cols 8-10 with `@` col 9 and a lamp. Cover 1 (cols 11-12, h2) hides you from the turret; the gap cols 13-14 has a burst pipe (`V` col 14: idle 2.0 / warn 0.5 / blast 1.0, 1 HP, not death); cover 2 (cols 15-16, h3) shields the last stretch.
- Turret on a 1-wide crate at col 18 (floor, line of sight along the street, range 10 tiles so the ledge is out of reach). Exit right at h1 (rows 1-4 open): hop the crate stack past the turret or stomp it (c3_c03 bottom screen, same height).
- **Tightened:** the vent sits on cover 1, spikes between the covers, cover 2 has a barbed lip.

### c3_c03 — Clock Tower
```
   01234567890123456789
32 #######.....########
31 #qqqqqqqooooqqqqqqq#
30 #qqqqqooqkkqooqqqqq#
29 #qqqqoqqBBBBBqo^^qC#
28 .qqqqoqqkkkkqqoBBBB#
27 .qqBBBBoqkkqooqqqqq#
26 .ql@qqqqoooolqqqqqq#
25 #&&&&&&&&&&&&&qqqqq#
24 #&&&&&&&&&PP&&qqqqq#
23 .q.qqqqqqqqqoqqqqqq#
22 ....qqqqqqqqqqqBBBq#
21 ....qqqqlqqqqq^BBBq#
20 #qqqqq&&&&&&&&&&&&&#
19 #qqqqq&&&PP&&&&&&&&#
18 #qqqoqqq.qqqqqqqq.q.
17 #====qq...qqqoqq....
16 #qqqqq^...qqlqqqg...
15 #&&&&&&&&&&&&&qqqqq#
14 #&&&&&&&&&PP&&qqqqq#
13 .q.oqlqqqq.qqqqqqqq#
12 ....qqqqq...oqqBBBq#
11 #...qqq^q...qqqBBBq#
10 #qqqqq&&&&&&&&&&&&&#
 9 #qqqqq&&&PP&&&&&&&&#
 8 #qqqqqqqqq.qq.qoqqq#
 7 #qBBBqqqq......qqqq#
 6 #qBBBq^qq...l..qgqq#
 5 #&&&&&&&&&&&&&qqqqq#
 4 .&&&&&&PP&&&&&qqqqq#
 3 .qqqq.qqqqqqqqqqqqq#
 2 .qqq...qqqoqqqqBBBqF
 1 .q@ql..qqqg^lqqBBBqF
 0 &&&&&&&&&&&&&&&&&&&&
```
```props
P reach = 3
P period = 2.0
P1 period = 1.8
P2 period = 1.8
P2 offset = 0.9
P3 offset = 1.0
P4 offset = 0.5
```
- Entry h1 (rows 1-4 open at col 0, `@` col 2). Climb = five stacked floors of the tower, each a 3-tall corridor under a slab with a hammer: floor 0 -> hole + gear step (cols 14-18) -> floor 5 -> hole + step (cols 1-5) -> floor 10 -> ... -> clock chamber (floor 25). Every floor is a rest floor; a fall lands on the floor below. Left walls of both upper screens and the whole right wall are closed.
- Hammers (`P`, solid housing in the slab, head fills the 3 air tiles, reach 3). Reading order: P1 = floor 20 corridor (cols 10-11), P2 = floor 15 (cols 9-10), P3 = floor 10 (cols 10-11), P4 = floor 5 (cols 9-10), P5 = floor 0 (cols 7-8). Periods 1.8 s (P1, P2) / 2.0 s (P3-P5), offsets P2 0.9, P3 1.0, P4 0.5: 0.4 s shake (safe), slam + hold 0.45 s (deadly), then retract: ~1.4 s safe. Wait on the 3-4 safe tiles before each head, watch the shake, run under on retract; never stand under a head. Safe tiles before/after: floor 0 cols 1-6 / 9-13; floor 5 cols 11-13 / 5-8; floor 10 cols 6-9 / 12-18; floor 15 cols 11-13 / 6-8; floor 20 cols 6-9 / 12-18.
- Skill crystal (4/5) at the clock face: from the gear platform (row 29, cols 8-12) jump the gap and two spikes (cols 15-16) to the ledge cols 15-18, crystal at col 18. Exit through the top hole (cols 7-11) from the gear platform; c3_c04 floor hole cols 7-11.
- Big crystal: the gap behind the gear step on floor 0 (col 18) is a dead end; the wall behind it (col 19, h1-h2) is fake. It leads to `c3_c03h`.
- **Tightened:** each floor has its own hop: a single spike before or behind the hammer in a 3-tall corridor, always two safe tiles between them.

### c3_c03h — the clock drive (big crystal)
```
   01234567890123456789
10 &&&&&&PP&&&PP&&&&&&&
 9 &qCqqqqqqqqqqqqqqqq&
 8 &qqqqqqqqqqqqqqqqqq&
 7 &qqqqlqqqqqqqqqlqqq&
 6 &>qq<&&&&&&&&&&&qqq&
 5 &>qq<&&PP&PP&PP&qqq&
 4 &qqqqqqqqqqqqqqqqqq&
 3 &qqqqqqqqqqqqqqqqqq&
 2 qqqqqqqqqqqqqqqqqqq&
 1 q@qlqqqqqqqqqqqqqSq&
 0 &&&&&~~~~~~~~~~~&&&&
```
```props
C variant = 3
C message = Array[String](["Nahoře nám zase zvedli normu. Krystalů je prý pořád málo.", "Kam je všechny dávají? V tom reaktoru už musí být půlka hory."])
~ speed = -60
P reach = 3
P3 reach = 4
P4 reach = 4
P5 reach = 4
P period = 2.0
P1 offset = 0.6
P4 offset = 1.5
P5 offset = 1.0
```
- Loop: the belt drags you back under three hammers that strike in a wave (run on the retract of the first one and keep going), spring (col 17), two more hammers on the way back above, then leap at the crystal over the spiked hole (cols 2-3) and fall home.

### c3_c04 — Tower gallery (the hub)
```
   01234567890123456789
10 ####....#####&&&&&&&
 9 #qqq....qqqqq&&&&&&&
 8 #qoq....qqoqqqq&&&&&
 7 #qqq..BBBBqqqqq&&&&&
 6 #qqq....qqqqqoq&&&&&
 5 #qqq....qqqqqqq&&&&&
 4 .qqBBB..qqoqqqq"q"..
 3 .qqqq...qqqqqqq"q"..
 2 .qoqq...qqqqqqq"q"..
 1 .lqgq.......l@!"q"..
 0 &&&&&&&.....&&&&&&&&
```
```props
room checkpoint = true
"1 flag = "c3_c04g/Switch"
"2 flag = "c3_c04e/Switch"
! speaker_name = "Vesper (vysílačka)"
! portrait_texture = "res://assets/npc/vesper_portrait.png"
! dialogue_pages = Array[String](["Vidím tě z rafinerie! Nad tebou je už jen citadela a za ní holá severní stěna.", "Cestu ale zavírají dvě brány. Jedna páka je nahoře na hodinových střechách, druhá vlevo v zákulisí věže. Začni, kde chceš.", "Sídlo korporace je vysoko ve skále nad ní. A Robin... v citadele tě korporace nebude jen hledat. Bude tě lovit."])
```
- Crossroads and checkpoint: arrive through the floor hole (cols 7-11). The way on (right, h1) is closed by two gates in a row; each opens from a lever at the end of one branch, in any order, and slides away in front of you when you come back.
- **Up** (hole cols 4-7, over the brass ledges h4 -> h7): the clock roofs `c3_c04f` -> `c3_c04g`, blocks swapping with the clock. **Left** (h1-h4): backstage of the tower `c3_c04b` -> `c3_c04e`, two layers. Both branches loop back by a door that only their own lever opens.

### c3_c04b — backstage: first arch
```
   01234567890123456789
10 ####################
 9 .qqqqqq./...&&qqqqq#
 8 .qoqqqq./...&&qoqqq#
 7 .qq&&q#####.&&qqqqq#
 6 ##qqqqq.....&&qqqqq#
 5 #qqqqqq.....&&qqqqq#
 4 #qoqqqq.....&&qoqqq.
 3 #qqqqqq.....&&qqqqq.
 2 #qqqqqq.....&&q/qqq.
 1 #lqqqqq.....&&q/q@l.
 0 ####################
```
```back
   01234567890123456789
10 ####################
 9 .qqqqBB./.........q#
 8 .qoqqBB./.........q#
 7 .qqqqB#####.......q#
 6 ##qqqBB...........q#
 5 #qqqqBB...........q#
 4 #qoqqBB...........q.
 3 #qqqqBB....BB.....q.
 2 #qqqqBB......../..q.
 1 #lqqqBB......../.@l.
 0 ####################
```
- In from the hub on the right. The brick wall (cols 12-13) closes the front layer: touch the arch (col 15), the wall fades and the brass step (cols 11-12, h3) of the background becomes solid. Two jumps, step and ledge (h7).
- On the ledge the brass wall (cols 5-6) closes the background: the second arch (col 8) brings you back to the front, the brick step (cols 3-4) leads to the exit on the left. No hazards.

### c3_c04c — backstage: arches in flight
```
   01234567890123456789
10 ####################
 9 #qqq..../...../.qoq.
 8 #qqq..../...../.qqq.
 7 #qoq..../...../.l.@.
 6 #qqq..../...../.####
 5 #qqq..../...../.####
 4 #...&&&./...../.qqq#
 3 #......./...../.qqq#
 2 #......./.......qqq#
 1 #...^^^^^^^^^^^^^^^#
 0 #...################
```
```back
   01234567890123456789
10 ####################
 9 #qqq..../...../.qoq.
 8 #qqq..../...../.qqq.
 7 #qoq..../...../.l.@.
 6 #qqq..../...../.####
 5 #qqq..../.BBB./.####
 4 #......./...../.qqq#
 3 #......./...../.qqq#
 2 #......./.......qqq#
 1 #...^^^^^^^^^^^^^^^#
 0 #...################
```
- Two full-height arches stand in the air over spikes, so every jump goes through one: jump at a platform that is still a ghost, it becomes solid in flight. Start ledge h6 -> arch (col 14) -> brass platform (cols 10-12, h5, back) -> arch (col 8) -> brick platform (cols 4-6, h4, front) -> drop through the hole (cols 1-3) to c3_c04d.

### c3_c04d — backstage: press or spikes
```
   01234567890123456789
10 #...################
 9 #qqq################
 8 #qqq################
 7 #qqq##########PP####
 6 #qqqq/qq&&qqqqqqqqq#
 5 #qoqq/qo&&qoqqqqqoq#
 4 #qqqq/qq&&qqqqqqqqq#
 3 #qqqq/qq&&qqqqqqqqq.
 2 #qqqq/qq&&qq/qqqqqq.
 1 #@qlq/qq&&qq/qqqqql.
 0 ####################
```
```back
   01234567890123456789
10 #...################
 9 #qqq################
 8 #qqq################
 7 #qqq####PP##########
 6 #qqqq/qqqqqqqqqqqqq#
 5 #qoqq/qoqqqoqqqqqoq#
 4 #qqqq/qqqqqqqqqqqqq#
 3 #qqqq/qqqqqqqqqqqqq.
 2 #qqqq/qqqqqq/qqqqqq.
 1 #@qlq/qqqqqq/q^^^ql.
 0 ####################
```
```props
P reach = 6
P period = 2.2
P2 offset = 1.1
```
- In through the ceiling (cols 1-3). The first arch (col 5) is forced (brick wall in front): in the background you run under a press (cols 8-9). The second arch (col 12) is only 2 tall, a choice: walk through it and time the front press (cols 14-15), or jump over it and jump the spikes (cols 14-16) of the background.

### c3_c04e — backstage: the lever
```
   01234567890123456789
10 ####################
 9 #qqqq/qqqqqqq/qqqqq#
 8 #qoqq/qqqoqqq/qqqoq#
 7 #qqqq/qqqqqqq/qqqqq#
 6 #qqqq/qqqqqqq/qqqqq"
 5 #qqqq/qqqq]]q/qqqqq"
 4 #qqqq/qqqqqqq/qqq'@"
 3 .qqqq/qqqqqqq/q#####
 2 .qqqq/qqqqqqq/q#####
 1 .@ql^^^^^^^^^^^#####
 0 ####################
```
```back
   01234567890123456789
10 ####################
 9 #qqqq/qqqqqqq/qBqqq#
 8 #qoqq/qqqoqqq/qBqoq#
 7 #qqqq/qqqqqqq/qBqqq#
 6 #qqqq/qqqqqqq/qBqqq"
 5 #qqqq/qqqq]]q/qBqqq"
 4 #qqqq/qqqqqqq/qBq'@"
 3 .qqqq/qBBqqqq/q#####
 2 .qqqq/qqqqqqq/q#####
 1 .@ql^^^^^^^^^^^#####
 0 ####################
```
```props
" flag = "c3_c04e/Switch"
] period = 3.2
```
- Everything together: arch (col 5) in flight -> brass platform (cols 7-8, h3, back) -> clock block (cols 10-11, h5, both layers) on the beat -> arch (col 13) in flight, because the brass wall (col 15) closes the ledge in the background. The lever (col 17) opens hub gate 2 and the door (col 19) into the clock chamber of c3_c03, right under the hub.

### c3_c04f — clock roofs: tick
```
   01234567890123456789
21 ..........qq........
20 .........qqqq.......
19 ........qqqqqq......
18 ........qqqqqq......
17 ........qqq\qq......
16 ........qqqqqq......
15 ..@..l..qqqqqq......
14 RRRRRRR.qqqqqq......
13 &&&&&...]]]qqq......
12 &&&&&...qqqqqq......
11 &&&&&...qqqq[[[.....
10 &.......qqqqqq......
 9 &.......qoqqoq...l..
 8 &.......qqqqqqRRRRRR
 7 &.......qqqqqqqqq&&&
 6 &.......qqq[[[qqq&&&
 5 &.......qoqqqqqoq&&&
 4 &.......qqqqoqqqq&&&
 3 .......]]]qqqqqqq&&&
 2 ........qoqqqqqoq&&&
 1 ........q@qqlqqqq&&&
 0 &&&&....&&&&&&&&&&&&
```
```props
[ period = 4.0
] period = 4.0
\ period = 4.0
```
- Clock blocks intro, a fall is always safe: teal (`]`) and brass (`[`) blocks swap every 2 s, the strip on each block shows how long it lasts. h3 -> h6 -> the right roof h8 (rest) -> h11 -> h13 -> the left roof h14, exit left. Eaves keep walls from being climbed around it. The closed door at the bottom left (it stands in c3_c04g) is the way back.

### c3_c04g — clock roofs: tock
```
   01234567890123456789
21 ........qq..........
20 .......qqqq.........
19 ......qqqqqq........
18 ......qqq\qq........
17 ......qqqqqq........
16 ......qqqqqq........
15 ......qq]]qq....l.@.
14 ....[[qqqqqq[[..RRRR
13 ......qqqqqq....&&&&
12 ......qqqqqq....&&&&
11 ...^^^^^^^^^^^^^&&&&
10 ...&&&&&&&&&&&&&&&&&
 9 &..qqq[[qqq]]qqqqqq&
 8 &qqqqq[[qqq]]qqqqqq&
 7 &qqoqq[[qoq]]qqoqqq&
 6 &qqqqq[[qqq]]qqqqqq&
 5 &qqqqq[[qqq]]qqqqqq&
 4 &qqoqq[[qoq]]qqoqqq&
 3 &qqqqq[[qqq]]qqqqqq"
 2 &qqqqq[[qqq]]qqqqqq"
 1 &qqqlq[[qVq]]qVq'q@"
 0 &&&&&&&&&&&&&&&&&&&&
```
```props
[ period = 3.2
] period = 3.2
\ period = 3.2
V2 offset = 1.7
" flag = "c3_c04g/Switch"
```
- The same blocks with stakes: three hops over the spiked roof (h14, h15, h14, a swap every 1.6 s), then drop down the shaft (cols 1-2) into the hall. There the blocks are walls: wait for each to vanish, mind the vents between them. The lever (col 16) opens hub gate 1 and the door back to c3_c04f.

### c3_c05 — Cable gantry
```
   01234567890123456789
10 ######.....#########
 9 #qqqLqqqqqqqqq......
 8 #qCqLqqqqqqqlqq.....
 7 #BBBB~~~~~~~~~>q....
 6 #qqqq.....qqqqq..l..
 5 #qKqqq....qqqqq<BBB.
 4 .BBBqqqqqqqqq==qq...
 3 ....................
 2 ......<~~~~.........
 1 ..@.l...............
 0 &&&&&kkkkkkkkkkkkkk#
```
```props
~1 speed = -60
```
- Enter h1 (ledge cols 0-4, `@` col 2) over the abyss: everything below row 1 is a deadly pit (dark `k` void). Gantries rise by 2: belt h2 (cols 6-10, ->), crumbling grates h4 (cols 12-15), brass h5 (cols 16-18), then the return belt h7 (cols 5-13, <- toward the exit) and up through the top hole (cols 6-10; c3_c06 floor hole). Belts only add speed.
- Key/backtrack: the key `K` lies on a shelf above the start ledge (cols 1-3, h4, jump from col 4); the cage `L` (col 4, rows 8-9) seals the nook at the end of the return belt (cols 1-3, crystal col 2). Take the key first, walk the gantries, touch the block when the belt delivers you: it frees the crystal.
- **Tightened:** grate only 2 tiles, belt h2 shorter, barbed lips on both belts and the brass landing.

### c3_c06 — Inner wall walk
```
   01234567890123456789
10 &...................
 9 #qq.......q.........
 8 #qqqq.....q.........
 7 #qqqqqq...q.........
 6 #qqoqqqq..q.........
 5 #qq.qqqqqqq.........
 4 #q...qqqqqqq........
 3 #q...qqqqoqqq.......
 2 #q...qqqqqqqqqqqqqq.
 1 #lqgqqqqqqql@qBqGqp.
 0 &&&&&&.....&&&&&&&&&
```
- Arrive through the floor hole (cols 6-10); ledge right of it with `@` col 12; the guard patrols the wall walk (cols 15-18, merlon at col 14) - hop or stomp. Searchlight pylon at the end; exit right at h1 (rows 1-4 open, row 0 solid) into d01.

### c3_d01 — citadel gate
```
   0123456789012345678901234567890123456789
10 #.....##################################
 9 #q....###################qqqqqq(qqqqqq##
 8 #q...q###################qqq.qqq.qqqqq##
 7 #qqqqq###################qq...q...qqqq##
 6 #qqoqo###################qq...qBBBBqqq##
 5 #qqqqq####PP#######PP####qq...q...qqqqq|
 4 .qqqqqqqq.qqqqq.qqqq.qqq|qqqqqqqqqqqqqq|
 3 .qqqqqqq...qqq...qq...qq|qqqqqqqqqqqqqq|
 2 .qqqqqqq...qqq...qq...qq|qqqqqqqqqqqgqq|
 1 .q@lgq$qp..qqql..qq...gq|qlSqVqqVq######
 0 ########################################
```
```props
room checkpoint = true
P reach = 4
P2 reach = 4
P2 offset = 0.6
$ dialogue_pages = Array[String](["Psst, tady u brány citadely. Korporace sem nevidí a zboží je pořád poctivé.", "Novinka: Krystalový prach. [V] a chvíli vidíš skrz falešné zdi, schované krystaly prosvítají a cítíš, kterým směrem leží ten nejbližší.", "Taky jed jako stimulant, toxicita se sčítá. Dva najednou nepolykej.", "A pro rváče Tlumič: [T] a chvíli bereš poloviční rány, jenže se ploužíš jako v sirupu. Za nádvořím ho oceníš."])
$ stock = Array[String](["health_pack", "stim_pill", "vision_pill", "damp_pill"])
```
- Entry h1 (floor cols 0-5, `@` col 2, row 0 solid / rows 1-4 open at col 0) in the forecourt under the banners; then the gateway under the citadel wall (tunnel cols 6-24, 4 high). Two blast-door presses (`P` cols 10-11 and 19-20, reach 4, period 2.0): head down 0.4-0.85 s into each cycle, so run through right after a slam; P2 offset 0.6 slams just after P1, so follow the wave. Safe tiles: 3 before P1 (cols 7-9), 7 between (12-18), 5+ after (21-24).
- **Miniboss Věžní kanonýr** (`(`, steam cannon on a rail under the ceiling of the inner court, row 9; was a turret on a long brass platform): arena gates `|` at col 24 (end of the gateway tunnel, rows 1-4) and col 39 (the exit, rows 2-5). Kvido sells right before it. The cannon tracks the player, aims (orange beam 0.6 s) and fires 3 shots (5 below half HP), then reloads 2.2 s with its boiler open (teal): reach it from the floor spring (col 27) or the brass ledge (row 6, cols 31-34); no spring by the exit, players coming back from d02 walk in over the raised step and hit it (max 6 per reload). Two floor vents (cols 29, 32) puff on the beat. Beating it opens both gates (flag `boss_c3`, +5 crystals).
- Past the gate the turret (col 31, on the slab of the right tower, floor under it) covers the yard: step out, duck behind the 2-high crate (cols 27-28), hop it and run under the slab (cols 31-37), where it cannot see you. The last 6 tiles of floor are one tile higher (h2): exit R at h2 (rows 2-5 open at col 39) drops 12 px into d02.

### c3_d02 — security court
```
   0123456789012345678901234567890123456789
21 #####.............##########....########
20 #####...............qqqqqqqqqqqqqqqq####
19 ####qq...........qqgqqqqqqqqqqlqqgqqq###
18 ####qqq.......qqqBBBBBBBBBBBBBBBBBBqqqq#
17 ####qqoqqqqqgqqqqqqqq###q.qqqqq.qqqqqqq#
16 #FFFqqqqqqqqBBBBqqqqq###...qqq...qqqqqq#
15 #FcFqqqqlqqqqqqqqqqqq###...qqq...qqqqqq#
14 #BBBBBBBBB>qqqqqqqqqqqqq...qDq...qqq....
13 #qqqqqqqqqqqqqpqqqqqqqqq...qqq..........
12 #qqqq.qqqqqqBBBB>qqqqqqqqqoqqqqqqqq.....
11 #qqq...qqqqq...qqqqqGqqqqqqqqqqqqq......
10 #qqq...qqqqq...qqBBBBBBqqqqqqqqqqqqq....
 9 #qqq...qqqqq...qqqqqqqqqqqlqqqqqqqq.....
 8 #qqq...qqqoq...qqqqqDqqqBBBBBBqqqqqqq...
 7 #qqqqqqqqqqqqqqqqqqqqqpqqqqqq.qqqqqqqqq#
 6 #qqqqqqqqqqqqqqqq<BBBBBqqqqq...qqqqoqqq#
 5 #qqqqoqqqqqqqql.qqqqq.qqqqqq...qqqq.qqq#
 4 .qqqqqqqqqq<BBBBBqqq...qqqqq...qqq...qq#
 3 .qqqqqqqlqqqqq...qqq...qqqqq...qqq...qq#
 2 .qqqqqBBBBBqqq...qqq...qqqqqqqqqqq...qq#
 1 .q@qgqqqqqq^^^^^^^^^^^^^^^^^^^^^^^^^^^^#
 0 ########################################
```
```props
D patrol_distance = 24.0
```
- Entry h1 (floor cols 0-5, `@` col 2, rows 1-4 open at col 0), rows of the lower-left screen. Brass balconies climb in a zigzag, every hop rises 2: S1-S4 up to the right (h2/4/6/8), then back left over S5 (wide, a guard patrols it), S6, S7 (dead-end shelf into the wall), and right again over S8 to the terrace S9 (h18, cols 17-34) under the 4-wide hole (cols 28-31, top row of the top-right screen). Jump + double jump from S9 through the hole into d03.
- Drones: D1 hovers in the notch between S3 and S5, D2 in the open middle of the top-right screen; bait them into the balconies, the hanging bracket (cols 21-23) or the right wall and stomp. The floor is open everywhere, so a fall only costs the climb.
- Secret: S7 ends in a 3x2 stub of wall (cols 1-3, h15-16) = whole pocket `F` with the crystal `c` inside; col 0 stays solid. Hint only by the dead-end shelf running into the wall.
- **Tightened:** spikes on the court floor (a miss restarts the room instead of a long walk back), barbed lips on S2, S3, S6 and S7.

### c3_d03 — press shaft
```
   01234567890123456789
21 ####################
20 ####################
19 ####################
18 ####################
17 ####################
16 ##########PP#####...
15 ####Cqqqqqqqqq.qo...
14 ###qqqqqqqqqq...q...
13 ###qqqqqgqqqq...l...
12 ###qq<BBBPPBBBBBB###
11 ###qoq.qqq.qqqqoq###
10 ###qq...q...qqqqq###
 9 ###qg...q...lqqqq###
 8 ###BBBBBBPPBBB>qq###
 7 ###oqqqqqqqqqqqqq###
 6 ###qqqqqqqqqqqqqo###
 5 ###qqqlqqqqqqqxqq###
 4 ###qq<BBBBBBBBBBB###
 3 ###qqq...qqq...qq###
 2 ###qqq...qqq...qq###
 1 ###q@q...qqq..glq###
 0 ########....########
```
```props
P period = 1.8
P2 period = 1.8
P3 period = 1.8
P reach = 3
P2 reach = 3
P3 reach = 3
P2 offset = 0.6
P3 offset = 1.2
```
- Arrive through the floor hole (cols 8-11, from d02): ledges cols 3-7 (`@` col 4) and 12-16. Three brass slabs (A h4 cols 6-16, B h8 cols 3-13, C h12 cols 6-19) zigzag up the shaft, each rising 4 through a 3-wide gap by the wall (double jump / wall jump off the shaft wall). Each walkway has one press (period 1.8, 2-wide, reach 3) in the slab above: P1 cols 9-10 over A, P2 cols 9-10 over B (offset 0.6), P3 cols 10-11 over C (offset 1.2), a wave one step behind you. Heads are down 0.4-0.85 s of every 1.8 s; safe tiles: 3 before and 3 after P1/P2 (6-8 / 11-13), 4 before and 5 after P3.
- Exit R on the top screen at h12 (rows 5-8 open at col 19, floor row 9) into d04. Skill detour: the crystal at the top of the left gap (col 4, h15) is a wall-jump up the left shaft wall from slab B; drop onto C afterwards. Left wall of both screens, right wall of the bottom screen closed.
- **Tightened:** all three slabs have a barbed lip at the gap you climb through.

### c3_d04 — drill log control room
```
   01234567890123456789
10 ##############....##
 9 #q.qqqqqqq.qqqqqoq##
 8 #...qqqqq...oqlqqq##
 7 #..dqqdqo...qq######
 6 #...qqqqq...qx######
 5 .qqoqqqqqq##########
 4 .qgqqqq!lq##########
 3 .qqqqq##############
 2 .q@qlq##############
 1 ####################
 0 ####################
```
```props
! speaker_name = "Deník vrtu"
! dialogue_pages = Array[String](["Vrt 7: hloubka 11 400 m. Gravitační anomálie v okolí jádra rostou o dvanáct procent denně.", "Rozkaz vedení: těžbu nezastavovat. Evakuaci Smallville urychlit."])
```
- Breather (no hazards): entry plate at row 9 (floor cols 0-5, `@` col 2, rows 5-8 open at col 0) matching d03's exit; the abandoned control room: three steps up (rows 7, 5, 3, rises 2) with the drill log terminal (`!`, col 7), corp banner, blight crystal in a crack.
- Exit through the 4-wide hatch (cols 14-17, top row) over the top step (cols 14-19, row 3): double jump up into d05 (its floor is 24 px above this room's top row). Right wall closed.

### c3_d05 — steam elevator
```
   01234567890123456789
21 ####..........######
20 ##q............qqq##
19 ##qq....T....qqqoq..
18 ##q...qBBBqqqqqqqq..
17 ##qoqqqqqqqqZZqqqq..
16 ##qqqpqqqlqqZZqglq..
15 ##qq<BBBBBBBBBBBBBBB
14 ##qq.qqqqqqq.qqqqq##
13 ##q...qqqqo...qqqq##
12 ##q...qqqqq...qqqq##
11 ##qS..Vqqxq...qqqq##
10 ##BBBBBBBB>qq.qqqq.#
 9 ##qq.qqqqqqq...qqq.#
 8 ##q...qqqqqq...oqqC#
 7 ##q...qqqqqq...qqq##
 6 ##qqqqqqVqqSqSqqqq##
 5 ##qq<BBBBBBBBBqqqq##
 4 ##qqq.qqqqqqqqq.qq##
 3 ##qq...oqqqqqq...q##
 2 ##qq...qqqqqqq...q##
 1 ##gS...lqq@qlq...q##
 0 ##############....##
```
```props
S3 direction = Vector2(1, -1)
V2 offset = 1.0
```
- Arrive through the floor hole (cols 14-17), ledge cols 2-13 with `@` (col 10). Steam elevator in 3 beats: spring S4 (col 3) -> brass deck E1 (h5, cols 5-13) with a vent (col 8, 2 s idle / 0.5 warn / 1 s blast) -> spring S2 (col 11) -> deck E2 (h10, cols 2-9) with a vent (col 6, offset 1.0) -> spring S1 (col 3) -> the top deck E3 (h15, cols 5-19) = d06's floor. Safe tiles: 3 before each vent. Springs are numbered in reading order (S1 top, S4 bottom).
- Turret on the balcony (cols 7-9, h18, floor under it): the balcony blinds it for the left half of E3, the 2x2 crate stack (cols 12-13) covers the run to the exit. Exit R at h15 (rows 16-19 open at cols 18-19). Trick crystal (col 18, h8, visible from E1): the angled spring S3 (`Vector2(1, -1)`, col 13) flings you across the shaft into the wall niche; the checker reaches it with the spring sim.
- **Tightened:** the three decks have barbed lips on the side the spring throws you at.

### c3_d06 — terrace above the city
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 ....................
 6 ....................
 5 .g@.l.!..p.x........
 4 ############.l.x....
 3 ################.g..
 2 ####################
 1 ####################
 0 ####################
```
```props
! speaker_name = "Nad městem"
! dialogue_pages = Array[String](["Pod tebou leží Parní město v páře, za ním Smallville a rokle. Nad tebou se zvedá holá severní stěna hory.", "Vysoko ve skále blikají rudá světla — Hlavní sídlo korporace. Tam vede cesta dál."])
```
- Terrace above the city, short and safe: open sky under a solid top row, `!` Nad městem at col 6, lamps, a corp pylon and banners. Entry h5 from d05 (plate cols 0-11, `@` col 2, rows 1-5 open at col 0), then two small steps down (h4, h3) to the exit R at h3 (rows 3-9 open at col 19) into d07.

### c3_d07 — the citadel's back workshops
```
   0123456789012345678901234567890123456789
10 ########################################
 9 #qqqLqqq.qq#####################q.qqqqq#
 8 #qqqLqo...q###o######o##########...qoqo#
 7 #qCqLqq...q####PP#####PP########...qqqq#
 6 #BBBBBB...qqqqqqqqqqqqqqqqqqqqqq..Kqqqq#
 5 .qqqqqqqqqqqqo.qqqoqq.qqqoq.qqoqqBBBBqq#
 4 .qqoqqqqq##qq...qqqq...qqq...qqqqqqqqqq#
 3 .g@qqlqqq##ql...qqq^...qqq^..qGqxqplqEl#
 2 ###########################~~~~~~#######
 1 ########################################
 0 ########################################
```
```props
P reach = 4
P2 reach = 4
P2 offset = 0.6
E next_level = "res://levels/c4/chapter4.tscn"
E stage_title = "KAPITOLA 3: PARNÍ MĚSTO"
E stage_index = 3
E max_stage_crystals = 12
```
- Entry h2 (hall floor cols 0-10, `@` col 2). The back workshops: workshop corridor (cols 11-31, 4 high) with the last two presses (cols 15-16 and 22-23, reach 4, period 2.0, P2 offset 0.6; safe: 4 tiles before P1, 5 between, 8 after), a belt along the travel direction (cols 27-32), a guard patrolling from the belt to the shaft mouth. `E` at col 37 (lamps frame it), right wall closed.
- Key/backtrack: the key `K` sits on a shelf at col 34 (h5, a double jump from the floor, visible from the corridor). The caged crystal is in the hall: mezzanine (cols 1-6, h6) reached by the steps (cols 9-10, then up-left), the single block `L` (col 4) in front of it. Take the key, run back through the presses to the hall (the block touched first frees the crystal), then return to `E`.
- **Tightened:** two single spikes in the press corridor.
