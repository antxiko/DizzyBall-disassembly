#!/usr/bin/env python3
"""La pantalla de SCREEN 2 y las ordenes de dibujo del BASIC que usa el juego: PSET, LINE, CIRCLE, PAINT, PUT SPRITE y escribir letras.

Las cuentas son las de la ROM del BASIC, direccion a direccion:
    un punto     0x186C  en cada linea de 8 puntos solo caben dos colores: si llega un tercero, los puntos pintados cambian de color
    LINE         0x593C  siempre de arriba abajo; el error empieza en la mitad del lado largo
    CIRCLE       0x5BBD  por octavos, con el radio al doble y el lado corto multiplicado por la proporcion en 256 avos
Las letras son las de la BIOS del ordenador, no de la cinta.
"""


class Lienzo:
    def __init__(self, fondo=1):
        self.pat, self.col = bytearray(6144), bytearray([fondo]) * 6144
        self.fondo, self.color, self.x, self.y = fondo, 15, 0, 0
        self.sp = {}                                                   # numero: (x, y, color, dibujo)

    # ------------------------------------------------------------ puntos
    @staticmethod
    def _d(x, y):
        return y // 8 * 256 + x // 8 * 8 + y % 8

    def ve(self, x, y):
        d = self._d(x, y)
        return self.col[d] >> 4 if self.pat[d] & (0x80 >> x % 8) else self.col[d] & 15

    def _pon(self, d, m, c):
        p, tinta, papel = self.pat[d], self.col[d] >> 4, self.col[d] & 15
        if c == papel:
            self.pat[d] = p & ~m
        elif c == tinta:
            self.pat[d] = p | m
        elif p | m == 0xFF:
            self.pat[d], self.col[d] = ~m & 0xFF, tinta << 4 | c
        else:
            self.pat[d], self.col[d] = p | m, c << 4 | papel

    def punto(self, x, y, c):
        if 0 <= x < 256 and 0 <= y < 192:
            self._pon(self._d(x, y), 0x80 >> x % 8, c)

    def pset(self, x, y, c=None):
        self.punto(x, y, self.color if c is None else c)
        self.x, self.y = x, y

    def _tramo(self, x0, x1, y, c):
        """Una fila de puntos seguidos: los grupos de 8 enteros se quedan sin tinta."""
        x = x0
        while x <= x1:
            n = min(8 - x % 8, x1 - x + 1)
            d = self._d(x, y)
            if n == 8:
                self.pat[d], self.col[d] = 0, c
            else:
                self._pon(d, (0xFF >> x % 8) & (0xFF << 8 - x % 8 - n) & 0xFF, c)
            x += n

    # ------------------------------------------------------------ ordenes
    def linea(self, x1, y1, c=None):
        """LINE -(x1,y1)"""
        self.recta(self.x, self.y, x1, y1, self.color if c is None else c)
        self.x, self.y = x1, y1

    def recta(self, x0, y0, x1, y1, c):
        if y1 < y0:
            x0, y0, x1, y1 = x1, y1, x0, y0
        dx, dy, sx = abs(x1 - x0), y1 - y0, 1 if x1 >= x0 else -1
        largo, corto = max(dx, dy), min(dx, dy)
        e = largo // 2
        for _ in range(largo + 1):
            self.punto(x0, y0, c)
            e += corto
            pasa = e >= largo
            if pasa:
                e -= largo
            if dx > dy:
                x0, y0 = x0 + sx, y0 + pasa
            else:
                x0, y0 = x0 + sx * pasa, y0 + 1

    def caja(self, x0, y0, x1, y1, c, llena=True):
        x1, y1 = min(x1, 255), min(y1, 191)
        x0, x1, y0, y1 = min(x0, x1), max(x0, x1), min(y0, y1), max(y0, y1)
        if llena:
            for y in range(y0, y1 + 1):
                self._tramo(x0, x1, y, c)
        else:
            for a in ((x0, y0, x1, y0), (x0, y1, x1, y1), (x0, y0, x0, y1), (x1, y0, x1, y1)):
                self.recta(*a, c)

    def circulo(self, cx, cy, r, c, prop=1.0):
        mas = prop > 1
        k = int(256 * (1 / prop if mas else prop))
        esc = lambda v: v if k == 256 else (v * k + 128) >> 8          # noqa: E731
        x2, y2, s = 2 * r, 0, 0
        while True:
            if not y2 & 1:
                x, y = (x2 + 1) // 2, (y2 + 1) // 2
                for a, b in ((x, y), (y, x)):
                    a, b = (esc(a), b) if mas else (a, esc(b))
                    for q in ((a, b), (-a, b), (a, -b), (-a, -b)):
                        self.punto(cx + q[0], cy + q[1], c)
            if y2 >= x2:
                break
            s += 2 * y2 + 1
            if s >= 0:
                s -= 2 * x2 - 1
                x2 -= 1
            y2 += 1
        self.x, self.y = cx, cy

    def rellena(self, x, y, c=None):
        """PAINT: hasta los puntos del mismo color que se pinta."""
        c = self.color if c is None else c
        dentro, cola = set(), [(x, y)]
        while cola:
            a, b = cola.pop()
            if (a, b) in dentro or not (0 <= a < 256 and 0 <= b < 192) or self.ve(a, b) == c:
                continue
            dentro.add((a, b))
            cola += [(a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)]
        for b in sorted({q[1] for q in dentro}):
            f = sorted(q[0] for q in dentro if q[1] == b)
            ini = f[0]
            for k, a in enumerate(f):
                if k + 1 == len(f) or f[k + 1] != a + 1:
                    self._tramo(ini, a, b, c)
                    ini = f[k + 1] if k + 1 < len(f) else 0
        self.x, self.y = x, y

    def escribe(self, x, y, t, letras, c=None):
        """PRESET (x,y): PRINT #1,t. t, los bytes; letras, las de la BIOS (8 bytes cada una)."""
        c = self.color if c is None else c
        i = 0
        while i < len(t):
            n = t[i]
            if n == 1:                                                 # las de detras de un 1 son las 0 a 31
                i += 1
                n = t[i] - 0x40
            i += 1
            for f in range(8):
                for b in range(8):
                    if letras[n * 8 + f] & (0x80 >> b):
                        self.punto(x + b, y + f, c)
            x += 8

    def sprite(self, n, x, y, c, dibujo):
        self.sp[n] = (x, y, c, dibujo)

    # ------------------------------------------------------------ el resultado
    def indices(self, dibujos=None, lado=8, amplia=2):
        """256 x 192 indices de color. dibujos: {numero: bytes}; como mucho cuatro sprites por linea."""
        o = bytearray(256 * 192)
        for y in range(192):
            for x in range(256):
                o[y * 256 + x] = self.ve(x, y)
        for y in range(192):
            puesto, n = set(), 0
            for s in sorted(self.sp):
                sx, sy, c, d = self.sp[s]
                f = y - sy - 1
                if not 0 <= f < lado * amplia:
                    continue
                n += 1
                if n > 4:
                    break
                f //= amplia
                q = dibujos[d]
                b = q[f] << 8 | q[16 + f] if lado == 16 else q[f] << 8
                for k in range(lado * amplia):
                    if b & (0x8000 >> k // amplia) and sx + k not in puesto and 0 <= sx + k < 256:
                        puesto.add(sx + k)
                        o[y * 256 + sx + k] = c
        return bytes(o)
