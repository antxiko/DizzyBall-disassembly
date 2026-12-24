# Por dentro

## Rehacer la cinta

La cinta no se distribuye. Con la tuya en la raíz como `dizzyball.cas` (10.248 bytes, sha1 `dd8d611ec695234d9b680bb5fbb58bbf66be7a87`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listados, la cinta montada byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS japonesa de MSX)
    make imagenes     # las imágenes (necesita PIL y la BIOS)
    make gif          # los GIF
    make sonidos      # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| código máquina del juego, en memoria | 4.096 bytes |
| de ellos, código | 2.388 |
| y datos, con nombre | 1.708 |
| instrucciones | 1.231 |
| instrucciones comentadas | 638 (51,8 %) |
| rutinas y etiquetas | 226 |
| líneas de BASIC, todas explicadas | 178 |
| dibujos, en otro listado | 2.560 bytes |
| bytes de la cinta sin identificar | 0 |

La demostración y ocho pantallas jugadas seguidas, 1.694 imágenes, son iguales punto por punto dibujadas con los datos de la cinta y sacadas de la cinta ejecutada. El ritmo y el sonido salen de nuestro emulador, no de un MSX real.

## Dos cosas en el mismo sitio

Un MSX de 16 KB deja muy poco sitio al lado del BASIC. La cinta lo resuelve cargando **dos veces en la misma memoria**:

1. DATA-1 trae los dibujos y se carga en 0xE000.
2. El programa los manda a la memoria de vídeo, y ya no hacen falta.
3. DATA-2 trae el juego y se carga **encima**, en el mismo 0xE000.

Los listados van aparte: `src/titulo.asm`, los dibujos; `src/dizzyball.asm`, la memoria como queda al jugar.

## El tablero

Diez filas de 16 casillas en 0xF000, un byte por casilla: la primera cifra dice qué hay, y la segunda, cómo se dibuja. Todo el juego pasa ahí. Las bolas, los bichos y el hombre leen y escriben casillas, y al final `pinta_tablero` repinta las 160.

## Un paso

`paso` (0xE800) mueve la mariposa, los surtidores y la araña, gasta el tiempo, mueve las bolas, mira si el hombre sigue vivo, lee las teclas, mueve al hombre y pinta. Son unos cinco pasos por segundo.

`suelta_bola` mira una columna al azar en cada uno: de cada 32 veces cae una bola roja, una amarilla y dos azules.
