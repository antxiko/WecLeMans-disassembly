# WEC Le Mans - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **WEC Le Mans** (Imagine Software, 1988) para MSX, una cinta.

- **100 %** del binario explicado: 14.463 bytes de código y 37.344 de datos con nombre; ni un byte sin asignar.
- **41,7 %** de las instrucciones comentadas, 676 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El circuito entero, con sus curvas, sus cuestas y sus controles: [EL CIRCUITO](docs/es/EL-CIRCUITO.md).
- Cómo se dibuja la carretera: [CÓMO SE DIBUJA LA PISTA](docs/es/COMO-SE-DIBUJA-LA-PISTA.md).
- La prima que paga diez veces lo que anuncia, y otros fallos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en nuestro propio emulador.

La web: <https://antxiko.github.io/WecLeMans-disassembly/es/>
(en inglés: <https://antxiko.github.io/WecLeMans-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `weclemans.tsx` (sha1 `4bd4106a...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
