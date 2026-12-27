# 2D skákačka s příběhem na styl Celeste

**Maturitní práce z informačních technologií: uživatelská a technická dokumentace**

| | |
|---|---|
| Autor | Matěj Kročil |
| Vedoucí práce | Ing. Pavel Knotek |
| Oponent | Ing. Martin Šimůnek |
| Výstup | spustitelná hra pro PC (Windows) a tato dokumentace |
| Nástroje | Godot 4.6, GDScript, Aseprite, Python, Git |
| Repozitář | https://github.com/Tym9/maturita-hra |

> Místa označená **DOPLNIT** čekají na údaje, které vzniknou až při exportu, testování s lidmi nebo odevzdání.

## Obsah

1. [Úvod](#1-úvod)
2. [Splnění zadání](#2-splnění-zadání)
3. [Uživatelská dokumentace](#3-uživatelská-dokumentace)
4. [Technická dokumentace](#4-technická-dokumentace)
5. [Funkce navíc nad rámec zadání](#5-funkce-navíc-nad-rámec-zadání)
6. [Testování](#6-testování)
7. [Závěr](#7-závěr)
8. [Zdroje](#8-zdroje)

---

## 1. Úvod

Hra je 2D plošinovka s přesným ovládáním ve stylu hry Celeste, zasazená do steampunkového fantasy světa. Megakorporace v něm ovládá těžbu magických gravitačních krystalů. Její vrty sahají k jádru planety a způsobují gravitační anomálie. Hráč ovládá Robin, hrdinskou postavu z odboje: vyšplhá na horu k sídlu korporace, sestoupí jejími doly až k reaktoru, zastaví ho a najde ztracenou sestru.

Hra má prolog, sedm kapitol a závěrečný souboj. Kapitoly jsou složené z malých místností, každá je jedna čitelná výzva. Po smrti se hráč během okamžiku objeví na vstupu do místnosti a zkouší to znovu.

**Cíle práce:**

- pohyb, který poslouchá přesně a odpouští drobné chyby v načasování,
- mechaniky představované postupně: nejdřív bezpečně, pak v ohrožení a nakonec v kombinaci,
- příběh vyprávěný krátkými rozhovory, cedulemi, vysílačkou a hlášením korporace,
- úrovně, u kterých lze strojově ověřit, že jdou projít.

---

## 2. Splnění zadání

| Požadavek | Minimum | Ve hře |
|---|---|---|
| Pohyb | dvojskok, přitahovací hák, prohození gravitace | všechno; navíc lezení po zdi, dash a vrták |
| Pohybové a plošinové překážky | 3 typy | propasti, drolící se plošiny, pružiny, dopravníky, důlní vozíky, horský vítr, kotvy háku, gravitační pole, anomální zdi, rytmické bloky a další |
| Způsoby útoku | 2 | hasák (zblízka), hák (na dálku), dash s cívkou, dupnutí |
| Typy nepřátel | 3 | 6: strážný, parní věž, dron, tlaková mina, jeskynní lezec, anomální ozvěna |
| Rozmístění nepřátelé | 10 | 108 v kapitolách 1–7 (bez bossů) |
| Boss | 2 útoky nebo fáze | Správce reaktoru: 2 útoky, 2 fáze, obracení gravitace; navíc 7 minibossů |
| Hrozby prostředí | 3 typy | bodáky, parní trysky, lisy, pily, struska, tesla oblouky, padající kameny, krystalové bodce |
| Úrovně | 3 | prolog (10 místností), 7 kapitol (223 místností) a aréna bosse |
| NPC | 3 | 9: Otis, Mira, Brann, Elda, Tobi, Vesper, Hron, Rusty, Kvido; v epilogu navíc Nela |
| Dialogové scény a události | 5 | 53 spouštěčů událostí a 20 setkání s NPC |
| Předměty | 3 typy | 4 nástroje, lékárnička, klíč, 3 druhy pilulek, krystaly |
| Zobrazení předmětů | UI nebo inventář | batoh 6 × 4, dva sloty nástrojů, počítadlo krystalů |
| Hlavní menu | hra, pokračování, konec | Pokračovat, Nová hra, Výběr kapitoly, Nastavení, Ukončit |
| Ukládání pozice | ano | automaticky u checkpointu i ručně v pauze |
| Spouštěče událostí | dialog, prostředí, příběh | `EventTrigger` (dialog a příběh), uzamčení arén, záplava strusky |
| Závěrečná obrazovka | ano | epilog, titulky a souhrn celé hry po poražení Správce |
| Testování | 3 testeři | automatické testy hotové; testeři **DOPLNIT** (kapitola 6.3) |

---

## 3. Uživatelská dokumentace

### 3.1 Požadavky a spuštění

- Windows 10 nebo novější (64bit), grafika s podporou OpenGL 3.3, klávesnice a myš, nebo ovladač Xbox či PlayStation.
- Hra se neinstaluje. Rozbalte ZIP (asi 60 MB) a spusťte `SteampunkOdyssey.exe` (asi 130 MB, 64bitový Windows). Hra není digitálně podepsaná, takže Windows může ukázat varování: *Další informace → Přesto spustit*.
- Hra běží na celé obrazovce, `F11` přepíná okno.

### 3.2 Ovládání

| Akce | Klávesa |
|---|---|
| Pohyb vlevo / vpravo | `A` / `D` |
| Skok, ve vzduchu dvojskok | `W` (krátký stisk = nižší skok) |
| Skrčení a plazení | `S` |
| Držení zdi | `Shift` (v nastavení lze přepnout na automatické) |
| Lezení po zdi | při držení zdi `W` nahoru, `S` dolů |
| Dash (s gravitační cívkou) | `Mezerník` + směr, osm směrů |
| Použít nástroj ve vybraném slotu | levé tlačítko myši |
| Hasák | `F` |
| Hák | pravé tlačítko myši nebo `E`, míří se myší; držet = navíjet lano, `A`/`D` = houpat, skok = odraz |
| Vybrat slot | `1`, `2` nebo kolečko myši |
| Batoh | `Tab` |
| Otočit předmět v batohu nebo truhle | `R` nebo pravé tlačítko myši |
| Lékárnička | `Q` |
| Pilulky: stimulant / krystalový prach / tlumič | `R` / `V` / `T` |
| Použít lékárničku nebo pilulku přímo v batohu | dvojklik levým tlačítkem |
| Mluvit s postavou, otevřít krám | `X` |
| Další stránka dialogu | `X`, `E`, `Mezerník`, `Enter` nebo levé tlačítko myši |
| Otevřít truhlu | `E` |
| Pauza, zavření okna | `Esc` |
| Celá obrazovka | `F11` |

**Ovladač.** Hra sama pozná, čím hráč zrovna ovládá i jestli má ovladač Xbox, nebo PlayStation, a podle toho přepíše nápovědy a návody.

| Akce | Xbox | PlayStation |
|---|---|---|
| Pohyb, skrčení, směr lezení a dashe | levá páčka | levá páčka |
| Skok, v menu potvrdit, další stránka dialogu | `A` | `✕` |
| Dash | `X` | `□` |
| Hasák, v oknech a menu zpět | `B` | `○` |
| Mluvit, otevřít truhlu, krám, ventil | `Y` | `△` |
| Držení zdi | `LT` | `L2` |
| Použít nástroj ve vybraném slotu | `RT` | `R2` |
| Hák | `RB`, míří se pravou páčkou (bez ní směrem levé páčky) | `R1`, míří se stejně |
| Přepnout slot | `LB` | `L1` |
| Lékárnička / stimulant / krystalový prach / tlumič | křížek nahoru / vlevo / vpravo / dolů | stejně |
| Batoh | `View`; páčka posouvá kurzor, `A` vezme a položí, dvakrát `A` použije lékárničku nebo pilulku, `X` otočí | `Share`; `✕` vezme a položí, dvakrát `✕` použije, `□` otočí |
| Pauza | `Start` | `Options` |

### 3.3 Hlavní menu

![Hlavní menu](docs/obrazky/hlavni_menu.png)

*Obrázek 1: Hlavní menu.*

- **Pokračovat:** načte poslední uložené místo.
- **Nová hra:** začne prologem. Smaže uložení, sebrané krystaly i odemčené zámky, proto se při existujícím postupu ptá podruhé.
- **Výběr kapitoly:** všechny kapitoly jsou otevřené od začátku. Karta kapitoly ukazuje popis, nové mechaniky a sebrané krystaly. Hráč začíná s prázdným batohem a potřebné nástroje najde v truhle u startu.
- **Nastavení:** hlasitost hudby a efektů, způsob lezení, celá obrazovka.
- **Ukončit.**

### 3.4 Obrazovka hry

![Herní obrazovka](docs/obrazky/hud_hra.png)

*Obrázek 2: Vlevo nahoře zdraví a pod ním toxicita. Níž počet smrtí, dva sloty nástrojů (vybraný je podtržený), lékárničky, běžící pilulka a počet krystalů, který se ukáže jen chvíli po sebrání. Vpravo nahoře počet poražených nepřátel, vlevo dole nápověda ovládání.*

Barvy mají stálý význam: **červená a oranžová zabíjí, tyrkysová a mosazná pomáhá, fialová patří gravitaci.**

### 3.5 Základy hraní

- **Zdraví:** hráč má 100 životů, běžný zásah ubere 25, lékárnička vrátí 40. Lékárniček je málo (jedna až dvě na kapitolu, mimo hlavní cestu); nalezená s plným zdravím se uloží do batohu, další prodává Kvido. Bodáky, struska, lisy, pily, oblouky a propast zabíjejí hned.
- **Smrt:** hráč se objeví na vstupu do místnosti, nepřátelé a pasti se vrátí do původního stavu.
- **Výdrž:** na zdi vydrží 8 sekund. Obnoví se dopadem na zem.
- **Nástroje:** fungují jen ty ve dvou slotech. Mění se kdykoli v batohu.
- **Krystaly:** leží mimo hlavní cestu a nejsou nutné. Krystal za hráčem letí a započítá se, až hráč chvíli stojí na bezpečné zemi. Okřídlený krystal uletí, když hráč v jeho místnosti použije dash.
- **Velké krystaly:** zlaté, v každé kapitole jeden v tajné místnosti. Počítají se zvlášť, u Kvida mají cenu pěti běžných a každý přehraje vzkaz od Nely.
- **Zamčené krystaly:** ve stejné místnosti je létající klíč; klíč lze i koupit u Kvida.
- **Kvido:** potulný kramář, jeden v každé kapitole. Prodává za sebrané krystaly.
- **Minibossové:** po vstupu do arény se zavřou brány. Každý má okamžik, kdy je zranitelný, a poznáte ho podle barvy nebo pohybu.

### 3.6 Nástroje

| Nástroj | Kde ho hráč získá | K čemu je |
|---|---|---|
| Hasák | kapitola 1, truhla | útok zblízka, rozsekne i parní střelu |
| Gravitační cívka | kapitola 5, Otis | dash do osmi směrů, průlet zraní nepřítele |
| Přitahovací hák | kapitola 6, Rusty | houpání na laně u kotev, zraní nepřítele na dálku |
| Důlní vrták | kapitola 6, vrtná stanice | za 2 sekundy provrtá popraskanou skálu |

### 3.7 Ukládání

Hra se uloží sama při příchodu do kapitoly a v místnostech s checkpointem. Ručně ji lze uložit v pauze (`Esc` → Uložit hru). Sebrané krystaly, odemčené zámky a poražení minibossové se zapisují hned a zůstanou, i když hráč hru vypne bez uložení.

### 3.8 Řešení potíží

| Potíž | Řešení |
|---|---|
| Postava se nechytá zdi | držte `Shift`, nebo v Nastavení zapněte automatické lezení |
| Dash nebo hák nefunguje | nástroj musí být v jednom ze dvou slotů (`Tab`); v šedém tlumicím poli nefunguje nikdy |
| Hák se nechytí | chytá se jen kotev do 5,5 dlaždice, mezi hráčem a kotvou nesmí být zeď |
| Životy klesají samy | toxicita je nad 50, počkejte s další pilulkou |
| Hra je potichu | Nastavení nebo pauza, posuvníky Hudba a Efekty |

### 3.9 Režim pro předvádění

Kód `↑ ↑ ↓ ↓ ← → ← → B A` zapne kdekoli ve hře cheaty, stejný kód je vypne. Hráče nic nezraní (kromě pádu do propasti), výdrž a dash se neomezeně obnovují, hasák, cívka a hák fungují i bez předmětu a u Kvida je k utracení 999 krystalů. `F2` a `Shift+F2` skočí na další nebo předchozí místnost, `F1` ukáže jejich hranice. Režim se neukládá a skutečné krystaly neutratí.

---

## 4. Technická dokumentace

### 4.1 Použité technologie

| Nástroj | Použití | Proč |
|---|---|---|
| Godot 4.6 | herní engine, režim GL Compatibility | zdarma, open source, silná podpora 2D, export pro Windows |
| GDScript | veškerá herní logika | je součástí enginu, změny se projeví bez kompilace |
| Aseprite | návrh a původní animace hlavní postavy | nástroj určený pro pixel art |
| Python | kontrola úrovní a generování části grafiky | rychlé skripty mimo hru |
| Git a GitHub | historie a záloha | vyžaduje zadání |

Hra se vykresluje v rozlišení 320 × 180 px a zvětšuje na velikost obrazovky. Dlaždice má 16 px, obrazovka je tedy 20 × 11,25 dlaždice.

### 4.2 Struktura projektu

| Složka | Obsah |
|---|---|
| `autoload/` | globální služby: ukládání, dialogy, zvuk, rytmus pastí |
| `mechanics/` | místnosti, kamera, pasti, plošiny, krystaly, inventář |
| `enemies/` | nepřátelé, minibossové a Správce reaktoru |
| `npc/` | postavy a kramář |
| `ui/` | HUD, batoh, krám, dialogy, pauza, obrazovky statistik |
| `levels/c0` (prolog), `levels/c1` až `levels/c7`, `levels/boss` | místnosti kapitol |
| `assets/` | grafika a zvuk |
| `test/` | automatické testy |
| `tools/` | stavba a kontrola úrovní, generátory grafiky |
| kořen projektu | hráč (`player.gd`), stav hry (`global.gd`), hlavní menu |

Soubory `level1.tscn` až `level3.tscn` jsou starší úrovně mimo kampaň, používají je jen testy. Scény `enemy`, `spikes`, `zip_block` a `moving_platform` v kořeni jsou z prvního prototypu a kampaň je nepoužívá.

### 4.3 Globální služby (autoloady)

| Služba | Odpovědnost |
|---|---|
| `Global` | statistiky hry a kapitol, přenos hráče mezi kapitolami, nastavení, signály `room_entered`, `room_exited`, `room_reset`, cheaty |
| `SaveManager` | uložená hra, trvalý postup, peněženka |
| `DialogueManager` | zobrazení dialogu a zamčení ovládání |
| `BeatClock` | společné hodiny pastí; po smrti začínají od nuly, takže každý pokus je stejný |
| `Audio` | efekty a hudba |
| `Pad` | ovladač: překládá tlačítka na klávesy, které hra už zná, řeší míření páčkou, kurzor v batohu a texty nápověd |

### 4.4 Obsah hry a místnosti

![Struktura herního obsahu](docs/obrazky/er_content.png)

*Obrázek 3: Z čeho se skládá kapitola. Hra nemá databázi, tato data jsou uložená ve scénách Godotu.*

Kapitola (`Chapter`) obsahuje místnosti (`Room`) položené hranou k hraně. Místnost má velikost v celých obrazovkách, alespoň jeden bod oživení a může být checkpointem. Počítá se jen aktuální místnost a její sousedé.

![Přechod mezi místnostmi a smrt](docs/obrazky/fl_rooms.png)

*Obrázek 4: Co se děje při opuštění místnosti a při smrti.*

**Rozcestí (kapitola 3, `c3_c04`).** Cestu dál zavírají dvě brány. Každou otevře páka na konci jedné větve, pořadí si hráč volí sám: nahoře hodinové střechy s bloky, které se střídají v rytmu věžních hodin, vlevo zákulisí věže se dvěma vrstvami. Obě větve se vracejí zkratkou zpátky. Stav pák se ukládá (`GateSwitch`, vlastnost `flag` u `Gate`).

Druhé rozcestí je v kapitole 6 (`c6_c07`, jeskyně přes čtyři obrazovky): nahoru vede stará zvonice (hák, střídavé krystalové bloky), dolů sklad náloží (vrták, šikmý vozík). Z první větve hráč propadne poklopem zpátky, z druhé ho vyhodí vozík ve výtahové šachtě. Kdo do šachty spadne z rozcestí, toho vozík vrátí, takže nikde nezůstane viset. Přechody a brány hlídají testy `test/test_hub.gd` a `test/test_hub_c6.gd`.

**Tvar místností.** Místnost nemusí být uzavřená krabice: kde není soused, drží hráče neviditelná stěna a zabíjí jen pád dolů. Venkovní místnosti (tábor, vesnice, hora) proto mají nad sebou oblohu a uzavírá je jen terén nebo dům. V Parním městě mají haly proražené střechy a okna, za kterými je vidět město.

**Druhé cesty (okruhy).** Každá kapitola má dvě až tři místa, kde se cesta rozdělí a po jedné až třech místnostech zase spojí. Druhá cesta není povinná a hra ji neoznačuje jako vedlejší: je jen jiná (střechy, sklep, rokle, šachta). Vznikla podle měření map hry Celeste, kde má kapitola 3 až 11 takových okruhů. Přechody hlídá `test/test_loops.gd`.

**Dvě vrstvy (`DepthLayer`, `DepthArch`).** Místnost má popředí a pozadí, průchod svítícím obloukem je prohodí. Neaktivní vrstva je vybledlá, nemá kolizi a nezabíjí.

**Život místnosti (`mechanics/room_life.gd`).** Kapitola při načtení přidá každé místnosti povrch stěn (hmota místo jednotlivých kostek, světlé hrany, tráva, sníh, stíny), houpající se řetězy, částice podle prostředí, světlo lamp a ptáky, kteří před hráčem uletí. Svět na hráče reaguje: lucerny se rozsvítí, až když kolem nich projde (je vidět, kde už byl), řetězy se o něj rozhoupou a oči korporátních sloupů ho sledují. Je to jen kresba, kolize se nemění.

- Za okrajem je jiná místnost: kamera přejede, hra na 0,3 s stojí a nastaví se nový bod oživení.
- Za bočním nebo horním okrajem nic není: hráče zastaví neviditelná zeď.
- Pod dolním okrajem nic není: hráč zemře.
- Po smrti signál `room_reset` postaví nepřátele a pasti znovu a vrátí nezapočítané krystaly.

### 4.5 Pohyb hráče

![Stavy hráče](docs/obrazky/st_player.png)

*Obrázek 5: Stavy pohybu hráče.*

Hráč je `CharacterBody2D`, logika je v `player.gd`.

| Veličina | Hodnota |
|---|---|
| Rychlost běhu / při skrčení | 150 px/s / 60 px/s |
| Zrychlení / tření | 800 / 1000 px/s² |
| Počáteční rychlost skoku | 300 px/s |
| Skok po opuštění hrany (coyote time) | 0,1 s |
| Odraz po puštění stěny (směr pryč stisknutý dřív než skok) | 0,1 s |
| Skluz po zdi / lezení | 50 px/s / 60 px/s |
| Výdrž na zdi | 8 s |
| Dash | 400 px/s po dobu 0,2 s, bez gravitace; cívka se pak 7 s nabíjí |
| Hák | dosah 88 px, lano se navíjí 300 px/s, houpání nejvýš 430 px/s |
| Nezranitelnost po zásahu | 1 s |

- **Krátký skok:** puštění klávesy zmenší stoupání na polovinu.
- **Obnovení pohybu:** dvojskok se vrací na zemi, dupnutím na nepřítele, pružinou a hákem. Dash potřebuje dotyk země a nabitou cívku (7 s); hned ji nabije dash krystal, pružina, dupnutí a průlet anomální zdí, po smrti začíná hráč s nabitou. Zbývající sekundy ukazuje ikona cívky ve slotu.
- **Švy místností:** schod nižší než 12 px se přejde chůzí. Místnosti mají 176 px na obrazovku vysokou 180 px, takže na švech malé schody vznikají.

### 4.6 Hák a gravitace

**Hák.** Paprsek směrem k myši nejdřív hledá nepřítele, jinak nejbližší kotvu v dosahu s volným výhledem. Zachycením vznikne lano dlouhé jako vzdálenost ke kotvě. Na hráče dál působí gravitace a vstup do stran, a kdyby ho další krok dostal dál než délka lana, poloha se vrátí na kružnici kolem kotvy a rychlost se podle toho přepočítá. Tím vzniká kyvadlo bez zvláštního fyzikálního kloubu. Držené tlačítko lano navíjí, skok hráče pustí s celou rychlostí houpání (v letu ji ztrácí pomalu), skrčení ho jen pustí. Zeď hák zastaví, ale nezachytí, takže autor úrovně přesně určuje, kde jde použít. Zlatý kroužek zaměřovače znamená kotvu v dosahu, červený rámeček nepřítele, bronzový kroužek nic.

**Prohození gravitace.** Proměnná `gravity_dir` má hodnotu 1, nebo −1 a násobí všechny svislé výpočty: pád, skok, skluz i odrazy. Díky tomu stejný kód funguje na podlaze i na stropě. Anomálie gravitaci buď přepne při doteku (`TOGGLE`), nebo ji obrací jen uvnitř pole (`WHILE_INSIDE`). Po smrti se gravitace vrátí dolů.

### 4.7 Souboj a nepřátelé

Hasák a dash ubírají 2 životy, hák z dálky 1 (nejvýš jednou za 0,5 s), dash je omezený nabíjením cívky. Dupnutí shora hráče odrazí a vrátí mu dash. Zasažený nepřítel zabliká a po vyčerpání životů zmizí. Společnou logiku dotyku a dupnutí má `EnemyContact`.

| Nepřítel | Životy | Chování |
|---|---|---|
| Hodinový strážný | 2 | hlídkuje, otáčí se u zdi a hrany |
| Parní věž | 2 | 0,75 s míří a vystřelí; střelu jde rozseknout hasákem, zdí nevidí |
| Dron | 1 | uvidí hráče, zamkne se a rovně vyrazí; nárazem do zdi se omráčí |
| Tlaková mina | – | u hráče se nafoukne, praskne a odhodí ho; na výbuchu se dá svézt |
| Jeskynní lezec | 1 | leze po podlaze, zdech i stropě |
| Anomální ozvěna | nezranitelná | opakuje cestu hráče o 1,5 s později, dotyk zabíjí |

### 4.8 Správce reaktoru

Závěrečný boss (`enemies/reactor_warden.gd`) má 16 životů a pancíř, který mimo okno zranitelnosti všechno odrazí.

| Fáze | Průběh |
|---|---|
| 1 (16–9 životů) | salva tří mířených střel, potom úder pístem, který po zemi vyšle dvě střely do stran |
| 2 (8–0 životů) | Správce obrací gravitaci sálu, salvy jsou vějíře a útoky rychlejší |

Po úderu pístem je jádro odkryté 1,8 s (ve druhé fázi 1,5 s) a jde mu ubrat nejvýš 4 životy. Když hráč zemře, začíná znovu aktuální fáze. Po porážce se uprostřed sálu objeví ventil. Když ho hráč otočí, následuje epilog, titulky a závěrečný souhrn s časem, krystaly, smrtmi a řádkem za každou dokončenou kapitolu.

![Závěrečný souhrn](docs/obrazky/zaverecny_souhrn.png)

*Obrázek 6: Závěrečný souhrn (ukázková data).*

### 4.9 Pasti a prvky prostředí

Každá aktivní past se předem ohlásí třesem, světlem nebo syčením, obvykle 0,4 s. Smrtící oblasti jsou o 2–4 px menší než obrázek, aby těsné minutí nebylo smrt.

| Prvek | Chování |
|---|---|
| Bodáky | okamžitá smrt |
| Parní tryska | 2 s klid, 0,5 s varování, 1 s pára: 25 životů a odhození |
| Parní lis | v rytmu udeří a pomalu se zatáhne, zabíjí; vysunutý sloup je pevný a nejde přeskočit |
| Důlní vozík | rozjede se, když na něj hráč stoupne, a na konci kolejnice ho vymrští; skok za jízdy přičte rychlost vozíku |
| Ozubená pila | jezdí po viditelné kolejnici, zabíjí |
| Tesla oblouk | výboj mezi cívkami se v rytmu zapíná a vypíná, zabíjí |
| Padající kámen | uvolní se, když hráč projde pod ním |
| Krystalové bodce | vyrazí u hráče, po 2 s se zatáhnou |
| Roztavená struska | smrtící hladina, ve finále kapitoly 5 zaplavuje šachtu |
| Drolící se plošina | 0,5 s po došlápnutí spadne, za 2,5 s se vrátí |
| Pružina, dash krystal | vymrští hráče / obnoví dash ve vzduchu |
| Dopravník, horský vítr | unášejí hráče |
| Rytmické bloky | dvě sady se střídají mezi pevnou a průchozí |
| Anomální zeď | dash skrz ni proletí; zablokovaný výstup zabíjí |
| Tlumicí pole | uvnitř nefunguje dash a hák |
| Falešná zeď | vypadá jako okolní zeď a skrývá krystal |
| Brána arény | zavře se při vstupu k minibossovi, po výhře zůstane otevřená |

### 4.10 Kampaň

Příběh vede nejdřív nahoru na horu (kapitoly 1–4) a pak dovnitř a dolů (5–7).

| Část | Místnosti | Krystaly | Nové prvky | Miniboss |
|---|---|---|---|---|
| Prolog: Na povrchu | 10 | 3 | běh, dvojskok, lezení, plazení, odraz od stěny | – |
| 1 Základna odboje | 18 | 7 | hasák, pružiny, strážní, pára, dopravník | Kapitán hlídky |
| 2 Smallville | 32 | 12 | krystalové bodce, dron, padající kameny | Matka dronů |
| 3 Parní město | 37 | 12 | parní lis, dopravníky, výtahy, proměnlivé bloky, dvě vrstvy místnosti, rozcestí | Věžní kanonýr |
| 4 Severní stěna | 32 | 12 | horský vítr, otevřené místnosti | Lanovková hlídka |
| 5 Slévárna | 32 | 12 | dash, struska, dash krystaly, pily | Struskový golem |
| 6 Krystalové doly | 40 | 12 | hák, kotvy, důlní vozíky, miny, lezci, vrták, rozcestí | Krystalový červ |
| 7 Těžební komplex | 32 | 12 | gravitační pole, tesla oblouky, anomální zdi, ozvěna | Stín |
| Finále: Sál reaktoru | 1 | – | – | Správce reaktoru |

V každé kapitole 1–7 je navíc jedna tajná místnost s **velkým krystalem** (počítá se zvlášť, v tabulce není). Vchod je falešná zeď na slepém místě, uvnitř je těžší zkouška z mechaniky kapitoly. Krystal po sebrání přehraje vzkaz od Nely z doby, než korporace směnu 3 odřízla. Kdo najde všech sedm, uvidí v epilogu scénu navíc; samotný konec zůstává stejný.

**Příběh po kapitolách:**

Hlavní postavou je **Robin**. Hledá sestru Nelu, hornici ze směny 3, kterou korporace odepsala jako mrtvou. Robin nemluví, ostatní postavy na něj reagují. Texty neprozrazují, jestli je Robin kluk, nebo holka.

1. **Základna odboje.** Velitelka Mira ví, že Nela zmizela v dolech, a chce zničit reaktor. Kramář Kvido se vyptává, kolik lidí je v táboře. Krátce nato tábor přepadne kolona korporace, někdo ho prozradil.
2. **Smallville.** Vesnice umírá na krystalovou nákazu. Z praskliny zní písnička, kterou zpívala Nela. Tobi se vrací pro babičku Eldu.
3. **Parní město.** Vesper, bývalá konstruktérka lisů, vede hráče továrnami. Dělník Hron pamatuje, že se výtah směny 3 vrátil prázdný.
4. **Severní stěna.** V rozkazu velení stojí, že výbuch reaktoru by zničil celou horu.
5. **Slévárna.** Otis předá gravitační cívku a mění plán: reaktor se musí zastavit, ne zničit.
6. **Krystalové doly.** Krystaly opakují zvuky z hloubky a zpěv přidává nové sloky. Někdo dole tedy žije.
7. **Těžební komplex.** Směna 3 je zavřená pod reaktorem. Účetní kniha usvědčí Kvida, že tábor prodal. Kvido se přizná a protože se mu korporace přestala vyplácet, zradí i ji a dá hráči klíč od ventilu.

**Konec.** Po porážce Správce hráč sám otočí ventilem (`X`, `mechanics/reactor_valve.gd`) a reaktor utichne. Následuje epilog (`ui/epilogue.tscn`): směna 3 vyjede nahoru, Smallville zvoní na zvon, odboj ruší hlídky a Kvidovi zůstane hromada bezcenných krystalů. Potom běží titulky a otevře se závěrečný souhrn. Klávesa `Esc` epilog přeskočí.

### 4.11 Jak vznikají úrovně

1. Místnost se nakreslí znaky do `LEVEL_cN.md`; jeden znak je jedna dlaždice.
2. `tools/level_check.py` simuluje pohyb hráče podle hodnot z `player.gd` a hledá cestu k východům i ke všem krystalům. Zohledňuje výbavu, kterou hráč v dané části má.
3. `tools/level_difficulty.py` změří obtížnost. Každý skok zkusí i s lidskou nepřesností (postoj o pár pixelů vedle, stisk až o 67 ms jinak) a spočítá šanci na průchod a podíl skoků, které zabijí. Umí také zjistit, zda místnost jde projít bez dashe, háku nebo vrtáku, tedy jestli v ní vybavení má skutečné použití.
4. `tools/room_lint.py` najde chyby, které simulace nepozná, například předměty visící ve vzduchu.
5. `tools/ascii_room_builder.gd` vytvoří z plánu scény Godotu.
6. `tools/exit_test_cli.gd` ověří východy přímo v enginu.
7. Následuje ruční hraní a úpravy plánu.

První hráči řekli, že kapitoly 1 až 3 jsou jednotvárné. Měření to potvrdilo: ve všech místnostech kapitol 1 až 4 měl opatrný hráč stoprocentní šanci a chyba zabila nejvýš v 16 % skoků, takže obtížnost vůbec nerostla. Důvodem bylo automatické chytání zdí, protože bok plošiny zachránil každý nepovedený skok. Místnosti proto dostaly dopady zarovnané s bodáky, ostnaté hrany a komíny s bodáky na střídavých stěnách.

Díky tomu jde celou kapitolu po změně znovu zkontrolovat během chvíle a úroveň nemůže zůstat neprůchodná kvůli přehlédnuté dlaždici. Simulace nezohledňuje tesla oblouky, ozvěnu ani pilulky; ty se zkoušejí ručně a testy.

### 4.12 Inventář

`GridInventory` (`mechanics/grid_inventory.gd`) spravuje mřížku 6 × 4, kontroluje překryv předmětů a drží dva sloty nástrojů. Předměty popisuje `ItemData`.

| Předmět | Velikost | Účinek |
|---|---|---|
| Hasák | 1 × 2 | útok zblízka |
| Přitahovací hák | 2 × 1 | lano na kotvy, útok na dálku |
| Gravitační cívka | 2 × 2 | dash |
| Důlní vrták | 2 × 1 | vrtání popraskané skály |
| Lékárnička | 1 × 1 | +40 životů |
| Klíč | 1 × 2 | odemkne jeden zámek |
| Pilulky (3 druhy) | 1 × 1 | viz kapitola 5.3 |

Při přesouvání zelený náhled znamená volné místo, červený kolizi. Když má hráč nástroj jen v batohu a některý slot je prázdný, nástroj se při použití nasadí sám. Lékárnička ležící v místnosti se použije hned po dotyku.

### 4.13 Klíče a zámky

Létající klíč (`CelesteKey`) po sebrání následuje hráče. Když hráč zemře dřív, než ho použije, klíč se vrátí na své místo. Zámek (`KeyBlock`) použije nejdřív létající klíč, jinak klíč z batohu. V kapitolách 1–7 je 15 zámků a každý má klíč ve stejné místnosti. Odemčení se ukládá, takže koupený klíč nepropadne smrtí ani novým načtením.

### 4.14 Dialogy a události

- **NPC** (`npc/npc_base.gd`): klávesa `X` otevře rozhovor, postava může mít jiný text při opakování.
- **Spouštěč** (`mechanics/event_trigger.gd`): neviditelná oblast, která při vstupu hráče jednou zobrazí text cedule, deníku, vysílačky nebo hlášení.
- **Změna prostředí**: vstup do arény zavře brány a spustí souboj, vstup do šachty ve Slévárně spustí záplavu struskou.

### 4.15 Ukládání

Data jsou ve formátu JSON ve složce `user://` (ve Windows `%APPDATA%\Godot\app_userdata\Steampunk Odyssey`).

| Soubor | Obsah | Kdy se zapisuje |
|---|---|---|
| `save.json` | scéna, místnost, bod oživení, zdraví, batoh, obsah truhel, statistiky (celkový čas, smrti, poražení nepřátelé, dokončené kapitoly a rozehraná kapitola) | příchod do kapitoly, checkpoint, ruční uložení |
| `progress.json` | sebrané krystaly, příznaky odemčených zámků a poražených minibossů, peněženka | hned při každé změně |
| `settings.cfg` | způsob lezení, celá obrazovka, hlasitost | při změně nastavení |

- Oddělení obou souborů zajišťuje, že sebraný krystal nezmizí smrtí ani návratem ke staršímu uložení.
- Když se po úpravě úrovně uložená pozice ocitne mimo místnosti, hráč začne v uložené místnosti.
- Statistiky se po Pokračovat obnoví z posledního uložení. Krystaly se při dokončení kapitoly počítají z `progress.json`, takže nechybí ani ty sebrané po uložení.
- Výběr kapitoly z menu začíná nový průchod s nulovými statistikami.
- Starší uložené hry se třemi srdíčky se převedou na 100 životů.

### 4.16 Zvuk a hudba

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

### 4.17 Grafika

- **Hlavní postava:** návrh postavy a první animace (stání, chůze, skok, lezení) nakreslil autor v Aseprite, originály jsou v `assets/aseprite/`. Podle nich skript `tools/create_player_art.py` kreslí verzi, kterou hra používá (`assets/player/`, 37 snímků 32×32): styl podle Celeste, tedy jeden pixel kresby na jeden pixel hry, dva odstíny na materiál, jednotný tmavý obrys a dlouhé vlasy složené z kruhů. Postava má výšku hitboxu, který se nezměnil.
- **Výběr animace:** jediné místo, `Player.pick_animation()`, podle priority od zásahu po stání.
- **NPC, nepřátelé, bloky a pozadí:** pixel art generovaný skripty v Pythonu (`tools/create_*.py`, `tools/make_room_tiles.py`).
- **Bloky:** 16 materiálů (kámen, mosaz, prkna, plech, šindel, cihly, skála, čedič, zadní stěny…) je v `assets/blocks/blocks.png`. Každý materiál je navazující vzor 5×5 dlaždic v 16 verzích podle toho, které strany bloku jsou volné. Verzi vybírá třída `BlockArt`, kreslí ji `RoomLife`, takže zeď vypadá jako jedna hmota s okraji. TileSet zůstal kvůli kolizím a editoru, úrovně se nezměnily. Stejné textury mají plošiny v prologu (`GridPlatform`), vrtatelná skála a pruhy sousedních zdí na švech místností.
- **Pozadí:** třída `Panorama`. Venkovní kapitoly a prolog mají 4 vrstvy (obloha, dálka, střed, popředí) široké 640 px, které se s kamerou posouvají různě rychle (paralaxa) a vodorovně navazují. Uvnitř hory (kap. 5 až 7) se dvě vrstvy opakují oběma směry. Poloha se počítá ze světových souřadnic, takže obraz přes hranici místností pokračuje. Styl kapitoly vybírá `RoomDecor`, v horách obzor s výškou klesá a objeví se polární záře. Pozadí je tlumené, výrazné barvy zůstávají pro pasti a pomůcky.
- **Barvy nepřátel a pastí:** stroje korporace mají tmavou ocel, mosaz a rudé oko, smrtící věci jsou rudé a oranžové. Bodáky, krystalové bodce, drolící plošiny (dřevo, nebo rezavý rošt podle kapitoly) a hodinové bloky mají textury ze skriptu `tools/create_enemy_assets.py`.
- **Minibossové a Správce:** pixel art po dílech (tělo, nohy, hlaveň, štít, oko) ze skriptu `tools/create_boss_assets.py` v `assets/bosses/`; díly skládá podle stavu souboje třída `BossArt`. Před útokem se kolem celého těla rozsvítí oranžový obrys, tyrkysová barva ukazuje odkryté slabé místo. Stín a anomální ozvěny přehrávají zaznamenané snímky animace hráče.
- **Herní prvky:** padající kámen, truhla, krystaly, trysky a pára, pružiny, kotvy a mířidla háku, lisy, pásy, zámek s klíčem, oheň a láva mají textury v `assets/props/` ze skriptu `tools/create_prop_assets.py`. Animaci (výběr snímku, posun, třes) řídí skript prvku; lis, pás a zámek se roztahují na libovolnou velikost přes `PropArt`.
- **Předměty a HUD:** každý předmět má obrázek ve velikosti svých políček (`assets/items/<id>.png`) a ikonu 16×16 do lišt. Načítá je `ItemData`, takže batoh, truhla, krámek i sloty ukazují totéž. HUD (`assets/hud/`) má srdce a prosklený ukazatel zdraví, stejný rámeček má i boss; smrti a zabití mají ikonu, sloty výstroje a léčiva v batohu jsou malé ikony pod ukazatelem zdraví, vybraný nástroj má mosaznou linku.
- **Okna:** batoh, truhla, krámek, pauza, dialog, konec kapitoly a závěrečný souhrn mají společný motiv `GameTheme` (`ui/game_theme.gd`): mosazný rám s nýty, štítek s nadpisem, tlačítka s tyrkysovým světlem u vybraného a texty v prohlubni.
- **Hlavní menu:** pixelové ozubené kolo, karta kapitoly ve stejném rámu a hrdina u ohně na zasněžené římse; rozložení a písmo zůstaly.
- **Postavy:** deset NPC má ve stejném stylu sprite 24×24 se dvěma snímky dýchání a plochý portrét 32×32 do dialogu; vytváří je `tools/create_npc_assets.py`.
- **Dekorace:** lampy, vlajky (6 snímků vlnění), anténa odboje, kamera korporace, která se otáčí za hráčem, krystalová nákaza, strom, věžní hodiny, cedule, důlní vozík s kolejí a světlo u cíle mají textury ze skriptu `tools/create_decor_assets.py`. Pilu, teslu, bránu a pole kreslí kód.
- **Test:** `test/test_look.gd` (každá dlaždice má texturu, materiály mají všechny verze okrajů, pozadí pokryje záběr a navazuje).

### 4.18 Spuštění a sestavení ze zdrojů

1. Stáhnout Godot 4.6 (standardní verze) a otevřít `project.godot`.
2. Při prvním otevření počkat na import a spustit klávesou `F5`.
3. Export: *Projekt → Exportovat → Windows Desktop*; jednou je potřeba stáhnout exportní šablony. Nastavení je v `export_presets.cfg` (předvolba *Windows*): jeden soubor `.exe`, bez testů, nástrojů a testovací kapitoly. Výsledek je ve složce `build/`, která není v Gitu.

Projekt nepotřebuje žádné další knihovny. Python je nutný jen pro nástroje ve složce `tools/`.

---

## 5. Funkce navíc nad rámec zadání

Schválil je vedoucí práce Ing. Knotek (2026-11-29); plán a pořadí v `PLAN_EXTRAS.md`. Drží pohromadě jako jedna smyčka, ne čtyři samostatné funkce: hráč sbírá krystaly → u kramáře je utratí za léčení a pilulky → Krystalový prach ukáže skryté krystaly a stimulant zkrátí cestu → víc krystalů. Pilulky ale stojí toxicitu a dojezd, takže je to rozhodnutí, ne bonus zdarma. Minibossové za výhru přidají krystaly navíc.

Pravidla, která platí pro všechno níže:
- Žádná místnost pilulku nevyžaduje (pilulky jen zkracují cestu nebo ukazují tajemství; `tools/level_check.py` je nesimuluje).
- Utrácení nesnižuje sbírku: statistiky a karta kapitoly počítají sebrané krystaly, peněženka je zvlášť.
- Smrt vynuluje všechno z pilulek (účinky, dojezd i toxicitu).
- Minibossové používají jen výbavu, kterou hráč v té kapitole má, a každý útok má varování aspoň 0,4 s.
- Okamžité smrti (bodáky, struska, pily, propast) zabíjejí dál hned jako v Celeste; 100 životů se týká jen zásahů.

### 5.1 Životy (100) a ukazatel zdraví
- **Místo 3 srdíček 100 životů (`player.gd`, třída `Player`):** konstanty `MAX_HEALTH` 100, `HIT_DAMAGE` 25 (běžný zásah: nepřítel, parní střela, parní tryska), silný útok bosse 35 (`MiniBoss.STRONG_DAMAGE`), lékárnička `HEALTH_PACK_HEAL` +40 (klávesa `[Q]` i sebraná ze země, nad maximum nepřidá). Čtyři běžné zásahy = smrt.
- **Ukazatel (`ui/hearts_ui.gd`):** pruh vlevo nahoře v mosazném rámečku, rysky po 25, po zásahu světlý kus pomalu dojede, při 25 a méně životech pulzuje. Pod ním pruh toxicity (viz pilulky).
- **Staré uložené hry** (maximum 3 srdíčka) se při načtení převedou na 100.
- **Test:** `test/test_combat_hp.tscn` (skript `test_combat_hp_runner.gd`; 4 zásahy = smrt, lékárnička nad maximum, převod starého savu).

### 5.2 Krystaly jako měna a krámky kramáře Kvida
- **Peněženka (`SaveManager.wallet()`):** krystaly k utracení = sebrané krystaly (velký krystal má hodnotu 5) minus utracené. Utracené krystaly se ukládají hned do `user://progress.json` (klíč `wallet.spent`). Utrácení **nemění sbírku**: statistiky kapitol, karta v menu i „Krystaly x / y“ počítají sebrané krystaly dál. Nová hra peněženku vynuluje. V pauze je řádek „K utracení: N“.
- **Kramář Kvido (`npc/kvido.tscn`, skript `npc/shopkeeper.gd`, třída `Shopkeeper`):** potulný obchodník s cylindrem a krosnou, stojí v každé kapitole u jednoho checkpointu (c1_b01, c2_d01, c3_d01, c4_b01, c5_c01, c6_c01, c7_d01). Nad hlavou má odznak `[X] Krám`. Při prvním oslovení řekne svou větu pro danou kapitolu, pak (a při každém dalším `[X]`) otevře krám. V ASCII plánech místností je to znak `$`.
- **Okno krámku (`ui/shop_window.gd`, třída `ShopWindow`):** postavené v kódu ve stylu hlavního menu (mosaz, patkové písmo). Ukazuje peněženku, zboží s cenou a popis. Nákup klikem nebo Enterem: předmět jde do batohu; bez dost krystalů nebo s plným batohem se nic nekoupí a okno napíše proč. Lékárničky prodá Kvido jen do 3 kusů v batohu (`ShopWindow.LIMITS`, počítají se i nalezené), aby bohatý hráč bosse jen nepřetankoval; řádek zboží na limitu zešedne. Hra během nákupu stojí, `[Esc]` / `[X]` / `[E]` / `[Tab]` krám zavře (pauza se tím neotevře).
- **Zboží a ceny:** lékárnička 3 krystaly, parní stimulant 4 (od c2), Krystalový prach 5 a Tlumič 4 (od c3), klíč 2 (všude: `Shopkeeper` ho přidá ke každému sortimentu); ceny v `ShopWindow.PRICES`, sortiment v props `$ stock` v `LEVEL_cN.md`. Klíč je pro hráče, kteří nenajdou schovaný létající klíč u zamčeného krystalu (15 zámků v kapitolách 1–7, každý má svůj klíč ve stejné místnosti mimo hlavní cestu).
- **Ekonomika:** všech 79 krystalů (c1 7, c2–c7 po 12, velké se počítají zvlášť) leží na odbočkách, hlavní cesta žádný nedá. Hráč, který jde jen po hlavní cestě, má tedy jen odměny za minibosse (5 za každého). U Kvida má postupně: c1 0, c2 10, c3 10 (po kanonýrovi 15), c4 15, c5 20, c6 25, c7 30 (po Stínu 35). Před Správcem reaktoru je to 35 krystalů = 11 lékárniček, požadavek plánu (aspoň 1–2) je splněný s velkou rezervou; proto limit 3 lékárničky z krámu v batohu. Hráč, který sebere všechno, má 79 + 35 = 114, se sedmi velkými krystaly (po 5) 149. Kromě krámu jsou v kapitolách lékárničky i zdarma (8 na zemi v místnostech + v truhlách).
- **Test:** `test/test_shop.gd` (peněženka, Kvido v každé kapitole, dialog → krám, nákup, nedostatek krystalů, limit 3 lékárniček, plný batoh, Esc).

### 5.3 Pilulky a toxicita
- **Předměty (`mechanics/item_data.gd`, 1 × 1):** **Parní stimulant** `[R]`, **Krystalový prach** `[V]` (psychedelikum) a **Tlumič** `[T]`. Stačí je mít v batohu, jako lékárničku; použít je jde i dvojklikem v okně batohu. Získají se v krámku a po jednom kusu v první truhle c5 (stimulant) a c6 (prach). Žádná místnost pilulku nevyžaduje.
- **Stimulant:** 10 s běh ×1,4, s gravitační cívkou navíc druhý dash ve vzduchu. Pak 10 s **dojezd**: běh ×0,7 a jen polovina staminy na lezení. Nový stimulant dojezd přeruší.
- **Krystalový prach:** 8 s falešné zdi zprůhlední (`FakeWall.set_vision`), krystaly se kreslí nad zdmi se září a neodhalené skryté krystaly jako obrys (`CollectibleCrystal.set_vision`); kolem hráče obíhá fialová šipka k nejbližšímu nesebranému krystalu v kapitole (`ui/crystal_compass.gd`).
- **Tlumič:** 8 s bereš poloviční zásahy (25 → 12, silný útok bosse 35 → 17), ale běžíš pomaleji (×0,75; se stimulantem se násobí). Stamina beze změny, bez dojezdu. Okamžité smrti (bodce, struska, propast, oblouky) ani poškození z toxicity nezmírní. Zásah s tlumičem blikne tyrkysově. Kvido ho prodává od c3 za 4 krystaly.
- **Toxicita 0–100 (`player.gd`):** stimulant +30, prach +35, tlumič +25. Neklesá, dokud trvá účinek a ještě 10 s potom, pak klesá 4 za sekundu. Nad 50 každé 2 s ubere `ceil((toxicita − 50) / 2)` životů (bez odhození a bez neviditelnosti), na 100 hráč hned umře. Smrt vynuluje účinky, dojezd i toxicitu.
- **HUD a obraz:** pod ukazatelem zdraví pruh toxicity (zelená → fialová, ryska na 50, nad 50 bliká), vpravo zbývající čas účinků a dojezdu. Filtr obrazovky (shader nad světem, pod HUD): stimulant oranžový okraj, prach fialový posun barev a vlnění, tlumič tyrkysový okraj, dojezd šedší obraz.
- **Stupně toxicity (`Player.tox_stage`):** účinky se sčítají, takže toxicita není jen trest. Od 25 *Rozjetý*: výdrž na zdi ubývá o 40 % pomaleji, ale drony a věže míří o 40 % rychleji. Nad 50 *Otrávený*: ubývá zdraví, zato zpevní přeludy. Od 75 *Na hraně*: běh ×1,2. Stupně mají na ukazateli rysky a název je vedle účinků.
- **Přeludy (`mechanics/mirage.gd`, znak `Ř`):** plošiny z krystalového prachu na kratší cestě ke krystalu v `c4_b05b`, `c5_b05b`, `c6_b05b` a `c7_b03`. Čistý hráč je nevidí, od 25 vidí obrys, nad 50 se na ně dá stoupnout. Místnosti jdou projít i bez nich. V kapitole 5 je naznačí Kvido.
- **Kombinace (`Player.active_combos`):** dvě různé pilulky najednou dají nový účinek, dokud obě působí. Stimulant + prach = *Pomalý tep* (`BeatClock` běží na polovinu: lisy, pily, bloky, pára, vítr i posuvné kotvy). Prach + tlumič = *Duch* (drony a věže hráče nevidí, postava zprůhlední). Stimulant + tlumič = *Parní píst* (odraz od nepřítele ×1,4 a zásah neodhodí). Cenou je součet toxicity, který je vždy nad 50. Hra je nevysvětluje, první naznačí Kvido v kapitole 4 a zbytek hráč objeví sám; název kombinace se ukáže nad postavou a v HUD.
- **Následky (`Global.pill_count`, ukládá se se statistikami):** od 5 spolknutých pilulek má Kvido novou větu a za každou pilulku chce o krystal víc (`ShopWindow.price_of`). V epilogu Nela pozná hráče bez jediné pilulky i toho, kdo jich spolkl 12 a víc. Brann reaguje na počet zabitých stráží (do 20, od 80). Počet pilulek je i v závěrečném souhrnu. Věty vybírá `consequences()` v `ui/epilogue.gd`, test je v `test/test_ending.gd`.
- **Test:** `test/test_pills.gd` (rychlost a stamina, držení a pokles toxicity, poškození, smrt na 100 a vynulování, stupně a přelud, kombinace, dash navíc, falešné zdi, krystaly, šipka, sortiment).

### 5.4 Minibossové
- **Společný základ (`enemies/mini_boss.gd`, třída `MiniBoss`):** životy, ukazatel nahoře uprostřed (`ui/boss_bar.gd`, třída `BossBar`, stejný jako u Správce reaktoru), uzamčení arény a odměna. Aréna = část místnosti mezi branami `|` (třída `Gate` s `arena`): brány jsou otevřené, a když hráč vejde mezi ně, zavřou se a ukáže se ukazatel. Porážka se uloží jako příznak `boss_<id>` do `user://progress.json`, brány se otevřou a do peněženky přibude 5 krystalů (`SaveManager.reward`, sbírka se nemění). Poražený boss se při dalším načtení kapitoly neobjeví. Když hráč umře, `room_reset` postaví bosse znovu s plnými životy a ten brány otevře (hráč se objeví u vchodu).
- **Kapitola 1: Kapitán hlídky (`enemies/guard_captain.gd`, ASCII znak `9`, místnost c1_c04):** velký hodinový strážný s mosazným štítem vepředu, 16 životů (8 ran hasákem). Útoky: **výpad** přes arénu (0,6 s natahuje klíček a svítí oranžově, pak se řítí až do zdi; zásah 35) a **rána štítem** (zvedne štít nad hlavu, pak pošle po podlaze dvě rázové vlny do stran). Štít odrazí ránu zepředu; zranit ho jde **zezadu** (přeskočit a praštit do zad) nebo když je po nárazu do zdi **omráčený** (1,6 s, pak i zepředu a dupnutím, nejvýš 6 poškození). Od půlky životů je o 30 % rychlejší. Brann před arénou hráči poradí, jak na něj.
- **Kapitola 2: Matka dronů (`enemies/drone_mother.gd`, ASCII znak `0`, loď kostela c2_c01):** velký létající dron pod klenbou, 16 životů. Každý druhý cyklus vypustí dva malé drony, pak se zamkne (rudý paprsek) a vyrazí na místo, kde hráč stál (zásah 35). Když narazí do zdi, podlahy, galerie nebo brány, spadne omráčená na zem a 1,5 s ji jde mlátit hasákem i dupnout (nejvýš 6 poškození). Pak se 0,4 s zvedá neškodně (oko ještě šedé), aby hráč stihl odstoupit. Jinak ji chrání pancíř. Malé drony zmizí s ní.
- **Kapitola 3: Věžní kanonýr (`enemies/tower_gunner.gd`, ASCII znak `(`, nádvoří citadely c3_d01):** parní dělo na kolejnici pod stropem, 16 životů. Jezdí za hráčem, 0,6 s míří (oranžový paprsek) a vystřelí salvu 3 střel (od půlky 5). Pak 2,2 s přebíjí s otevřeným tyrkysovým kotlem: z pružin nebo z mosazné římsy se k němu hráč dostane a praští ho hasákem (nejvýš 6). Ventily v podlaze bafají do rytmu `BeatClock`. Kvido prodává hned před arénou.
- **Kapitola 4: Lanovková hlídka (`enemies/cable_patrol.gd`, ASCII znak `)`, sedlo c4_c07):** pancéřovaná gondola s dělem na laně nad sedlem, 16 životů. Jezdí sem a tam, cestou shazuje kameny (poklop předem zabliká) a na konci jízdy vystřelí salvu 3 střel. Každou druhou jízdu, tedy při každém dojezdu ke sloupu, zakotví 2,5 s (tyrkysová pára; salvu střílí jen na levém konci): skok ze sloupu na střechu ubere 4, hasák 2, nejvýš 8 za zakotvení. Horský vítr nad sedlem mění směr s každou jízdou. Úvodní text před arénou radí, jak na ni. Brány arény sahají až k hornímu okraji otevřené místnosti, takže jejich kolize pokrývá i volný pás nad ní.
- **Kapitola 5: Struskový golem (`enemies/slag_golem.gd`, ASCII znak `s`, stavidlová galerie c5_d01):** rozžhavený golem, 16 životů. Hází hroudy strusky obloukem (`enemies/slag_blob.gd`) a každý třetí útok udeří pěstmi do země: struska zaplaví podlahu arény o 24 px (zabíjí hned jako každá struska) a asi 3 s drží. Přečkat se dá na kamenných římsách: golem se zastaví dlaždici před jejich bokem (`WALL_GAP`), takže jeho žhavá hlava nedosáhne ani na hráče na samém kraji římsy. Pak golem 2,5 s chladne (šedý, neškodný): dash skrz něj ubere 4, hasák 2, nejvýš 8 za jedno vychladnutí. Rozžhavený rány nevnímá a dotyk pálí.
- **Kapitola 6: Krystalový červ (`enemies/crystal_worm.gd`, ASCII znak `;`, galerie c6_d01):** žije pod podlahou arény, 16 životů. Výpad: 0,8 s praská podlaha, pak se vymrští obloukem přes hráče (zásah 35) a zaryje se o kus dál. Hlava 1,8 s trčí ze země a jde ji zranit hasákem, dashem, hákem i dupnutím (nejvýš 6). Každý třetí útok podlaha arény zasvítí a vyrostou z ní krystalové bodce (zásah 25): uhnout se dá na pilíř nebo hákem na kotvy.
- **Kapitola 7: Stín (`enemies/shadow_echo.gd`, ASCII znak `{`, galerie u brány do jádra c7_d01):** anomální ozvěna hráče, 3 životy. O 1,2 s později přesně opakuje hráčovu cestu (na posledním životě 0,9 s), dotyk zraní, útoky hráče jím projdou. Zranit ho jde jen tesla obloukem: když hráč proběhne obloukem, dokud je vypnutý, stín tam dorazí o 1,2 s později, kdy už oblouk nejspíš svítí. Tři zásahy a zmizí. Oba oblouky v aréně sahají od podlahy jen do poloviny výšky (běh 4 cívek), takže zapnutý oblouk jde přeskočit skokem s dvojskokem; stín pak skočí taky a zásah nedostane. Kvido prodává hned před arénou; Správce reaktoru zůstává finálním bossem kapitoly.
- **Test:** `test/test_mini_bosses.gd` (brány, okno zranitelnosti, reset po smrti, porážka, příznak, odměna, nové načtení) a `test/test_mini_bosses_fight.gd` (skutečný souboj jen přes ovládání hráče).

---

## 6. Testování

### 6.1 Automatické testy

Složka `test/` obsahuje 46 testovacích skriptů, které se spouštějí bez okna hry:

```
godot --headless --path . res://test/<název>.tscn
godot --headless --path . -s res://test/<název>.gd
```

První tvar platí pro testy, které mají vlastní scénu, druhý pro ostatní.

| Oblast | Testy |
|---|---|
| Pohyb a lezení | `test_wall_grab`, `test_elements`, `test_player_anims` |
| Souboj a nepřátelé | `test_combat_hp`, `test_hook_damage`, `test_enemies`, `test_boss`, `test_mini_bosses`, `test_mini_bosses_fight` |
| Pasti a klíče | `test_hazards`, `test_celeste_key_hazards` |
| Místnosti a průchod kampaní | `test_chapter_rooms`, `test_room_seams`, `test_story_chapters`, `test_e2e_progression`, `test_tutorial`, `test_loops`, `test_room_log` |
| Krystaly, inventář, krám, pilulky | `test_crystals_secrets`, `test_inventory_chest`, `test_shop`, `test_pills` |
| Důlní vozíky v kapitole 6 (bot je projede vstupy hráče) | `test_c6_carts` |
| Konec hry: ventil, epilog, titulky, souhrn | `test_ending` |
| Velké krystaly: vchody, vzkazy, záznam, průchod lisy a větrem | `test_big_crystals` |
| Ovladač: pohyb, míření, okna, menu, texty | `test_gamepad` |
| Dialogy, menu, zvuk, cheaty | `test_dialogue_npc`, `test_main_menu`, `test_audio`, `test_cheats` |
| Ukládání a statistiky | `test_save_pause`, `test_save_continue`, `test_stage_clear_stats` |

`test_mini_bosses_fight` hraje souboje jen stisky kláves jako hráč. 5. 12. 2026 porazil všech sedm minibossů ve všech 21 pokusech v obou režimech lezení.

### 6.2 Nalezené a opravené chyby

| Chyba | Příčina | Oprava |
|---|---|---|
| Kapitola 5 nešla dohrát | smrtící okraj strusky zasahoval do východu nad šachtou | hloubka strusky nad hladinou zrušena |
| Lanovková hlídka nešla porazit | počítaly se dojezdy na oba konce, takže u sloupu nikdy nezakotvila | kotví při každém dojezdu ke sloupu |
| Kapitána hlídky nešlo přeskočit | hráč pod plošinou narazil hlavou | plošiny o dlaždici výš |
| Matka dronů zraňovala hned po omráčení | začátek vzletu už byl nebezpečný | 0,4 s neškodného vzletu |
| Struskový golem pálil hráče na římse | zastavil se těsně u ní | zastaví dlaždici před ní |
| Zapnutý oblouk v aréně Stínu nešel přeskočit | paprsek byl příliš vysoký | oblouky zkráceny |
| Ikona háku se ve Windows 10 nezobrazila | písmo nemá použitý znak | nahrazena kotvou |
| Po Pokračovat chyběl v závěrečném souhrnu čas a kapitoly | ukládaly se jen smrti a zabití | ukládají se všechny statistiky |
| Závěrečný souhrn přetékal z obrazovky | rozložení počítalo se třemi úrovněmi, řádků je devět | menší rozestupy, výšku hlídá test |

### 6.3 Testování s hráči

**DOPLNIT.** Zadání vyžaduje nejméně 3 testery. Každý projde stejný seznam a zapíše výsledek.

Testovací verze hry k tomu sama zapisuje průchod do souboru `prubeh_hry.csv` vedle hry (`mechanics/room_log.gd`): za každý pobyt v místnosti čas, počet sekund, počet smrtí a dlaždice, na kterých hráč zemřel. Osobní údaje v něm nejsou. Je z něj vidět, kde se hráči zasekli.

| | Tester 1 | Tester 2 | Tester 3 |
|---|---|---|---|
| Jméno, zkušenost s plošinovkami | | | |
| Datum, verze hry, počítač | | | |
| Kam došel a za jak dlouho | | | |
| Pohyb: skok, lezení, dash, hák, gravitace | | | |
| Souboje a nepřátelé | | | |
| Pasti: jsou čitelné a férové? | | | |
| Dialogy a srozumitelnost příběhu | | | |
| Předměty, batoh a krám | | | |
| Uložení, vypnutí hry, Pokračovat | | | |
| Menu, nastavení a HUD | | | |
| Dokončení hry a závěrečná obrazovka | | | |

| Č. | Nalezená chyba nebo poznatek | Tester | Místnost | Řešení |
|---|---|---|---|---|
| 1 | | | | |

---

## 7. Závěr

Výsledkem je hratelná 2D plošinovka s prologem, sedmi kapitolami, sedmi minibossy a závěrečným bossem. Obsahuje mechaniky požadované zadáním a navíc ekonomiku krystalů, pilulky s toxicitou a minibosse. Nejvíc práce si vyžádalo spojení mnoha pohybových schopností tak, aby každá místnost zůstala průchodná; to vyřešil vlastní nástroj na kontrolu úrovní.

**Známá omezení:**

- část grafiky je dočasná a kreslená kódem,
- některá gravitační pole v kapitole 7 jde obejít šplháním po zdi.

**Možná rozšíření:** třetí fáze Správce (útěk před struskou).

**DOPLNIT:** vlastní zhodnocení autora a poznatky z testování.

---

## 8. Zdroje

Citace podle ČSN ISO 690. **DOPLNIT** data citování u položek, kde chybí, a další použité návody.

### 8.1 Software a dokumentace

1. GODOT ENGINE. *Godot Engine 4.6 documentation* [online]. [cit. DOPLNIT]. Dostupné z: https://docs.godotengine.org/
2. EXTREMELY OK GAMES. *Celeste* [počítačová hra]. 2018. Inspirace pro pohyb, místnosti a sběratelské předměty.

### 8.2 Zvuk a hudba (licence CC0)

3. JUHANI JUNKALA. *4 Chiptunes (Adventure)* [online]. OpenGameArt.org [cit. 2026-12-01]. Dostupné z: https://opengameart.org/content/4-chiptunes-adventure
4. JUHANI JUNKALA. *5 Chiptunes (Action)* [online]. OpenGameArt.org [cit. 2026-12-01]. Dostupné z: https://opengameart.org/content/5-chiptunes-action
5. JUHANI JUNKALA. *JRPG Pack 1 Exploration* [online]. OpenGameArt.org [cit. 2026-12-01]. Dostupné z: https://opengameart.org/content/jrpg-pack-1-exploration
6. KENNEY. *Impact Sounds, Interface Sounds, Sci-fi Sounds, RPG Audio, Digital Audio, Music Jingles* [online]. [cit. 2026-12-01]. Dostupné z: https://kenney.nl/assets

Přiřazení jednotlivých souborů je v `assets/audio/SOURCES.md`.

### 8.3 Grafika třetích stran

7. KENNEY. *Pixel Platformer (1.2)* [online]. 2023. Licence CC0. Dostupné z: https://www.kenney.nl. Použito jen v prvním prototypu, v kampani není.

### 8.4 Použití umělé inteligence

Při práci byl použit nástroj Claude Code (Anthropic, https://claude.com/claude-code). Pomáhal s programováním, návrhem a stavbou místností, skripty pro generování grafiky, automatickými testy a s textem této dokumentace. Zadání, rozhodnutí o podobě hry, původní animace hlavní postavy a zkoušení hry jsou práce autora.

**DOPLNIT:** autor rozsah zkontroluje a upraví citaci do tvaru, který vyžaduje vnitřní směrnice školy čj. 025/ORG/2023.
