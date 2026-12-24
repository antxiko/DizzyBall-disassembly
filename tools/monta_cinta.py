#!/usr/bin/env python3
"""La cinta, desmontada y vuelta a montar.

    monta_cinta.py extrae CARPETA    deja en ella ball.bin (el programa en BASIC), titulo.bin (lo de DATA-1 que DATA-2 pisa,
                                     0xE000-0xE9FF) y dizzyball.bin (la memoria de 0xE000 a 0xEFFF lista para jugar)
    monta_cinta.py monta CARPETA     con esos tres ficheros ya REENSAMBLADOS vuelve a montar la cinta y la compara byte a byte

Como va la cinta: por cada fichero, marca de 8 bytes, cabecera de 16 (diez veces el tipo y seis letras de nombre), marca y
contenido. El de un binario empieza por tres direcciones: donde empieza, donde acaba y donde arranca.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cinta  # noqa: E402
import formatos as F  # noqa: E402

CEROS = 8                                                              # detras del programa en BASIC


def fichero(tipo, nombre, contenido):
    return cinta.SINCRO + bytes([tipo]) * 10 + nombre.ljust(6).encode("ascii") + cinta.SINCRO + contenido


def binario(nombre, datos):
    return fichero(0xD0, nombre, b"".join(x.to_bytes(2, "little") for x in (F.ORG, F.ORG + len(datos) - 1, F.ORG)) + datos)


def monta(prog, titulo, juego):
    return fichero(0xD3, "BALL", prog + bytes(CEROS)) + binario("DATA-1", titulo + juego[len(titulo):]) + binario("DATA-2", juego[:len(titulo)])


def main(orden, carpeta):
    os.makedirs(carpeta, exist_ok=True)
    rutas = [os.path.join(carpeta, n) for n in ("ball.bin", "titulo.bin", "dizzyball.bin")]
    if orden == "extrae":
        for r, d in zip(rutas, (F.PROG, F.DATA1[:len(F.DATA2)], F.JUEGO)):
            with open(r, "wb") as g:
                g.write(d)
        return 0
    d = []
    for r in rutas:
        with open(r, "rb") as g:
            d.append(g.read())
    m, c = monta(*d), F.lee_cinta()
    print("  la cinta: %d bytes montados, %d en %s: %s" % (len(m), len(c), F.CAS, "IGUALES" if m == c else "DISTINTAS"))
    return 0 if m == c else 1


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
