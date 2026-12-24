# Secretos y fallos

## La fila que mata sin tocar

![la fila de arriba](../imagenes/muerte_arriba.gif)

En cada paso, el juego elige una casilla de la fila de arriba y escribe en ella una bola... o un hueco, que es lo que toca 28 veces de cada 32. **No mira qué había** (`suelta_fin`, 0xE0F1). Si ahí está el hombre, lo borra.

Y el juego no comprueba si algo ha chocado con el hombre: mira si el hombre sigue en su sitio. Como ya no está, ha muerto. En esa fila hay 16 casillas y cae una por paso, así que se dura poco.

Con los surtidores pasa lo mismo: ponerse encima mata **aunque no echen nada**, porque entre bocanada y bocanada vacían la casilla (`sin_bocanada`, 0xE452).

## La demostración juega por el récord

Al pulsar la barra, el programa mira si hay récord **antes** de poner los puntos a cero (líneas 390 a 410). Los puntos que haya en ese momento son los de la demostración. Dejándola correr un poco, la primera partida empieza ya con un récord de 90.

## Morir complica el juego

Cada vez que se monta la cuarta pantalla, el programa cuenta una vuelta más (línea 710), y cada vuelta quita una fila de sitio a las cuevas. Pero si se pierde un hombre ahí, la pantalla se monta otra vez, y cuenta otra vuelta. **Cada hombre perdido en la cuarta pantalla estrecha las siguientes.**

En otra cinta que circula está arreglado: cuenta la vuelta al acabarla, y no al empezarla.

## Siempre la misma partida

Con las mismas teclas en los mismos pasos, caen las mismas bolas en los mismos sitios. El azar vuelve al principio al empezar la partida (líneas 590 y 600), y no depende de nada de fuera.

Sus números no los calcula: **son los bytes de la BIOS del ordenador**, leídos hacia atrás (`azar`, 0xE018). Con otra BIOS debería salir otra partida; eso está deducido, no probado.

## El hombre que llega a tiempo

El hombre de los 10.000 puntos se reparte después de quitar el que se acaba de perder (líneas 1270 y 1350). Si es el último, y es la primera vez que se pasa de ahí, la partida sigue. Comprobado poniendo los puntos a mano.

## Cosas menores

- **La pantalla 100 se lee 0**, porque el número solo tiene dos cifras y la primera se queda en blanco. Y al pasar de 655.350 los puntos vuelven a empezar. También con los valores puestos a mano.
- **Cuatro restos** a los que no llama nadie (0xE7A0, 0xE7C4, 0xE8A0 y 0xE8C6): uno pone el número de pantalla sin sumar, otro es una pausa, otro una copia de la rutina del taladro, y el último, el final de una rutina borrada.
- **Un farol de más.** Hay cuatro y bastan tres.
