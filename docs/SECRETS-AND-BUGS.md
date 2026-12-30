# Secrets and bugs

*Everything on this page has been checked by running the game, except where noted.*

## The bonus pays ten times more

When you win you see the time left and **\* 1000**. In fact each second is worth **10,000 points** and each tenth 1,000. In our race 47.0 seconds were left and the score went from 447,000 to 917,000.

The game adds the seconds to the tens of thousands (`suma_el_tiempo`, 0x972C).

## And sometimes it keeps ten thousand

In that same sum, the game forgets to carry from one figure to the next. With 5,580 points and 57.9 seconds it should give 584,580, and it gives **574,580**. It happens when the tenths push the tens of thousands up.

## TOP never finds out

The record at the top is compared while you drive, not when the bonus is added. You can be first in the table with 917,000 points, and TOP will still say 447,000 in the next race.

## "Your lap time" is all four

The final screen says **YOUR LAP TIME**. It is the time of **the four laps together**: 780.5 in ours. The record to beat, 640.0, is also for the whole race.

![the final screen](imagenes/felicidades.gif)

## Too much time is a bad thing

The clock only has two figures for the seconds. If you pass a checkpoint with 50 left and are given 57, you do not get 107: you get **7**. We saw it by setting 50 seconds in the memory. In real play you never arrive with that many.

## IMANOK

When the car spins you see its side, with the name **KONAMI**. For the other side the game uses the same drawing flipped, and then it reads **IMANOK**.

![the spin](imagenes/choque.png)

## Sizes nobody sees

The rivals are drawn in eleven sizes, but the game picks them **two by two**. The second, sixth and eighth never appear. That is why the cars shrink in jumps and, far away, twice as fast as the boards (`pinta_rival`, 0x3CD2).

![the rivals](imagenes/rival_en.png)

## The lap starts before the line

The lap time is reset **some 35 stretches before** the gate: when the game loads the data for the start of the track, not when you get there. Flat out, it already shows about three seconds as you cross the line.

## The text that is not a text

In the middle of the program you can read `WIXUHTUHSTG`. It looks like a password, and it is **the eleven time extensions**: 57, 49, 58, 55, 48, 54, 55, 48, 53, 54 and 47 seconds. The number 57, the way the game stores it, is the same byte as the letter W.

We have found no hidden messages, passwords or cheats: the program does not compare what you type with any word.

## Why it hangs on some MSX machines

The game prepares each picture in the last 4 KB of memory. The very last byte, 0xFFFF, is not ordinary memory on MSX machines whose RAM sits in an expanded slot: it decides which memory is visible. **The game writes to it** when it draws the grass at the edge.

*That it writes there has been checked. That this is why it fails on those machines follows from how they work; we have not tried it.* One of the copies in circulation carries precisely that fix: it changes three instructions so that nothing is written to that address.

## Leftovers

- **The labels TOP, SCORE, TIME, LAP and SPEED** are written twice. The ones you see are the others.
- **A list of 72 keys** that nothing reads.
- **Loose bits of program**: a clearing routine nobody calls, another that worked out the steering from the speed, and two halves of repeated routines.

## The other copies

| | |
|---|---|
| The English tape and the Spanish one by ERBE | the same program, byte for byte |
| The .cas copy with the fix | 14 bytes differ: those for 0xFFFF |
| G.P. Endurance, on Hit Parade MSX 16 and Super MSX 22 | the same Italian reissue: another title, texts in Italian, no authors' names, and seven of the ten records signed MIC |
| Kids Drive, on C16-MSX 33 | its data is transformed: we could not compare it |
