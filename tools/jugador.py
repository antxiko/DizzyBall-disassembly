#!/usr/bin/env python3
"""Quien juega en los GIF: piensa las teclas sobre el juego escrito otra vez (tools/juego.py), que con las mismas teclas hace siempre lo
mismo, y se las da a la cinta ejecutada. Prueba muchas partidas a la vez y a cada paso se queda con las que mejor van.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# direccion y disparo
TECLAS = ((0, 0), (3, 0), (7, 0), (1, 0), (2, 0), (8, 0), (3, 1), (7, 1), (5, 1), (1, 1))


def lejos(j):
    """Del hombre al farol que le pilla mas cerca. Hacia arriba cuesta mas."""
    o = j.w(0xF159) - 0xF000
    f, c = o >> 5, o & 15
    d = []
    for k in range(0x130):
        if j.r[k] == 0x91 and not k & 16:
            y, x = (k >> 5) - f, (k & 15) - c
            d.append(abs(x) + (y if y >= 0 else -2 * y))
    return min(d) if d else 0


def nota(j):
    return 60 * j.b(0xF15F) + lejos(j) - min(j.b(0xF166), 60) / 30


def _busca(j, ancho, tope, fin, junto, nota):
    haz = [(0, j.copia(), None)]
    for _ in range(tope):
        nuevos, vistos = [], set()
        for _, a, cam in haz:
            for t in TECLAS:
                b = a.copia()
                v = b.paso(*t)
                if fin(b, v):
                    r = [t]
                    while cam:
                        r.append(cam[0])
                        cam = cam[1]
                    return r[::-1]
                if v:
                    continue
                k = bytes(b.r[:0x130]) + bytes(b.r[0x159:0x15D])
                if k in vistos:
                    continue
                vistos.add(k)
                nuevos.append((nota(b), b, (t, cam)))
        nuevos.sort(key=lambda q: q[0])
        # variedad: no demasiadas con el hombre en la misma casilla
        haz, casillas = [], {}
        for q in nuevos:
            c = q[1].w(0xF159)
            if casillas.get(c, 0) < junto:
                casillas[c] = casillas.get(c, 0) + 1
                haz.append(q)
                if len(haz) == ancho:
                    break
        if not haz:
            return None
    return None


def piensa(j, fin=None, tope=260, nota=nota):
    """Las teclas, paso a paso, para acabar la pantalla (o para que se cumpla fin(j, v))."""
    for ancho, junto in ((60, 6), (200, 12), (600, 30), (1500, 60)):
        r = _busca(j, ancho, tope, fin or (lambda j, v: v == 3), junto, nota)
        if r:
            return r
    raise RuntimeError("no encuentra como")
