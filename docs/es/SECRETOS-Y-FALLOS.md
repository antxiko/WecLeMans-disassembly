# Secretos y fallos

*Todo lo de esta página está comprobado ejecutando el juego, salvo donde se dice.*

## La prima paga diez veces más

Al ganar sale el tiempo que te sobra y pone **\* 1000**. En realidad cada segundo da **10.000 puntos** y cada décima, 1.000. En la nuestra sobraron 47,0 segundos y los puntos pasaron de 447.000 a 917.000.

El juego suma los segundos en las cifras de las decenas de millar (`suma_el_tiempo`, 0x972C).

## Y a veces se queda con diez mil

En esa misma suma, el juego no apunta lo que se lleva de una cifra a otra. Con 5.580 puntos y 57,9 segundos debería dar 584.580, y da **574.580**. Pasa cuando las décimas hacen saltar la cifra de las decenas de millar.

## TOP no se entera

El récord de arriba se compara mientras corres, no al sumar la prima. Puedes ser el primero de la tabla con 917.000 puntos, y TOP seguirá diciendo 447.000 en la carrera siguiente.

## "Tu tiempo de vuelta" son las cuatro

La pantalla final dice **YOUR LAP TIME**, tu tiempo de vuelta. Es el de **las cuatro vueltas juntas**: en la nuestra, 780,5. El récord que hay que batir, 640,0, también es de la carrera entera.

![la pantalla final](../imagenes/felicidades.gif)

## Llevar mucho tiempo sale caro

El reloj solo tiene dos cifras de segundos. Si al pasar un control tienes 50 y te dan 57, no te quedan 107: te quedan **7**. Lo hemos visto poniendo 50 segundos en la memoria. Jugando de verdad no llegas nunca con tantos.

## IMANOK

Cuando el coche da vueltas se le ve el costado, con el nombre de **KONAMI**. Para el otro costado el juego usa el mismo dibujo al revés, y entonces pone **IMANOK**.

![el trompo](../imagenes/choque.png)

## Tamaños que nadie ve

Los rivales están dibujados en once tamaños, pero el juego los elige **de dos en dos**. El segundo, el sexto y el octavo no salen nunca. Por eso los coches encogen a saltos y, de lejos, el doble de deprisa que los carteles (`pinta_rival`, 0x3CD2).

![los rivales](../imagenes/rival.png)

## La vuelta empieza antes de la meta

El tiempo de vuelta se pone a cero **unos 35 tramos antes** de la puerta: cuando el juego carga los datos del principio de la pista, no cuando los pisas. A fondo, al cruzar la meta ya marca unos tres segundos.

## El texto que no es un texto

En medio del programa se lee `WIXUHTUHSTG`. Parece una clave, y son **las once prórrogas**: 57, 49, 58, 55, 48, 54, 55, 48, 53, 54 y 47 segundos. El número 57, escrito como lo guarda el juego, es el mismo byte que la letra W.

No hemos encontrado mensajes escondidos, claves ni trucos: el programa no compara lo que tecleas con ninguna palabra.

## Por qué se cuelga en algunos MSX

El juego prepara cada imagen en los últimos 4 KB de la memoria. El último byte, 0xFFFF, no es memoria corriente en los MSX que llevan la RAM en una ranura ampliada: ahí se decide qué memoria se ve. **El juego escribe en él** al dibujar la hierba del borde.

*Que escribe ahí está comprobado. Que por eso falle en esos ordenadores se deduce de cómo funcionan; no lo hemos probado.* Una de las copias que circulan trae justo ese arreglo: cambia tres instrucciones para que no se escriba en esa dirección.

## Restos

- **Los rótulos TOP, SCORE, TIME, LAP y SPEED** están escritos dos veces. Los que se ven son otros.
- **Una lista de 72 teclas** que nadie lee.
- **Trozos sueltos de programa**: una rutina para borrar que nadie llama, otra que calculaba el volante según la velocidad y dos mitades de rutinas repetidas.

## Las otras copias

| | |
|---|---|
| La cinta inglesa y la española de ERBE | el mismo programa, byte a byte |
| La copia .cas con el arreglo | 14 bytes distintos: los de 0xFFFF |
| G.P. Endurance, en Hit Parade MSX 16 y Super MSX 22 | la misma reedición italiana: otra cabecera, textos en italiano, sin los nombres de los autores y con siete de los diez récords a nombre de MIC |
| Kids Drive, en C16-MSX 33 | sus datos van transformados: no la hemos podido comparar |
