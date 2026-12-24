#!/usr/bin/env python3
"""Los GIF. Cada imagen la dibuja tools/juego.py con las losetas de la cinta; las teclas las pone tools/jugador.py, y la cinta ejecutada
(tools/partida.py) da el tiempo y comprueba que las dos pantallas son iguales punto por punto: si una no lo es, falla.
No se cambia nada de la memoria: todo sale jugando.

    escenas.py CARPETA [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vdp  # noqa: E402
import jugador  # noqa: E402
from juego import imagen  # noqa: E402
from partida import Partida  # noqa: E402

ESCENAS = {}


def escena(f):
    ESCENAS[f.__name__] = f
    return f


def graba(p, ruta, desde=0, zona=None, n=1, cola=0.0):
    """Las imagenes apuntadas desde ese momento, cada una lo que dura hasta la siguiente. zona: solo ese trozo, ampliado n veces."""
    from PIL import Image
    v = [q for q in p.fotos if q[0] >= desde] + [(p.segundos() + cola, None)]
    g = vdp.Gif(1000.0)
    for (t, i), (t2, _) in zip(v, v[1:]):
        im = imagen(i)
        if zona:
            im = im.crop(zona)
        if n > 1:
            im = im.resize((im.width * n, im.height * n), Image.NEAREST)
        g.pon(im, t2 - t)
    g.guarda(ruta)
    print("%-22s %3d imagenes, %5.1f s, %d pantallas cotejadas" % (os.path.basename(ruta), len(g), sum(g.durs) / 1000, p.cotejos), flush=True)


def en_marcha(pantallas=0):
    """Una partida recien empezada, con las primeras pantallas ya jugadas."""
    p = Partida()
    p.presenta()
    p.paso()
    p.empieza()
    for _ in range(pantallas):
        juega(p)
    p.fotos = []
    p.mira()
    return p


def juega(p, teclas=None):
    v = 0
    for q in teclas or jugador.piensa(p.j):
        v = p.paso(*q)
    if v:
        p.tras(v)
    return v


# ------------------------------------------------------------ la demostracion y las cuatro pantallas
@escena
def demo(d):
    """De la espera mientras carga a la demostracion entera, y como vuelve a empezar."""
    p = Partida()
    p.fotos = []
    p.presenta()
    while not p.paso():
        pass
    p.m.hasta(1690)
    p.m.hasta(550)
    p.j.demo_otra()
    p.mira()
    for _ in range(12):
        p.paso()
    graba(p, d + "demo.gif", p.fotos[1][0])


@escena
def pantallas(d):
    """Las cuatro pantallas de la primera vuelta, jugadas en la misma partida. Al acabar la cuarta llega el hombre extra."""
    p = Partida()
    p.presenta()
    p.paso()
    p.fotos = []
    p.empieza()
    for n in (1, 2, 3, 4):
        juega(p)
        graba(p, d + "pantalla_%d.gif" % n, cola=1.0)
        p.fotos = p.fotos[-1:]
    assert p.j.basic["boy"] == 4


# ------------------------------------------------------------ las maneras de perder
def muerte(d, nombre, n, fin, nota, antes=6.0):
    p = en_marcha(n)
    k = jugador.piensa(p.j, fin, nota=nota)
    for q in k:
        v = p.paso(*q)
    fin_ = p.segundos()
    p.tras(v)
    graba(p, d + nombre + ".gif", max(p.fotos[0][0], fin_ - antes), cola=0.5)
    return p


def hombre(j):
    o = j.w(0xF159) - 0xF000
    return o >> 5, o & 15


def cerca(f, c):
    def nota(j):
        y, x = hombre(j)
        return abs(y - f) + abs(x - c)
    return nota


def choca(*que):
    return lambda j, v: v == 1 and j.b(0xF17E) & 0xF0 in que


@escena
def muerte_bola(d):
    muerte(d, "muerte_bola", 0, choca(0x10, 0x20, 0x30), lambda j: 0)


@escena
def muerte_mariposa(d):
    def nota(j):
        o = j.w(0xF160) - 0xF000
        return cerca(o >> 5, o & 15)(j)
    muerte(d, "muerte_mariposa", 0, choca(0x80), nota)


@escena
def muerte_bocanada(d):
    muerte(d, "muerte_bocanada", 1, choca(0xA0), cerca(8, 1))


@escena
def muerte_arania(d):
    def nota(j):
        return abs(hombre(j)[1] - (j.w(0xF164) & 15)) + 8 - hombre(j)[0]
    muerte(d, "muerte_arania", 2, lambda j, v: v == 1 and j.b(0xF17E) == 0xB1, nota)


@escena
def muerte_escupitajo(d):
    def nota(j):
        return abs(hombre(j)[1] - (j.w(0xF164) & 15)) + abs(8 - hombre(j)[0])
    muerte(d, "muerte_escupitajo", 2, lambda j, v: v == 1 and j.b(0xF17E) == 0xB2, nota)


@escena
def muerte_arriba(d):
    """La fila de arriba: el juego vacia cada paso una de sus casillas, y si el hombre esta en ella, muere sin que lo toque nada."""
    muerte(d, "muerte_arriba", 0, lambda j, v: v == 1 and not j.b(0xF17E) and hombre(j)[0] == 0, lambda j: hombre(j)[0])


@escena
def muerte_tiempo(d):
    muerte(d, "muerte_tiempo", 0, lambda j, v: v == 2, lambda j: 0, 12.0)


@escena
def final(d):
    """Los tres hombres perdidos, la musica del final y la demostracion otra vez."""
    p = en_marcha()
    for n in (2, 1):
        for q in jugador.piensa(p.j, choca(0x10, 0x20, 0x30), nota=lambda j: 0):
            v = p.paso(*q)
        p.tras(v)
    p.fotos = p.fotos[-1:]
    for q in jugador.piensa(p.j, choca(0x10, 0x20, 0x30), nota=lambda j: 0):
        v = p.paso(*q)
    assert not p.tras(v)
    p.j.demo()
    p.m.hasta(550)
    p.mira()
    for _ in range(12):
        p.paso()
    graba(p, d + "final.gif", p.fotos[0][0])


# ------------------------------------------------------------ cada cosa que se mueve, de cerca
def zona(f0, c0, f1, c1):
    """Las casillas de la fila f0 a la f1 y de la columna c0 a la c1, en puntos."""
    return c0 * 16, 16 + f0 * 16, c1 * 16 + 16, 32 + f1 * 16


def aguanta(j, teclas):
    """Cuantos pasos hay que esperar quieto para que esas teclas no acaben con una bola en la cabeza."""
    for n in range(100):
        k = j.copia()
        if not any(k.paso(*q) for q in [(0, 0)] * n + teclas):
            return n
    raise RuntimeError("no hay manera")


def vivo(j, pasos):
    """Teclas para seguir vivo ese numero de pasos, sin acabar la pantalla."""
    return jugador.piensa(j, lambda j, v: j.b(0xF140) == 256 - pasos and not v, nota=lambda j: 0)


def trozo(d, nombre, n, teclas, z, amplia=3):
    p = en_marcha(n)
    for q in [(0, 0)] * aguanta(p.j, teclas):
        p.paso(*q)
    p.fotos = p.fotos[-1:]
    for q in teclas:
        if p.paso(*q):
            raise RuntimeError("ha acabado antes de tiempo")
    p.m.hasta_pc(0xE800)
    graba(p, d + nombre + ".gif", zona=zona(*z), n=amplia)
    return p


CAE = [(0, 0)] * 7                                                     # de la fila 2 al suelo de la cueva


@escena
def anda(d):
    """Cae, anda a la derecha, se da la vuelta y anda a la izquierda."""
    trozo(d, "anda", 0, CAE + [(3, 0)] * 4 + [(7, 0)] * 6 + [(0, 0)] * 2, (6, 5, 9, 11))


@escena
def salta(d):
    """Salto recto, salto a la derecha y salto a la izquierda."""
    trozo(d, "salta", 0, CAE + [(1, 0)] + [(0, 0)] * 4 + [(2, 0)] * 2 + [(0, 0)] * 4 + [(8, 0)] * 2 + [(0, 0)] * 4, (6, 5, 9, 11))


def se_ven(j, teclas):
    """Hacia que lados se ve el taladro en el aire con esas teclas"""
    k, r = j.copia(), set()
    for q in teclas:
        if k.primera_mitad(*q):
            return set()
        r |= {v & 15 for v in k.r[:0x130] if v & 0xF0 == 0xC0}
        k.segunda_mitad()
        k.quita_taladro()
    return r


@escena
def taladro(d):
    """El taladro al aire hacia los cuatro lados (hacia abajo, cayendo) y rompiendo una bola."""
    j = en_marcha().j
    for a in range(1, 6):
        for b in range(2, 30):
            k = [(0, 0)] * a + [(5, 1)] + [(0, 0)] * b + [(7, 1), (0, 0), (1, 1), (0, 0), (3, 0), (3, 1), (0, 0), (5, 1)] + [(0, 0)] * 4
            if se_ven(j, k) == {1, 3, 5, 7}:
                return trozo(d, "taladro", 0, k, (3, 5, 9, 11))
    raise RuntimeError("no hay manera")


@escena
def mariposa(d):
    trozo(d, "mariposa", 0, [(0, 0)] * 48, (4, 0, 9, 15), 2)


@escena
def surtidores(d):
    trozo(d, "surtidores", 1, [(0, 0)] * 40, (6, 0, 9, 15), 2)


def seguido(d, nombre, n, pasos, z, amplia):
    p = en_marcha(n)
    for q in vivo(p.j, pasos):
        p.paso(*q)
    p.m.hasta_pc(0xE800)
    graba(p, d + nombre + ".gif", zona=zona(*z), n=amplia)


@escena
def arania(d):
    """Va detras del hombre por la fila de abajo y escupe."""
    seguido(d, "arania", 2, 70, (5, 0, 9, 15), 2)


@escena
def bolas(d):
    """Quince segundos esquivando: caen bolas de los tres colores, ruedan y se amontonan."""
    seguido(d, "bolas", 3, 76, (0, 0, 9, 15), 2)


def main(d, *cuales):
    os.makedirs(d, exist_ok=True)
    for n in cuales or ESCENAS:
        ESCENAS[n](os.path.join(d, ""))


if __name__ == "__main__":
    main(*(sys.argv[1:] or ["work/web"]))
