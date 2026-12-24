#!/usr/bin/env python3
"""La cinta, abierta: los tres ficheros y lo que dejan en la memoria.

    BALL     el programa en BASIC, desde 0xC001: es para un MSX de 16 KB
    DATA-1   0xE000-0xEFFF: los dibujos de la pantalla y la rutina que los sube (0xEF00). Entra primero
    DATA-2   0xE000-0xE9FF: el codigo maquina del juego. Entra despues y pisa los primeros 2560 bytes de DATA-1

JUEGO es la memoria de 0xE000 a 0xEFFF cuando ya se puede jugar: DATA-2 y lo que queda de DATA-1.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import cinta  # noqa: E402

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CAS = "dizzyball.cas"
SHA = "455391278ebf68732865867ffeef04123956f28c6386afe3ac542e99042b583b"
ORG, FIN = 0xE000, 0xF000
BASIC = 0xC001
DIBUJOS, COLORES, LOSETAS = 0xE300, 0xE900, 192


def lee_cinta():
    with open(os.path.join(RAIZ, CAS), "rb") as f:
        return f.read()


def ficheros(d=None):
    """{nombre: {tipo, datos (sin direcciones ni relleno), relleno}}"""
    r = {}
    for f in cinta.ficheros(d if d is not None else lee_cinta()):
        dat = f["datos"]
        if f["tipo"] == "basic":
            a = 0
            while dat[a] | dat[a + 1] << 8:
                a = (dat[a] | dat[a + 1] << 8) - BASIC
            f["datos"], f["relleno"] = dat[:a + 2], dat[a + 2:]
        else:
            f["relleno"] = f["crudo"][6 + len(dat):]
        r[f["nombre"]] = f
    return r


FICHEROS = ficheros()
PROG = FICHEROS["BALL"]["datos"]
DATA1, DATA2 = FICHEROS["DATA-1"]["datos"], FICHEROS["DATA-2"]["datos"]
JUEGO = DATA2 + DATA1[len(DATA2):]


def B(a, n=1):
    """n bytes de la memoria, ya con todo cargado."""
    return JUEGO[a - ORG:a - ORG + n]


def losetas():
    """Los dibujos y los colores de las 192 losetas, de DATA-1."""
    n = LOSETAS * 8
    return DATA1[DIBUJOS - ORG:][:n], DATA1[COLORES - ORG:][:n]


def lineas():
    """{numero: (direccion, bytes)} del programa."""
    import basic
    return {n: (a, b) for a, n, b in basic.lineas(PROG)[0]}


def texto(n):
    """La linea n como la ensenia LIST."""
    import basic
    return basic.texto(lineas()[n][1])
