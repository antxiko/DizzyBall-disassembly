#!/usr/bin/env python3
"""Las imagenes fijas, dibujadas por tools/juego.py con las losetas de la cinta. tools/partida.py comprueba que las pantallas son, punto
por punto, las de la cinta ejecutada.

    imagenes.py CARPETA
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from juego import COL, DIB, imagen  # noqa: E402

# nombre: primera loseta. Son de 2 x 2
COSAS = {"bola_azul": 0x04, "bola_azul_aplastada": 0x08, "bola_amarilla": 0x0C, "bola_amarilla_aplastada": 0x10, "bola_roja": 0x14, "bola_roja_aplastada": 0x18,
         "bola_rota": 0x1C, "farol_roto": 0x20, "farol": 0x24, "roca": 0x28, "arania": 0x2C, "escupitajo": 0x30, "mariposa_1": 0x34, "mariposa_2": 0x38,
         "mariposa_3": 0x3C, "hombre_izquierda": 0x40, "hombre_izquierda_anda": 0x44, "hombre_derecha": 0x48, "hombre_derecha_anda": 0x4C, "hombre_vuelta": 0x50,
         "surtidor": 0x54, "bocanada_baja": 0x58, "bocanada_alta": 0x5C, "taladro_arriba": 0xAE, "taladro_derecha": 0xB2, "taladro_abajo": 0xB6, "taladro_izquierda": 0xBA,
         "hombre_reserva": 0xAA}


def losetas(filas):
    """Indices de color de una rejilla de losetas: lista de filas de numeros de loseta."""
    an, al = 8 * len(filas[0]), 8 * len(filas)
    o = bytearray(an * al)
    for f, fila in enumerate(filas):
        for c, l in enumerate(fila):
            for y in range(8):
                p, k = DIB[l * 8 + y], COL[l * 8 + y]
                for x in range(8):
                    o[(f * 8 + y) * an + c * 8 + x] = (k >> 4 or 10) if p & 0x80 >> x else (k & 15 or 10)
    return imagen(o, an, al)


def amplia(im, n):
    from PIL import Image
    return im.resize((im.width * n, im.height * n), Image.NEAREST)


def cueva(m, ci, c0=1):
    """La pantalla c0 de la vuelta ci, recien montada."""
    from juego import Juego
    j = Juego(m)
    j.presenta()
    j.empieza()
    j.basic.update(c0=c0, ci=ci)
    j.pantalla()
    return j


def main(d):
    from PIL import Image
    from maquina import bios
    os.makedirs(d, exist_ok=True)
    b = bios()

    def guarda(im, n):
        im.save(os.path.join(d, n + ".png"))
        print("%s.png %d x %d" % (n, im.width, im.height))
    for n, l in COSAS.items():
        guarda(amplia(losetas([[l, l + 1], [l + 2, l + 3]]), 4), "cosa_" + n)
    guarda(amplia(losetas([[f * 16 + c for c in range(16)] for f in range(12)]), 3), "losetas")
    guarda(amplia(losetas([[0x78 + i for i in range(6)], [0x7E + i for i in range(6)]]), 4), "emblema")
    guarda(amplia(losetas([[0x84 + i for i in range(13)], [0x92 + i for i in range(13)]]), 4), "rotulo")
    guarda(amplia(losetas([[0xA0 + i for i in range(9)]]), 4), "barra")
    from juego import Juego
    j = Juego(b)
    j.presenta()
    guarda(j.imagen(), "espera")
    for c in (1, 2, 3, 4):
        guarda(cueva(b, 0, c).imagen(), "pantalla_%d" % c)
    t = Image.new("P", (3 * 256 + 16, 2 * 160 + 8))
    t.putpalette(imagen(bytes(256 * 192)).getpalette())
    t.paste(15, (0, 0, t.width, t.height))
    for i in range(6):
        t.paste(cueva(b, i).imagen().crop((0, 16, 256, 176)), (i % 3 * 264, i // 3 * 168))
    guarda(t, "cuevas")
    guarda(t.convert("RGB").resize((t.width // 2, t.height // 2), Image.BOX), "cuevas_peq")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
