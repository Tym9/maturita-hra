# LEVEL c6 — The Crystal Mines (Krystalové doly)

Under the foundry's sump (end of c5) the great shaft breaks into the **crystal mines**: old timbered galleries of the first miners, then raw veins of living gravity crystal, then the deep shafts the corp drilled toward the planet's core. Rusty's resistance camp hides in the mouth of the mines; he hands the hero a miner's **grappling hook**. Deeper, in an abandoned drill station, the hero finds a **drill** head for the Gravity Coil. The corp starts blasting to bury the intruder: the last section is a descent through a collapsing shaft to the gate of the mining complex (→ chapter 7, `LEVEL_c7.md`).

- **Kit:** run, jump, double jump (DJ), wall climb/jump (8 s stamina), wrench, dash; **hook from a01** (Rusty's chest); **drill from c01** (chest in the drill station). The player has **two tool slots** (wrench / hook / coil / drill, any tool in either slot, swapped in the backpack with Tab): from a01 on they carry hook + coil, from c01 on hook + drill when a room has rock. The drill is a slot tool, so a room may need at most two of hook / coil / drill (never the wrench).
- **New here:** **grapple anchors** `+` (a01–a04), **crystal spikes** `I` (a05), **pressure mines** `M` and **cave crawlers** `e` (b02), **mine carts** `,` (a08, b07), **moving / breakable anchors** (b03, b05b), **drillable rock** `r` (c01). Develops: spikes, falling rocks, grates, guards, turrets, drones, dash shards.
- **Precision pass (2026-12-26):** 17 rooms. Wherever the hook or the drill is the point of the room, the room cannot be passed without it (`level_difficulty.py --kit`): far walls carry barbs instead of a climbable face, rock over a plug reaches the top of the room and its face is barbed. Landings are two or three tiles wide, spikes hang where a swing would go too high.
- **Signature:** **hook lines through the mines.** Travel is ↓ and →. Long rope swings over pits and spike beds, swing → jump-off → double jump, later dash-drilling through cracked rock mid-line.
- **Look:** `#` stone (the default mine rock), `U` basalt (deep shafts, section c–d), `%` blight soil (crystal-infested rock around veins), `W` planks (timbering, old scaffolds, bridges), `Z` iron (corp catwalks, braces), `B` brass (corp machinery, the drill station), `&` brick (rare: the camp's stove wall, the gate); back walls `w` planks, `k` dark rock (sparingly), `z` iron, `t` resistance tarp (camp), `d` doors, `o` lit windows. Decor `l` lanterns, `x` blight crystals (lots, growing from floors), `y` dead roots/trees (upper galleries only), `f` resistance banner (camp), `g` corp banner, `p` corp pylon, `a` antenna. Mostly air `.`: the backdrop (the seam wall with crystal veins and old gallery mouths) must show in every room.
- **Rules:** LEVEL_DESIGN §1–2, §5, ASCII format §6. Crystals: 12, route types never repeat back to back.

## Open rooms — not boxes (read first)

Same as c5 (`LEVEL_c5.md`, "Open rooms in the shaft"). A room edge with **no neighbouring room** is an invisible wall (left, right, top). Only falling out the **bottom** where no room continues kills.

- **Rooms are ledges, galleries, timber scaffolds and rock shelves in big caverns, with open air around them.** No solid frame around a room: never a solid top row or a full-height side wall just to close it. Draw terrain as masses: outcrops, overhangs, pillars, stalactite-like hanging rock, a lone ledge. At least a third of every room is open air.
- **Down-exits (the main way between rooms):** a gap ≥3 tiles wide in the bottom row (air above it) over the room below. The room below has the **same columns open in its top row** and, right under the gap, a safe landing ledge with `@` at most ~6 tiles below its top (no hazard, no enemy in the landing zone). Everywhere else the two rooms' shared edge is closed with terrain **in the upper room's bottom row** (otherwise it is a second exit, or the player lands on the lower room's roof).
- **Side exits:** where two rooms share a side edge, the terrain on both sides matches exactly (same floor height, same solid rows), ≥3 tiles open, floors flush (no lip or crate at the edge).
- **Pits:** a bottom-row gap with **no room below** = bottomless pit (death). Allowed as stakes, never under a respawn. A 2-wide room above a 1-wide room: only the half above the lower room can be an exit; gaps over the other half are pits.
- **Respawns:** every entrance gets a ≥3-tile safe ledge with `@`, right at the entrance (side) or under the drop (top).
- **No backtracking up:** never require climbing back up through a down-exit; every room must be finishable from each of its `@`.
- **Secrets must be invisible:** fill the whole pocket with `F` and put its crystal as `c`; keep a solid tile between the pocket and the room edge. Hint only by geometry.
- Other crystals are visible from the main path. Key cages: one key opens one `L` block.

## Element rules

- **Grapple anchor `+`** (new): a brass ring bolted into rock or hanging from a timber. The hook (right mouse button, aimed) latches only onto anchors, **range 5.5 tiles (88 px), needs a clear line of sight** (no solid tile on the straight line from the player to the anchor). It is a **rope**: the player swings under the anchor with gravity, A/D pumps, holding the button reels in, a jump lets go with all the speed (one swing + jump-off covers ~16 tiles, ~20+ with the double jump). Latching refills the double jump, **not the coil** (dash cooldown 7 s).
  - Leave the anchor's own cell and the 8 cells around it as air; anchors float in the open (nothing needs to hold them).
  - **Few anchors (user, 2026-12-26):** one anchor per gap up to ~16 tiles, two for 20+ (about 14 tiles apart), none where a jump is enough. The first within ~5 tiles (diagonal) of the take-off edge, 3–5 tiles above it, with ≥5 open tiles below for the swing (no spikes on the arc).
  - **Teach (a01):** the first anchor hangs over a **safe pit** (floor ~4 tiles below, steps back up on the near side). The gap must be too wide for jump + DJ + dash (≥ 20 tiles) so the hook is needed, or check that `--nohook` cannot reach the exit. a02 adds stakes (spikes).
  - **Hook gaps:** make them 18+ tiles (a dash alone clears up to 17), or put the landing 6+ tiles higher than the take-off.
  - **Moving anchor** (b03+): props `+2 rail_end = Vector2(48, 0)` (px, relative), `+2 period = 3.0`. The checker treats it as standing at its drawn cell, so the route must work from there; keep rails ≤3 tiles. **Breakable anchor** (b05b+): props `+3 breakable = true` snaps 0.6 s after latching: never the only rest in a chain longer than one pull.
- **Crystal spikes `I`** (a05+): a floor cluster that shoots out when the player comes near (0.4 s glowing crack, out 2 s, retracts). Place on a floor (solid under each `I`), runs of 2–4. The checker ignores them: there must always be a way to wait them out or jump over (never on a 1-tile landing, never right under a down-exit).
- **Pressure mine `M`** (b02+): floats in the air, inflates when near (0.5 s), bursts and launches the player (dash refill), respawns. Checker ignores it: never required, never in a landing zone; use as a risk next to a line or as an optional bounce.
- **Cave crawler `e`** (b02+): crawls around the block it starts on (floors, walls, ceilings), kills on touch, stompable from its outer side. Start it on a floor cell (air cell with solid below) of a **free-standing pillar or block** it can circle. Checker ignores it: leave room to time a pass (the block ≥3 tiles around, a rest ledge before it).
- **Drillable rock `r`** (c01+): cracked rock, solid. Using the **drill** (LMB, aimed with the mouse, reach ~1 tile) stops the player in place, even mid-air, shakes the screen for 2 s and then that vertical run of `r` breaks (each column is drilled separately). The player keeps no momentum: after drilling in the air they fall straight down, so put a safe landing under any mid-air drilling spot. Draw a vertical run of `r` (1 tile thick, 2–4 tall) as a plug in a passage. First one (c01) on a safe floor. Don't put a drilling spot under falling rocks or in a turret's line: 2 s standing still.
- **Mine cart `,`** (a08+): a run of `,` = the cart (top flush with the deck next to it), props `, rail_end = Vector2(320, 0)` (px, relative). Touch it and it rattles 0.15 s, races to the end (360 px/s) and flings the rider; a jump during the ride adds its speed. It returns slowly (60 px/s). The checker only knows "standing on the cart → standing on it at the rail's end": it ignores crouching and the ride-jump, so the landing must be reachable from the end without them.
- **Dash:** 8 directions, ~5 tiles, recharges on the ground, on a spring, a dash shard `*`, or an anomaly wall; it recharges 7 s after every dash. Winged crystals (`C variant = 1`) fly away if the player dashes anywhere in the room: their route must work with `--nodash` (hook allowed).
- **Spikes `^ v < >`**, **falling rock `O`** (hangs under a ceiling/overhang, drops once when you pass under), **grate `=`** (2-tile pieces, collapses 0.5 s after landing; never chain more than two), **spring `S`**, **turret `T`** (stand it on a floor, give cover on the approach), **drone `D`** (hovers, charges straight, stuns on walls: give it rock to crash into), **guard `G`** (patrols a floor, turns at walls and ledges), **vent `V`** as in c5.

## Dialogue (place via props, text verbatim)

- **a01** `6` (Rusty) `dialogue_pages = Array[String](["Tak ty jsi Robin. Vesper hlásila, že přijdeš. Vítej v dolech.", "Tyhle štoly kopali naši dědové, než přišla Korporace. Teď tu roste krystal přímo ze skály. A skála kvůli němu praská.", "Slyšíš ten zpěv? Říkáme tomu ozvěna, krystal opakuje, co slyší. Jenže ozvěna nezná nové sloky.", "Tady máš hornický hák. Miř myší a pravým tlačítkem ho vystřel na mosazný kruh. Visíš pak na laně: rozhoupej se a ve správnou chvíli vyskoč. Když tlačítko podržíš, lano se navíjí.", "Vezmi si ho z truhly a dej ho do slotu místo hasáku. V rukou uneseš naráz jen dva nástroje, vyměníš je kdykoli v batohu klávesou Tab. Cívku si nech.", "Kruhů už tu moc nezbylo, tak ať každý houpnutím využiješ."])`, `repeat_dialogue_pages = Array[String](["Hák: pravé tlačítko myši na mosazný kruh, podržením se navíjí. [A] / [D] tě rozhoupe a skok tě pustí i s rychlostí."])`
- **a01** `X` `initial_items = Array[String](["grapple_hook"])`
- **a07** `!` speaker_name `"Stará výtahová klec"`, dialogue_pages `Array[String](["Na dveřích klece je vyryto: SMĚNA 3, VŠICHNI DOLE. Pod tím jiným písmem: Krystal zpívá. Neposlouchejte ho.", "A úplně dole, sotva čitelně: N. + R."])`
- **b01** `!` speaker_name `"Hlas Korporace"`, dialogue_pages `Array[String](["Těžební úsek B. Výskyt nestabilních žil. Pracovníci se žádají, aby se nedotýkali rostoucích krystalů.", "Ztráty na životech budou odečteny z výplaty směny."])`
- **b04** `!` speaker_name `"Deník horníka"`, dialogue_pages `Array[String](["Krystaly vyrážejí ze země, když kolem někdo projde. Jako by nás cítily.", "Včera jsem zaklepal na skálu. Krystal klepání zopakoval. A pak někdo zaklepal zpátky.", "Tlakové miny tu nechala Korporace proti nám. Kdo je šikovný, nechá se jimi vystřelit dál."])`
- **c01** `!` speaker_name `"Vrtná stanice 7"`, dialogue_pages `Array[String](["Opuštěná stanice. Ve skříni zůstala vrtná hlavice na gravitační cívku.", "Hlavice se nasadí na cívku sama, stačí ji mít v batohu. S ní prorazíš dashem popraskanou skálu a letíš dál."])`
- **c01** `X` `initial_items = Array[String](["drill"])`
- **c04** `!` speaker_name `"Vesper (vysílačka)"`, portrait_texture `"res://assets/npc/vesper_portrait.png"`, dialogue_pages `Array[String](["Robin, slyšíš mě? Jsi hluboko, signál se láme o krystal.", "Pod doly je těžební komplex a pod ním reaktor. Korporace o tobě ví. Chystají odstřel hlubokých šachet, pospěš si."])`
- **d01** `!` speaker_name `"Hlas Korporace"`, dialogue_pages `Array[String](["Narušitel v hlubokých šachtách. Odstřel úseku D za tři minuty. Bezpečnostní jednotky na místa."])`
- **d04** `!` speaker_name `"Protokol odstřelu"`, dialogue_pages `Array[String](["Nálože rozmístěny v šachtě D-6. Po odpalu bude spojení s horními doly přerušeno.", "Poznámka: žíly reagují na otřesy. Doporučeno neprodlévat."])`
- **d05** `!` speaker_name `"Odstřel"`, dialogue_pages `Array[String](["ODPAL. Šachta se hroutí. Dolů, dolů, dolů!"])`
- **d07** `E` next_level `"res://levels/c7/chapter7.tscn"`, stage_title `"KAPITOLA 6: KRYSTALOVÉ DOLY"`, stage_index `6`, max_stage_crystals `12`
- **a01, b01, c01, d01**: `room checkpoint = true`

## Layout

Fixed positions (screens, top-left; y grows downward). Don't move or resize rooms. Rooms touch only their neighbours in the chain (plus the branches; section d moved one screen right on 2026-12-23 to make room for the c07 crossroads).

```layout
chapter res://levels/c6/chapter6.tscn
start_items wrench gravity_coil
kit dash hook drill
c6_a01 0 0
c6_a02 2 0
c6_a02b 3 0
c6_a03 2 1
c6_a04 3 2
c6_a05 4 3
c6_a06 5 4
c6_a07 5 5
c6_a08 6 5
c6_b01 8 5
c6_b02 9 6
c6_b03 10 7
c6_b03b 12 7
c6_b04 11 8
c6_b05 12 8
c6_b05b 13 8
c6_b06 12 10
c6_b07 14 10
c6_c01 16 10
c6_c02 17 11
c6_c02h 15 12
c6_c03 18 12
c6_c03b 20 12
c6_c04 19 13
c6_c05 20 13
c6_c06 21 14
c6_c07 22 14
c6_c07b 24 13
c6_c07c 23 12
c6_c07d 22 12
c6_c07e 22 16
c6_c07f 23 17
c6_c07g 23 16
c6_d01 24 15
c6_d02 25 16
c6_d03 26 17
c6_d04 27 18
c6_d05 28 18
c6_d06 28 19
c6_d07 28 22
```

## Rooms

Fixed section boundaries: **a07 → a08 → b01**, **b06 → b07 → c01** and **c07 → d01** are right-edge crossings with the floor at **h2** (rows 0–1 solid on both sides of the edge), rows 2–6 open on both sides; rows 7+ free. All other connections are agreed inside a section. "top" = you arrive by falling in through the top edge; "bottom" = you leave by dropping through the bottom edge. A 2×1 room's "right screen" = columns 20–39; a 1×2 room's "bottom screen" = rows labelled 10…0. The kit line gives the checker hook + drill everywhere, so **a and b must not contain `r`**, and the hook must not be needed before a01's chest.

| id | size | from → to | challenge | elements | diff | crystal | CP |
|---|---|---|---|---|---|---|---|
| c6_a01 | 2×1 | start (L) → a02 (R, floor h4) | The mouth of the mines: Rusty's camp on a rock shelf (tarps `t`, banner `f`, lanterns, Rusty `6`, chest `X` with the hook) — no hook needed up to the chest. Past the camp the gallery floor has caved in: the first anchor(s) over a **safe pit** (floor ~4 tiles below, steps back up on the near side), gap ≥ 20 tiles. | Rusty, chest, **hook** | 1 | — | ✔ |
| c6_a02 | 1×1 | a01 (L, floor h4) → a03 (bottom, columns 17–19) | The broken gallery: one anchor over a spike bed, land on a timber stub, drop off its end into the old lift shaft. | hook, spikes | 3 | **Skill detour**: crystal on a perch high above, reached by jumping off the swing upward. | — |
| c6_a03 | 1×2 | a02 (top, columns 17–19) → a04 (R, bottom screen, floor h5) | The old lift shaft, open air: timber landings zig-zag down; one hook swing across the shaft under a hanging rock, a falling rock under a landing. | hook, falling rocks | 3 | — | — |
| c6_a04 | 2×1 | a03 (L, floor h5) → a05 (bottom, right screen, columns 31–33) | The timber bridge over the big cavern (bottomless under the left screen): two crumbling grates, a guard on the sound span, then the fallen middle: two anchors to the far pier. Drop down the pier's chute. | hook chain, grates, guard, pits | 4 | **Secret passage**: hidden pocket in the far pier (`F` + `c`), hinted by a dead-end shelf. | — |
| c6_a05 | 1×2 | a04 (top, columns 11–13) → a06 (R, bottom screen, floor h3) | The first vein: a crevice where crystal grows from every shelf. **Crystal spikes** intro: the first cluster on a wide safe shelf (walk up, watch it shoot, wait, pass), then clusters on the shelves you drop between. | **crystal spikes**, spikes | 3 | — | — |
| c6_a06 | 1×1 | a05 (L, floor h3) → a07 (bottom, columns 15–17) | A hanging rock tooth with an anchor under it: hook up and over a spike pit to the lift mouth. A **winged** crystal on the timbers above the entrance: reach it by hook or jumps, without dashing. | hook, spikes, winged crystal | 4 | **Winged**: reachable from the entrance with `--nodash`. | — |
| c6_a07 | 1×1 | a06 (top, columns 15–17) → a08 (R, h2 fixed) | Breather: the old lift cage station on a ledge (a timber structure with air around it), `!` Stará výtahová klec. | `!` | 1 | — | — |
| c6_a08 | 2×1 | a07 (L, h2 fixed) → b01 (R, h2 fixed) | The first **mine cart**: sign `!`, step onto the cart on the timber deck and it carries you over 18 tiles of spikes to the far deck; just standing on it is enough. The first tiles under the rail are a safe floor (jump back up to the deck). | **mine cart**, spikes, `!` | 1 | — | — |
| c6_b01 | 2×1 | a08 (L, h2 fixed) → b02 (bottom, right screen) | Mining sector B: corp catwalks over a floor of crystal spikes, loudspeaker `!`, a guard on the catwalk, a turret on a gantry (cover), an anchor over the gap between the catwalk's two halves. | crystal spikes, guard, turret, hook, `!` | 4 | — | ✔ |
| c6_b02 | 1×2 | b01 (top) → b03 (R, bottom screen) | **Mines and crawlers** intro: a pressure mine floating beside the first drop (safe to ignore, fun to ride), then a free-standing pillar with a **crawler** circling it that you must pass (rest ledge before it), spike floor below. | **pressure mines**, **crawler**, spikes | 4 | **Key/backtrack**: key on a ledge off the path, caged crystal (`L`) near the exit. | — |
| c6_b03 | 2×1 | b02 (L) → b04 (bottom, right screen) | **Moving anchors**: first one sliding over a safe floor, then another moving one over a long bed of crystal-infested spikes. | **moving anchors**, spikes | 3 | **Mechanic trick**: hook → jump off upward → dash to a crystal high over the spikes. | — |
| c6_b04 | 1×1 | b03 (top) → b05 (R) | Breather: a miner's niche with a bunk and a lamp (timber lean-to with air around it), `!` Deník horníka. | `!` | 1 | — | — |
| c6_b05 | 1×2 | b04 (L, top screen) → b06 (bottom); branch R (top screen) ↔ b05b | The great geode: a cavern of giant crystals; anchors between crystal-crusted pillars, two crawlers on the pillars, a drone patrolling the drop. | hook, crawlers, drone, spikes | 4 | **Secret passage**: hidden niche in a pillar's base (`F` + `c`). | — |
| c6_b05b | 1×1 | b05 (its R edge, top screen) ↔ b05 | Side gauntlet: two anchors over a spike bed, the first one **breakable**, crystal at the far right; return the same way. Right and top edges have no room, bottom edge = pit or spikes. | breakable anchors, spikes | 4 | **Side gauntlet** | — |
| c6_b06 | 2×1 | b05 (top, left screen) → b07 (R, h2 fixed) | The vein gallery: pressure mines in the flight path of one long swing over crystal spikes, a guard-free floor section with a turret behind cover at the far end. | hook, mines, crystal spikes, turret | 4 | — | — |
| c6_b07 | 2×1 | b06 (L, h2 fixed) → c01 (R, h2 fixed) | Heads down: the cart races over a bottomless pit under a hanging rock with spikes: **crouch on the cart**, stand up behind the rock and jump at the end over the last 7 tiles (standing passengers are flung only ~3 tiles: finish with the double jump or dash). | **mine cart**, spikes, pit | 3 | — | — |
| c6_c01 | 2×1 | b07 (L, h2 fixed) → c02 (bottom, right screen) | Drill station 7: a brass-and-iron corp station on a basalt shelf, `!` and the chest `X` with the **drill**. Then the first **drillable rock**: a cracked plug in a gallery over a safe floor (dash through), then a second with a pit in front of it. | **drill**, drillable rock, `!` | 3 | — | ✔ |
| c6_c02 | 1×2 | c01 (top) → c03 (R, bottom screen) | The bore shaft: rock plugs across the ledges you descend between; dash through one sideways, one diagonally down. | drill, spikes | 3 | **Skill detour**: crystal in a pocket sealed by a rock plug off the path (visible through a gap). | — |
| c6_c03 | 2×1 | c02 (L) → c04 (bottom, right screen) | Hook-and-drill line: latch an anchor, jump off, dash through a hanging rock plug to the next ledge; a drone in the hall. | hook, drill, drone, spikes | 4 | — | — |
| c6_c04 | 1×1 | c03 (top) → c05 (R) | Breather: a survey niche with instruments, Vesper on the radio (`!`). | `!` | 1 | — | — |
| c6_c05 | 2×1 | c04 (L) → c06 (bottom, right screen) | The crawler pillars: three basalt pillars with crawlers over a spike floor, a rock plug guarding the far side. | crawlers, hook, drill, spikes | 4 | **Key/backtrack**: key behind the middle pillar, caged crystal near the exit. | — |
| c6_c06 | 1×2 | c05 (top) → c07 (R, bottom screen) | The blast shaft: drop between ledges past pressure mines, anchors and a dash shard, a crawler on the last block. | mines, hook, shard, crawler | 4 | — | — |
| c6_c07 | 2×2 | c06 (L, bottom screen) → d01 (R, h2 fixed, behind two gates) | **Crossroads: the sealed heart.** A cavern with a crystal rib in the middle; both locks of the gate to sector D stand in the way on. Up right the old headframe, down the hole the charge store, any order. A drone by the scaffold. | gates, hook, drill, drone, `!` | 2 | **Mechanic trick**: hook up under the roof and drill upward through the plug to the crystal. | ✔ |
| c6_c07b | 1×2 | c07 (R, top screen) → c07c (up) | The old headframe: hook climb, one sliding anchor, a miss only drops you back to the floor. | hook, moving anchor | 3 | — | — |
| c6_c07c | 2×1 | c07b (bottom) → c07d (L, h6) | The choir gallery: swapping crystal blocks over the void, a spiked tooth to duck under. | crystal spikes, rhythm blocks | 3 | — | — |
| c6_c07d | 1×2 | c07c (R, top screen) → c07 (drop) | The bell loft: down past a crawler to the lever; it opens gate 1 and the trapdoor home, a long fall through the whole hub. | crystal spikes, crawler, lever, `!` | 3 | — | — |
| c6_c07e | 1×2 | c07 (top) → c07f (R, h2) | The charge store: drill the floor plug, or squeeze past the mine. | drill, mine, crawler | 3 | — | — |
| c6_c07f | 2×1 | c07e (L) → c07g (up) | The powder rail: the first **slanted cart** throws you onto a deck, hook out through the roof. | mine cart, hook, spikes | 3 | — | — |
| c6_c07g | 2×1 | c07f (bottom) → c07 (up) | The blaster's post: turret and drone, the lever opens gate 2 and the door to a **cart lift** that throws you back into the hub. Whoever falls into the lift from the hub is thrown back out and sees the lever behind the bars. | turret, drone, hook, lever, mine cart, `!` | 3 | — | — |
| c6_d01 | 2×1 | c07 (L, h2 fixed) → d02 (bottom, right screen) | Sector D gate gallery: alarm `!`, two guards on the left, then the **miniboss Krystalový červ** (`;`) under the right half: bursts from the floor, crystal spikes, anchors and the buttress to dodge; arena gates `|`. | `!`, guards ×2, miniboss, hook | 3 | — | ✔ |
| c6_d02 | 1×2 | d01 (top) → d03 (R, bottom screen) | The crystal cascade: stepped shelves of crystal spikes, hook down between them; falling rocks under the overhangs. | crystal spikes, hook, falling rocks | 4 | — | — |
| c6_d03 | 2×1 | d02 (L) → d04 (bottom, right screen) | The charge hall: an anchor, rock plugs and mines combined over a spike channel; a drone. | hook, drill, mines, spikes, drone | 4 | **Winged**: reachable with `--nodash` from the entrance. | — |
| c6_d04 | 1×1 | d03 (top) → d05 (R) | Breather: the blasting crew's booth, `!` Protokol odstřelu. | `!` | 1 | — | — |
| c6_d05 | 1×1 | d04 (L) → d06 (bottom) | The detonator platform: `!` Odstřel as you enter; a short drop to a wide hole over the shaft. | `!` | 1 | — | — |
| c6_d06 | 1×3 | d05 (top) → d07 (bottom) | **Finale: the collapsing shaft**: a 3-screen descent — falling rocks under every overhang, rock plugs in the floors you dash-drill down through, anchors across the gaps, a few spikes. Keep it flowing: every stop is under something that falls. | falling rocks, drill, hook, spikes | 4 | — | — |
| c6_d07 | 2×1 | d06 (top, left screen) → `E` (right end) | The bottom of the mines: rubble settles; the brass blast door of the mining complex in a brick-and-iron wall, `E` at the door on the right. | — | 1 | **Secret passage**: pocket in the rubble wall (`F` + `c`). | — |

Crystal route order: skill (a02) → secret (a04) → winged (a06) → key (b02) → trick (b03) → secret (b05) → gauntlet (b05b) → skill (c02) → key (c05) → trick (c07) → winged (d03) → secret (d07).
Enemies: guards a04, b01, d01 ×2 = 4; turrets b01, b06, d01 = 3; drones b05, c03, c07, d03 = 4; crawlers b02, b05 ×2, c05 ×3, c06 = 7 → 18 on the main path; crossroads branches: crawlers c07d, c07e, turret and drone c07g (+ pressure mines b02, b06, c06, d03).
Travel: ↓ and →; the chapter descends 23 screens to the gate of the mining complex.

## Rooms (ASCII)


### c6_a01 — the mouth of the mines
```
   0123456789012345678901234567890123456789
10 #####...................####.......#####
 9 ###......................##.......######
 8 ##............+..............+..........
 7 ...wtttfttw.............................
 6 ...wttltttw.............................
 5 .l@wt6ttXtw..........................l..
 4 ###########......................#######
 3 ###########......................#######
 2 #############.......................####
 1 #############.....x.......x......x..####
 0 ########################################
```
```props
room checkpoint = true
6 dialogue_pages = Array[String](["Tak ty jsi Robin. Vesper hlásila, že přijdeš. Vítej v dolech.", "Tyhle štoly kopali naši dědové, než přišla Korporace. Teď tu roste krystal přímo ze skály. A skála kvůli němu praská.", "Slyšíš ten zpěv? Říkáme tomu ozvěna, krystal opakuje, co slyší. Jenže ozvěna nezná nové sloky.", "Tady máš hornický hák. Miř myší a pravým tlačítkem ho vystřel na mosazný kruh. Visíš pak na laně: rozhoupej se a ve správnou chvíli vyskoč. Když tlačítko podržíš, lano se navíjí.", "Vezmi si ho z truhly a dej ho do slotu místo hasáku. V rukou uneseš naráz jen dva nástroje, vyměníš je kdykoli v batohu klávesou Tab. Cívku si nech.", "Kruhů už tu moc nezbylo, tak ať každý houpnutím využiješ."])
6 repeat_dialogue_pages = Array[String](["Hák: pravé tlačítko myši na mosazný kruh, podržením se navíjí. [A] / [D] tě rozhoupe a skok tě pustí i s rychlostí."])
X initial_items = Array[String](["grapple_hook", "vision_pill"])
```

### c6_a02 — the broken gallery
```
   01234567890123456789
10 ##..######..C.......
 9 ##..######WWWW......
 8 ....######..........
 7 ....................
 6 ......+.........l...
 5 .@l...........<WW...
 4 ####...........W....
 3 ####^^^^^^^^^^^W^...
 2 ####^^^^^^^^^^^W^...
 1 ####^^^^^^^^^^^^^...
 0 #################...
```
```props

```
- **Tightened:** the stub is two tiles wide with a barbed edge: let go of the rope so that you land on top.

### c6_a02b — the hanging gallery
```
   01234567890123456789
21 ...........#########
20 ...............#####
19 .................###
18 .................###
17 .@l..............###
16 ###...........######
15 ##............######
14 ##..............####
13 #................###
12 #..........x.....###
11 #.......#######..###
10 ........#######...##
 9 ........######....##
 8 ..................##
 7 ..................##
 6 l@..............x.##
 5 ##.......###########
 4 ##.......###########
 3 ##.......###########
 2 ##.......###########
 1 ###...^^^###########
 0 ###...##############
```
- Second way a02 -> a04 around the lift shaft: down on the right, back on the left.

### c6_a03 — the old lift shaft
```
   01234567890123456789
21 ########............
20 ########............
19 ######..............
18 ####................
17 ##............l...@.
16 .............WWWWWWW
15 ...............#####
14 ...............#####
13 .........l.....#####
12 ....WWWWWWWWW#######
11 ...............O....
10 .........+..........
 9 ....................
 8 ...l................
 7 ####................
 6 ####..............x.
 5 ####.............<##
 4 ####.............<##
 3 ###...............##
 2 ###...............##
 1 ###...............##
 0 ###...............##
```
```props

```
- **Tightened:** the upper landing reaches the wall, so the only way is left and down, then 14 tiles across the shaft (was: just drop down the right side) onto a two-tile ledge with a barbed face.

### c6_a04 — the timber bridge
```
   0123456789012345678901234567890123456789
10 ###...#####...###################....###
 9 .......##.....###################....###
 8 ....................vvvvv............FF#
 7 ...............+.............+.....l.Fc#
 6 ..@.....lG........................######
 5 ####====WWWW......................######
 4 ####..............................######
 3 ####................^^^^^^^^^^^...######
 2 ####................^^^^^^^^^^^...######
 1 ####................^^^^^^^^^^^...######
 0 ####................###########...######
```
```props

```
- **Tightened:** spikes under the ceiling between the two anchors: a flat, early jump off the first rope.

### c6_a05 — the first vein
```
   01234567890123456789
21 ###########...######
20 #########.......####
19 ######............##
18 ....................
17 .......xl...@.......
16 ......#########.....
15 ......#########.....
14 ....................
13 ....................
12 ....................
11 ........^^.III.^^x..
10 ........############
 9 ........############
 8 ....................
 7 ...III......l.......
 6 ..########..........
 5 ..########..........
 4 ....^^...III..^^^...
 3 ####################
 2 ####################
 1 ####################
 0 ####################
```
```props

```
- **Tightened:** spikes on both ends of the second shelf and on the floor: the drop has to be steered to the clean middle, the crystal spikes give the rhythm.

### c6_a06 — the tooth over the pit
```
   01234567890123456789
10 #########...........
 9 ......###...........
 8 .C..................
 7 WWWW....+..<###.....
 6 ...........<###.....
 5 ...........<###.....
 4 x..@.......<###.....
 3 #####......<###...WW
 2 #####.......###...WW
 1 #####^^^^^^^###...WW
 0 ###############...##
```
```props
C variant = 1
```
- **Tightened:** the block is one tile higher and its face is barbed: swing off the anchor and let go at 20-60 degrees. The tooth ends at col 8 and the rock goes on to the left edge: with a block two tiles higher and the tooth up to col 10 there was no room at all between the barb and the tooth, and the only way led over the tooth outside the picture (playtest 2026-12-27). A dash gets over too, the hook is the easier way.

### c6_a07 — the old lift cage
```
   01234567890123456789
10 ####................
 9 ##..................
 8 ....................
 7 ..............l.@...
 6 ......WWWWWWWWWWWW..
 5 .......zzzz.........
 4 .......zzzz.........
 3 .......zzzz.........
 2 ...x...z!zz.........
 1 ####################
 0 ####################
```
```props
! speaker_name = "Stará výtahová klec"
! dialogue_pages = Array[String](["Na dveřích klece je vyryto: SMĚNA 3, VŠICHNI DOLE. Pod tím jiným písmem: Krystal zpívá. Neposlouchejte ho.", "A úplně dole, sotva čitelně: N. + R."])
```


### c6_a08 — the first cart
```
   0123456789012345678901234567890123456789
10 ######..........############............
 9 ..................#######...............
 8 ........................................
 7 ........................................
 6 ........l...........................l...
 5 ........WWW,,,....................WWW...
 4 ........w.w.......................w.w...
 3 ......WWw.w.......................w.w...
 2 ..@.!.WWw.w.....^^^^^^^^^^^^^^^^^^w.w.x.
 1 ########################################
 0 ########################################
```
```props
, rail_end = Vector2(320, 0)
! speaker_name = "Cedule u kolejí"
! dialogue_pages = Array[String](["Důlní vozík. Stoupni si na něj a rozjede se sám. Kdo těsně před koncem vyskočí, doletí mnohem dál.", "Pozor na nízký strop! Hlavu dolů: skrčíš se klávesou S."])
```


### c6_b01 — sector B catwalks
```
   0123456789012345678901234567890123456789
10 ######..................######..........
 9 ######..................######..........
 8 ##.........<WWWWW.......................
 7 ........................................
 6 ...........+........................T...
 5 ..........................G.........ZZZZ
 4 .....................<ZZZZZZZZ.........Z
 3 .....................<Z......Z.........Z
 2 ..@.!...............l.Z.III..Z....x....Z
 1 ######............<ZZZZZZZZZZZ....ZZZZZZ
 0 ######............<ZZZZZZZZZZZ....ZZZZZZ
```
```props
room checkpoint = true
! speaker_name = "Hlas Korporace"
! dialogue_pages = Array[String](["Těžební úsek B. Výskyt nestabilních žil. Pracovníci se žádají, aby se nedotýkali rostoucích krystalů.", "Ztráty na životech budou odečteny z výplaty směny."])
```
- **Tightened:** the gap is 13 tiles, the catwalk and the timber above have barbed ends; swing in, then a double jump onto the guard's catwalk.

### c6_b02 — mines and crawlers
```
   01234567890123456789
21 ...............#####
20 ...............#####
19 ...............#####
18 .K..............####
17 WWWW.....l.@........
16 .......WWWWWWWW.....
15 .....M..........####
14 ................####
13 ...@.x.^........####
12 ########........####
11 .............#######
10 .............#######
 9 ................####
 8 ..........e.....####
 7 ........ZZZZZ...##C#
 6 ........ZZZZZ...##L#
 5 ........ZZZZZ.......
 4 ....................
 3 .............^^^....
 2 .^^^^^^^^^^^^#######
 1 ####################
 0 ####################
```
```props

```
- **Tightened:** the shaft is closed on the right, so the way leads over the crawler's pillar; spikes on the ledge and at the bottom.

### c6_b03 — sliding rings
```
   0123456789012345678901234567890123456789
10 ######........####...........###.....###
 9 ######........####.....C.....###.....###
 8 ####.................................###
 7 ####..+.............+...................
 6 ####....................................
 5 ........................................
 4 ........................................
 3 ..@....x..............................l.
 2 #########^^^^^^^^^^^^^^^^^^^^^^^....####
 1 #########%%%%%%%%%%%%%%%%%%%%%%%....####
 0 #########%%%%%%%%%%%%%%%%%%%%%%%....####
```
```props
+1 rail_end = Vector2(48, 0)
+1 period = 3.0
+2 rail_end = Vector2(0, 32)
+2 period = 2.5
```

### c6_b03b — the breathing vein
```
   01234567890123456789
10 ####################
 9 ####..........######
 8 ###.............####
 7 .................###
 6 ........##.......###
 5 ....[[..##..]]....##
 4 ........##........##
 3 .@l.....##.......l##
 2 ####^^^^##^^...#####
 1 ############...#####
 0 ############...#####
```
```props
[ period = 4.0
] period = 4.0
```
- Second way b03 -> b05: swapping blocks on both sides of a crystal rib (or just climb the rib).

### c6_b04 — the miner's niche
```
   01234567890123456789
10 #######..........###
 9 #######..........###
 8 #######.............
 7 WWWWWWWW............
 6 .wwwwwl......@......
 5 .wwwwww...WWWWWWW...
 4 .wwwwww...w.....w...
 3 WWww!ww...w...x.w.x.
 2 ####################
 1 ####################
 0 ####################
```
```props
! speaker_name = "Deník horníka"
! dialogue_pages = Array[String](["Krystaly vyrážejí ze země, když kolem někdo projde. Jako by nás cítily.", "Včera jsem zaklepal na skálu. Krystal klepání zopakoval. A pak někdo zaklepal zpátky.", "Tlakové miny tu nechala Korporace proti nám. Kdo je šikovný, nechá se jimi vystřelit dál."])
```

### c6_b05 — the great geode
```
   01234567890123456789
21 ###.....%%%%...####.
20 ###.....%%%%...####.
19 ###.....%%%%...####.
18 ###.................
17 ....................
16 ....................
15 ..........+.........
14 .@.l.........@...x@.
13 #####......%%%%..%%%
12 #####..e...%%%%..%%%
11 #####.%%%........%%%
10 #####.%%%........%%%
 9 #####.%%%.......<%%%
 8 #####.%%%...D...<%%%
 7 #####.%%%.......<%%%
 6 #####.%%%>.......%%%
 5 #####.%%%>.......%%%
 4 #####.%%%>.......%%%
 3 #####.%%%........FF%
 2 #####^%%%^.....x.Fc%
 1 ##########.....#####
 0 ##########.....#####
```
```props
D patrol_distance = 40.0
```
- **Tightened:** barbs on both walls of the drop past the drone.

### c6_b05b — breaking rings
```
   01234567890123456789
10 ...##########.......
 9 .....##...........C.
 8 ........+.....+.####
 7 ................####
 6 .............ŘŘ.....
 5 ..........ŘŘ........
 4 ....................
 3 .@l...ŘŘ............
 2 ###^^^^^^^^^^^^^^^^^
 1 ####################
 0 ####################
```
```props
+1 breakable = true
```
- **Mirage `Ř`:** platforms that only a poisoned player (toxicity over 50) can stand on, a shorter way to the crystal. The room must work without them.

### c6_b06 — the vein gallery
```
   0123456789012345678901234567890123456789
10 #######........####.....................
 9 #######........####.....................
 8 #######.............+...................
 7 #######.................................
 6 .......................M.....M..........
 5 ..........l.@...........................
 4 ........WWWWWWWWW.................ZZ.T..
 3 ........W.......W.................ZZ.ZZ.
 2 .x.x....W.....x.W^^^^^^^^^^^^^^^..ZZ.ZZ.
 1 ########################################
 0 ########################################
```
```props

```
- **Tightened:** 15 tiles of spikes instead of the floor with three crystal clusters: the long swing through the mines is now the way, landing two tiles before the turret's cover.

### c6_b07 — heads down
```
   0123456789012345678901234567890123456789
10 ........#############..........UUUUUUU..
 9 ........#############...................
 8 ..............##........................
 7 ..............##........................
 6 ..............##........................
 5 ..............##........................
 4 ..............##........................
 3 ..............vv........................
 2 ..@.l.............................l.xx..
 1 #######,,,....................UUUUUUUUUU
 0 #######.......................UUUUUUUUUU
```
```props
, rail_end = Vector2(208, 0)
```


### c6_c01 — the drill station
```
   0123456789012345678901234567890123456789
10 .......<UUUUUUUUUUUUU...................
 9 .......<UUUUUUUUUUUUUUU.................
 8 .......<UUUUUUUUUUUUUUUU................
 7 .......<UUUUUUUUUUUUUUUUU...............
 6 ...BBBB<UUUUUUUUUUUUUUUUUU..............
 5 ...Zlzz..rr...........rr..........l...UU
 4 ...zzzz..rr...........rr............UUUU
 3 ...zzzz..rr...........rr............UUUU
 2 .@.z!Xz$.rr.x......x..rr...x......xxUUUU
 1 UUUUUUUUUUUUUU..<UUUUUUUUUUUU....UUUUUUU
 0 UUUUUUUUUUUUUU..<UUUUUUUUUUUU....UUUUUUU
```
```props
room checkpoint = true
! speaker_name = "Vrtná stanice 7"
! dialogue_pages = Array[String](["Opuštěná stanice. Ve skříni zůstala vrtná hlavice na gravitační cívku.", "Hlavice se nasadí na cívku sama, stačí ji mít v batohu. S ní prorazíš dashem popraskanou skálu a letíš dál."])
X initial_items = Array[String](["drill"])
$ dialogue_pages = Array[String](["I v dolech se dá obchodovat. Krystaly tu leží všude, jen je umět najít.", "Jenže korporace těží čím dál víc a cena krystalu padá. To se mi vůbec nelíbí."])
$ stock = Array[String](["health_pack", "stim_pill", "vision_pill", "damp_pill"])
```
- **Tightened:** the rock with the plug cannot be climbed over; barbed edge of the pit before the second plug.

### c6_c02 — the bore shaft
```
   01234567890123456789
21 UUUUUUUU........UUUU
20 UUUUUUU..........UUU
19 ....rr........UUUUUU
18 ....rr........UUUUUU
17 ....rr..^.@.l.UUUUUU
16 ....UUUUUUUUUUUUUUUU
15 ....UUUUUUUUUUUUUUUU
14 ........l.....UUUUUU
13 ..............UUUUUU
12 .....^......x.UUUUUU
11 UUUUUUUrrrUUUUUUUUUU
10 UUUUUUUrrrUUUUUUUUUU
 9 UUUU................
 8 U...rr..............
 7 F...rr..............
 6 F.C.rr...@.xx.......
 5 UUUUUUUUUUUUU.......
 4 UUUUUUUUUUUUU.......
 3 UUUUUUUUUUUUU^^^^.x.
 2 UUUUUUUUUUUUUUUUUUUU
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```
```props
```
- Big crystal: the wall behind the caged crystal (col 0, h6-h7) is fake. It leads to `c6_c02h`.
- **Tightened:** single spikes to hop on the way to both plugs, a wider spike row at the exit.

### c6_c02h — the choir vein (big crystal)
```
   0123456789012345678901234567890123456789
10 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
 9 UUUUUUUUUUUUUkkkkkkkkUUkkkkkkkkkkkUUUUUU
 8 UUkkkkkrrkkkkkkkkk+kkkkkkkkkkk+kkkkkkUUU
 7 Ukkkkkkrrkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk
 6 UkCkxkkrrklkkkkkkkkkkkkkkkkkkkkkkkklkk@k
 5 UUUUUUUUUUUUkkkkkkkkkkkkkkkkkkkkkkkUUUUU
 4 UUUUUUUUUUUUkkkkkkkkkkkkkkkkkkkkkkkUUUUU
 3 UUUUUUUUUUUUkkkkkkkkkkkkkkkkkkkkkkkUUUUU
 2 UUUUUUUUUUUU^^^^^^^^^^^^^^^^^^^^^^^UUUUU
 1 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
```
```props
C variant = 3
C message = Array[String](["Zavřeli za námi vrata. Výtah stojí, telefon mlčí. Prý je to kvůli bezpečnosti.", "Jsme tu všichni a nikdo nebrečí. Zpíváme, aby nás bylo slyšet."])
+1 rail_end = Vector2(-48, 0)
```
- Right to left: 23 tiles of spikes on two anchors, the second one moves; then drill the plug (cols 7-8) to the crystal.

### c6_c03 — hook and drill line
```
   0123456789012345678901234567890123456789
10 ..............<UUUUUUUU..UUUUUUU...UUUUU
 9 ..............<UUUUUUUU..UUUUUUU...UUUUU
 8 ..............<UUUUUUUU............UUUUU
 7 ...................rr......D............
 6 .........+.........rr...................
 5 ...................rr...................
 4 ...................rr...................
 3 ..@.xx.............UU.x.^^^..x.....l....
 2 UUUUUU.............UUUUUUUUUUU....UUUUUU
 1 UUUUUU.............UUUUUUUUUUU....UUUUUU
 0 UUUUUU.............UUUUUUUUUUU....UUUUUU
```
```props
D patrol_distance = 24.0
```
- **Tightened:** barbed face of the rock over the plug.

### c6_c03b — the driller's shortcut
```
   01234567890123456789
10 UUUUUUUUUUUUUUUUUUUU
 9 UUUUUUUUUUUUUUUUUUUU
 8 UUUUU........rr.UUUU
 7 UU...........rr..UUU
 6 ..........UUUrr...UU
 5 ........lHUUUrr....U
 4 .......UUUUUUrr....U
 3 .@lx...UUUUUUrr....U
 2 UUUUUUUUUUUUUUUU...U
 1 UUUUUUUUUUUUUUUU...U
 0 UUUUUUUUUUUUUUUU...U
```
- Second way c03 -> c05: drill through, land in the middle of the crawler pillars.

### c6_c04 — survey niche
```
   01234567890123456789
10 ...............UUU..
 9 ...a...........UUU..
 8 .ZZZZZZZZ.......U...
 7 .Zzzlzzz............
 6 .Zzzozzz............
 5 .Zzzzzzz............
 4 .Z.!........@..x.l..
 3 UUUUUUUUUUUUUUUUUUUU
 2 UUUUUUUUUUUUUUUUUUUU
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```
```props
! speaker_name = "Vesper (vysílačka)"
! portrait_texture = "res://assets/npc/vesper_portrait.png"
! dialogue_pages = Array[String](["Robin, slyšíš mě? Jsi hluboko, signál se láme o krystal.", "Pod doly je těžební komplex a pod ním reaktor. Korporace o tobě ví. Chystají odstřel hlubokých šachet, pospěš si."])
```

### c6_c05 — the crawler pillars
```
   0123456789012345678901234567890123456789
10 ..........<UUUUU...UUUUUUUUUUUUUUU....UU
 9 ..........<UUUUU...UUUUUUUUUUUUUUU....UU
 8 ...........vvvvv....vvv....UUUUUUU....UU
 7 ..............................rr......UU
 6 .........e.......@.......e....rr......UU
 5 ........UUU.....UUU.....UUU...rr......L.
 4 .@.x.l..UUU.....UUU..K..UUU^..rr.x...xLC
 3 UUUUUU..UUU.....UUU.UUU.UUUUUUUUUU...UUU
 2 UUUUUU^^UUU^^^^^UUU^UUU^UUUUUUUUUU...UUU
 1 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU...UUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU...UUU
```
```props
```
- **Tightened:** a low roof with spikes over the gaps between the pillars: short jumps only; one spike in front of the plug.

### c6_c06 — the blast shaft
```
   01234567890123456789
21 UUUUUUUUU........UUU
20 UUUUUU...........UUU
19 UUUUUU...........UUU
18 UUUUUU..............
17 ....................
16 ...............@..l.
15 ........M...UUUUUUUU
14 ............UUUUUUUU
13 ....................
12 ..x.l...............
11 UUUUU...............
10 UUUUU....*....+.....
 9 ......M.............
 8 .......^.x.^........
 7 .......UUUUU....e...
 6 .......UUUUU...UUU..
 5 ...............UUU..
 4 ^^^^^^^^^^^^^^^UUU..
 3 UUUUUUUUUUUUUUUUUUUU
 2 UUUUUUUUUUUUUUUUUUUU
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```
```props
```
- **Tightened:** the floor is spikes: ledge, anchor or shard, block, crawler's pillar, exit. The right side of the shaft is closed.

### c6_c07 — the sealed heart (the hub)
```
   0123456789012345678901234567890123456789
21 UUUU....UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
20 UUU......UUUUUUUUU.CUUUUUUUUUUUUUUUUUUUU
19 UU........UUUUUUUU..UUUUUUUUUUUUUUUUUUUU
18 UU........UUUUUUUUrrUUUUUUU.....UUUUUUUU
17 UU.........UUUUUUUrrUUUUUU..............
16 UU..........UUUUUU..UUUUU...............
15 UU...........UUUU.....UU................
14 UU.............U...+..U.................
13 UU...........................p...l......
12 UUU.........................ZZZZUUUUUUUU
11 UUUU........................z.UUUUUUUUUU
10 UUUU...................+....z.UUUUUUUUUU
 9 UU..........................z..UUUUUUUUU
 8 .............................D.UUUUUUUUU
 7 ................................UUUUUUUU
 6 ................................z"zz"zzz
 5 ..................x..x..........z"zz"zzz
 4 .@.l!............%%%%%..........z"zz"zzz
 3 UUUUUUUUU.......%%%%%%%.........z"zz"zzz
 2 UUUUUUUUUU.....%%%%%%%%....l..g.z"zz"zlz
 1 UUUUUUUUUUU...UUUUUUUUU....UUUUUUUUUUUUU
 0 UUUUUUUUUUU...UUUUUUUUU....UUUUUUUUUUUUU
```
```props
room checkpoint = true
"1 flag = "c6_c07d/Switch"
"2 flag = "c6_c07g/Switch"
D patrol_distance = 24.0
! speaker_name = "Cedule na vratech"
! dialogue_pages = Array[String](["SEKTOR D. Vrata drží dvě závory. Páka první: stará zvonice, nahoře vpravo. Páka druhá: sklad náloží, šachtou dolů.", "Pod tím je připsáno křídou: Na pořadí nezáleží. Zvoník ani střelmistr už tu stejně nejsou."])
```

### c6_c07b — the old headframe
```
   01234567890123456789
21 UUUUUUUU....UUUUUUUU
20 UUUUUUU...+..UUUUUUU
19 UUUUUU........UUUUUU
18 UUUUU..........UUUUU
17 UU...............UUU
16 UU................UU
15 UU................UU
14 UU.l..............UU
13 UUWWWWWW..........UU
12 UUw.w.........+...UU
11 UUw.w.............UU
10 UUUUU.............UU
 9 UUUUUU..........l.UU
 8 UUUUU.......WWWWWWUU
 7 UU...........w..w.UU
 6 .............w..w.UU
 5 .............w..w.UU
 4 .............w..w.UU
 3 .............w..w.UU
 2 .@.l.x......^^^^^^UU
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```
```props
+2 rail_end = Vector2(-48, 0)
```

### c6_c07c — the choir gallery
```
   0123456789012345678901234567890123456789
10 UUUUUUUUU..UUUUU...UUUU....UUU..UUUUUUUU
 9 UUUUUUU....UUUU.....UU......U....UUUUUUU
 8 ...........UUUU...................UUUUUU
 7 ...........UUU....................UUUUUU
 6 .l..........UU.....................UUUUU
 5 UUU.........vv......................UUUU
 4 UUU.................................UUUU
 3 UU..................................UUUU
 2 UU.....]]]..........x...II......@.l.UUUU
 1 U..............[[[..UUUUUUUU....UUUUUUUU
 0 U...................UUUUUUUU....UUUUUUUU
```
```props
[ period = 4.0
] period = 4.0
```

### c6_c07d — the bell loft
```
   01234567890123456789
21 UUUUUUUUUUUUUUUUUUUU
20 UUUUUUUUUUUUUUUUUUUU
19 UUUU....UUUU........
18 UUU.................
17 UUU.............l.@.
16 UUU...........UUUUUU
15 UUU..........UUUUUUU
14 UUUU.........UUUUUUU
13 UUUU..........UUUUUU
12 UUU...........UUUUUU
11 UUU.x..III....UUUUUU
10 UUUUUUUUUUUU...UUUUU
 9 UUUUUUUUUUU.....UUUU
 8 UUUUwwwww........UUU
 7 UUUwwwwww........UUU
 6 UUUwwwwww.....e..UUU
 5 UUUwwwwwww...UUU.UUU
 4 UUUwwwwwww...UUU.UUU
 3 UUUwwwwwww.......UUU
 2 UUUwwwwww'!l.^^^^UUU
 1 UUUU""""UUUUUUUUUUUU
 0 UUUU....UUUUUUUUUUUU
```
```props
" flag = "c6_c07d/Switch"
! speaker_name = "Stará zvonice"
! dialogue_pages = Array[String](["Zvon praskl při prvním odstřelu. Od té doby zvoní krystal, sám od sebe.", "Na trámu je řada čárek, jedna za každou směnu, která se vrátila. Končí v půlce."])
```

### c6_c07e — the charge store
```
   01234567890123456789
21 UUUUUUUUUUU...UUUUUU
20 UUUUUUUUUU.....UUUUU
19 UUUUU............UUU
18 UUUzzzz...........UU
17 UUzxzzz.g..@.l....UU
16 UUUrrUUUUUUUUU....UU
15 UUUrrUUUUUUUUUU...UU
14 UU..zzzzzz....UU..UU
13 UU..zozzoz....UU..UU
12 UU..zzzzzz.....U..UU
11 UU..zzzzdz...M....UU
10 UUUUUUUUUU......^^UU
 9 UUUUUUUUU.......UUUU
 8 UUUUUU...........UUU
 7 UUU...............UU
 6 UU..................
 5 UU..................
 4 UU.....e....zzzz....
 3 UU....ZZZ...zzzz....
 2 UUx.f.ZZZ..IIIzz.l@.
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```

### c6_c07f — the powder rail
```
   0123456789012345678901234567890123456789
10 UUUUUUUUUUUUUUUUUUUUUUUUUUUU....UUUUUUUU
 9 UUUUUUUUUUUUUUUUUU..UUUUUUU..+..UUUUUUUU
 8 UUUUUUUUUUUUUU...................UUUUUUU
 7 UUUUUUUUU........................UUUUUUU
 6 ...........................l.....UUUUUUU
 5 ........................ZZZZZ.....UUUUUU
 4 ........................zzzzz.....UUUUUU
 3 .........................z.z...@..UUUUUU
 2 .@l......................z.z.UUUUUUUUUUU
 1 UUUUUU,,,^^^^^^^^^^^^^^^^^^^^UUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
```
```props
, rail_end = Vector2(224, -80)
```

### c6_c07g — the blaster's post
```
   0123456789012345678901234567890123456789
10 UUU....UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
 9 UUU....UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
 8 UUU....UUUUU....UUUU.......UUUUUUUUUUUUU
 7 UU......UUU.................UUUUUUUUUUUU
 6 UU......".........D.................UUUU
 5 UU......"...........................UUUU
 4 UU......"...........................UUUU
 3 UU......"...........................UUUU
 2 UU....@l"..'!l..^^^^^T....ZZ....@.l.UUUU
 1 UUU,,,UUUUUUUUUUUUUUUUUUUUUU....UUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUU....UUUUUUUU
```
```props
" flag = "c6_c07g/Switch"
, rail_end = Vector2(0, -112)
D patrol_distance = 24.0
! speaker_name = "Kniha střelmistra"
! dialogue_pages = Array[String](["Šachta D-6 je naložená. Zvoník zůstal nahoře, prý musí mít kdo zvonit.", "Páku nechávám nezamčenou. Kdo bude utíkat, ať má kudy."])
```

### c6_d01 — sector D gate gallery
```
   0123456789012345678901234567890123456789
10 ......UUUUUU.......UUUUUUUUUUUUUUUUUUUUU
 9 .......UUUU.........|............UUUUUUU
 8 ....................|...................
 7 ....................|...................
 6 ....l...............|..+.....+..........
 5 ...............G....|...................
 4 ............ZZZZZZZZ|............BBBBBBB
 3 ....................|............BBBBBBB
 2 ..@..!.....G........|.....;......BBBBBBB
 1 UUUUUUUUUUUUUUUUUUUUUUUUUU|||||UUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUU.....UUUUUUUUU
```
```props
room checkpoint = true
! speaker_name = "Hlas Korporace"
! dialogue_pages = Array[String](["Narušitel v hlubokých šachtách. Odstřel úseku D za tři minuty. Bezpečnostní jednotky na místa.", "Vypustit červa z úseku D."])
```
- **Miniboss Krystalový červ** (`;`, lives under the floor of the right half; was a turret and a pillar): arena gates `|` at col 20 (rows 2-9, under a new rock ceiling over the right half, so nobody hops over through the space above the room) and over the exit hole (row 1, cols 26-30). He bursts out of the floor in an arc over the player (cracks 0.8 s before), dives in further on and his head stays stuck 1.8 s: hit it (wrench, dash, hook or stomp, max 6). Every third attack the arena floor (cols 21-32) glows, then grows crystal spikes for 1.5 s: get onto the buttress (cols 33-39, top row 4) or hang on the anchors (`+` at row 6, cols 23 and 29). Beating him opens the gates and the hole down to d02 (flag `boss_c6`, +5 crystals).

### c6_d02 — the crystal cascade
```
   01234567890123456789
21 UUU...............UU
20 UUU...............UU
19 UU................UU
18 U.................UU
17 .....l..@...........
16 UUUUUUUUUUUUU.......
15 .......O.O..........
14 ....................
13 ....................
12 ..........II.^^.....
11 .....UUUUUUUUUUUUUUU
10 .....O...O..........
 9 ....................
 8 ....................
 7 ....................
 6 ^^.....II...........
 5 UUUUUUUUUUU.........
 4 UUUUUUUUUU..........
 3 UUUUUUUU............
 2 UUUUUU..............
 1 UUUUU...........<UUU
 0 UUUUU...........<UUU
```
```props
```
- **Tightened:** spikes on the landing side of both shelves, the last ledge is three tiles wide with a barbed face.

### c6_d03 — the charge hall
```
   0123456789012345678901234567890123456789
10 ...UUUUU..............<UUUUUUUUU........
 9 ....UUU................vvvUUUUUU........
 8 ..........................UUUUUU........
 7 ..............C.......D...UUUUUU........
 6 ..........................UUUUUU........
 5 ...........+..............UUrr..........
 4 ...............M.....M......rr..........
 3 ............................rr..........
 2 ..@.......^^^^^^^^^^^^^.....rr..........
 1 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU......UU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU......UU
```
```props
C variant = 1
```
- **Tightened:** barbs and spikes on the overhang: the plug has to be drilled (was: climbed over).

### c6_d04 — the blasting crew's booth
```
   01234567890123456789
10 ....................
 9 .WWWWWWWWWW.........
 8 .WwwwwwwwW..........
 7 .WwwwowwwW..........
 6 .Wwwlwwwww..........
 5 .W..!.........@..l..
 4 UUUUUUUUUUUUUUUUUUUU
 3 UUUUUUUUUUUUUUUUUUUU
 2 UUUUUUUUUUUUUUUUUUUU
 1 UUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUU
```
```props
! speaker_name = "Protokol odstřelu"
! dialogue_pages = Array[String](["Nálože rozmístěny v šachtě D-6. Po odpalu bude spojení s horními doly přerušeno.", "Poznámka: žíly reagují na otřesy. Doporučeno neprodlévat."])
```

### c6_d05 — the detonator platform
```
   01234567890123456789
10 ....................
 9 ....................
 8 ....................
 7 ................BB.l
 6 ...............ZZZZZ
 5 .@..!..........ZZZZZ
 4 UUUUUUU........ZZZZZ
 3 UUUUUUU........ZZZZZ
 2 UUUUUUUUU......ZZZZZ
 1 UUUUUUUUU......ZZZZZ
 0 UUUUUUUUU......ZZZZZ
```
```props
! speaker_name = "Odstřel"
! dialogue_pages = Array[String](["ODPAL. Šachta se hroutí. Dolů, dolů, dolů!"])
```

### c6_d06 — the collapsing shaft
```
   01234567890123456789
32 UUU..............UUU
31 UUU..............UUU
30 UU................UU
29 U..................U
28 ....................
27 ........@...l.......
26 ...UUUUUUUUUUU......
25 ........O..O........
24 ....................
23 ....................
22 ....................
21 UUUUrrrUUUUUUUUUUUUU
20 UUUUrrrUUUUUUUUUUUUU
19 .......OO.........UU
18 ..................UU
17 ..........+.......UU
16 .................UUU
15 UUUUUUU......UUUUUUU
14 UU............O.O...
13 UU..................
12 UU.....^^...........
11 UUUUUUUUU...^.......
10 UUUUUUUUU...UUUUU...
 9 ......OO.....O.O....
 8 ....................
 7 ....................
 6 ....................
 5 .........^^^^^^^^^^^
 4 UUrrrrUUUUUUUUUUUUUU
 3 UUrrrrUUUUUUUUUUUUUU
 2 UU....UUUUUUUUUUUUUU
 1 UU....UUUUUUUUUUUUUU
 0 UU....UUUUUUUUUUUUUU
```
```props
```
- **Tightened:** spikes on the ledges and over the whole floor except the three tiles next to the last plug.

### c6_d07 — the bottom of the mines
```
   0123456789012345678901234567890123456789
10 UU....UUUUUU..................UUUUUUUUUU
 9 U.....UUUUU...................UUUUUUUUUU
 8 ................................UUUUUUUU
 7 .................................&&&&&&&
 6 ...@.......l.....................ZZZZZZZ
 5 UUUUUUUUU........................qoqqqoq
 4 UUUUUUUUU...........UUUUUUUU.....qqdddqq
 3 UUUUUUUUUUU.........FFFFFUUU.....qqdddqq
 2 UUUUUUUUUUUUUU......FFFcFUUU.....qqdEdqq
 1 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
 0 UUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
```
```props
E next_level = "res://levels/c7/chapter7.tscn"
E stage_title = "KAPITOLA 6: KRYSTALOVÉ DOLY"
E stage_index = 6
E max_stage_crystals = 12
```

