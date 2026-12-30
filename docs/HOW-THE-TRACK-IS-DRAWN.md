# How the track is drawn

The MSX cannot draw roads. Everything you see below the sky is worked out and painted from scratch **eight or nine times a second**.

![bends and hills](imagenes/curva_y_cuesta.gif)

## 1. Four strings of numbers

The track is four strings: the bends (0x5FE5), the hills (0x60BE), what stands on the left (0x6144) and on the right (0x61B7). In all, **575 bytes** for the whole circuit. Each byte says how many stretches in a row, and of what.

| Byte | In the bends |
|---|---|
| `F5` | 16 stretches, normal bend to the right |
| `14` | 2 stretches, normal bend to the left |
| `FF` | another square of the map starts here |
| `00` | end of the lap: start again |

The game only looks at the 32 stretches ahead. Each time you move one forward, it feeds another in at the far end.

## 2. The hills

For each of the 21 distances, the game adds up the slopes on the way there and works out **on which line of the screen the ground falls**. If a hill rises, it hides what is behind.

## 3. The bends

From far to near, each stretch shifts the road a little to one side. Adding up the bends gives the heading, and a perspective table tells how many dots to move it at each distance. The result is two edges: for each line of the screen, where the tarmac begins and ends.

## 4. Line by line

From the bottom up, each line is filled like this: grass, kerb, tarmac, kerb, grass. The program contains a strip of thirty "put a byte" instructions and **jumps to exactly the right point** so that only the ones needed are run. It does not count: it jumps.

The stripes on the grass and the black and white blocks of the kerb change from one stretch to the next. They are what gives the feeling of speed.

## 5. What goes on top

The mountains are painted, and then, **from far to near**, boards, trees and rivals, so that what is near hides what is far. Your car comes last.

The boards are not scaled: there are **eleven drawings** of each, and the medium and small ones also come in several positions.

![the sizes](imagenes/objetos_en.png)

## 6. To the screen

The picture is prepared in memory and copied in one go: 3,968 bytes, 31 columns by 128 lines. To go faster, the instructions that copy a whole row are **written one after another**, with no loop: they take more than 2,000 bytes. The leftmost column is not used: it is the black strip you always see.
