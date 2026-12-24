#!/usr/bin/env python3
"""Los textos del programa y sus traducciones: los de pantalla (entre comillas) y los comentarios.

    textos.py            los saca de la cinta: linea y texto, con el dakuten ya en su letra
    textos.py comprueba  que tools/traducciones.tsv los tiene todos, tal como estan en la cinta

tools/traducciones.tsv: linea, original, espanol, ingles, separados por tabuladores.
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import basic as B  # noqa: E402
import formatos as F  # noqa: E402

FICHA = range(2, 9)                                                    # las lineas de comentario con algo escrito


def textos():
    r = []
    for n, (_, b) in F.lineas().items():
        t = B.junta(B.texto(b))
        q = [t[2:].strip("* ")] if n in FICHA else re.findall(r'PRINT(?:#1,)?"([^"]*)"', t)
        r += [(n, x.strip()) for x in q]
    return r


def tabla():
    with open(os.path.join(AQUI, "traducciones.tsv"), encoding="utf-8") as f:
        r = [l.split("\t") for l in f.read().split("\n") if l]
    return [(int(n), o, e, i) for n, o, e, i in r]


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if sys.argv[1:] == ["comprueba"]:
        mal = [t[:2] for t in tabla()] != textos()
        print("  %d textos, %s" % (len(textos()), "FALTAN O SOBRAN" if mal else "todos traducidos"))
        sys.exit(mal)
    for n, t in textos():
        print("%d\t%s" % (n, t))
