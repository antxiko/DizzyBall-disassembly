# Dizzy Ball - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Dizzy Ball** (Pony / Ponyca, 1984) para MSX, una cinta de 10.248 bytes para un MSX de 16 KB: un programa en BASIC que dirige y 4 KB de código máquina que juegan.

- **100 %** del binario explicado: 2.388 bytes de código y 1.708 de datos con nombre; ni un byte sin asignar.
- **51,8 %** de las instrucciones comentadas, 226 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las 178 líneas de BASIC, una a una: [EL PROGRAMA EN BASIC](docs/es/EL-PROGRAMA.md). Además, 2.560 bytes de dibujos.
- La fila que mata sin tocar, la demostración que marca el récord y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la cinta o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/DizzyBall-disassembly/es/>
(en inglés: <https://antxiko.github.io/DizzyBall-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `dizzyball.cas` (sha1 `dd8d611e...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
