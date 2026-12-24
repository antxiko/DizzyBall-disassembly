#!/usr/bin/env python3
"""Los sonidos: lo que la cinta ejecutada escribe en el PSG, con el tiempo en que lo escribe, a tools/psg_sintesis.py.

Los seis efectos del codigo maquina (0xE0A0 a 0xE0B9) se cogen de una partida jugada; las melodias, de las ordenes PLAY del programa.

    sonidos.py CARPETA
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import jugador  # noqa: E402
from juego import SONIDOS  # noqa: E402
from maquina import CICLOS_CUADRO  # noqa: E402
from partida import Partida  # noqa: E402

ORDEN = [r for r in range(13, 0, -1)]


def efectos(escrituras):
    """[(ciclo, nombre)] de los efectos que hay en una lista de escrituras: trece seguidas, del registro 13 al 1."""
    r, i, nombre = [], 0, {bytes(v): k for k, v in SONIDOS.items()}
    while i + 13 <= len(escrituras):
        t = escrituras[i:i + 13]
        if [q[1] for q in t] == ORDEN and bytes(q[2] for q in t) in nombre:
            r.append((t[0][0], nombre[bytes(q[2] for q in t)]))
            i += 13
        else:
            i += 1
    return r


def captura():
    """{nombre: (cuadros con sus escrituras, registros de antes)}"""
    p = Partida(False)
    m, r, regs = p.m, {}, {}

    def corta(nombre=None, cola=0):
        """Lo escrito desde la ultima vez. Si tiene nombre, se guarda por cuadros."""
        s, antes = m.sonidos(), dict(regs)
        for _, k, v in s:
            regs[k] = v
        if nombre:
            ini = s[0][0]
            c = [[] for _ in range((m.reloj - ini) // CICLOS_CUADRO + 1 + cola)]
            for t, k, v in s:
                c[(t - ini) // CICLOS_CUADRO].append((k, v))
            r[nombre] = c, antes
        return s

    p.presenta()
    p.paso()
    m.pulsa("espacio")
    m.hasta(860)
    m.pulsa()
    corta()
    m.hasta(900)
    corta("empieza_pantalla")                                          # 21 notas al azar: cada vez son otras
    m.hasta(450)
    p.j.empieza()
    p.j.pantalla()
    corta()
    # cuatro pantallas: la musiquilla, y al pasar de 10.000 puntos la del hombre extra
    for n in range(4):
        for q in jugador.piensa(p.j):
            v = p.paso(*q)
        corta()
        m.hasta(1320)
        corta()
        m.hasta(1340)
        if not n:
            corta("pantalla_acabada")
        corta()
        if n == 3:
            m.hasta(1360)
            corta("hombre_extra", 30)
        p.tras_suelto(v)
        corta()
    # los hombres, uno a uno
    while True:
        for q in jugador.piensa(p.j, lambda j, v: v == 1, nota=lambda j: 0):
            v = p.paso(*q)
        m.hasta(1250)
        corta()
        m.hasta(1270)
        if "hombre_menos" not in r:
            corta("hombre_menos")
        corta()
        if p.j.basic["boy"] == 1:
            break
        p.tras_suelto(v)
        corta()
    m.hasta(1430)
    corta("final")
    for n, b in SONIDOS.items():
        r["efecto_" + n] = [list(zip(ORDEN, b))] + [[] for _ in range(60)], {}
    return r


def main(d):
    import psg_sintesis as ps
    os.makedirs(d, exist_ok=True)
    for n, (c, regs) in captura().items():
        assert not ps.sonido_mudo(c), n
        ps.a_mp3(ps.sintetiza(c, 60, regs), os.path.join(d, n + ".mp3"))
        print("%s.mp3 %.1f s, %d escrituras en el PSG" % (n, len(c) / 60, sum(map(len, c))))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
