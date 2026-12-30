# Por dentro

| | |
|---|---|
| Bytes explicados | 51.807, todos |
| Código | 14.463 |
| Datos | 37.344 |
| Instrucciones | 8.585 |
| Comentadas | 3.582 (41,7 %) |

De los comentarios, unos 1.280 están escritos a mano. Casi mil son la misma explicación repetida en las tiras de instrucciones iguales, con la línea o la columna que toca. El resto los pone un programa con el nombre de la variable o de la rutina.

## Cómo se carga

La cinta trae un programita en BASIC y tres ficheros. El juego ocupa la memoria desde la dirección **0**, donde normalmente está el sistema del MSX: por eso cada fichero lleva delante un cargador que busca la RAM, copia su trozo y devuelve las cosas a su sitio. El tercero ya no vuelve: tapa el BASIC y arranca.

| Fichero | Va a |
|---|---|
| 1 | 0x0000-0x3FFF |
| 2 | 0x4000-0x7FFF |
| 3 | 0x8000-0xC7FF |

Como la BIOS queda tapada, el juego **no usa nada de ella**: lleva sus rutinas de pantalla, teclado y sonido.

## La memoria al correr

| | |
|---|---|
| 0x0000 | programa y dibujos |
| 0xE100 | letras, montañas y tablas de perspectiva |
| 0xEA00 | los 24 rivales, metidos **en los huecos** que dejan las filas de las tablas |
| 0xED00 | los tramos de pista que vienen |
| 0xF000 | la imagen que se está preparando |

## Rutinas

| En `juego.asm` | |
|---|---|
| `corre_reloj` (0x05A4) | el reloj |
| `mira_puerta` (0x0650) | las puertas y las prórrogas |
| `pinta_recorrido` (0x083F) | el recorrido pintado en el mapa |
| `bucle` (0x2148) | una imagen de la carrera, de principio a fin |
| `mueve_de_lado` (0x21DA) | el volante y la curva mueven el coche |
| `pinta_objetos` (0x23E6) | carteles, árboles y rivales, de lejos a cerca |
| `vuelca_imagen` (0x2602) | vuelca la imagen a la pantalla, sin un solo bucle por dentro |
| `mandos` (0x303D) | los mandos |
| `mete_tramo` (0x3140) | mete un tramo nuevo de pista, 31 por delante |
| `pinta_pista` (0x31FE) | hierba, arcén y asfalto, línea a línea |
| `calcula_bordes` (0x3430) | las curvas: los dos bordes de la carretera |
| `calcula_alturas` (0x3592) | las cuestas: la línea del suelo en cada distancia |
| `mueve_rivales` (0x387B) | los rivales |
| `mira_choques` (0x3E68) | los choques |
| `rival_carril` (0x3F4D) | los cambios de carril |
| `suma_el_tiempo` (0x972C) | los puntos por el tiempo que sobra |
| `toca` (0xB09A) | la música y los efectos |


## Se nota el Spectrum

Los colores de las imágenes comprimidas vienen con el formato de un **Spectrum**: un byte por casilla, con tinta y papel. El juego los traduce a los del MSX al sacarlos (`color_del_spectrum`, 0x026F).

## La copia de partida

Es la cinta inglesa en formato TSX, sha1 `4bd4106a22e34f71bbbee550ee14832d2c8ce33f`. El programa es idéntico, byte a byte, en la cinta española de ERBE. La copia .cas más extendida, en cambio, está retocada: [14 bytes](SECRETOS-Y-FALLOS.html).

## Cómo se ha comprobado

- `make verify` ensambla los listados, vuelve a montar la cinta y da **el mismo fichero**.
- La cabecera, el mapa y la pantalla final, dibujados desde la cinta, son **iguales punto por punto** a los que pone el juego.
- Los tramos de pista leídos de la cinta coinciden con los que el juego carga al correr, en 300 tramos seguidos.
- Las once prórrogas, los puntos, la prima, el empuje de las curvas y los topes de velocidad están medidos ejecutando.

Lo que no hemos probado: el juego en un MSX con la RAM en una ranura ampliada, y un joystick de verdad.
