# PLAN_EXTRAS: funkce navíc nad rámec zadání

Zadání je splněné (viz GAME_BRIEF „Assignment minimums“). Tento soubor je plán pro další sessions.
Každá session: přečti GAME_BRIEF.md + PROGRESS.md + tento soubor, vezmi první krok z §4, který není DONE,
dodělej ho a označ ho tady jako `DONE (datum)`.

## 0. Co řekl vedoucí (Ing. Knotek, 2026-11-29)
- Hra je zatím nejdál ze všech, co viděl.
- Můžu přidat věci navíc a porota má ráda, když je ve hře něco, co není v zadání.
- Konkrétně schválil:
  1. **Pilulky na zrychlení** (speed boost).
  2. **Psychedelika**: ukážou krystaly schované za zdmi (skryté krystaly za falešnými zdmi) a **šipku k nejbližšímu krystalu**.
  3. **Miniboss v každé kapitole**.
  4. **Krystaly jako herní měna**: dají se za ně koupit věci, např. léčení.

## 0b. Co k tomu rozhodl Matěj (2026-11-29)
- **Obchody jsou místa ve světě**: během hry narazíš na pár krámků, kde se dá nakupovat. Žádný automat v každé místnosti.
- **Pilulky trvají jen pár sekund a smrt je ruší.**
- **Životy místo srdíček: 100 HP, ukazatel zdraví (health bar).**
- **Toxicita 0–100**: každá pilulka ji zvýší.
  - Nad 50 začne ubírat životy každých pár sekund, a čím vyšší toxicita, tím víc.
  - Na 100 hráč rovnou umře.
  - Toxicita postupně klesá, ale ne dřív, než skončí účinek pilulky a pak ještě 10 s. Do té doby ubírá pořád stejně.
- **Dojezd po stimulantu**: po skončení účinku se znatelně sníží rychlost i stamina na lezení. Po psychedeliku zatím bez dojezdu.

## 1. Proč to drží pohromadě (věta pro porotu)
Sbírej krystaly → utrať je v krámku za léčení a pilulky → psychedelikum ukáže skryté krystaly, stimulant
zkrátí cestu → víc krystalů. Pilulky ale stojí toxicitu a dojezd, takže je to rozhodnutí, ne zadarmo.
Minibossové za výhru dávají krystaly navíc. Jedna smyčka místo čtyř samostatných funkcí.

## 2. Pravidla, která platí pro všechno níže
- **Žádná místnost nesmí pilulku vyžadovat.** Pilulky jen zkracují cestu nebo ukazují tajemství; `tools/level_check.py` je nesimuluje a nemá.
- **Utrácení nesnižuje sbírku.** Statistiky kapitol, karta v menu a „Krystaly x / y“ počítají sebraná id jako dosud. Peněženka je zvlášť: `peněženka = sebrané krystaly + odměny za bossy − utraceno`.
- **Smrt vynuluje všechno z pilulek**: účinky, dojezd i toxicitu (jinak by hráč po respawnu dál umíral na toxicitu).
- Minibossové používají jen výbavu, kterou hráč v té kapitole má: c1–c4 hasák + skoky + zdi, c5 + dash (cívka), c6 + hák + vrták, c7 + gravitační pole.
- Každý útok má varování (telegraph) ≥ 0,4 s, stejně jako všechny hazardy. Smrtící = červená/oranžová, užitečné = tyrkysová/mosaz.
- Hazardy, které zabíjejí hned (`HazardKill`: bodce v mřížce, struska, pily, propast…), zabíjejí dál hned. 100 HP se týká zásahů, ne okamžitých smrtí (styl Celeste).
- Česky v UI i komentářích, typované GDScript, konvence z GAME_BRIEF.
- Každý krok = hratelný stav + test v `test/` + zápis do PROGRESS.md + commit (bez AI atribuce).

## 3. Funkce

### A. Životy 100 HP + ukazatel zdraví
- `player.gd`: `max_health` 3 → 100, `health` 100. `take_damage(amount)` zůstává, jen čísla jsou v HP.
- Kdo zraňuje hráče (všechno předělat na HP):
  - `enemies/enemy_contact.gd` (`damage`)
  - `enemies/steam_bullet.gd` (`damage`, střílí ji i Správce)
  - `mechanics/grid_spikes.gd` (1)
  - `mechanics/steam_vent.gd` (1)
  - ve `.tscn` hledat přepsané `damage =`
- Výchozí hodnoty: běžný zásah 25 HP (4 zásahy = smrt), lékárnička +40 HP (`use_health_pack` v `player.gd`, popis v `item_data.gd`).
- Ukazatel: přepsat `ui/hearts_ui.gd/.tscn` na pruh (červená výplň, mosazný rámeček, opožděný úbytek jako u bosse). Metoda `set_hearts(hp, max)` zůstane, ať se nemusí měnit volající. Pod ním pruh toxicity (viz C).
- Uložení: `global.gd` (`persistent_player_health` / `_max_health`, výchozí 3 na řádcích ~29 a ~240) a `autoload/save_manager.gd` (`health`, `max_health`).
  - Starý save s `max_health` 3 převést: `health = health * 100 / 3`.
- Testy se staré hodnoty dotknou: `test_combat_hp_runner`, `test_enemies`, `test_hazards`, `test_elements`, `test_hook_damage`, `test_save_pause`, `test_inventory_chest`, `test_stage_transition_inventory`, `test_progressive_chapters`, `test_celeste_key_hazards`, `test_boss`. Projít `grep -rn "health" test/` a opravit. Nové testy: zásah = −25, lékárnička +40 a ne nad 100, převod starého savu.
- Ukazatel Správce (`BAR_X` v `reactor_warden.gd`) počítá se srdíčky vlevo nahoře: zkontrolovat, že se s novým pruhem nepřekrývá.

### B. Krystaly jako měna `DONE (2026-11-29)`
- `autoload/save_manager.gd`: do `progress` přidat `"spent": 0`; funkce `wallet() -> int` a `spend(n) -> bool`.
  Ukládá se do `user://progress.json` hned (jako krystaly), New Game vynuluje. Starý progress.json bez klíče `spent` = 0.
- Hodnota: běžný krystal 1, GRAND 5, miniboss 5. Celkem ve hře ~82 běžných krystalů (3 + 7 + 6×12).
- Zobrazení: v krámku a v pauze („Krystaly k utracení: N“). HUD počítadlo kapitoly zůstává, jak je.
- Test: `test/test_wallet.gd` (sebrání zvýší peněženku, nákup sníží peněženku, ale ne počet sebraných; nákup bez peněz selže; záloha a obnovení `user://`).

### C. Krámky (místa ve světě) `DONE (2026-11-29)`
- **Jeden potulný kramář Kvido** (cylindr, krosna s parní trubkou) stojí v každé kapitole kousek od checkpointu. Running gag: vždycky je tam dřív než hráč. Jedna postava = jeden sprite, liší se jen jeho věta podle kapitoly.
- Hotové soubory:
  - `npc/kvido.tscn` + `npc/shopkeeper.gd` (`Shopkeeper` extends NPCBase, `stock`)
  - `ui/shop_window.gd` (`ShopWindow`, `PRICES`, `buy(id)`, pozastaví hru, Esc zavře)
  - znak `$` v builderu, checkeru a lintu
  - sprite z `tools/create_npc_assets.py`
  - test `test/test_shop.gd`
- Ovládání: první [X] = jeho věta (`$ dialogue_pages` v `LEVEL_cN.md`), pak krám; další [X] rovnou krám.
- Rozmístění:

  | Kap. | Místnost | Kde |
  |---|---|---|
  | c1 | c1_b01 | střechy tábora odboje, u checkpointu |
  | c2 | c2_d01 | stezka pod sesuvem |
  | c3 | c3_d01 | brána citadely |
  | c4 | c4_b01 | dolní stanice lanovky |
  | c5 | c5_c01 | vchod do licí haly |
  | c6 | c6_c01 | vrtná stanice |
  | c7 | c7_d01 | galerie u brány do jádra (poslední před Správcem) |

- Sortiment zatím všude jen lékárnička (3 ◆).
- **Pro krok D:** pilulky přidat přes `$ stock = Array[String]([...])` v `LEVEL_c2.md` (+ stimulant) a od `LEVEL_c3.md` (+ psychedelikum), ceny do `ShopWindow.PRICES`. Kvidovu větu v c2 a c3 rozšířit o vysvětlení pilulek a toxicity. Místnosti pak přestavět (`tools/build_rooms_cli.gd`, diff má být jen Kvido).

### D. Pilulky, toxicita, dojezd `DONE (2026-11-30)`
- Odchylky od plánu: šipka obíhá hráče (ne u okraje obrazovky, na 320×180 čitelnější); ochutnávky pilulek jsou v první truhle c5 (stimulant) a c6 (prach) místo nových truhel na odbočkách c2+.
Nové typy v `mechanics/item_data.gd` (1×1, v batohu, použití klávesou jako lékárnička Q, i přímo z batohu):

| Id | Název ve hře (návrh) | Klávesa | Účinek | Toxicita | Dojezd |
|---|---|---|---|---|---|
| `stim_pill` | Parní stimulant | R | 10 s: běh ×1,4, od c5 druhý dash ve vzduchu | +30 | 10 s: běh ×0,7, stamina na lezení ×0,5 |
| `vision_pill` | Krystalový prach (psychedelikum) | V | 8 s: falešné zdi zprůhlední, skryté krystaly prosvítají zdí, šipka k nejbližšímu krystalu | +35 | žádný (zatím) |

**Toxicita** (`player.gd`, `toxicity: float` 0–100):
- Pilulka přičte svou hodnotu.
- **Držení**: toxicita neklesá, dokud neskončí účinek poslední pilulky a pak ještě 10 s (`TOX_HOLD = 10.0`). Nová pilulka držení posune.
- **Pokles**: potom −4 za sekundu (`TOX_DECAY`) až na 0.
- **Poškození**: nad 50 každé 2 s (`TOX_TICK`) ubere `ceil((toxicita − 50) / 2)` HP. Při 60 je to 5 HP, při 90 už 20 HP za tik. Ubírá i během držení, dokud toxicita nezačne klesat pod 50.
  - Jde mimo `take_damage`: bez odhození a bez neviditelnosti po zásahu, jen červené bliknutí.
- **100 = okamžitá smrt** (`die()`).
- Co to dělá v praxi (výchozí čísla):
  - 1 pilulka je bezpečná.
  - 2 stimulanty hned po sobě (60) stojí ~40 HP.
  - 3 pilulky (90+) skoro jistě zabijí, 3× psychedelikum (105) zabije hned.
- **Dojezd stimulantu** začne, když skončí účinek, a trvá stejných 10 s jako držení toxicity (jeden časovač pro obojí). Nový stimulant během dojezdu dojezd přeruší a po svém účinku přijde znovu.
- Opakovaná pilulka stejného druhu během účinku: účinek začne znovu na plnou délku (nesčítá se), toxicita se přičte.
- Smrt: účinky, dojezd i toxicita na 0.

Technika:
- Stav drží `player.gd` (časovače účinků a dojezdu, toxicita, tik poškození) v `_physics_process`.
- Stimulant a dojezd: násobič rychlosti v místě, kde se počítá `current_speed`, a násobič `stamina_max` (`stamina` se při dojezdu ořízne). Druhý dash = počítadlo vedle `can_dash`.
- Psychedelikum:
  - `FakeWall`: přidat do skupiny `fake_walls`; metoda pro průhlednost (už má `_fade(alpha)`).
  - `crystal.gd`: dočasně zvednout `z_index` nad zdi a přidat záři; HIDDEN krystaly (čekají na signál) jen jako obrys.
  - Šipka: `ui/crystal_compass.gd` (CanvasLayer). Kreslí šipku u okraje obrazovky směrem k nejbližšímu krystalu ze skupiny `collectibles`, který ještě není sebraný (`SaveManager.has_crystal`) a nikoho nenásleduje. Kapitola má instancované všechny místnosti, takže najde krystal i v jiné místnosti. Když v kapitole nic nezbývá, šipka zmizí.
- HUD:
  - Pod ukazatelem zdraví pruh toxicity (zelená → fialová, ryska na 50, nad 50 bliká).
  - Ikonky aktivních účinků a dojezdu se zbývajícím časem.
  - Filtr obrazovky: stimulant teplý oranžový okraj, psychedelikum fialový posun barev a vlnění, dojezd lehce šedý obraz.
- Kde je získat: krámky (C) + pár kusů v truhlách na krystalových odbočkách od c2, aby je hráč poznal i bez nakupování.
- Příběh (dohodnuto dřív): korporace dává horníkům čip do hlavy; pilulky jsou z odboje. Obchodník v c2 vysvětlí toxicitu jednou větou.
- Test: `test/test_pills.gd`:
  - rychlost během účinku, během dojezdu a po něm; stamina při dojezdu
  - držení toxicity přesně do konce účinku + 10 s, potom pokles
  - poškození nad 50 roste s toxicitou, pod 50 žádné; 100 = smrt
  - smrt vše vynuluje
  - psychedelikum: alfa falešné zdi, šipka ukazuje na nejbližší nesebraný krystal a po sebrání přeskočí na další

### E. Minibossové (jeden na kapitolu)
- `DONE (2026-11-30)`: společná sada + c1 Kapitán hlídky. Odchylky: písmena v legendě jsou všechna obsazená (`B` = mosaz), takže každý boss má vlastní znak (c1 = `9`, další třeba `0`, `s`, `;`), brána arény je znak `|`; ukazatel bosse je `ui/boss_bar.gd` (třída `BossBar`); odměna jde do `progress.wallet.bonus` (`SaveManager.reward`). Aréna c1 = c1_c04 (popel), Brann a lékárnička stojí před ní.
**Společná sada (udělat jednou, s prvním bossem):**
- `ui/boss_bar.gd`: vytáhnout ukazatel životů z `enemies/reactor_warden.gd` (konstanty `BAR_*`, rámeček, jméno, opožděný úbytek). Používá ho Správce i minibossové; Správce se nesmí rozbít (`test/test_boss.gd` 18/18).
- `enemies/mini_boss.gd` (základ):
  - HP, `take_hit`, ukazatel.
  - Uzamčení arény: při vstupu se zavřou `Gate` na vstupu a výstupu, po porážce se otevřou.
  - Vlajka porážky `progress.flags["boss_cN"]`: poražený se už neobjeví, brány zůstanou otevřené.
  - Odměna +5 do peněženky + krátká hláška.
  - Smrt hráče = boss se resetuje celý (běžný `room_reset`, HP bosse 8–10 zásahů, takže to nevadí).
- Aréna = **existující místnost na hlavní cestě** překreslená v `LEVEL_cN.md` se stejnou velikostí a stejnými východy. Nic se tím v kapitole neposune. Kandidáty níže ověř podle blueprintu; aréna má být 1 obrazovka nebo 2×1, aby byl boj celý vidět. Krámek kapitoly ideálně stojí před arénou.
- Poškození hráče v HP (běžný útok 25, silný 35).
- Builder: znak legendy pro minibosse (návrh `B` + `boss = "c1"` v props).
- Test: `test/test_mini_bosses.gd` (každý boss: dá se zranit jen v okně zranitelnosti, porážka otevře brány, uloží vlajku a připíše odměnu; po smrti hráče plné HP).

**Seznam (2 útoky + slabé místo, každý staví na mechanice své kapitoly):**

| Kap. | Boss | Útoky | Jak ho porazit | Znovu použít | Kandidát arény |
|---|---|---|---|---|---|
| c1 Základna | **Kapitán hlídky** (velký strážný se štítem) | výpad přes arénu (natahuje klíč 0,6 s), rána štítem do země (rázová vlna po podlaze) | štít vepředu: přeskočit, praštit hasákem zezadu, nebo dupnout po nárazu do zdi (omráčení) | `patrol_guard` stavový automat, `EnemyContact` | konec náletu c1_c0x |
| c2 Smallville | **Matka dronů** | vypustí 2 malé drony, sama se zaměří a vyrazí | nechat ji narazit do zdi nebo zvonu → omráčená 1,5 s → zásah | `drone` (sight → lock → charge → stun) | zvonice c2_c02 |
| c3 Parní město | **Věžní kanonýr** (dělo na kolejnici pod stropem) | salva 3 střel, parní ventily v podlaze do rytmu `BeatClock` | vyskákat po pružinách k jeho kotli a praštit, když přebíjí | `shooter`, `steam_vent`, `pressure_spring`, `mine_cart` (kolejnice) | bezpečnostní nádvoří c3_d02 (2×2) |
| c4 Severní stěna | **Lanovková hlídka** (gondola s dělem na laně) | shazuje kameny, salvy; střídá se směr větru | když gondola zakotví u sloupu, vyšplhat a dupnout na střechu | `falling_rock`, `bellows_wind` (`bellows = false`), `shooter` | sekce c (hřeben), lanovka sekce b |
| c5 Slévárna | **Struskový golem** | hází hroudy strusky obloukem, hladina strusky stoupá a klesá | když vychladne (šedý), prorazit dashem | `molten_slag` (stoupání), dash damage | sekce c, ne útěk d06 |
| c6 Krystalové doly | **Krystalový červ** (obří `cave_crawler`) | prorazí stěnou s varováním (praskliny), krystalové bodce z podlahy | vrtákem rozbít krystalové pláty, hákem uhýbat po kotvách | `cave_crawler`, `crystal_spikes`, `drillable_rock`, `grapple_point` | c6_b05b nebo sekce c po vrtáku |
| c7 Komplex | **Stín** (anomální ozvěna hráče) | opakuje hráčovu cestu se zpožděním, gravitační pole se přepínají | nalákat ho 3× do tesla oblouku (vlastní útoky ho neberou) | `anomaly_echo`, `tesla_arc`, `gravity_anomaly` s `size` | před c7_c05–c06 (honičky s ozvěnou) |

Poznámka: c7 končí Správcem reaktoru (finální boss), takže c7 miniboss patří doprostřed kapitoly.

## 4. Pořadí sessions
1. `DONE (2026-11-29)` **A**: 100 HP, ukazatel zdraví, převod zdrojů poškození, lékárnička +40, převod starého savu, opravené testy. *(Základ pro toxicitu, proto první.)*
2. `DONE (2026-11-29)` **B + C**: peněženka, obchodník + okno krámku, znak builderu + lint, krámky do c1–c7 (zatím jen lékárnička), testy.
3. `DONE (2026-11-30)` **D**: stimulant + psychedelikum + toxicita + dojezd + šipka + pruh toxicity + filtry + ikonky. Pak pilulky do sortimentu c2+, do pár truhel a repliky obchodníků v c2/c3. Testy.
4. `DONE (2026-11-30)` **E sada + c1 Kapitán hlídky**: `boss_bar`, `mini_boss`, brány, vlajka, odměna, aréna c1, testy, exit test kapitoly.
5. `DONE (2026-11-30)` **c2 Matka dronů** (aréna loď kostela c2_c01 místo zvonice c2_c02: zvonice má 1×3 obrazovky, znak `0`)
6. `DONE (2026-11-30)` **c5 Struskový golem** (aréna pravá půlka stavidlové galerie c5_d01 místo strážných a věže, znak `s`)
7. `DONE (2026-11-30)` **c6 Krystalový červ** (aréna pravá půlka galerie c6_d01, znak `;`; vrtání plátů vynecháno: vrták v enginu umí jen `DrillableRock`, zranit ho jde čímkoli, když mu uvízne hlava)
8. `DONE (2026-11-30)` **c3 Věžní kanonýr** (aréna vnitřní nádvoří c3_d01 hned za Kvidem místo nádvoří c3_d02 2×2, znak `(`; bez vozíku)
9. `DONE (2026-11-30)` **c4 Lanovková hlídka** (aréna sedlo c4_c07 před sídlem, výchoz zvednutý na sloup, znak `)`)
10. `DONE (2026-11-30)` **c7 Stín** (aréna pravá půlka galerie u brány do jádra c7_d01 hned za Kvidem, znak `{`; přepínání gravitačních polí vynecháno). Při tom opravena kotva tesla oblouku v builderu (počátek = první cívka) a přestavěny místnosti c7 s oblouky
    *(Pořadí 5–10: nejdřív bossové, kteří nejvíc znovu používají existující kód.)*
11. **Vyvážení + dokumentace**:
    - `DONE (2026-11-30)` Ceny vs. počet krystalů: hlavní cesta krystaly nedává (všech 79 je na odbočkách), jen minibossové po 5 → před Správcem 35 krystalů = 11 lékárniček (požadavek 1–2 splněný). Matěj 2026-12-01: krám prodá lékárničku, jen když jich je v batohu méně než 3 (`ShopWindow.LIMITS`).
    - Čísla toxicity a dojezdu podle playtestu.
    - `DONE (2026-12-01)` `dokumentace.md`: sekce „Funkce navíc nad rámec zadání“ (smyčka, pravidla, 100 HP, krám, pilulky, minibossové). `DONE (2026-12-01)` Návrh řešení `docs/krocil_…_navrh-reseni.docx` + PDF (Word): nová kapitola 7 Funkce navíc, Video → 8, Stav práce k 1. 12., boss hotový, HUD „ukazatel zdraví“, Kvido v postavách; originál z 2. 11. vedle jako `_2026-11-02`. Online Google Doc neaktualizovaný.
    - Testovací protokol se 3 testery (povinné ze zadání), export .exe.

Po každé změně místností: `python tools/level_check.py LEVEL_cN.md --room <room>`, `python tools/room_lint.py LEVEL_cN.md`, exit test kapitoly (`tools/exit_test_cli.gd` + `tools/room_exits.py`), `test_story_chapters`, `test_e2e_progression`.

## 5. Odloženo (bylo v plánu dřív, až po bodech výše)
- Zpětná vazba z playtestu c6/c7: pole v c7 a01, b05, d06 se dají obejít šplháním po zdi; gauntlet c6 b05b je krátký.
- Správce, díl 5 (ventil, epilog a titulky HOTOVO 2026-12-22, zbývá volitelně): fáze 3 útěk před struskou k ventilu, útok „čip táhne hráče k hazardu“.
- `DONE (2026-12-22)` Velké krystaly v tajných místnostech c1–c7 se vzkazy od Nely (LEVEL_DESIGN §2).
- Dojezd po psychedeliku (Matěj zatím neví; nápad: pár sekund rozmazaný obraz nebo prohozené ovládání vlevo/vpravo).
- `DONE (2026-11-30)` Třetí pilulka „Tlumič“: podle Matěje místo průchodu anomální zdí 8 s poloviční zásahy a pomalejší běh (×0,75), stamina beze změny, bez dojezdu, toxicita +25, klávesa T, cena 4, u Kvida od c3.

## 6. Výchozí čísla (rozhodnuto bez ptaní, mění se na jednom místě v kódu)
- Klávesy: R stimulant, V psychedelikum, T tlumič, Q lékárnička.
- Název psychedelika ve hře: „Krystalový prach“.
- Zdraví 100, zásah 25, silný útok bosse 35, lékárnička +40.
- Účinek: stimulant 10 s (Matěj 2026-11-30: dřív 6 s), psychedelikum 8 s.
- Toxicita: stimulant +30, psychedelikum +35, držení 10 s po účinku, pokles 4/s, tik 2 s, poškození `ceil((tox − 50) / 2)`, smrt na 100.
- Dojezd stimulantu: 10 s, běh ×0,7, stamina ×0,5.
- Ceny: lékárnička 3, stimulant 4, psychedelikum 5, tlumič 4, klíč 2 (Matěj 2026-12-01: klíč k zamčeným krystalům půjde koupit u Kvida); GRAND krystal = 5, miniboss = 5. Krám prodá nejvýš 3 lékárničky v batohu.
- Jeden krámek na kapitolu (potulný kramář Kvido).

## 7. Rozcestí a skákání v pozadí (c3 hotové 2026-12-23)
Proč: všech 7 kapitol je jedna čára s krátkými odbočkami, Matěj chce méně jednoznačnou cestu a bonus „vejdeš do pozadí a skáčeš po něm“. Matějovi se líbí rozcestí a u pozadí chce určitě variantu se dvěma vrstvami v jedné místnosti.

**Dvě vrstvy v jedné místnosti (nová mechanika):**
- Svítící oblouk (průchod) při dotyku přepne hráče mezi popředím a pozadím. Velikost hráče i fyzika zůstávají stejné.
- Aktivní vrstva: sytá barva (nápad Matěje) + světlý obrys. Neaktivní: vybledlá a ztmavená. Jen sytost nestačí, cihly v c3 jsou samy šedohnědé.
- Bloky a pasti v neaktivní vrstvě nic nedělají (bez kolize, nezabíjejí).
- Potřeba: druhá mřížka v ASCII formátu a stavbě místností, vrstvy v `tools/level_check.py`, po smrti návrat do vrstvy, ve které je respawn.

**Rozcestí v c3 = `c3_c04`** (galerie nad Hodinovou věží, na mřížce (14,-15), nic se neposouvá):
```
   [střechy 2]─[střechy 1]
   [         ] [         ]
[pozadí 2]─[pozadí 1]─[ROZCESTÍ c04]═brány═[c05]→ citadela
[pozadí 3]─[pozadí 4]─[věž c03 ]
```
- Pravý východ c04 zavřou dvě brány za sebou, každou otevře spínač na konci jedné větve (pořadí libovolné, stav se ukládá). `GateSwitch` má cesty k branám jen ve své místnosti: brána v jiné místnosti musí číst uložený flag spínače.
- Střechy: (14,-17) a (13,-17), obě 1×2, venku nad městem, z toho, co hráč už umí; na konci pád zpátky do c04.
- Pozadí, 4 místnosti 1×1: (13,-15) první průchod bez nebezpečí; (12,-15) střídání vrstev nad propastí; (12,-14) lis v jedné vrstvě, obejít druhou; (13,-14) zkouška všeho a spínač, seskok do horní obrazovky c03 a výstup do c04. Z c03 se do větve nesmí dát vejít pozpátku.
- c3 naroste z 29 na 35 místností. Vesper v c04 řekne, že jsou zavřené dvě brány (rod Robin neprozradit).

**Pořadí:**
1. `DONE (2026-12-23)`: zkušební místnost, Matějovi se líbila (jen chtěl menší kontrast); je z ní `c3_c04b`, zkušební scéna smazaná.
2. `DONE (2026-12-23)`: rozcestí `c3_c04` + 6 místností (`c04b`–`c04e` zákulisí, `c04f`–`c04g` hodinové střechy). Odchylky: páka zároveň otevírá dveře zpátky, zákulisí ústí do hodinové místnosti `c3_c03`. Podle Matěje navíc proměnlivé bloky (mění se po 2 s) a „život“ všech místností (`RoomLife`).
3. `DONE (2026-12-23)`: Matěj chtěl větvení vícekrát v každé kapitole. 19 nových místností, 2–3 okruhy v každé kapitole (c1 střechy a sklepy, c2 sklep / pod ulicí / sklep pastýře, c3 stoka a střecha továrny, c4 ledová dutina / rokle / komín, c5–c7 zdviž, šachta, bloky, vrt, membrány), proměnlivé bloky v c5–c7, svět reaguje na hráče.
4. `DONE (2026-12-23)`: druhé velké rozcestí `c6_c07` (2×2, dvě závory do sektoru D; nahoru zvonice `c07b`–`c07d` s hákem, dolů sklad náloží `c07e`–`c07g` s vrtákem, šikmým vozíkem a výtahovým vozíkem) a nové tvary 71 místností v c1–c3: venku obloha místo rámu, v c3 proražené střechy, chybějící rohy a okna s výhledem na město. Herní prvky zůstaly na místě.
5. Další na řadě: Matěj projde c1–c3 a rozcestí v c6; podle toho opravy, potom export a první tester (níže).

**Časový plán (3 měsíce):** do půlky ledna export, první tester a c3; do půlky února c5, c6 a opravy podle testerů; potom už nic nového, jen ladění, dokumentace a obhajoba.

**Před odevzdáním:** vypnout čísla místností (`SHOW_ROOM_NUMBER` v `mechanics/chapter.gd`).

**Export, co vyřešit před testery:** chybí `export_presets.cfg` i exportní šablony (asi 1 GB, stáhnout až po souhlasu Matěje); písmo menu a krámu je systémové (Palatino, `main_menu.gd`, `ui/shop_window.gd`), jistější je přibalit volné písmo; `HOTOVO 2026-12-24` název hry je „Steampunk Odyssey“ (určuje složku `user://`, už neměnit, jinak testeři přijdou o uložené pozice); zkusit na cizím počítači.

## 8. Zbytek grafiky (zadal Matěj 2026-12-25, dělat v další session)
Bloky, pozadí, nepřátelé, minibossové, Správce, bodáky a drolící plošiny už nový styl mají. Vedle nich bijí do očí věci, které zůstaly postaru. Styl: pixel art s tmavým obrysem ze skriptu v Pythonu (`tools/pixel_art.py`), smrtící = rudá a oranžová, pomocné = tyrkysová a mosaz. Hitboxy, časování ani čísla neměnit. Po každém bodu fotka ze hry, test a commit.

| Pořadí | Co | Kde se to kreslí | Co Matěj řekl |
|---|---|---|---|
| 1 ✔ | Padající kámen | `mechanics/falling_rock.gd` | „vypadá otřesně“ |
| 2 ✔ | Truhla | `mechanics/chest.gd`, `chest.tscn`, `chest_prompt.gd` | „ve starém stylu“ |
| 3 ✔ | Krystaly jako měna | `mechanics/crystal.gd`, ikona v `ui/crystal_ui.gd`, velké krystaly, `dash_shard.gd` | rework |
| 4 ✔ | Parní trysky | `mechanics/steam_vent.gd` | rework |
| 5 ✔ | Pružiny | `mechanics/pressure_spring.gd` | rework |
| 6 ✔ | Kotevní body pro hák | `mechanics/grapple_point.gd`, zaměřovač `hook_reticle.gd` | „určitě“ |
| 7 ✔ | Lisy | `mechanics/piston_crusher.gd` | přidal po zkoušení |
| 8 ✔ | Pás (dopravník) | `mechanics/conveyor_belt.gd` | přidal po zkoušení |
| 9 ✔ | Zámek na klíč | `mechanics/key_block.gd` (klíč `celeste_key.gd` ve stejném stylu) | přidal po zkoušení |
| 10 ✔ | Vzhled všech věcí do inventáře (11: hasák, hák, cívka, lékárnička, 3 pilulky, klíč, vrták, 2 krystaly) | `mechanics/item_data.gd` (`icon_symbol`), kreslí `ui/grid_inventory_view.gd`; stejný obrázek i v hotbaru, krámku a na zemi (`health_pack.gd`, `celeste_key.gd`) | „ať mají skin“ |
| 11 ✔ | Ukazatel zdraví a celé HUD | `ui/hearts_ui.gd`, `equip_hotbar_view.gd`, `crystal_ui.gd`, `inventory_ui.gd`, `boss_bar.gd`, texty Smrti / Zabití | rework |
| 12 ✔ | Animace vrtáku | `tools/create_player_art.py`, funkce `drill()` | vrták má být širší, zabírat půlku postavy, teď je moc úzký |
| 13 ✔ | Postavy (NPC, portréty) a ostatní animace hráče | `tools/create_player_art.py`, `EXTRA_ANIMS` a `ANIMS` v `player.gd`, skripty NPC v `tools/` | upravit postavy, animace taky |

Pozor u bodu 13: stání, chůzi, skok a lezení nakreslil Matěj sám v Aseprite a dokumentace to tak uvádí. Originály v `assets/aseprite/` nepřepisovat, nové snímky dát vedle a v dokumentaci (§4.17) upravit autorství.
`HOTOVO 2026-12-25`: body 1–13 a navíc oheň (dekorace při náletu) a láva (`molten_slag.gd`), obojí přidal Matěj během práce. Bod 13: NPC, portréty i hlavní postava (styl Celeste, `tools/create_player_art.py` → `assets/player/`, originály beze změny); dekorace, cedule, lampy, vozík, světlo u cíle a sloty v HUD jsou hotové taky (`tools/create_decor_assets.py`); postaru vypadá pila, tesla, brána s pákou, měchy a gravitační a tlumicí pole.
Projít přitom i zbytek, co kreslí kód a není v seznamu (ohně při náletu, sloup páry, pila, tesla, vozík, brána, lampy, korouhve), a ukázat Matějovi, co ještě vyčnívá.

## 9. Vyšší obtížnost a přesné skoky (Matěj 2026-12-26)

**Zadání:** kamarádi hráli c1–c3 a přišly jim jednotvárné. Celá hra má být těžší, hlavně přesnými skoky jako v Celeste, s postupným stupňováním podle zkušenosti hráče. Nové vybavení (dash, hák, vrták, gravitace, pilulky) musí mít skutečné použití, ne být na okrasu.

**Co ukázalo měření** (`tools/level_difficulty.py`): v c1 až c4 měl opatrný hráč ve všech místnostech stoprocentní šanci a zabíjelo 0–16 % skoků. Obtížnost vůbec nerostla. Pravidla pro přesné skoky jsou v LEVEL_DESIGN „Precision“.

| Kapitola | Co má hráč umět | Smrtících skoků na hlavní cestě | Stav |
|---|---|---|---|
| c1 | trefit dvoudlaždicový dopad | 7–25 % | `DONE (2026-12-26)` |
| c2 | ostnaté hrany, komín s bodáky, dopad na strážného | 11–35 % | `DONE (2026-12-26)` |
| c3 | totéž v rytmu lisů a pásů | 6–22 % + načasování lisů | `DONE (2026-12-26)` |
| c4 | řetězy skoků bez odpočinku ve větru, drolící se rošty | 9–38 % | `DONE (2026-12-26)` |
| c5 | dash na přesný dopad, dash mezi dvěma bodáky | 9–31 % (dash nutný ve všech místnostech, kde má co dělat; předtím v 6 z 20) | `DONE (2026-12-26)` |
| c6 | hák ze švihu na malý dopad, vrták jako jediná cesta | 6–57 % (a03 1 %, ale hák je tam nutný) | `DONE (2026-12-26)` |
| c7 | gravitace + všechno dohromady | 3–37 %, k tomu oblouky, ozvěna a rytmické bloky, které měřič nevidí | `DONE (2026-12-26)`; hák v c7 zatím nemá místnost |

- Měřič nevidí lisy, páru ani nepřátele. Skoky v c3 jsou proto podle čísel o něco mírnější než v c2; jestli to rytmus lisů vyrovná, ukážou testeři.
- c4 jde měřit hned. Měřič už umí i dash, hák, vrták a gravitaci (2026-12-26).
- U každé místnosti c5–c7 se zeptat: „Projde se to i bez nového vybavení?“ Odpoví `level_difficulty.py --kit`. Když ano, vybavení je tam na okrasu a místnost se překreslí.
- **Nepovinné těžké místnosti** (obtížnost 5) v každé kapitole, něco jako B-strany v Celeste.
- **Hádanky** z toho, co se používá málo: dvě vrstvy místnosti, páky ve větvích, rytmické bloky, gravitační pole.

Záznam smrtí a času po místnostech `DONE (2026-12-26)`: `mechanics/room_log.gd`, soubor `prubeh_hry.csv` vedle hry. Nový build pro testery udělat, až bude hotová obtížnost c5–c7.

## 10. Pilulky jako proměnné hry (Matěj schválil 2026-12-26)

**Proč:** oponenta loni nadchla hra, kde výsledek ovlivňovalo hodně proměnných. Pilulky dnes fungují každá zvlášť a toxicita je jen trest, takže se jim hráč může celou hru vyhnout a nic se nezmění.

**Myšlenka:** tělo hráče je stroj s několika ukazateli, které na sebe působí, a hra na ně reaguje. Pravidlo z §2 platí dál: hlavní cesta nesmí pilulku vyžadovat.

1. **Kombinace** `DONE (2026-12-26)`: dvě pilulky najednou dají nový účinek.
   - stimulant + prach: „Pomalý tep“: lisy, pily, bloky, pára, vítr a posuvné kotvy běží na 50 % (na 70 % by se to za tu toxicitu nevyplatilo)
   - prach + tlumič: „Duch“: drony a věže hráče nevidí (strážní se jen procházejí, minibossové vidí dál)
   - stimulant + tlumič: „Parní píst“: zásah neodhodí a skok na nepřítele vynese výš
2. **Toxicita jako stupně, ne jen trest** `DONE (2026-12-26)`, účinky stupňů se sčítají:
   - 0–25 čistý: beze změny
   - 25–50 rozjetý: delší výdrž na zdi, ale drony a věže míří rychleji
   - 50–75 otrávený: ubývají životy jako dnes, zato jsou vidět a pevné „přeludy“ (plošiny z krystalového prachu) na zkratkách ke krystalům: c4_b05b, c5_b05b, c6_b05b, c7_b03
   - 75–100 na hraně: nejrychlejší pohyb, každou chvíli hrozí smrt
3. **Místa, kde se to vyplatí** (přeludy hotové v kroku 2, brána na čas a pára zbývají): jedna nepovinná trasa na kapitolu od c4: rychlá brána na čas (stimulant), pára, kterou jde projít (tlumič), přeludy (prach). U každé i těžší cesta bez pilulky.
4. **Následky v příběhu** `DONE (2026-12-26)` pilulky a zabité stráže: Kvidovy ceny a řeči, dvě scény epilogu, souhrn; věty horníků a vliv krystalů a smrtí zatím ne. Původní návrh: hra počítá spolknuté pilulky, smrti, zabité hlídky a krystaly. Podle nich se mění Kvidovy ceny a řeči, věty horníků a jedna až dvě scény v epilogu. V závěrečném souhrnu je vidět, co rozhodlo.
5. **Až nakonec, možná vůbec:** tolerance (každá další stejná pilulka působí kratší dobu). Hráč ji těžko pozná, proto bych ji nedělal první.

**Pořadí:** 1 → 2 → 3 spolu s překreslením c4–c7 → 4. Každý krok je hratelný sám.

**Rozhodnuto (Matěj 2026-12-26):** směr platí. Kvido naznačí jednu kombinaci, ostatní hráč objeví sám. Pilulky smí ovlivnit konec hry.
