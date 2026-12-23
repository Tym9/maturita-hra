# LEVEL vrstvy: zkušební místnost se dvěma vrstvami

Zkouška mechaniky z PLAN_EXTRAS §7, mimo kampaň. Spustit: otevřít `levels/test_chapter/vrstvy.tscn` a F6. Až ji Matěj schválí, místnost se přesune do `LEVEL_c3.md` na (13,-15).

- První blok = popředí, ` ```back ` = pozadí (stejný rozměr). **Stejný znak ve stejné buňce obou mřížek = společné** (platí pořád), jinak patří jen té jedné vrstvě.
- `/` = oblouk, každý dotyk přepne vrstvu.

```layout
chapter res://levels/test_chapter/vrstvy.tscn
c3_e01 0 0
```

### c3_e01 — first arch
```
   01234567890123456789
10 ####################
 9 .qqqqqq./...&&qqqqq#
 8 .qoqqqq./...&&qoqqq#
 7 .qq&&q#####.&&qqqqq#
 6 ##qqqqq.....&&qqqqq#
 5 #qqqqqq.....&&qqqqq#
 4 #qoqqqq.....&&qoqqq#
 3 #qqqqqq.....&&qqqqq#
 2 #qqqqqq.....&&q/qqq#
 1 #lqqqqq.....&&q/q@l#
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
 4 #qoqqBB...........q#
 3 #qqqqBB....BB.....q#
 2 #qqqqBB......../..q#
 1 #lqqqBB......../.@l#
 0 ####################
```
- In from the right. The brick wall (cols 12-13) closes the front layer: touch the arch (col 15), the wall fades and the brass step (cols 11-12, h3) of the background becomes solid. Two jumps, step and ledge (h7).
- On the ledge the brass wall (cols 5-6) closes the background: the second arch (col 8) brings you back to the front, the brick step (cols 3-4) leads to the exit on the left.
- No hazards. Falling is safe everywhere (wall climb back up).
