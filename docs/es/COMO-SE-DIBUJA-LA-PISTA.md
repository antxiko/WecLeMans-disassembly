# Cómo se dibuja la pista

El MSX no sabe dibujar carreteras. Todo lo que ves por debajo del cielo se calcula y se pinta entero **ocho o nueve veces por segundo**.

![curvas y cuestas](../imagenes/curva_y_cuesta.gif)

## 1. Cuatro tiras de números

La pista son cuatro tiras: las curvas (0x5FE5), las cuestas (0x60BE), lo de la izquierda (0x6144) y lo de la derecha (0x61B7). En total, **575 bytes** para todo el circuito. Cada byte dice cuántos tramos seguidos y de qué.

| Byte | En las curvas |
|---|---|
| `F5` | 16 tramos, curva normal a la derecha |
| `14` | 2 tramos, curva normal a la izquierda |
| `FF` | aquí empieza otra casilla del mapa |
| `00` | fin de la vuelta: vuelta a empezar |

El juego solo tiene a la vista los 32 tramos que van por delante. Cada vez que avanzas uno, mete otro al fondo.

## 2. Las cuestas

Para cada una de las 21 distancias, el juego suma las cuestas que hay hasta allí y calcula **en qué línea de la pantalla cae el suelo**. Si una cuesta sube, tapa lo que hay detrás.

## 3. Las curvas

De lejos a cerca, cada tramo corre la carretera un poco a un lado. Sumando curvas sale el rumbo, y con una tabla de perspectiva se sabe cuántos puntos hay que moverla en cada distancia. El resultado son dos bordes: para cada línea de la pantalla, dónde empieza el asfalto y dónde acaba.

## 4. Línea a línea

De abajo arriba, cada línea se rellena así: hierba, arcén, asfalto, arcén, hierba. El programa tiene escrita una tira de treinta instrucciones de "pon un byte" y **salta al punto justo** para poner solo las que hacen falta. No cuenta: salta.

Las rayas de la hierba y los trozos blancos y negros del arcén cambian de un tramo a otro. Son lo que da la sensación de velocidad.

## 5. Lo de encima

Se pintan las montañas y luego, **de lejos a cerca**, carteles, árboles y rivales, para que lo cercano tape lo lejano. Al final, tu coche.

Los carteles no se agrandan: hay **once dibujos** de cada uno, y los medianos y pequeños, además, en varias posiciones.

![los tamaños](../imagenes/objetos.png)

## 6. A la pantalla

La imagen se prepara en la memoria y se copia de golpe: 3.968 bytes, 31 columnas por 128 líneas. Para ir más deprisa, las instrucciones que copian una fila entera están **escritas una detrás de otra**, sin bucle: ocupan más de 2.000 bytes. La columna de la izquierda no se usa: es la franja negra que se ve siempre.
