# Dokumentace Projektu: 2D Plošinovka (Steampunk Odyssey)

Vítej v dokumentaci pro moderní 2D přesnou plošinovku vytvořenou v Godot Engine 4.6. Hra kombinuje dynamické prvky pohybu inspirované Celeste s klasickými mechanikami Super Mario Bros. Hra byla kompletně vizuálně přepracována pomocí vlastních textur, procedurálního steampunkového stylu a uspořádána do ucelené kampaně s kapitolami (**Prolog + 3 Etapy + Boss aréna**).

---

## 🎮 Ovládání a Mechaniky Pohybu

- **Pohyb vlevo / vpravo:** A / D (plynulá akcelerace a tření)
- **Skok:** W
  - **Coyote Time:** Umožňuje skočit ještě chvíli (0.1s) poté, co hráč opustil okraj plošiny.
  - **Jump Cut:** Uvolnění klávesy W během vzestupu zkrátí výšku skoku pro maximální kontrolu.
- **Přikrčení:** Držet S (zmenší velikost kolizního tvaru na polovinu, sníží rychlost pohybu)
- **Wall-Cling, Wall-Climb & Wall-Jump (Wall Stamina System):**
  - **Celeste-style Šplhání (Climb):** Pokud hráč drží směr do zdi, přichytí se k ní. V tomto stavu se může aktivně pohybovat nahoru a dolů po stěně:
    - **Pohyb nahoru:** Držet **W** (klávesa pro skok / nahoru). Postava začne šplhat vzhůru.
    - **Pohyb dolů:** Držet **S** (klávesa pro skrčení / dolů). Postava začne slézat dolů.
    - **Visení na místě (Cling):** Pokud hráč nedrží vertikální směr, zůstane pevně viset na místě.
  - **Výdrž (8 sekund):** Na celý proces šplhání a visení má hráč celkovou zásobu **8 sekund staminy**.
  - **Visual Cooldown Bar:** Při aktivním držení na stěně se nad hlavou postavy objeví barevný ukazatel, který postupně mizí a plynule mění barvu ze **zelené** (plná výdrž) přes žlutou do **červené** (vyčerpání).
  - Pokud hráč směr do stěny pustí, sklouzává dolů pomalým skluzem.
  - Pokud stamina klesne na 0, bar zmizí, hráč ztrácí kontakt se zdí, padá dolů plnou gravitací a nemůže provést Wall-Jump, dokud opět nedopadne na zem.
  - Wall-Jump na stěně mírně vyčerpává výdrž.
- **Dash:** Stiskni Space. Umožňuje bleskový skok jakýmkoliv směrem (včetně diagonálního). Dash se resetuje po dopadu na zem.

---

## 🎨 Grafický Kabát a Styl

Hra využívá speciální autorské pixel-artové textury nakopírované ze složky `assets/aseprite`:
- **Hlavní postava:** Má plynulé animace pro nečinnost (`idle`), chůzi (`walk`), skok (`jump`) a lezení po stěnách (`climb`) nakreslené v Aseprite a k nim 7 dalších (`tools/create_player_anims.py`, stejnou paletou 32×32, hlava, vlasy a trup převzaté z těchto snímků, výstup `assets/aseprite/{skrceni,zed,hasak,vrtak,hak,dash,zasah}.png`): skrčení (`crouch`), visení na zdi bez pohybu (`wall`), rána hasákem (`attack`, 3 snímky, dohraje do konce), vrták (`drill`, točící se hrot a jiskry), výstřel háku (`hook_fire`) a přitahování (`hook_pull`), dash (`dash`, za postavou zůstávají fialové stíny) a zásah (`hurt`). Při pádu běží dál animace skoku (vlastní snímek pádu Matěj zamítl). Animaci vybírá jedno místo, `Player.pick_animation()` v `_process` (běží i při háku, dashi a vrtání), podle priority: zásah, vrták, úder, hák, dash, rozhovor, zeď / lezení, vzduch (skok), skrčení, chůze, stání. Nové animace přidává `Player._add_animations()` za běhu z tabulky `EXTRA_ANIMS` (scéna `player.tscn` se nemění). Test `test/test_player_anims.gd`. Vše se vykresluje pomocí `AnimatedSprite2D` a přizpůsobuje se retro rozlišení.
- **Plošiny a překážky:** Jsou tvořeny dlaždicovou (opakující se) texturou `block-trava.png` s jemným retro měřítkem. Skript automaticky barví (moduluje) tyto plošiny podle unikátních barev každého levelu, což vytváří jedinečnou atmosféru.
- **Bodáky (Pasti):** Jsou nahrazeny detailním spritem `trap.png`.
- **Atmosférické pozadí:** Každá úroveň má statické pixel-artové pozadí `background.png` vykreslované na pozadí, což dodává hře hloubku.

---

## 🎛️ Hlavní Menu a Herní Smyčka (res://global.gd)

- **Hlavní Scéna:** Projekt začíná v `main_menu.tscn` (UI staví `main_menu.gd`). Nabídka Pokračovat / Nová hra / Výběr kapitoly / Nastavení / Ukončit leží nad živým pozadím hry (`RoomDecor`, Severní stěna, padající sníh). Výběr kapitoly: seznam prologu, kapitol 1–7 a finále (šipky, kolečko myši, posuvník) a karta vybrané kapitoly s popisem, novými mechanikami a sebranými krystaly; pozadí se prolne do stylu kapitoly. Nová hra se při existujícím postupu ptá podruhé, protože maže uložení i krystaly. **Nastavení:** posuvníky hlasitosti hudby a efektů (s procenty, šipky vlevo / vpravo po 5 %), lezení (Shift / automaticky) a celá obrazovka (Ano / Ne, totéž dělá F11 i ve hře); všechno platí hned a ukládá se do `user://settings.cfg` (celá obrazovka se při startu použije, jen když ji hráč někdy změnil). Esc nebo „Zpět“ vrátí hlavní nabídku.
- **Statistiky na obrazovce (Autoload res://global.gd):**
  - **Počítadlo Smrtí (Death Count - vlevo nahoře):** Sleduje celkový počet úmrtí hráče.
  - **Počítadlo Zabití (Kill Count - vpravo nahoře):** Zobrazuje celkový počet zničených nepřátel.
  - Obě počítadla se při návratu do hlavního menu nulují.
- **Zóna Cíle (level_end.tscn):** Zlatý portál na konci každého levelu, který automaticky vyvolá StageClearScreen a načte další etapu v pořadí.
- **Cheaty na předvádění (jako Cheat Mode v Celeste):** v Celeste se cheat mode zapíná tajnou kombinací kláves (v prologu) a odemkne všechny kapitoly; tady jsou všechny kapitoly ve výběru odjakživa, takže cheaty slouží k rychlému posunu ke konkrétní ukázce. Kód **↑ ↑ ↓ ↓ ← → ← → B A** kdekoli (menu, hra, pauza) je zapne, stejný kód vypne (zvuk + tyrkysový nápis „CHEATY“ vpravo dole). Se zapnutými cheaty hráče nic nezraní ani nezabije (zásahy, bodáky, hazardy; pád do propasti ano), výdrž na zdi a dash se hned doplňují (nekonečné dashe jako Assist Mode v Celeste), hasák (F), cívka (dash) a hák (RMB) fungují i bez předmětu v batohu, u Kvida je k utracení vždy 999 krystalů (nákup skutečnou peněženku nezmění, limit 3 lékárniček v batohu platí dál) a v kapitole **F2 / Shift+F2** skočí na další / předchozí místnost, **F1** ukáže hranice a id místností. Neukládá se, po spuštění hry jsou vypnuté. Kód: `Global.toggle_cheats()`, `Global.cheats`; test `test/test_cheats.gd`.

---

## 🔊 Zvuk a hudba (autoload `Audio`, `autoload/audio.gd`)

- **Efekty:** `Audio.play("jump")` přehraje `assets/audio/sfx/jump.ogg`, soubor se hledá podle názvu. Hraje najednou až 12 zvuků, výška je pokaždé o ±5 % jiná, aby se opakovaný zvuk neomrzel. Stejný zvuk spuštěný ve stejné chvíli (vějíř střel, dvě brány arény) zazní jen jednou. Časté zvuky (dopad, posun v menu, výstřel) hrají tišeji (`Audio.QUIET`).
- **Kde zní:**
  - hráč: skok, odraz od zdi, dvojskok, dopad z výšky, dash, zásah, smrt, léčení, pilulka, rána hasákem a zásah nepřítele, výstřel a zachycení háku, vrták, prohození gravitace, chybějící předmět,
  - svět: krystal (velký hlouběji), dash krystal, pružina, checkpoint (jen při prvním příchodu do místnosti), klíč, otevření a zavření brány, truhla, rozpadající se plošina a skála,
  - nepřátelé a bossové: výstřel (každá parní střela), zničení nepřítele a miny, zásah a porážka bosse,
  - UI: posun výběru a stisk tlačítka ve všech oknech (Audio se samo napojí na každé tlačítko), otevření a další stránka dialogu, nákup a odmítnutí v krámu, znělka konce kapitoly.
- **Hudba:** `Audio.music("c3")` plynule (0,8 s) přejde na `assets/audio/music/c3.ogg` a hraje dokola. Skladbu podle scény vybírá `Audio.SCENE_MUSIC` (Global při změně scény volá `Audio.on_scene`): menu, každá kapitola vlastní (prolog sdílí kapitolu 1), Správce reaktoru, závěrečná obrazovka; konec kapitoly hudbu ztlumí a zahraje znělku. Souboj s minibossem přepne na bossovou skladbu, výhra nebo smrt hráče vrátí hudbu kapitoly.
- **Hlasitost:** v Nastavení hlavního menu a v pauze (`ui/volume_slider.gd`, třída `VolumeSlider`, stejný posuvník na obou místech); v pauze dva posuvníky v jednom řádku, „Hudba“ (výchozí 80 %) a „Efekty“ (100 %), krok 5 %, myší nebo šipkami. Změna platí hned, u efektů cvakne zvuk, aby byla nová hlasitost slyšet. Hudba a efekty mají vlastní sběrnice (`Music`, `SFX`), nastavení se ukládá do `user://settings.cfg` (sekce `[audio]`).
- **Zdroje:** všechno pod licencí CC0, seznam souborů a původních názvů v `assets/audio/SOURCES.md`. Efekty: Kenney (kenney.nl: Impact Sounds, Interface Sounds, Sci-fi Sounds, RPG Audio, Digital Audio, Music Jingles), normalizované na stejnou hlasitost. Hudba: Juhani Junkala (OpenGameArt.org: Chiptune Adventures, Retro Game Music Pack, JRPG Music Pack #1 Exploration).
- **Test:** `test/test_audio.gd` (každé `Audio.play("…")` v kódu má soubor, všechny skladby existují, kapitola pustí svou hudbu, miniboss přepne na bossovou a zpět, hlasitost, ztlumení a posuvník v pauze); `test/test_main_menu.gd` zkouší stránku Nastavení.

---

## 🗺️ Přehled Kampaně

1. **Prolog: Na Povrchu (tutorial_level.tscn) [Celeste-Style Redesign, 6 velkých místností / 16 obrazovek]:** Úvod do ovládání, skákání, plazení pod nízkými stropy, Wall-Jumpů a sestupu po starém lešení do rokle, kde začíná Kapitola 1 (Základna odboje).
2. **Etapa 1: Staré dílny / Šachta (level1.tscn) [Celeste-Style Redesign]:**
   - Level je tvořen **6 velkými Celeste místnostmi (19 obrazovek)** – kamera v každé jede za hráčem; hráč má jen hasák, dvojskok a lezení po zdech (bez háku a dashe).
   - **Místnost 1 – Vstupní slévárna (2x1):** skákání, dvojskok na plovoucí plošinu se strážcem, bodáky, drolící můstek a pád dírou do šachty.
   - **Místnost 2 – Sklad ventilů (3x2):** sestup věží k Celeste klíči, nesení klíče halou (parní tryska, střelec s krytím, dron nad bodáky, tryska u pilíře) k zamčené bráně; volitelný krystal přes drolící plošiny pod stropní tryskou.
   - **Místnost 3 – Vertikální šachta (1x3):** schody plošin nad bodáky, lezení po zdi (stamina) a drolící můstek s dronem; krystal v bočním výklenku.
   - **Místnost 4 – Přetlaková komora (2x2):** diagonální sestup po ostrůvcích nad polem bodáků, strážce a parní tryska na ostrově, volitelný krystal dvěma dvojskoky.
   - **Místnost 5 – Jádro generátoru (1x2):** gravitační výtah – anomálie otočí gravitaci, hráč „padá“ vzhůru úzkou šachtou mezi bodáky, projde po stropě a druhou anomálií se vrátí na balkón.
   - **Místnost 6 – Vstup do krystalových dolů (2x1):** závěrečný klidnější úsek s bodáky a portálem do Etapy 2.
3. **Etapa 2: Krystalové doly (level2.tscn) [Celeste-Style Redesign]:**
   - Level je tvořen **6 velkými Celeste místnostmi (21 obrazovek)**; hlavní novinkou je **dash (Gravity Coil)** od Rustyho, hák hráč ještě nemá.
   - **Místnost 1 – Krystalový vestibul (2x2):** výuka dashe – mezera 12 dlaždic, kterou přeskočí jen skok + dash; pod ní bezpečná jáma se schody zpět, stěna na druhé straně je pokrytá bodáky.
   - **Místnost 2 – Krystalová propast (2x2):** dash přes 16 dlaždic širokou propast s bodáky na ostrůvek s dronem; krystal nad ostrůvkem (skok + dvojskok + dash nahoru).
   - **Místnost 3 – Větrná šachta (1x2):** lezení po pilíři a skok s dashem přes šachtu na výstupní římsu (pravá stěna s bodáky nejde vylézt).
   - **Místnost 4 – Safírová geoda (3x2):** drolící se schody, strážce, střelec a parní tryska; Celeste klíč na odbočce přes široký skok s dashem, krystal nad klíčem (diagonální dash) a brána.
   - **Místnost 5 – Chrám gravitace (1x2):** gravitační výtah – chůze po stropě, přeskok stropního příkopu s bodáky a návrat druhou anomálií na balkón.
   - **Místnost 6 – Výtah do reaktoru (3x1):** závěrečná zkouška – dva široké příkopy s bodáky (skok + dvojskok + dash) s ostrůvkem s tryskou, drolící schody ke krystalu a portál do Etapy 3; styl reaktoru předznamenává další etapu.
4. **Etapa 3: Předpolí reaktoru (level3.tscn) [Celeste-Style Redesign]:**
   - Level je tvořen **6 velkými Celeste místnostmi (20 obrazovek)**; hlavní novinkou je **přitahovací hák** od Vesper, který se kombinuje s dashem a lezením.
   - **Místnost 1 – Kotevní hala (2x2):** výuka háku – propast 16 dlaždic se 3 kotvami nad bezpečným dnem se schody zpět; převis na druhé straně nedovolí propast obejít lezením; krystal nad propastí.
   - **Místnost 2 – Parní galerie (2x1):** příkop s bodáky přes 2 kotvy, mezi nimi stropní parní tryska (načasování), strážce a střelec.
   - **Místnost 3 – Chladicí šachta (1x3):** sestup po plošinách a drolících prknech, bodáky na stěnách, boční trysky, strážce a dron; krystal nad šachtou jen s hákem.
   - **Místnost 4 – Gravitační komora (3x2):** anomálie otočí gravitaci, chůze po stropě přes bodáky a tunelem s tryskou ke klíči, druhá anomálie vrátí hráče do vzdálené haly k bráně.
   - **Místnost 5 – Jádro reaktoru (1x3):** lezení úzkou dírou na římsu a žebřík ze 3 kotev mezi stěnami s bodáky; krystal u vrcholu.
   - **Místnost 6 – Předsíň reaktoru (2x1):** finální příkop se 2 kotvami a tryskou v dráze letu, truhla se zásobami před bossem a portál do boss arény.
5. **Boss Aréna: Velín reaktoru (boss_room.tscn):** Finální komora reaktoru po dokončení Etapy 3.
---


## 🛠️ Maturitní projekt – Etapa 1+2: nové pohybové mechaniky

- **Přitahovací hák (grappling hook) s mířením myší a poškozením:**
  - **Inventář & výbava:** hák je položka v inventáři (`ui/inventory_ui.tscn`), zobrazená ve spodním HUD slotu `[1] ⚓ Hák`. Lze jej zapnout/vypnout klávesou **1** nebo kliknutím myší na slot. Ve výchozím stavu je aktivní.
  - **Míření myší & zaměřovač (HookReticle):** při vybaveném háku se zobrazuje dynamický zaměřovač s laserovým naváděním:
    - **Zlatý kroužek:** míří na kotvu (`mechanics/grapple_point.tscn`) v dosahu (88 px) a v přímé viditelnosti; zeď hák zastaví, ale nezachytí.
    - **Červený rámeček [ X ]:** míří na nepřítele v dosahu.
    - **Bronzový kroužek:** prázdný prostor / mimo dosah.
  - **Vystřelení (L-Klik / R-Klik / E):**
    - Pokud zasáhne **nepřítele**, udělí mu poškození (**2 DMG**), nepřítel červeně zabliká a po vyčerpání životů padne (+1 zabití do počítadla).
    - Pokud míří na **kotvu**, hák se pevně zachytí a plynule přitáhne hráče rychlostí 380 px/s (hák se chytá jen kotev, aby level design určoval, kde jde použít).
    - **Katapultový odskok (Slingshot jump):** stiskem **W (skok)** během přitahování hráč hák odpojí a vystřelí se dopředu/nahoru s obnoveným dashem i dvojskokem.
- **Prohození gravitace:** energetické anomálie (`mechanics/gravity_anomaly.tscn`) volají `set_gravity_dir()` na hráči. Režim `TOGGLE` gravitaci při vstupu přepne, režim `WHILE_INSIDE` ji obrátí jen uvnitř anomálie. Hráč se při obrácené gravitaci překlopí a chodí po stropě.
- **Testovací místnost:** `test/test_movement.tscn` (v menu tlačítko „Test pohybu“) obsahuje ověřovací úseky pro dvojskok, míření a přitahování hákem, útok hákem na cvičného nepřítele i gravitační chodbu.

---

## 💾 Maturitní projekt – Ukládání hry, pauza a mřížkový inventář (Grid Inventory & Truhla)

### 1. Systém ukládání hry (SaveManager)
- **Autoload:** `autoload/save_manager.gd` registrovaný globálně v `project.godot`.
- **Ukládání do JSON souboru (`user://save.json`):**
  - Ukládá aktuální scénu, pozici hráče (spawn checkpoint), počet HP a maximální životy, sebrané krystaly a jejich unikátní ID, statistiky (smrti, zabití) a kompletní stav mřížkového inventáře hráče (souřadnice X, Y i rozměry po rotaci).
  - Tlačítko **"Pokračovat"** v hlavním menu je aktivní pouze tehdy, pokud existuje platný save soubor.
  - V menu pauzy (`ui/pause_menu.tscn`) klávesou `[ESC]` lze hru kdykoliv uložit, pokračovat, restartovat od checkpointu nebo se vrátit do hlavního menu.

### 2. Mřížkový inventář (Grid Inventory - styl Resident Evil / Backpack Hero)
- **Třída `GridInventory` (`mechanics/grid_inventory.gd`):** spravuje matici buněk $6 \times 4$, ověřuje AABB kolize předmětů a podporuje ukládání/načítání.
- **Různé rozměry a tvary předmětů (`mechanics/item_data.gd`):**
  - 🔧 **Hasák (Wrench):** $1 \times 2$ (vertikální obdélník) – zbraň na blízko (LMB/F, 2 poškození).
  - ⚓ **Přitahovací hák (Grapple Hook):** $2 \times 1$ (horizontální obdélník) – přitahování ke kotvám (RMB/LMB).
  - ⚡ **Gravitační cívka (Gravity Coil):** $2 \times 2$ (čtverec) – pohání bleskový Dash a uděluje průrazné poškození (2 poškození + knockback).
  - ✚ **Lékárnička (Health Pack):** $1 \times 1$ – obnovuje 40 ze 100 životů (běžný zásah ubere 25, takže 4 zásahy = smrt; zdraví ukazuje pruh vlevo nahoře).
  - 🗝 **Klíč (Key, id `mine_key`):** $1 \times 2$ – odemkne jeden zámek s klíčovou dírkou (KeyBlock) a spotřebuje se; prodává ho Kvido za 2 krystaly.
- **Rotace a manipulace:**
  - Klávesa **[R]** nebo **Pravé tlačítko myši (RMB)** prohodí šířku a výšku drženého předmětu (např. otočení hasáku z $1 \times 2$ na $2 \times 1$).
  - Vizuální preview (zelené = volné místo, červené = kolize s jiným předmětem nebo přesah z mřížky).
  - Samostatné okno batohu (`ui/backpack_window.tscn`) otevírané klávesou **[I]** nebo **[Tab]**.

### 3. Gravity Coil (Dash jako zbraň)
- Schopnost Dash je nyní podmíněna přítomností předmětu **Gravity Coil** v batohu hráče.
- Bez cívky se zobrazí plovoucí varování `⚠️ Chybí Gravity Coil!`.
- S cívkou hráč při stisku Mezerníku získá fialový energetický plášť a při průletu nepřítelem mu udělí **2 poškození** a knockback. Stejně tak hasák a hák vyžadují přítomnost příslušného předmětu v inventáři.

### 4. Interaktivní truhla se split-screen rozložením (Chest)
- **Prefab truhly (`mechanics/chest.tscn`):** umístěna na začátku Levelu 1 mezi hráčem a NPC Otisem na pozici `(65, 153)`.
- **Interakce klávesou [E]:** po přiblížení se zobrazí odznak `[E] Otevřít` a stiskem klávesy se otevře okno truhly (`ui/chest_window.tscn`).
- **Split-Screen UI:**
  - Vlevo: **Batoh hráče ($6 \times 4$)**.
  - Vpravo: **Obsah truhly ($6 \times 4$)**.
  - Truhla obsahuje výchozí výstroj: Hasák, Hák, Gravity Coil, Lékárničku a Klíč.
  - Hráč může kliknutím vyzvednout libovolný předmět z truhly, libovolně jej natočit klávesou `[R]` a umístit do svého batohu.

---

## ⭐ Funkce navíc nad rámec zadání

Schválil je vedoucí práce Ing. Knotek (2026-11-29); plán a pořadí v `PLAN_EXTRAS.md`. Drží pohromadě jako jedna smyčka, ne čtyři samostatné funkce: hráč sbírá krystaly → u kramáře je utratí za léčení a pilulky → Krystalový prach ukáže skryté krystaly a stimulant zkrátí cestu → víc krystalů. Pilulky ale stojí toxicitu a dojezd, takže je to rozhodnutí, ne bonus zdarma. Minibossové za výhru přidají krystaly navíc.

Pravidla, která platí pro všechno níže:
- Žádná místnost pilulku nevyžaduje (pilulky jen zkracují cestu nebo ukazují tajemství; `tools/level_check.py` je nesimuluje).
- Utrácení nesnižuje sbírku: statistiky a karta kapitoly počítají sebrané krystaly, peněženka je zvlášť.
- Smrt vynuluje všechno z pilulek (účinky, dojezd i toxicitu).
- Minibossové používají jen výbavu, kterou hráč v té kapitole má, a každý útok má varování aspoň 0,4 s.
- Okamžité smrti (bodce, struska, pily, propast) zabíjejí dál hned jako v Celeste; 100 životů se týká jen zásahů.

### 1. Životy (100) a ukazatel zdraví
- **Místo 3 srdíček 100 životů (`player.gd`, třída `Player`):** konstanty `MAX_HEALTH` 100, `HIT_DAMAGE` 25 (běžný zásah: nepřítel, parní střela, bodce v mřížce, parní ventil), silný útok bosse 35 (`MiniBoss.STRONG_DAMAGE`), lékárnička `HEALTH_PACK_HEAL` +40 (klávesa `[Q]` i sebraná ze země, nad maximum nepřidá). Čtyři běžné zásahy = smrt.
- **Ukazatel (`ui/hearts_ui.gd`):** pruh vlevo nahoře v mosazném rámečku, rysky po 25, po zásahu světlý kus pomalu dojede, při 25 a méně životech pulzuje. Pod ním pruh toxicity (viz pilulky).
- **Staré uložené hry** (maximum 3 srdíčka) se při načtení převedou na 100.
- **Test:** `test/test_combat_hp.tscn` (skript `test_combat_hp_runner.gd`; 4 zásahy = smrt, lékárnička nad maximum, převod starého savu).

### 2. Krystaly jako měna a krámky kramáře Kvida
- **Peněženka (`SaveManager.wallet()`):** krystaly k utracení = sebrané krystaly (velký krystal má hodnotu 5) minus utracené. Utracené krystaly se ukládají hned do `user://progress.json` (klíč `wallet.spent`). Utrácení **nemění sbírku**: statistiky kapitol, karta v menu i „Krystaly x / y“ počítají sebrané krystaly dál. Nová hra peněženku vynuluje. V pauze je řádek „K utracení: N“.
- **Kramář Kvido (`npc/kvido.tscn`, skript `npc/shopkeeper.gd`, třída `Shopkeeper`):** potulný obchodník s cylindrem a krosnou, stojí v každé kapitole u jednoho checkpointu (c1_b01, c2_d01, c3_d01, c4_b01, c5_c01, c6_c01, c7_d01). Nad hlavou má odznak `[X] Krám`. Při prvním oslovení řekne svou větu pro danou kapitolu, pak (a při každém dalším `[X]`) otevře krám. V ASCII plánech místností je to znak `$`.
- **Okno krámku (`ui/shop_window.gd`, třída `ShopWindow`):** postavené v kódu ve stylu hlavního menu (mosaz, patkové písmo). Ukazuje peněženku, zboží s cenou a popis. Nákup klikem nebo Enterem: předmět jde do batohu; bez dost krystalů nebo s plným batohem se nic nekoupí a okno napíše proč. Lékárničky prodá Kvido jen do 3 kusů v batohu (`ShopWindow.LIMITS`, počítají se i nalezené), aby bohatý hráč bosse jen nepřetankoval; řádek zboží na limitu zešedne. Hra během nákupu stojí, `[Esc]` / `[X]` / `[E]` / `[Tab]` krám zavře (pauza se tím neotevře).
- **Zboží a ceny:** lékárnička 3 krystaly, parní stimulant 4 (od c2), Krystalový prach 5 a Tlumič 4 (od c3), klíč 2 (všude: `Shopkeeper` ho přidá ke každému sortimentu); ceny v `ShopWindow.PRICES`, sortiment v props `$ stock` v `LEVEL_cN.md`. Klíč je pro hráče, kteří nenajdou schovaný létající klíč u zamčeného krystalu (16 zámků v kapitolách 1–7, každý má svůj klíč ve stejné místnosti mimo hlavní cestu).
- **Ekonomika (kontrola 2026-11-30):** všech 79 krystalů (c1 7, c2–c7 po 12, velké krystaly zatím žádné) leží na odbočkách, hlavní cesta žádný nedá. Hráč, který jde jen po hlavní cestě, má tedy jen odměny za minibosse (5 za každého). U Kvida má postupně: c1 0, c2 10, c3 10 (po kanonýrovi 15), c4 15, c5 20, c6 25, c7 30 (po Stínu 35). Před Správcem reaktoru je to 35 krystalů = 11 lékárniček, požadavek plánu (aspoň 1–2) je splněný s velkou rezervou; proto limit 3 lékárničky z krámu v batohu. Hráč, který sebere všechno, má 79 + 35 = 114. Kromě krámu jsou v kapitolách lékárničky i zdarma (29 na zemi v místnostech + v truhlách).
- **Test:** `test/test_shop.gd` (peněženka, Kvido v každé kapitole, dialog → krám, nákup, nedostatek krystalů, limit 3 lékárniček, plný batoh, Esc).

### 3. Pilulky a toxicita
- **Předměty (`mechanics/item_data.gd`, $1 \times 1$):** ▲ **Parní stimulant** `[R]`, ◉ **Krystalový prach** `[V]` (psychedelikum) a ▼ **Tlumič** `[T]`. Stačí je mít v batohu, jako lékárničku. Získají se v krámku a po jednom kusu v první truhle c5 (stimulant) a c6 (prach). Žádná místnost pilulku nevyžaduje.
- **Stimulant:** 10 s běh ×1,4, s gravitační cívkou navíc druhý dash ve vzduchu. Pak 10 s **dojezd**: běh ×0,7 a jen polovina staminy na lezení. Nový stimulant dojezd přeruší.
- **Krystalový prach:** 8 s falešné zdi zprůhlední (`FakeWall.set_vision`), krystaly se kreslí nad zdmi se září a neodhalené skryté krystaly jako obrys (`CollectibleCrystal.set_vision`); kolem hráče obíhá fialová šipka k nejbližšímu nesebranému krystalu v kapitole (`ui/crystal_compass.gd`).
- **Tlumič:** 8 s bereš poloviční zásahy (25 → 12, silný útok bosse 35 → 17), ale běžíš pomaleji (×0,75; se stimulantem se násobí). Stamina beze změny, bez dojezdu. Okamžité smrti (bodce, struska, propast, oblouky) ani poškození z toxicity nezmírní. Zásah s tlumičem blikne tyrkysově. Kvido ho prodává od c3 za 4 krystaly.
- **Toxicita 0–100 (`player.gd`):** stimulant +30, prach +35, tlumič +25. Neklesá, dokud trvá účinek a ještě 10 s potom, pak klesá 4 za sekundu. Nad 50 každé 2 s ubere `ceil((toxicita − 50) / 2)` životů (bez odhození a bez neviditelnosti), na 100 hráč hned umře. Smrt vynuluje účinky, dojezd i toxicitu.
- **HUD a obraz:** pod ukazatelem zdraví pruh toxicity (zelená → fialová, ryska na 50, nad 50 bliká), vpravo zbývající čas účinků a dojezdu. Filtr obrazovky (shader nad světem, pod HUD): stimulant oranžový okraj, prach fialový posun barev a vlnění, tlumič tyrkysový okraj, dojezd šedší obraz.
- **Test:** `test/test_pills.gd` (rychlost a stamina, držení a pokles toxicity, poškození, smrt na 100 a vynulování, dash navíc, falešné zdi, krystaly, šipka, sortiment).

### 4. Minibossové
- **Společný základ (`enemies/mini_boss.gd`, třída `MiniBoss`):** životy, ukazatel nahoře uprostřed (`ui/boss_bar.gd`, třída `BossBar`, stejný jako u Správce reaktoru), uzamčení arény a odměna. Aréna = část místnosti mezi branami `|` (třída `Gate` s `arena`): brány jsou otevřené, a když hráč vejde mezi ně, zavřou se a ukáže se ukazatel. Porážka se uloží jako příznak `boss_<id>` do `user://progress.json`, brány se otevřou a do peněženky přibude 5 krystalů (`SaveManager.reward`, sbírka se nemění). Poražený boss se při dalším načtení kapitoly neobjeví. Když hráč umře, `room_reset` postaví bosse znovu s plnými životy a ten brány otevře (hráč se objeví u vchodu).
- **Kapitola 1: Kapitán hlídky (`enemies/guard_captain.gd`, ASCII znak `9`, místnost c1_c04):** velký hodinový strážný s mosazným štítem vepředu, 16 životů (8 ran hasákem). Útoky: **výpad** přes arénu (0,6 s natahuje klíček a svítí oranžově, pak se řítí až do zdi; zásah 35) a **rána štítem** (zvedne štít nad hlavu, pak pošle po podlaze dvě rázové vlny do stran). Štít odrazí ránu zepředu; zranit ho jde **zezadu** (přeskočit a praštit do zad) nebo když je po nárazu do zdi **omráčený** (1,6 s, pak i zepředu a dupnutím, nejvýš 6 poškození). Dřevěné římsy v aréně jsou o dlaždici výš než první verze, aby se pod nimi dalo vyskočit nad kapitána (dřív se hráč praštil hlavou). Od půlky životů je o 30 % rychlejší. Brann před arénou hráči poradí, jak na něj.
- **Kapitola 2: Matka dronů (`enemies/drone_mother.gd`, ASCII znak `0`, loď kostela c2_c01):** velký létající dron pod klenbou, 16 životů. Každý druhý cyklus vypustí dva malé drony, pak se zamkne (rudý paprsek) a vyrazí na místo, kde hráč stál (zásah 35). Když narazí do zdi, podlahy, galerie nebo brány, spadne omráčená na zem a 1,5 s ji jde mlátit hasákem i dupnout (nejvýš 6 poškození). Pak se 0,4 s zvedá neškodně (oko ještě šedé), aby hráč stihl odstoupit; dřív zraňovala hned. Jinak ji chrání pancíř. Malé drony zmizí s ní.
- **Kapitola 3: Věžní kanonýr (`enemies/tower_gunner.gd`, ASCII znak `(`, nádvoří citadely c3_d01):** parní dělo na kolejnici pod stropem, 16 životů. Jezdí za hráčem, 0,6 s míří (oranžový paprsek) a vystřelí salvu 3 střel (od půlky 5). Pak 2,2 s přebíjí s otevřeným tyrkysovým kotlem: z pružin nebo z mosazné římsy se k němu hráč dostane a praští ho hasákem (nejvýš 6). Ventily v podlaze bafají do rytmu `BeatClock`. Kvido prodává hned před arénou.
- **Kapitola 4: Lanovková hlídka (`enemies/cable_patrol.gd`, ASCII znak `)`, sedlo c4_c07):** pancéřovaná gondola s dělem na laně nad sedlem, 16 životů. Jezdí sem a tam, cestou shazuje kameny (poklop předem zabliká) a na konci jízdy vystřelí salvu 3 střel. Každou druhou jízdu, tedy při každém dojezdu ke sloupu, zakotví 2,5 s (tyrkysová pára; salvu střílí jen na levém konci; do 2026-12-01 kvůli chybě v počítání jízd nezakotvila nikdy, takže nešla porazit): skok ze sloupu na střechu ubere 4, hasák 2, nejvýš 8 za zakotvení. Horský vítr nad sedlem mění směr s každou jízdou. Úvodní text před arénou radí, jak na ni. Brány arény sahají až k hornímu okraji otevřené místnosti, takže jejich kolize pokrývá i volný pás nad ní.
- **Kapitola 5: Struskový golem (`enemies/slag_golem.gd`, ASCII znak `s`, stavidlová galerie c5_d01):** rozžhavený golem, 16 životů. Hází hroudy strusky obloukem (`enemies/slag_blob.gd`) a každý třetí útok udeří pěstmi do země: struska zaplaví podlahu arény o 24 px (zabíjí hned jako každá struska) a asi 3 s drží. Přečkat se dá na kamenných římsách: golem se zastaví dlaždici před jejich bokem (`WALL_GAP`), takže jeho žhavá hlava nedosáhne ani na hráče na samém kraji římsy (od 2026-12-05). Pak golem 2,5 s chladne (šedý, neškodný): dash skrz něj ubere 4, hasák 2, nejvýš 8 za jedno vychladnutí. Rozžhavený rány nevnímá a dotyk pálí.
- **Kapitola 6: Krystalový červ (`enemies/crystal_worm.gd`, ASCII znak `;`, galerie c6_d01):** žije pod podlahou arény, 16 životů. Výpad: 0,8 s praská podlaha, pak se vymrští obloukem přes hráče (zásah 35) a zaryje se o kus dál. Hlava 1,8 s trčí ze země a jde ji zranit hasákem, dashem, hákem i dupnutím (nejvýš 6). Každý třetí útok podlaha arény zasvítí a vyrostou z ní krystalové bodce (zásah 25): uhnout se dá na pilíř nebo hákem na kotvy.
- **Kapitola 7: Stín (`enemies/shadow_echo.gd`, ASCII znak `{`, galerie u brány do jádra c7_d01):** anomální ozvěna hráče, 3 životy. O 1,2 s později přesně opakuje hráčovu cestu (na posledním životě 0,9 s), dotyk zraní, útoky hráče jím projdou. Zranit ho jde jen tesla obloukem: když hráč proběhne obloukem, dokud je vypnutý, stín tam dorazí o 1,2 s později, kdy už oblouk nejspíš svítí. Tři zásahy a zmizí. Oba oblouky v aréně sahají od podlahy jen do poloviny výšky (běh 4 cívek), takže zapnutý oblouk jde přeskočit skokem s dvojskokem; stín pak skočí taky a zásah nedostane. Kvido prodává hned před arénou; Správce reaktoru zůstává finálním bossem kapitoly.
- **Test:** `test/test_mini_bosses.gd` (pro každého bosse z tabulky: brány, okno zranitelnosti, reset po smrti, porážka, příznak, odměna, nové načtení; navíc štít, rána do zad, omráčení, výpad do brány, rázové vlny, reset po smrti, porážka, příznak, odměna, nové načtení).

---

## 🔑 Celeste-style létající klíč & klíčový blok (CelesteKey & KeyBlock)
- **Létající klíč (`mechanics/celeste_key.tscn`):**
  - Vznáší se na své výchozí pozici (např. vyvýšený trám v Sektoru 1-0).
  - Po sebrání hráčem přejde do stavu `FOLLOWING` a plynule následuje hráče vzduchem jako společník (plynulý elastický lerp s vlněním a náklonem).
  - **Reset při smrti hráče:** pokud hráč zemře dříve, než klíč použije v zámku, klíč se okamžitě vrátí na svou výchozí pozici (respawne se) a hráč jej u sebe po oživení nemá.
- **Klíčový blok / brána (`mechanics/key_block.tscn`):**
  - Pevný blok prostředí (StaticBody2D) s klíčovou dírkou, který brání v průchodu (např. bezpečnostní zábrana šachty na souřadnicích `(616, 310)`).
  - Když se k němu přiblíží hráč s klíčem: klíč se odpoutá, vletí do klíčové dírky, otočí se o 90°, odemkne zámek se zábleskem a zmizí.
  - Blok se rozpadne, vypne svou kolizi a trvale uvolní průchod do další části mapy.
  - **Koupený klíč:** když hráč nenese létající klíč, stačí mít v batohu Klíč od Kvida: dotykem zámku se spotřebuje a zámek se odemkne. Létající klíč má přednost (je zdarma).
  - **Odemčení se pamatuje:** v místnostech kapitol se uloží příznak `lock_<room_id>_<jméno>` do `user://progress.json`, takže koupený klíč nepřijde nazmar smrtí ani novým načtením; při dalším načtení zámek ani létající klíč místnosti už nejsou. Nová hra příznaky smaže.
  - **Test:** `test/test_shop.gd` (Kvido prodává klíč v každé kapitole, bez klíče zámek drží, klíč z batohu odemkne a spotřebuje se, po novém načtení je zámek pryč a jiný zámek zůstal).

---

## ⚙️ Steampunkové environmentální hrozby (SteamVent & CrumblingPlatform)
- **Časovaná parní tryska (`mechanics/steam_vent.tscn`):**
  - Pravidelně cykluje mezi třemi stavy:
    1. `IDLE` (2.0 s): tryska je neaktivní, z mřížky stoupá jen nepatrný kouř.
    2. `WARN` (0.5 s): tryska vibruje a syčí varovným přetlakem.
    3. `BLAST` (1.0 s): prudký výtrysk horké páry, který popálí hráče (**1 poškození**) a odhodí ho tlakovou vlnou.
- **Padající / drolící se plošina (`mechanics/crumbling_platform.tscn`):**
  - Pevná kamenná/kovová plošina, která po došlápnutí hráče začne 0.5 s vibrovat s prasklinami (`SHAKING`).
  - Po 0.5 s se zřítí (`FALLEN`), vypne svou kolizi a zmizí.
  - Po 2.5 s se automaticky plynule obnoví (`SOLID`) a je opět připravena ke skoku.

---

## 🎒 Progresivní odemykání nástrojů v sub-etapách (Celeste / Metroidvania Progression)
Hráč začíná s prázdným batohem a postupně si odemyká nástroje v jednotlivých sub-etapách od příběhových NPC:

1. **Sub-etapa 1: Povrchové ruiny (Otis):**
   - Hráč získá od Otise v dílně pouze **Hasák (Wrench)** a lékárničku.
   - V této sub-etapě **nemá** Gravity Coil ani Hák.
   - Výzvy a překážky jsou vybalancovány tak, aby stačil základní běh, dvojskok, šplh po zdi a útok hasákem na blízko.
2. **Sub-etapa 2: Parní šachty & Křižovatka (Rusty):**
   - Hráč získá od těžaře Rustyho **Gravitační cívku (Gravity Coil)**.
   - Nyní kombinuje **Hasák + Gravity Coil Dash**: překonává dlouhé propasti, parní trysky, drolící se mosty a získá létající Celeste klíč.
   - Hráč **stále nemá Hák** a žádná překážka v této části hák nevyžaduje.
3. **Sub-etapa 3: Velká propast & Reaktor (Vesper):**
   - Hráč získá od rebelky Vesper **Přitahovací hák (Grapple Hook)**.
   - Nyní kombinuje **všechny 3 nástroje současně (Hasák + Gravity Coil + Hák)**: míření pravým tlačítkem na zlaté kotvy nad propastí, katapultový odskok do dashe a překonání gravitační komory na stropě.

---





