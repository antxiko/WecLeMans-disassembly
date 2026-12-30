# Under the hood

| | |
|---|---|
| Bytes explained | 51,807, all of them |
| Code | 14,463 |
| Data | 37,344 |
| Instructions | 8,585 |
| Commented | 3,582 (41.7%) |

Of the comments, about 1,280 are written by hand. Almost a thousand are the same explanation repeated along strips of identical instructions, with the line or column they deal with. The rest are filled in by a program with the name of the variable or routine.

## How it loads

The tape holds a small BASIC program and three files. The game lives in memory from address **0**, where the MSX system normally is: that is why each file starts with a loader that looks for the RAM, copies its part and puts things back. The third one does not return: it covers BASIC and starts the game.

| File | Goes to |
|---|---|
| 1 | 0x0000-0x3FFF |
| 2 | 0x4000-0x7FFF |
| 3 | 0x8000-0xC7FF |

With the BIOS covered, the game **uses nothing from it**: it brings its own screen, keyboard and sound routines.

## Memory during the race

| | |
|---|---|
| 0x0000 | program and drawings |
| 0xE100 | letters, mountains and perspective tables |
| 0xEA00 | the 24 rivals, tucked **into the gaps** left by the rows of the tables |
| 0xED00 | the stretches of track ahead |
| 0xF000 | the picture being prepared |

## Routines

| In `juego.asm` | |
|---|---|
| `corre_reloj` (0x05A4) | the clock |
| `mira_puerta` (0x0650) | the gates and the extra time |
| `pinta_recorrido` (0x083F) | the distance painted on the map |
| `bucle` (0x2148) | one picture of the race, from start to end |
| `mueve_de_lado` (0x21DA) | steering and bend move the car |
| `pinta_objetos` (0x23E6) | boards, trees and rivals, from far to near |
| `vuelca_imagen` (0x2602) | copies the picture to the screen, with no inner loop |
| `mandos` (0x303D) | the controls |
| `mete_tramo` (0x3140) | feeds in a new stretch of track, 31 ahead |
| `pinta_pista` (0x31FE) | grass, kerb and tarmac, line by line |
| `calcula_bordes` (0x3430) | the bends: both edges of the road |
| `calcula_alturas` (0x3592) | the hills: the ground line at each distance |
| `mueve_rivales` (0x387B) | the rivals |
| `mira_choques` (0x3E68) | the crashes |
| `rival_carril` (0x3F4D) | the lane changes |
| `suma_el_tiempo` (0x972C) | the points for the time left |
| `toca` (0xB09A) | music and effects |


## The Spectrum shows

The colours of the compressed pictures come in the format of a **Spectrum**: one byte per square, with ink and paper. The game translates them into those of the MSX as it unpacks them (`color_del_spectrum`, 0x026F).

## The copy used

It is the English tape in TSX format, sha1 `4bd4106a22e34f71bbbee550ee14832d2c8ce33f`. The program is identical, byte for byte, on the Spanish ERBE tape. The most common .cas copy, however, has been altered: [14 bytes](SECRETS-AND-BUGS.html).

## How it has been checked

- `make verify` assembles the listings, rebuilds the tape and gives **the same file**.
- The title, the map and the final screen, drawn from the tape, are **identical dot by dot** to the ones the game shows.
- The stretches of track read from the tape match the ones the game loads while racing, over 300 stretches in a row.
- The eleven time extensions, the score, the bonus, the push of the bends and the top speeds are measured by running it.

Not tried: the game on an MSX with its RAM in an expanded slot, and a real joystick.
