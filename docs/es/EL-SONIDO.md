# El sonido

Las melodías las toca el BASIC con `PLAY`, y los efectos, el código máquina. Los MP3 se sintetizan con lo que la cinta escribe en el chip al ejecutarla (`tools/sonidos.py`): no están grabados de un MSX.

| Las melodías | |
|---|---|
| Pantalla acabada, y al cargar (líneas 20 y 30) | <audio controls src="../audio/pantalla_acabada.mp3"></audio> |
| Un hombre menos (línea 1250) | <audio controls src="../audio/hombre_menos.mp3"></audio> |
| Un hombre más (línea 1350) | <audio controls src="../audio/hombre_extra.mp3"></audio> |
| El final (líneas 40 y 50) | <audio controls src="../audio/final.mp3"></audio> |
| Al empezar cada pantalla: 21 notas al azar (líneas 860 a 880) | <audio controls src="../audio/empieza_pantalla.mp3"></audio> |

Esta última es distinta cada vez: aquí va una.

| Los efectos | |
|---|---|
| Los pasos (0xE950) | <audio controls src="../audio/efecto_paso.mp3"></audio> |
| El salto (0xE930) | <audio controls src="../audio/efecto_salto.mp3"></audio> |
| Una bola que rueda (0xE900) | <audio controls src="../audio/efecto_rueda.mp3"></audio> |
| Una bola rota (0xE910) | <audio controls src="../audio/efecto_rompe.mp3"></audio> |
| Un farol (0xE920) | <audio controls src="../audio/efecto_farol.mp3"></audio> |
| La muerte (0xE940) | <audio controls src="../audio/efecto_muerte.mp3"></audio> |

Cada efecto son trece bytes que van tal cual a los registros del chip (`suena`), y suena hasta que llega el siguiente. En el MP3 se cortan al segundo.
