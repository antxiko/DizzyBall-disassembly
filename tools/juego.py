#!/usr/bin/env python3
"""El juego escrito otra vez, a partir del listado: el tablero, el hombre, las bolas y los bichos, y la pantalla dibujada con las
losetas de la cinta. Cada metodo lleva la direccion de la rutina (src/dizzyball.asm) o la linea del programa (src/ball.bas) que
transcribe. Lo unico que no sale de la cinta son las letras de los avisos y los numeros al azar: los dos son la ROM del ordenador.

    j = Juego(bios); j.presenta(); j.empieza(); j.pantalla(); j.paso(3, 0); j.imagen().save("x.png")
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from lienzo import Lienzo  # noqa: E402

DIB, COL = F.losetas()
SONIDOS = {n: F.B(0xE900 + 16 * i, 13) for i, n in enumerate(("rueda", "rompe", "farol", "salto", "muerte", "paso"))}
# 0xE619: de lo que hay en la casilla a su primera loseta
LOSETA = {0x00: 0x00, 0x01: 0x00, 0x11: 0x04, 0x12: 0x08, 0x21: 0x0C, 0x22: 0x10, 0x31: 0x14, 0x32: 0x18, 0x40: 0x1C, 0x41: 0x20, 0x51: 0x40, 0x52: 0x44,
          0x61: 0x48, 0x62: 0x4C, 0x71: 0x50, 0x72: 0x50, 0x81: 0x34, 0x82: 0x38, 0x83: 0x3C, 0x91: 0x24, 0xD1: 0x28, 0xA1: 0x58, 0xA2: 0x5C, 0xA3: 0x54,
          0xB1: 0x2C, 0xB2: 0x30, 0xC1: 0xAE, 0xC3: 0xB2, 0xC5: 0xB6, 0xC7: 0xBA}
CELDAS = [f * 32 + c for f in range(10) for c in range(16)]            # el tablero, contado desde 0xF000
HOMBRE = (0x50, 0x60, 0x70)


class Juego:
    def __init__(self, bios):
        self.bios = bios
        self.r = bytearray(0x200)                                      # la memoria de 0xF000 a 0xF1FF
        self.nom = bytearray(768)                                      # que loseta va en cada sitio de la pantalla
        self.lz = Lienzo(4)
        self.sonido = None                                             # si es una lista, los sonidos que van saliendo
        self.basic = dict(boy=0, bf=0, c0=0, c2=0, ci=0)

    def copia(self):
        """Otro igual, solo para pensar: comparte los dibujos."""
        o = object.__new__(Juego)
        o.bios, o.lz, o.sonido = self.bios, self.lz, None
        o.r, o.nom, o.basic = bytearray(self.r), self.nom, dict(self.basic)
        return o

    # ------------------------------------------------------------ la memoria
    def w(self, a):
        return self.r[a - 0xF000] | self.r[a - 0xEFFF] << 8

    def pw(self, a, v):
        self.r[a - 0xF000], self.r[a - 0xEFFF] = v & 255, v >> 8 & 255

    def b(self, a):
        return self.r[a - 0xF000]

    def pon(self, a, v):
        if 0xF000 <= a < 0xF200:                                       # lo que apunta a la ROM se pierde
            self.r[a - 0xF000] = v & 255

    def _suena(self, n):
        if self.sonido is not None:
            self.sonido.append(n)

    # ------------------------------------------------------------ azar, cuentas y puntos
    def cuenta(self):
        """0xE000"""
        a = self.b(0xF140) - 1 & 255
        for i, m in enumerate((255, 15, 7, 3, 1)):
            self.pon(0xF140 + i, a & m)

    def azar(self):
        """0xE018"""
        p = (self.w(0xF145) or 0x3000) - 1
        self.pw(0xF145, p)
        self.pon(0xF147, self.bios[p])
        return self.bios[p]

    def suma(self, n):
        """0xE047"""
        p = self.w(0xF148) + n & 0xFFFF
        self.pw(0xF148, p)
        for i, c in enumerate("%05d0" % p):
            self.pon(0xF14A + i, int(c))

    @staticmethod
    def fuera(o):
        """0xE0F8, con la casilla contada desde 0xF000"""
        if o & 16 and o & 15 in (0, 15):
            return 1 if not o & 15 else 2
        return 3 if o < 0 else 4 if o >= 0x130 else 0

    # ------------------------------------------------------------ las bolas
    def libre(self, o):
        """0xE140"""
        return (not self.r[o] & 0xF0 or self.r[o] & 0xF0 in HOMBRE) and not self.fuera(o) if o >= 0 else False

    def mueve_bola(self, o):
        """0xE163: 0 quieta, 1 cae, 2 rueda"""
        t = self.r[o] & 0xF0
        if self.libre(o + 32):
            a, d = 1, o + 32
        else:
            izq = self.libre(o - 1) and self.libre(o + 31)
            der = self.libre(o + 33) and self.libre(o + 1)
            if izq and der:
                der = self.azar() & 1
            elif not izq and not der:
                return 0
            a, d = 2, o + 1 if der else o - 1
            self._suena("rueda")
        self.r[d], self.r[o] = t | a, 1
        return a

    def bolas(self):
        """0xE218"""
        r = self.r
        for o in CELDAS:
            if r[o] == 1 or r[o] & 0xF0 == 0x40:
                r[o] = 0
        i = 144
        while i:
            i -= 1
            o = CELDAS[i]
            if r[o] & 0xF0 in (0x10, 0x20, 0x30) and self.mueve_bola(o) == 2:
                i = max(i - 1, 0)                                      # 0xE259: se salta la siguiente
        c, n = self.azar() & 15, self.b(0xF140)                        # 0xE0C8
        r[c] = 0x32 if not n & 31 else 0x22 if not n & 15 else 0x12 if not n & 7 else 0

    # ------------------------------------------------------------ el hombre
    def _hombre_a(self, o):
        """0xE317, y 0xE327 si cabe"""
        if o < 0 or self.r[o] & 0xF0 not in (0, 0x80) or self.fuera(o):
            return
        self._llega(o)

    def _llega(self, o):
        self.pw(0xF159, 0xF000 + o)
        k = self.b(0xF15C) & 0xF0
        if self.b(0xF158) and k != 0x70:
            self.pon(0xF15C, k | 2)

    def hombre(self):
        """0xE263"""
        r, o = self.r, self.w(0xF159) - 0xF000
        r[o] = 1
        s = self.b(0xF15B)
        if s:
            self.pon(0xF15B, 0)
            return self._hombre_a(o - 32 + (s == 2) - (s == 3))
        ab = o + 32
        if not self.fuera(ab) and r[ab] & 0xF0 in (0, 0xC0):
            return self._hombre_a(ab)
        if self.b(0xF157):
            return self._hombre_a(ab)
        d = self.b(0xF158)
        if d not in (1, 2, 3, 7, 8):
            return
        if d != 1:
            e, k = (0x60 if d < 4 else 0x50), self.b(0xF15C) & 0xF0
            if k != e:
                self.pon(0xF15C, 0x71 if k == 0x50 else 0x72)
                return self._llega(o)
        if d in (3, 7):
            return self._hombre_a(o + (1 if d == 3 else -1))
        self.pon(0xF15B, 3 if d == 8 else d)
        self._suena("salto")
        self._hombre_a(o - 32)

    def taladra(self):
        """0xE33E"""
        o, d = self.w(0xF159) - 0xF000, self.b(0xF158)
        if d not in (1, 3, 5, 7):
            return
        if d in (3, 7):
            k = self.b(0xF15C) & 0xF0
            if k != 0x70 and d != (7 if k == 0x50 else 3):
                return
        o += {1: -32, 5: 32, 3: 1, 7: -1}[d]
        if self.fuera(o):
            return
        t = self.r[o] & 0xF0
        if t == 0:
            v = 0xC0 | d
        elif t == 0x90:
            self.suma(20)
            self._suena("farol")
            self.pon(0xF166, 255)
            self.barra()
            if self.b(0xF15F):
                self.pon(0xF15F, self.b(0xF15F) - 1)
            v = 0x41
        elif t in (0x10, 0x20):
            self.suma(1 if t == 0x10 else 5)
            self.pon(0xF166, min(255, self.b(0xF166) + (8 if t == 0x10 else 32)))
            self.barra()
            self._suena("rompe")
            v = 0x40
        else:
            return
        self.r[o] = v
        self.pw(0xF15D, 0xF000 + o)

    # ------------------------------------------------------------ los bichos
    def mariposa(self):
        """0xE3CE"""
        a = self.w(0xF160)
        self.pon(a, 1)
        if a < 256:
            return
        n = self.b(0xF142)
        self.pon(0xF162, 0x82 if n & 1 else 0x83 if n & 2 else 0x81)
        if not n:
            z = self.azar() & 7
            o = a - 0xF000
            if z == 1:
                o += 32
            elif z == 2:
                o -= 32
            elif z:
                o -= 1
                if o & 31 == 31:
                    o &= ~16
            if 0xA0 <= o < 0x120:
                a = 0xF000 + o
            self.pw(0xF160, a)
        self.pon(a, self.b(0xF162))

    def surtidores(self):
        """0xE43A"""
        if self.b(0xF163):
            n = self.b(0xF141)
            self.r[0x10E if n & 8 else 0x101] = 0xA1 if n & 2 else 0xA2 if n & 4 else 1

    def arania(self):
        """0xE461"""
        a, n = self.w(0xF164), self.b(0xF140)
        if a < 256:
            return
        if not n & 16:
            if n & 4:
                self.pon(a - 32, 0xB2)
            elif n & 3 != 3:
                self.pon(a - 32, 1)
            return
        if n & 7:
            return
        self.pon(a, 1)
        h, c = self.b(0xF159) & 15, a & 15
        b = a + (h > c) - (h < c)
        if self.b(b) in (0x91, 0xB1):
            b = a
        self.pw(0xF164, b)
        self.pon(b, 0xB1)

    # ------------------------------------------------------------ el tiempo
    def barra(self):
        """0xE4D4"""
        t = self.b(0xF166)
        for i in range(32):
            self.r[0x180 + i] = min(8, t)
            t -= min(8, t)

    def gasta(self):
        """0xE4AE"""
        self.pon(0xF166, max(0, self.b(0xF166) - 1))
        self.barra()

    def quieto(self):
        """0xE4F2"""
        k = self.b(0xF15C)
        self.pon(0xF15C, {0x71: 0x61, 0x72: 0x51, 0x52: 0x51, 0x62: 0x61}.get(k, k))

    def guion(self):
        """0xE516"""
        a = self.w(0xF168)
        if a & 255 < 0x60:
            a = 0xE9FF
        self.pon(0xF158, F.B(a)[0])
        self.pon(0xF157, F.B(a - 1)[0])
        self.pw(0xF168, a - 2)

    # ------------------------------------------------------------ un paso
    def primera_mitad(self, dire=0, disparo=0):
        """0xE800 hasta que acaba el primer pinta_tablero. Devuelve lo que ha pasado (0xF17F)"""
        self.mariposa()
        self.surtidores()
        self.arania()
        self.gasta()
        self.cuenta()
        self.bolas()
        v = self.b(self.w(0xF159))                                     # 0xE772
        self.pon(0xF17E, v)
        if v & 0xF0 not in HOMBRE:
            self.pon(0xF17F, 1)
        if not self.b(0xF17F):
            if self.b(0xF156) == 0xFF:
                self.guion()
            else:
                self.pon(0xF158, dire)
                self.pon(0xF157, 0xFF if disparo else 0)
            self.hombre()
            if self.b(0xF157):
                self.taladra()
            elif self.b(0xF158) in (3, 7):
                self._suena("paso")
            self.pon(self.w(0xF159), self.b(0xF15C))
            if not self.r[0x180]:
                self.pon(0xF17F, 2)
            if not self.b(0xF15F):
                self.pon(0xF17F, 3)
        if self.b(0xF17F) in (1, 2):
            self._suena("muerte")
        return self.b(0xF17F)

    def segunda_mitad(self):
        """De 0xE883 a 0xE895: el hombre parado, y fuera el taladro (sin pintarlo)"""
        self.quieto()

    def quita_taladro(self):
        """0xE889"""
        a = self.w(0xF15D)
        if a & 255 != 0x10:
            self.pon(a, 0)
            self.pon(0xF15D, 0x10)

    def paso(self, dire=0, disparo=0):
        """El paso entero, sin pintar."""
        v = self.primera_mitad(dire, disparo)
        if not v:
            self.segunda_mitad()
            self.quita_taladro()
        return v

    # ------------------------------------------------------------ la pantalla
    def _nom(self, v, l):
        self.nom[v - 0x1800] = l

    def _dibujo(self, v, l):
        """0xE5DE"""
        for i, d in enumerate((0, 1, 32, 33)):
            self._nom(v + d, l + i)

    def pinta_tablero(self):
        """0xE713"""
        for o in CELDAS:
            self._dibujo(0x1840 + (o >> 5) * 64 + (o & 15) * 2, LOSETA.get(self.r[o], 0))

    def pinta_barra(self):
        """0xE729"""
        for i in range(32):
            self._nom(0x1820 + i, 0xA0 | self.r[0x180 + i])

    def pinta_puntos(self, v=0x1813):
        """0xE73C; en 0x1806, el record: 0xE741"""
        for i in range(6):
            self._nom(v + i, 0x60 | self.r[0x14A + i])

    def pinta_pantalla(self, suma):
        """0xE7A4"""
        n = self.b(0xF150) + suma & 255
        self.pon(0xF150, n)
        for i, c in enumerate(divmod(n, 10)):
            self.pon(0xF151 + i, c)
            self._nom(0x181D + i, 0x60 | c)

    def record(self):
        """0xE754"""
        p = max(self.w(0xF148), self.w(0xF170))
        self.pw(0xF170, p)
        self.pw(0xF148, p)
        self.suma(0)
        self.pinta_puntos(0x1806)

    def pinta_paso(self):
        """La barra, los puntos y el tablero: 0xE859 a 0xE865"""
        if self.b(0xF17F) != 1:
            self.pinta_barra()
            self.pinta_puntos()
        self.pinta_tablero()

    def cartel(self):
        """0xE8AF"""
        for i in range(16):
            self._nom(0x1897 - i, 0xF6 - i)

    def pinta_choque(self, l):
        """0xE7D0, en la casilla del hombre"""
        o = self.w(0xF159) - 0xF000
        self._dibujo(0x1840 + (o >> 5) * 64 + (o & 15) * 2, LOSETA.get(l, 0))

    def indices(self):
        """256 x 192 indices de color. El color 0 deja ver el del borde, el 10."""
        o, pat, col = bytearray(256 * 192), self.lz.pat, self.lz.col
        for i, l in enumerate(self.nom):
            b = (i >> 8) * 2048 + l * 8
            for y in range(8):
                p, c = pat[b + y], col[b + y]
                t, f = c >> 4 or 10, c & 15 or 10
                q = (i >> 5) * 2048 + y * 256 + (i & 31) * 8
                for x in range(8):
                    o[q + x] = t if p & 0x80 >> x else f
        return bytes(o)

    def imagen(self):
        return imagen(self.indices())

    # ------------------------------------------------------------ el programa en BASIC
    def presenta(self):
        """Lineas 230 a 330, y la rutina 0xEF00: la espera mientras entra DATA-2"""
        z = self.lz
        for t in range(3):                                             # 0xEF0B a 0xEF50
            z.pat[t * 2048:t * 2048 + 1536], z.col[t * 2048:t * 2048 + 1536] = DIB, COL
        self.nom[:] = bytes([0x6A]) * 64 + bytes(640) + bytes([0x6A]) * 64
        for v, n, l in ((0x1801, 4, 0x6C), (0x180D, 5, 0x70), (0x181B, 1, 0x75), (0x1AC1, 6, 0x78), (0x1AE1, 6, 0x7E), (0x1AC9, 13, 0x84), (0x1AE9, 13, 0x92)):
            for i in range(n):
                self._nom(v + i, l + i)
        for i in range(32):
            self._nom(0x1880 + i, 0xE0 + i)
            self._nom(0x1A40 + i, 0xE0 + i)
        self.letrero(64, 56, 300, 6)
        self.letrero(16, 184, 320, 3)
        for v, l in ((0x194E, 4), (0x194F, 5), (0x196E, 6), (0x196F, 7)):
            self._nom(v, l)

    def letrero(self, x, y, linea, color):
        """Lineas 290 a 320, 350 y 360: una franja negra y el texto de esa linea encima, con las letras de la BIOS"""
        t = F.lineas()[linea][1]
        i = t.index(b"\x22") + 1
        self.lz.caja(0, y, 255, y + 7, 1)
        self.lz.pset(x, y, 1)
        l = self.bios[4] | self.bios[5] << 8
        self.lz.escribe(x, y, t[i:t.index(b"\x22", i)], self.bios[l:l + 2048], color)

    def espera(self):
        """Lineas 350 a 380"""
        self.letrero(65, 56, 360, 2)
        self.pw(0xF145, 0x3FFF)

    def _comunes(self):
        for a, v in ((0x15B, 0), (0x15D, 0x10), (0x15E, 0xF0), (0x15F, 3), (0x17F, 0)):
            self.r[a] = v

    def demo(self):
        """Lineas 540 y 1440 a 1650"""
        self.suma(0)
        self.demo_monta()

    def demo_monta(self):
        self.r[0x16A] = 7
        self.cueva()
        self.r[0x47] = 0x51
        self.pon(0xF15B, 0)
        self.pinta_tablero()
        for a, v in ((0x156, 0xFF), (0x166, 0x7F), (0x163, 0), (0x15C, 0x61)):
            self.r[a] = v
        self.r[0x165] = 0
        self.pw(0xF160, 0xF0ED)
        self.pw(0xF168, 0xE9FF)
        self.pw(0xF148, 0)
        self._comunes()

    def demo_otra(self):
        """Lineas 1680 y 1690"""
        self.demo_monta()
        self.suma(0)
        self.pinta_puntos()
        self.cartel()

    def empieza(self):
        """Lineas 560 y 590 a 640, y 390 a 430: el record, los puntos a cero y la primera pantalla"""
        self.r[0x156] = 0
        self.pw(0xF145, 0x3FFF)
        self.pon(0xF150, 0)
        self.basic = dict(boy=3, bf=0, c0=1, c2=0, ci=0)
        self.pinta_hombres()
        self.record()
        self.pw(0xF148, 0)
        self.suma(0)
        self.pinta_puntos()
        self.pinta_pantalla(1)

    def pinta_hombres(self):
        """Lineas 1120 a 1230"""
        for i in range(6):
            self._nom(0x1AD8 + i, 0x6A)
            self._nom(0x1AF8 + i, 0x6A)
        if self.basic["boy"] <= 0:
            self.basic["c2"] = 1
        for i in range(max(self.basic["boy"] - 1, 0)):
            self._dibujo(0x1AD8 + 2 * i, 0xAA)

    def cueva(self):
        """0xE530"""
        r = self.r
        for o in CELDAS:
            r[o] = 0
        for f in range(1, 10):
            r[f * 32:f * 32 + 16] = b"\x11" * 16
        for c in (0, 5, 10, 15):
            r[0x120 + c] = 0x91
        for f in range(self.b(0xF16A)):
            r[0x22 + f * 32:0x2E + f * 32] = bytes(12)
        self.pw(0xF159, 0xF047)

    def rocas(self):
        """0xE583"""
        r = self.r
        for o in CELDAS:
            r[o] = 0
        for p in (0x20, 0x61, 0xA0, 0xE1):
            for c in range(8):
                r[p + 2 * c] = 0xD1
        for p in (0x61, 0x6D, 0x120, 0x12F):
            r[p] = 0x91
        r[:16] = b"\x11" * 16
        self.pw(0xF159, 0xF127)
        self.pon(0xF15B, 0)
        self.pon(0xF15C, 0x51)
        self.r[0x127] = 0x51

    def pantalla(self):
        """Linea 440: la pantalla que dice C0, montada y pintada"""
        c, r = self.basic["c0"], self.r
        if c < 4:
            self.pon(0xF16A, max(3, 8 - self.basic["ci"]))
            self.cueva()
            r[0x47] = 0x51
            for o, v in {1: ((0xED, 0x81),), 2: ((0x121, 0xA3), (0x12E, 0xA3)), 3: ((0x128, 0xB1),)}[c]:
                r[o] = v
        else:
            self.rocas()
            self.basic["ci"] += 1
        r[0x140] = 0
        self._comunes()
        r[0x15C] = 0x51
        r[0x161] = r[0x163] = r[0x165] = 0
        r[0x166] = 129
        self.gasta()
        self.pinta_barra()
        self.pinta_tablero()
        if c < 4:
            self.pw(0xF160, 0xF0ED)
        if c == 2:
            r[0x163] = 1
        if c == 3:
            self.pw(0xF164, 0xF128)

    def acaba(self, v):
        """Lineas 480 a 520: muerto (1), sin tiempo (2) o pantalla acabada (3). Devuelve si sigue la partida"""
        b = self.basic
        if v == 3:
            self.suma(200)
            self.pinta_puntos()
            b["c0"] = b["c0"] % 4 + 1
        else:
            b["boy"] -= 1
            if not b["boy"]:
                b["c2"] = 1
        if not b["bf"] and self.w(0xF148) > 1000:
            b["boy"] += 1
            b["bf"], b["c2"] = 1, 0
        self.pinta_hombres()
        if b["c2"]:
            self.record()
            self.pw(0xF148, 0)
            return False
        if v == 3:
            self.pinta_pantalla(1)
        return True


def imagen(ind, ancho=256, alto=192):
    from PIL import Image
    import vdp
    im = Image.frombytes("P", (ancho, alto), bytes(ind))
    im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
    return im
