#!/usr/bin/env python3
"""La cinta ejecutada: un MSX1 (tools/maquina.c, compilado y manejado con ctypes) con la BIOS y el BASIC de un ordenador japones
de verdad, 32 KB que no se distribuyen (variable MSX_BIOS, o la de la carpeta de abajo). El programa entra con CLOAD y arranca con
RUN, tecleados en su teclado.

    m = Maquina(); m.arranca(); m.hasta(340); m.foto().save("x.png")
"""
import ctypes as ct
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import vdp  # noqa: E402

FUENTE, DLL = os.path.join(AQUI, "maquina.c"), os.path.join(RAIZ, "work", "maquina.dll")
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
JAPONESA = "FERPECT/FERPECT MSX1/MSX MSX - Firmware/National Matsushita CF-3300 MSX BIOS + BASIC v1.0 (1984)(Matsushita Electric Industrial)(JP)[MSX1.rom].rom"
CICLOS_CUADRO = 228 * 262
TECLAS = {"ctrl": (6, 1), "shift": (6, 0), "stop": (7, 4), "bs": (7, 5), "return": (7, 7), "espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5),
          "abajo": (8, 6), "derecha": (8, 7), "/": (2, 4), "esc": (7, 2), "tab": (7, 3), "select": (7, 6), "f1": (6, 5), "f2": (6, 6)}
TECLAS.update({str(n): (n // 8, n % 8) for n in range(10)})
TECLAS.update({c: ((22 + i) // 8, (22 + i) % 8) for i, c in enumerate("abcdefghijklmnopqrstuvwxyz")})


def bios():
    # bajo make, "~" puede ser otra carpeta: se busca tambien tres por encima del proyecto
    for r in (os.environ.get("MSX_BIOS"), os.path.join(os.path.expanduser("~/Documents"), JAPONESA), os.path.join(RAIZ, "..", "..", "..", JAPONESA)):
        if r and os.path.exists(r):
            with open(r, "rb") as f:
                return f.read()[:0x8000]
    return None


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Maquina:
    def __init__(self, cinta=None, kb=16):
        """cinta: los bytes de otro .cas en vez de dizzyball.cas. kb: la RAM, 16 o 64."""
        if not os.path.exists(DLL) or os.path.getmtime(DLL) < os.path.getmtime(FUENTE):
            subprocess.check_call([GCC, "-O2", "-shared", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                                      # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)                                # noqa: E731
        self.mem, self.vram, self.vr = v("ram", ct.c_uint8 * 65536), v("vram", ct.c_uint8 * 16384), v("vr", ct.c_uint8 * 8)
        self.teclas, self.z, self.orden = v("teclas", ct.c_uint8 * 16), v("z", Z), v("orden", ct.c_uint32 * 65536)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro, self._reloj = v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        self._para, self._parado = v("para", ct.c_uint8 * 65536), v("parado", ct.c_int)
        b = bios()
        assert b, "hace falta la ROM de una BIOS japonesa de MSX1 con su BASIC (variable MSX_BIOS)"
        ct.memmove(v("bios", ct.c_uint8 * 0x8000), b, 0x8000)
        c = cinta
        if not c:
            with open(os.path.join(RAIZ, "dizzyball.cas"), "rb") as f:
                c = f.read()
        ct.memmove(v("cinta", ct.c_uint8 * 65536), c, len(c))
        d.prepara()
        v("ram_desde", ct.c_int).value = 65536 - kb * 1024
        self.bios, self._para_pc = b, v("para_pc", ct.c_uint8 * 65536)
        v("n_cinta", ct.c_int).value = len(c)
        t = v("trampa", ct.c_int * 3)
        for i, e in enumerate((0xE1, 0xE4, 0xE7)):
            assert b[e] == 0xC3
            t[i] = b[e + 1] | b[e + 2] << 8

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def cuadros(self, n):
        self.d.corre(n)

    def _corre_hasta(self, donde, que, tope):
        fin = self.cuadro + tope
        for n in que:
            donde[n] = 1
        try:
            while self.cuadro < fin:
                self.d.corre(tope)
                if self._parado.value >= 0:
                    return self._parado.value & 0xFFFF
        finally:
            for n in que:
                donde[n] = 0
        raise RuntimeError("no llega a %s en %d cuadros: esta en la linea %d, PC %04X" % (que, tope, self.w(0xF41C), self.z.pc))

    def hasta(self, *lineas, tope=20000):
        """Corre hasta que vaya a empezar una orden de una de esas lineas del programa; devuelve cual."""
        return self._corre_hasta(self._para, lineas, tope)

    def hasta_pc(self, *pcs, tope=3000):
        """Corre hasta que vaya a ejecutar una de esas instrucciones; devuelve cual."""
        return self._corre_hasta(self._para_pc, pcs, tope)

    # ------------------------------------------------------------ el teclado
    def pulsa(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def toca(self, *que, dura=4, suelta=4):
        self.pulsa(*que)
        self.cuadros(dura)
        self.pulsa()
        self.cuadros(suelta)

    def escribe(self, texto):
        for c in texto:
            self.toca("return" if c == "\r" else c)

    def arranca_sin_run(self):
        """Enciende, CLOAD, y RUN escrito a falta de pulsar RETURN."""
        self.cuadros(400)
        self.escribe("cload\r")
        self.cuadros(60)
        self.escribe("run")

    def arranca(self):
        self.arranca_sin_run()
        self.escribe("\r")

    def guarda(self):
        """Todo lo que cambia, para volver a este punto."""
        b = (ct.c_uint8 * self.d.estado(None, 1))()
        self.d.estado(b, 1)
        return b

    def recupera(self, e):
        self.d.estado(e, 0)

    # ------------------------------------------------------------ el BASIC
    def variables(self):
        """Las variables sueltas del BASIC: {nombre: valor}; las reales, como numero."""
        a, fin, r = self.w(0xF6C2), self.w(0xF6C4), {}
        m = self.mem
        while a < fin:
            t, n = m[a], chr(m[a + 1]) + (chr(m[a + 2]) if m[a + 2] else "")
            d = bytes(m[a + 3:a + 3 + t])
            r[n + {2: "", 3: "$", 4: "!", 8: "#"}[t]] = self._valor(t, d)
            a += 3 + t
        return r

    def _valor(self, t, d):
        if t == 2:
            return int.from_bytes(d, "little", signed=True)
        if t == 3:
            p = d[1] | d[2] << 8
            return bytes(self.mem[p:p + d[0]])
        e = (d[0] & 0x7F) - 64
        v = int(d[1:].hex()) / 10 ** (2 * (t - 1)) * 10.0 ** e if d[0] else 0.0
        return round(-v if d[0] & 0x80 else v, 10)

    def tabla(self, nombre):
        """Una matriz entera, en el orden de la memoria: el primer indice es el que mas corre."""
        a, fin, m = self.w(0xF6C4), self.w(0xF6C6), self.mem
        while a < fin:
            t, n, largo = m[a], bytes(m[a + 1:a + 3]).rstrip(b"\0").decode(), self.w(a + 3)
            if t == 2 and n == nombre:
                p = a + 6 + 2 * m[a + 5]
                return [self._valor(2, bytes(m[i:i + 2])) for i in range(p, a + 5 + largo, 2)]
            a += 5 + largo
        raise KeyError(nombre)

    # ------------------------------------------------------------ lo que se ve y lo que se oye
    def indices(self, sprites=True):
        b = (ct.c_uint8 * (256 * 192))()
        self.d.pantalla(b, int(sprites))
        return bytes(b)

    def foto(self, sprites=True):
        from PIL import Image
        im = Image.frombytes("P", (256, 192), self.indices(sprites))
        im.putpalette([v for c in vdp.PALETA for v in c] + [0] * (768 - 48))
        return im

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        o = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return o
