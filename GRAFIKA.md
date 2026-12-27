SEZNAM GRAFIKY – PPJ 2D (steampunk/fantasy, styl Celeste)
Měřítko: obrazovka 320×180 px, dlaždice 16×16 px, postava v hře ~16×24 px (hitbox 14×18).
Barvy: smrtící = červená/oranžová, pomocné = tyrkysová/mosazná. Animace = počet snímků v závorce (doporučení).
[MÁ] = už existuje grafika (často jen placeholder), [KÓD] = teď kreslené kódem/tvary, [CHYBÍ] = nic.

==================================================
1. HRÁČ (Robin, z odboje)
==================================================
(hra čte listy z assets/player/, snímky 32×32 ve stylu Celeste z tools/create_player_art.py; originály z Aseprite v assets/aseprite/ zůstávají jako předloha)
[MÁ]    stání / idle (3)                – assets/aseprite/postava.png (snímky 128×128)
[MÁ]    chůze / běh (8)                 – chuze.png
[MÁ]    skok (9)                        – SKOK.png
[MÁ]    lezení po zdi (4)               – lezeni.png
[CHYBÍ] pád (2–3)                       – vlastní snímek z tools/create_player_anims.py Matěj zamítl, padá se se skokem
[CHYBÍ] skluz po zdi (2)
[KÓD]   držení na zdi bez pohybu (1)    – zed.png  (vyčerpání staminy zatím bez vlastní animace)
[CHYBÍ] dvojskok (3–4)
[KÓD]   přikrčení (2)                   – skrceni.png (plazení zatím ne)
[KÓD]   dash (1) + fialové stíny v kódu – dash.png (snímek chůze nakloněný dopředu)
[KÓD]   útok hasákem (3)                – hasak.png
[KÓD]   vrták (3, závit se točí)        – vrtak.png
[KÓD]   hák: výstřel (1), přitahování (1) – hak.png
[KÓD]   zásah / zranění (1)             – zasah.png
[CHYBÍ] smrt (4–6) + objevení po respawnu (3–4)
[CHYBÍ] klouzání anomální zdí (1–2)
[CHYBÍ] dopad / přistání (2)
[CHYBÍ] mluvení s NPC (volitelné)
(otočení gravitace = stejné snímky převrácené)

==================================================
2. ZBRANĚ A VYBAVENÍ (ikony do batohu, 1 buňka = 16 px)
==================================================
[MÁ] Hasák (wrench)            1×2 buňky = 16×32
[MÁ] Přitahovací hák           2×1 = 32×16
[MÁ] Gravitační cívka (dash)   2×2 = 32×32
[MÁ] Důlní vrták               2×1 = 32×16
[MÁ] Klíč                      1×2 = 16×32
[MÁ] Lékárnička                1×1 = 16×16
[MÁ] Gravitační krystal        1×1 = 16×16
[MÁ] Éterický krystal          1×1 = 16×16
[CHYBÍ] Hák ve hře: hlava háku + lano (tile 1×4 px opakovatelný)
[MÁ]   Zaměřovač háku (kurzor myši)

==================================================
3. SBĚRATELNÉ PŘEDMĚTY VE SVĚTĚ
==================================================
[MÁ] Krystal NORMAL (levitace 4–6, třpyt)
[MÁ] Krystal WINGED (s křídly, mávání 4, odlet)
[MÁ] Krystal HIDDEN (schovaný / odhalený)
[MÁ] Krystal GRAND (velký, srdce kapitoly)
[MÁ] Krystal „duch“ (už sebraný, průhledný)
[MÁ] Lékárnička ve světě
[MÁ] Celeste klíč (levitace) + Klíčový blok (zamčený / otevírání)
[MÁ] Truhla (zavřená / otevřená) + výzva „E“
[KÓD] Cíl úrovně (zlatý portál / brána)

==================================================
4. NEPŘÁTELÉ
==================================================
[MÁ]    Strážce (patrol_guard): chůze (3 – patrol_0..2), klíček na zádech se točí v kódu, [CHYBÍ] zásah, smrt
[MÁ]    Střelec / turret (shooter.png 48×24): [CHYBÍ] míření (laser), výstřel, zničení
[MÁ]    Parní střela (steam_bullet.png 12×12)
[MÁ]    Dron (drone_0..2): hlídka; [CHYBÍ] zaměření (rudé oko), nálet, omráčení (hvězdičky), smrt
[MÁ]    Tlaková mina (mine.png 32×32): klid, nafukování (3), rozžhavená; [KÓD] výbuch
[MÁ]    Jeskynní plazivec (crawler.png 16×10): lezení (2); [CHYBÍ] smrt
[MÁ]    Anomální ozvěna a Stín (c7): zaznamenané snímky hráče, fialové se svítícím obrysem
[MÁ]    Minibossové a Správce reaktoru (assets/bosses, tools/create_boss_assets.py): archy dílů, které
        kód skládá podle stavu – Kapitán, Matka dronů, Kanonýr, Lanovková hlídka, Golem, Červ, Správce
        (fáze 1 mosaz, fáze 2 fialová), hrouda strusky a kámen, pára a jiskry

==================================================
5. POSTAVY (NPC) – sprite (idle 2–4) + portrét do dialogu (32×32 nebo větší)
==================================================
[MÁ] Otis       – starý mentor, mechanik
[MÁ] Mira       – velitelka odboje v Základně
[MÁ] Brann      – odboj, Základna
[MÁ] Elda       – Smallville
[MÁ] Tobi       – kluk ze Smallville
[MÁ] Rusty      – horník v dolech
[MÁ] Vesper     – inženýrka odboje (i portrét pro vysílačku)
[MÁ] Hron       – dělník z kantýny v Parním městě
[KÓD]            Obecné NPC (npc_base)
(sprite 2 × 24×24 ve stylu Celeste jako hráč, nádech a výdech, a plochý portrét 32×32; i Kvido a Nela; tools/create_npc_assets.py)

==================================================
6. PASTI A PŘEKÁŽKY (stavy v závorce)
==================================================
[MÁ]  Bodáky 16×16 (hazards/spikes.png, 4 varianty) – nahoru / dolů / doleva / doprava
[MÁ] Parní tryska (klid, syčení – varování, výtrysk páry 4 dlaždice vysoký)
[MÁ]  Drolící mříž / shnilé prkno 32×16 (hazards/crumble.png) (klid, třes, zřícení, návrat)
[MÁ] Lis / píst (těleso 32×16, tyč, hlava; rudé varovné světlo, úder)
[MÁ] Ozubená pila + kolejnice
[MÁ] Teslova cívka ×2 (props/tesla_coil.png: klid, 2× rozzáření, 2× výboj); [KÓD] výboj po celých pixelech, 15 snímků/s, při varování se tečkuje dráha
[MÁ] Padající kámen (visí, prach + třes, pád, rozpad)
[MÁ] Roztavená struska (hladina animovaná, bubliny, stoupání)
[MÁ]  Nestabilní krystalové bodce (hazards/crystal_spikes.png, crystal_seeds.png) (prasklina, žhnoucí prasklina, vysunuté bodce)
[MÁ] Pružina (klid, stlačená, šikmá varianta)
[MÁ] Dash střep (plný, vypotřebovaný – tlumený, dorůstání)
[MÁ] Dopravní pás (levý konec, střed, pravý konec; animované šipky)
[MÁ] Důlní vozík + kolejnice (jízda, náraz)
[MÁ] Kotva háku (pevná, pohyblivá, lámavá s prasklinami)
[KÓD] Vrtatelná skála (popraskaná dlaždice) + úlomky
[KÓD] Měch (klid, nafukování) + proudnice větru
[KÓD] Horský vítr (sněhové proudnice, varování = první vločky)
[MÁ]  Rytmické bloky A / B (hazards/clock_block.png, clock_gear.png) (pevný, duch)
[KÓD] Gravitační anomálie (pole, třpyt)
[KÓD] Anomální zeď (hvězdné pole)
[KÓD] Tlumicí pole (šedé pole + přeškrtnutá ikona)
[KÓD] Brána (zavřená / otevřená) + spínač (vypnutý / zapnutý)
[—]   Falešná zeď = stejná dlaždice jako okolí (nic nového)

==================================================
7. DLAŽDICE 16×16 (assets/placeholder/room_tiles.png, 8 sloupců × 3 řádky)
==================================================
Pevné (s kolizí):
[MÁ] #  kámen
[MÁ] B  mosaz (potrubí, stroje, lávky)
[MÁ] W  prkna
[MÁ] Z  rezavý plech
[MÁ] R  střešní šindel
[MÁ] %  zem s krystalovou nákazou
[MÁ] _  hlína se suchou trávou
[MÁ] &  cihly
[MÁ] J  horská skála
[MÁ] J* horská skála se sněhem navrchu (automaticky na horní hraně)
Zadní stěny (bez kolize):
[MÁ] w  dřevěná stěna
[MÁ] z  plechová stěna
[MÁ] o  rozsvícené okno
[MÁ] b  zatlučené okno
[MÁ] d  dveře
[MÁ] t  plachta odboje
[MÁ] q  cihlová zeď
[MÁ] k  tmavá skála (jeskyně)
Ve hře se kreslí textury z assets/blocks/blocks.png (tools/make_room_tiles.py): 16 materiálů, každý
jako navazující vzor 5×5 dlaždic v 16 verzích podle volných stran. room_tiles.png je jen pro editor.
Stejné textury mají plošiny v prologu a starých levelech 1–3, vrtatelná skála a okraje sousedních místností.

==================================================
8. POZADÍ (320×180 na obrazovku, vodorovně navazující, ideálně 3–4 vrstvy paralaxy)
==================================================
Obrázky assets/backgrounds (tools/create_backgrounds.py), vrstvy obloha / dálka / střed / popředí, 640 px široké.
[MÁ] Prolog / Povrch – západ slunce, štíty, jehličnaté lesy, vesnička, vzducholoď
[MÁ] Kap. 1 Základna odboje – plechové chatrče se světýlky a anténami, za nimi rypadla, těžní věže, komíny;
     při náletu navíc žár a dým
[MÁ] Kap. 2 Smallville – prázdné chalupy, kostel, větrné mlýny, krystalové jehly, polámaný plot
[MÁ] Kap. 3 Parní město – továrny, mosazné kopule, komíny s kouřem, hodinová věž, vzducholoď, žlutý smog
[MÁ] Kap. 4 Severní stěna – zasněžené štíty, lanovka, sídlo ve skále, moře mraků, výš polární záře
Uvnitř hory 2 vrstvy (stěna / konstrukce před ní), 480×352 px, navazují oběma směry:
[MÁ] Kap. 5 Slévárna – zdivo, pece, potrubí, ozubená kola, řetězy
[MÁ] Kap. 6 Krystalové doly – vrstvy sloje, ústí štol, výdřeva, shluky krystalů
[MÁ] Kap. 7 Komplex a boss aréna – ocelové pláty, trubice s anomálií, průzory do jádra
[KÓD] Staré levely 1–3 (mimo kampaň)

==================================================
9. DEKORACE (bez kolize, stojí na zemi)
==================================================
[MÁ] Lucerna / plynová lampa
[MÁ] Korouhev odboje (tyrkysová)
[MÁ] Anténa
[MÁ] Suchý / větrem ohnutý strom
[MÁ] Krystal nákazy (fialový)
[KÓD] Korporátní stožár s reflektorem
[MÁ] Oheň / kamna
[KÓD] Korporátní prapor (rudý)

==================================================
10. UI
==================================================
[MÁ] Hlavní menu: pozadí, logo hry, tlačítka (normál / najetí / stisk)
[MÁ] HUD: srdíčka (plné, prázdné, animace ztráty), počítadlo krystalů s ikonou
[MÁ] Hotbar vybavení (sloty)
[MÁ] Batoh: okno + buňka mřížky 16×16 (prázdná / obsazená / zvýrazněná)
[MÁ] Okno truhly
[KÓD] Dialogové okno: rámeček, jmenovka, rámeček portrétu, šipka „pokračovat“
[MÁ] Pauza menu
[MÁ] Obrazovka konce kapitoly (statistiky) + závěrečný souhrn
[CHYBÍ] Titulní karta kapitoly / sekce
[KÓD] Výzva k interakci (klávesa E)
[CHYBÍ] Ikona ukládání (checkpoint)

==================================================
11. EFEKTY
==================================================
[KÓD] Seknutí hasákem (oblouk)
[CHYBÍ] Stopa / ozvěny při dashi
[CHYBÍ] Prach při rozběhu a dopadu, obláček dvojskoku, jiskry při skluzu po zdi
[KÓD] Záblesk zásahu nepřítele / hráče
[KÓD] Třpyt krystalu + efekt sebrání
[KÓD] Pára, kouř, výbuch miny, omráčení dronu
[KÓD] Smrt hráče (rozpad) + zatmění + respawn
