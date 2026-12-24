"""La cinta ejecutada con una BIOS de verdad, y a la vez el juego escrito desde el listado. Sin BIOS, falla."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import jugador  # noqa: E402
from juego import SONIDOS, Juego  # noqa: E402
from partida import Partida  # noqa: E402
from sonidos import efectos  # noqa: E402

BOLA = (0x10, 0x20, 0x30)


def nueva(demo=1):
    p = Partida()
    p.presenta()
    for _ in range(demo):
        p.paso()
    p.empieza()
    return p


def juega(p, fin=None, nota=jugador.nota):
    for q in jugador.piensa(p.j, fin, nota=nota):
        v = p.paso(*q)
    return v


def muere(p):
    return juega(p, lambda j, v: v == 1 and j.b(0xF17E) & 0xF0 in BOLA, lambda j: 0)


def hombre(j):
    o = j.w(0xF159) - 0xF000
    return o >> 5, o & 15


class Cotejo(unittest.TestCase):
    def test_demostracion_entera(self):
        """Pantalla, tablero y variables iguales en cada paso, hasta que muere y vuelve a empezar"""
        p = Partida()
        p.presenta()
        n = 1
        while not p.paso():
            n += 1
        print("\n  demostracion: %d pasos, %d pantallas iguales, 0 puntos distintos" % (n, p.cotejos))
        self.assertGreater(n, 100)

    def test_ocho_pantallas_jugadas(self):
        p = nueva()
        for n in range(8):
            self.assertEqual(juega(p), 3)
            self.assertTrue(p.tras(3))
            self.assertEqual(p.variables(), p.j.basic)
        print("\n  8 pantallas en %d pasos, %d pantallas iguales, 0 puntos distintos" % (p.pasos, p.cotejos))
        self.assertEqual((p.j.basic["ci"], p.j.basic["boy"], p.j.basic["bf"]), (2, 4, 1))

    def test_final_de_partida(self):
        p = nueva()
        for boy in (2, 1):
            self.assertTrue(p.tras(muere(p)))
            self.assertEqual(p.variables()["boy"], boy)
        self.assertFalse(p.tras(muere(p)))

    def test_efectos_en_su_paso(self):
        """Los mismos sonidos, en el mismo orden, que escribe el PSG"""
        p = nueva()
        p.m.sonidos()
        p.j.sonido = []
        for q in jugador.piensa(p.j):
            p.paso(*q)
        r = [n for _, n in efectos(p.m.sonidos())]
        print("\n  %d efectos: %s" % (len(r), ", ".join("%s %d" % (n, r.count(n)) for n in SONIDOS)))
        self.assertEqual(r, p.j.sonido)
        self.assertGreater(len(r), 20)


class Fallos(unittest.TestCase):
    def test_la_fila_de_arriba_mata_sin_nada(self):
        p = nueva()
        v = juega(p, lambda j, v: v == 1 and not j.b(0xF17E) and hombre(j)[0] == 0, lambda j: hombre(j)[0])
        self.assertEqual((v, p.m.mem[0xF17E]), (1, 0))

    def test_encima_del_surtidor_mata_sin_bocanada(self):
        p = nueva()
        p.tras(juega(p))
        v = juega(p, lambda j, v: v == 1 and not j.b(0xF17E) and hombre(j) in ((8, 1), (8, 14)), lambda j: abs(hombre(j)[0] - 8) + hombre(j)[1] - 1)
        self.assertEqual((v, p.m.mem[0xF17E]), (1, 0))

    def test_los_puntos_de_la_demostracion_son_el_record(self):
        p = nueva(100)
        r = p.m.w(0xF170)
        print("\n  record al empezar la primera partida: %d" % (r * 10))
        self.assertGreater(r, 0)
        self.assertEqual(p.m.w(0xF148), 0)

    def test_perder_en_la_cuarta_pantalla_la_hace_mas_dificil(self):
        p = nueva()
        for _ in range(3):
            p.tras(juega(p))
        self.assertEqual((p.variables()["c0"], p.variables()["ci"]), (4, 1))
        p.tras(muere(p))
        self.assertEqual((p.variables()["c0"], p.variables()["ci"]), (4, 2))

    def test_la_partida_es_siempre_la_misma(self):
        a, b = nueva(1), None
        k = jugador.piensa(a.j)
        for q in k:
            a.paso(*q)
        m = bytes(a.m.mem[0xF000:0xF130])
        b = nueva(37)
        for q in k:
            b.paso(*q)
        self.assertEqual(m, bytes(b.m.mem[0xF000:0xF130]))

    def test_el_hombre_extra_salva_la_ultima_vida(self):
        """Con 10.010 puntos puestos a mano: lo demas, jugado"""
        p = nueva()
        p.tras(muere(p))
        p.tras(muere(p))
        self.assertEqual(p.variables()["boy"], 1)
        p.pon(0xF148, 1001 & 255)
        p.pon(0xF149, 1001 >> 8)
        self.assertTrue(p.tras(muere(p)))
        self.assertEqual((p.variables()["boy"], p.variables()["bf"]), (1, 1))

    def test_la_pantalla_100_y_los_puntos_que_dan_la_vuelta(self):
        """Con el numero de pantalla en 99 y 655.000 puntos, puestos a mano"""
        p = nueva()
        for q in jugador.piensa(p.j):
            v = p.paso(*q)
        p.pon(0xF150, 99)
        p.pon(0xF148, 65500 & 255)
        p.pon(0xF149, 65500 >> 8)
        p.tras(v)
        self.assertEqual(bytes(p.m.vram[0x181D:0x181F]), b"\x6A\x60")  # la loseta del marco y un 0
        self.assertEqual(p.m.w(0xF148), 65700 - 65536)


class Cuevas(unittest.TestCase):
    def test_seis_alturas(self):
        """La cueva de cada vuelta, con CI cambiada en la memoria del BASIC antes de montarla"""
        from maquina import Maquina
        m = Maquina()
        m.arranca()
        m.hasta(550)
        m.pulsa("espacio")
        m.hasta(440)
        m.pulsa()
        e = m.guarda()
        for ci in range(7):
            m.recupera(e)
            a = m.w(0xF6C2)
            while bytes(m.mem[a + 1:a + 3]) != b"CI":
                a += 3 + m.mem[a]
            m.mem[a + 3], m.mem[a + 4] = (0x41, ci << 4) if ci else (0, 0)
            m.hasta(450)
            j = Juego(m.bios)
            j.presenta()
            j.empieza()
            j.basic["ci"] = ci
            j.pantalla()
            t = [f * 32 + c for f in range(10) for c in range(16)]
            self.assertEqual([m.mem[0xF000 + o] for o in t], [j.r[o] for o in t], ci)


if __name__ == "__main__":
    unittest.main()
