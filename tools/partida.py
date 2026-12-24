#!/usr/bin/env python3
"""La cinta ejecutada (tools/maquina.py) y el juego escrito otra vez (tools/juego.py), a la vez: cada vez que el juego acaba de pintar,
se comparan los 256 x 192 puntos, el tablero y las variables. Si algo no coincide, Distinta.

Donde se para, del listado: 0xE800 empieza un paso; 0xE878 pintado por primera vez; 0xE889 por segunda; 0xE870 ha pasado
algo (0xF17F). Y las lineas 340, 390, 450, 480, 500 y 550 del programa.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from juego import Juego  # noqa: E402
from maquina import CICLOS_CUADRO, Maquina  # noqa: E402

DIRECCION = {0: (), 1: ("arriba",), 2: ("arriba", "derecha"), 3: ("derecha",), 5: ("abajo",), 7: ("izquierda",), 8: ("arriba", "izquierda")}
# lo que se compara de la memoria, ademas del tablero: todas las variables que escribe el codigo maquina
VARIABLES = list(range(0x140, 0x14F)) + list(range(0x150, 0x153)) + list(range(0x156, 0x160)) + list(range(0x160, 0x16A)) + [0x170, 0x171, 0x17E, 0x17F] + list(range(0x180, 0x1A0))


class Distinta(Exception):
    pass


class Partida:
    def __init__(self, coteja=True):
        self.m = Maquina()
        self.j = Juego(self.m.bios)
        self.coteja, self.cotejos, self.fotos, self.pasos = coteja, 0, None, 0

    def segundos(self):
        return self.m.reloj / CICLOS_CUADRO / 60

    def mira(self, memoria=True):
        """Compara, y apunta la imagen (la dibujada desde la cinta) con el momento en que la maquina la tiene pintada."""
        i = self.j.indices()
        if self.coteja:
            v = self.m.indices()
            if i != v:
                k = [n for n in range(len(i)) if i[n] != v[n]]
                raise Distinta("%d puntos distintos en la linea %d, PC %04X, paso %d; el primero (%d,%d): %d y no %d" % (
                    len(k), self.m.w(0xF41C), self.m.z.pc, self.pasos, k[0] % 256, k[0] // 256, i[k[0]], v[k[0]]))
            if memoria:
                self.mira_memoria()
            self.cotejos += 1
        if self.fotos is not None:
            self.fotos.append((self.segundos(), i))

    def mira_memoria(self):
        a, b = bytes(self.m.mem[0xF000:0xF1A0]), self.j.r
        k = [n for n in [f * 32 + c for f in range(10) for c in range(16)] + VARIABLES if a[n] != b[n]]
        if k:
            raise Distinta("paso %d, PC %04X: " % (self.pasos, self.m.z.pc) + ", ".join("%04X es %02X y sale %02X" % (0xF000 + n, a[n], b[n]) for n in k[:12]))

    # ------------------------------------------------------------ de encender a la demostracion
    def presenta(self):
        m, j = self.m, self.j
        m.arranca()
        m.hasta(340)
        j.presenta()
        self.mira(False)
        m.hasta(350)
        # lo que nadie pone a cero antes de empezar: queda lo que hubiera en la memoria
        for a in (0x140, 0x141, 0x142, 0x143, 0x144, 0x147, 0x150, 0x151, 0x152, 0x157, 0x158, 0x162, 0x164, 0x160, 0x17E):
            j.r[a] = m.mem[0xF000 + a]
        for a in range(0x180, 0x1A0):
            j.r[a] = m.mem[0xF000 + a]
        m.hasta(390)
        j.espera()
        self.mira(False)
        j.demo()
        m.hasta(550)
        self.mira()

    # ------------------------------------------------------------ los pasos
    def paso(self, dire=0, disparo=0):
        """Un paso con esas teclas. Devuelve lo que ha pasado: 0, 1, 2 o 3"""
        m, j = self.m, self.j
        self.pasos += 1
        m.hasta_pc(0xE800)
        m.pulsa(*DIRECCION[dire] + (("espacio",) if disparo else ()))
        demo = j.b(0xF156) == 0xFF
        v = j.primera_mitad(dire, disparo)
        j.pinta_paso()
        q = m.mem[0xF17F] if m.hasta_pc(0xE878, 0xE870) == 0xE870 else 0
        m.pulsa()
        if q != v:
            raise Distinta("paso %d: %d, y el juego dice %d" % (self.pasos, q, v))
        self.mira()
        if v in (1, 2):
            return self._muere(v)
        if v:
            return v
        j.segunda_mitad()
        j.pinta_tablero()
        m.hasta_pc(0xE889)
        self.mira()
        j.quita_taladro()
        if demo:
            j.cartel()
            m.hasta_pc(0xE8C5)
            self.mira()
        return 0

    def _muere(self, v):
        """0xE7DC: el hombre y lo que lo ha matado, por turnos. Una imagen de cada cuadro."""
        m, j = self.m, self.j
        m.hasta_pc(0xE877)
        t, fin = self.ultima(), self.segundos()
        if self.fotos is not None:
            n = 0
            while t + 1 / 30 < fin:
                t += 1 / 30
                j.pinta_choque(j.b(0xF17E if n & 1 else 0xF15C))
                self.fotos.append((t, j.indices()))
                n += 1
        j.pinta_choque(j.b(0xF17E))
        self.mira()
        return v

    def ultima(self):
        return self.fotos[-1][0] if self.fotos else self.segundos()

    # ------------------------------------------------------------ el programa
    def empieza(self):
        """La barra de espacio en la demostracion."""
        m, j = self.m, self.j
        m.pulsa("espacio")
        m.hasta(590)
        m.pulsa()
        m.hasta(440)
        j.empieza()
        self.mira()
        self.monta()

    def monta(self):
        m, j = self.m, self.j
        m.hasta(450)
        j.pantalla()
        self.mira()

    def tras(self, v):
        """Despues de un paso que ha acabado con algo. Devuelve si sigue la partida"""
        m, j = self.m, self.j
        if v == 3:
            m.hasta(1330)
            j2 = j.copia()
            j2.nom = bytearray(j.nom)
            j2.suma(200)
            j2.pinta_puntos()
            self.j = j2
            self.mira()
            self.j = j
        sigue = j.acaba(v)
        if not sigue:
            m.hasta(390)
            self.mira()
            return False
        m.hasta(440)
        self.mira()
        self.monta()
        return True

    def tras_suelto(self, v):
        """Lo mismo que tras(), sin mirar nada por el camino: para grabar el sonido."""
        self.j.acaba(v)
        self.m.hasta(450)
        self.j.pantalla()

    def pon(self, a, v):
        """Cambia un byte de la memoria en los dos sitios. Lo que salga de aqui no se ha jugado: se dice."""
        self.m.mem[a] = v
        self.j.pon(a, v)

    def variables(self):
        v = self.m.variables()
        return {k: int(v[n]) for k, n in (("boy", "BO!" if "BO!" in v else "BO#"), ("bf", "BF#"), ("c0", "C0#"), ("c2", "C2#"), ("ci", "CI#"))}
