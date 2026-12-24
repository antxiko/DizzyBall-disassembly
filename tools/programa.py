#!/usr/bin/env python3
"""Lo que hace cada linea del programa en BASIC, en castellano y en ingles, y las variables. El texto de las lineas sale de
tools/basic.py; lo que hacen, de tools/lineas.tsv.

    programa.py genera       escribe src/ball.bas (el programa en texto) y src/ball.asm (cada linea con sus bytes y lo que hace)
    programa.py comprueba    que el texto vuelve a dar los bytes, que no hay linea ni variable sin explicar, que cada salto cae en
                             una linea que existe y en que se va cada byte de la cinta
"""
import os
import re
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import basic as B  # noqa: E402
import formatos as F  # noqa: E402

LINEAS = {}
with open(os.path.join(AQUI, "lineas.tsv"), encoding="utf-8") as _f:
    for _l in _f.read().split("\n"):
        if _l:
            _n, _es, _en = _l.split("\t")
            assert int(_n) not in LINEAS, _n
            LINEAS[int(_n)] = (_es, _en)

VARIABLES = {
    "M1$": ("la musiquilla de pantalla nueva, primera voz", "the new screen jingle, first voice"),
    "M2$": ("la misma, segunda voz", "the same, second voice"),
    "M3$": ("el resto de la música del final de partida, primera voz", "the rest of the game over tune, first voice"),
    "M4$": ("la misma, segunda voz", "the same, second voice"),
    "AD": ("0xF100, desde donde se cuentan los POKE", "0xF100, the base of the POKEs"),
    "I": ("cuentas", "counter"), "VA": ("la dirección de la bola de la espera", "the address of the waiting ball"),
    "A": ("lo que devuelven las USR; no se usa", "what the USRs return; not used"),
    "R": ("qué ha pasado en el paso: 0 nada, 1 muerto, 2 sin tiempo, 3 pantalla acabada", "what happened in the step: 0 nothing, 1 dead, 2 out of time, 3 screen finished"),
    "BO": ("BOY: los hombres que quedan, con el que juega", "BOY: the men left, including the one playing"),
    "BF": ("1 si ya se ha dado el hombre extra", "1 once the extra man has been given"),
    "C2": ("1 si se acaba la partida", "1 if the game is over"), "C0": ("qué pantalla de las cuatro, de 1 a 4", "which of the four screens, 1 to 4"),
    "CI": ("la vuelta, desde 0: sube cada vez que se monta la pantalla 4", "the round, from 0: goes up every time screen 4 is built"),
    "H": ("las filas de la cueva", "the rows of the cave"), "MC": ("el bicho de la pantalla", "the screen's creature"),
    "MA": ("dónde va", "where it goes"), "MB": ("dónde va el segundo; si no hay, el mismo sitio", "where the second one goes; if none, the same place"),
    "M": ("la nota al azar", "the random note"), "M$": ("la orden de música de esa nota", "the music command for that note"),
    "SC": ("los puntos, en decenas", "the score, in tens"),
}
BLOQUES = {1: "LA FICHA", 10: "PREPARATIVOS", 200: "LA CARGA", 370: "LA PARTIDA", 530: "LA ESPERA, CON LA DEMOSTRACION", 650: "MONTAR LA CUEVA",
           700: "MONTAR LAS ROCAS", 720: "LO QUE ES IGUAL EN TODAS LAS PANTALLAS", 910: "PANTALLA 1: LA MARIPOSA", 970: "PANTALLA 2: LOS SURTIDORES",
           1040: "PANTALLA 3: LA ARANIA", 1120: "LOS HOMBRES DE RESERVA", 1240: "UN HOMBRE MENOS", 1290: "PANTALLA ACABADA", 1370: "FINAL DE PARTIDA",
           1440: "PREPARAR LA DEMOSTRACION", 1660: "UN PASO DE LA DEMOSTRACION"}
SALTOS = ("GOTO", "GOSUB", "THEN", "ELSE", "RESTORE", "RETURN")


def explica(n, i):
    """Lo que hace la linea n: i = 0 en castellano, 1 en ingles."""
    return LINEAS[n][i] if n in LINEAS else ""


def referencias(b):
    """[(palabra, linea)] de los saltos de una linea."""
    r, ult = [], None
    for _, z, t in B.trozos(b):
        if z[0] == 0x0E and len(z) == 3:
            r.append((ult, int(t)))
        elif t in SALTOS:
            ult = t
    return r


def variables(b):
    """Los nombres de variable de una linea, como los ve el BASIC (dos letras y el signo)."""
    s, p = "", list(B.trozos(b))
    for k, (_, z, t) in enumerate(p):
        s += " " if B.en_literal(p, k) or z == b"\x22" or p[0][1][:1] == b"\x84" or len(z) > 1 or z[0] >= 0x80 or z[0] < 0x20 else t
        if s.endswith(" $"):
            s = s[:-1]
    if any(t in ("LINE", "OPEN") for _, _, t in p):                    # la BF de LINE y el AS de OPEN no son variables
        s = re.sub(r"AS#|(?<=,)BF(?=:|$)", " ", s)
    return {n[:2] + g for n, g in re.findall(r"([A-Z][A-Z0-9]*)([$!#%]?)", s)} 


def llano(s):
    """Sin tildes, para el listado."""
    return "".join(c for c in unicodedata.normalize("NFD", s) if ord(c) < 0x80)


def genera():
    ls, fin = B.lineas(F.PROG)
    src = os.path.join(F.RAIZ, "src")
    with open(os.path.join(src, "ball.bas"), "w", encoding="utf-8", newline="\n") as f:
        f.write(B.listado())
    o = ["; Dizzy Ball (PONY INC., 1984) para MSX, en cinta: el programa en BASIC, fichero BALL, %d lineas" % len(ls),
         "; Cada linea: donde empieza la siguiente, su numero, lo que dice (partido aqui en ordenes) y un 0.",
         "; El mismo programa, solo en texto: src/ball.bas. El codigo maquina: src/dizzyball.asm; los dibujos: src/titulo.asm",
         "; Generado por tools/programa.py", ";", "; LAS VARIABLES (el BASIC solo mira las dos primeras letras)"]
    o += [";   %-4s %s" % (k, llano(v[0])) for k, v in sorted(VARIABLES.items())]
    o += ["", "\torg 0%04xh" % B.INICIO, ""]
    for a, n, b in ls:
        if n in BLOQUES:
            o += ["", "; ===== %s =====" % BLOQUES[n]]
        o += ["; %s" % llano(explica(n, 0)), "l%d:\tdefw l%d_fin,%d\t\t;%04x   %d" % (n, n, n, a, n)]
        for i, f, t in B.ordenes(b):
            for k in range(i, f, 24):
                o.append("\tdefb %s\t;%04x%s" % (",".join("0%02xh" % x for x in b[k:min(f, k + 24)]), a + 4 + k, "   " + B.junta(t) if k == i else ""))
        o += ["\tdefb 000h", "l%d_fin:" % n]
    o += ["", "; ===== EL FINAL =====", "; No hay mas lineas", "\tdefw 00000h\t\t;%04x" % fin, ""]
    with open(os.path.join(src, "ball.asm"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(o))
    print("  src/ball.bas: %d lineas; src/ball.asm: %d renglones" % (len(ls), len(o)))


def comprueba():
    ls, _ = B.lineas(F.PROG)
    hay, mal = {n for _, n, _ in ls}, []
    with open(os.path.join(F.RAIZ, "src", "ball.bas"), encoding="utf-8") as f:
        t = B.programa(f.read())
    print("  ball.bas vuelto a convertir: %d bytes, %s" % (len(t), "iguales que los de la cinta" if t == F.PROG else "DISTINTOS"))
    if t != F.PROG:
        mal.append("el texto no da los bytes")
    mal += ["linea %d sin explicar" % n for n in sorted(hay) for i in (0, 1) if not explica(n, i)]
    mal += ["nota de una linea que no existe: %d" % n for n in sorted(set(LINEAS) - hay)]
    refs = [(n, p, r) for _, n, b in ls for p, r in referencias(b)]
    mal += ["la linea %d salta a la %d, que no existe" % (n, r) for n, _, r in refs if r not in hay]
    vs = set().union(*(variables(b) for _, _, b in ls))
    mal += ["variable %s sin explicar" % v for v in sorted(vs - set(VARIABLES))] + ["variable %s que no se usa" % v for v in sorted(set(VARIABLES) - vs)]
    print("  lineas: %d, explicadas %d; ordenes: %d; saltos: %d; variables: %d" % (
        len(hay), sum(bool(explica(n, 0)) for n in hay), sum(len(B.ordenes(b)) for _, _, b in ls), len(refs), len(vs)))
    k = len(F.lee_cinta())
    s = {"marcas y cabeceras de la cinta": 3 * 32 + 2 * 6, "programa en BASIC": len(F.PROG), "DATA-1": len(F.DATA1),
         "DATA-2": len(F.DATA2), "ceros de relleno tras los ficheros": sum(len(f["relleno"]) for f in F.FICHEROS.values())}
    for q, v in s.items():
        print("    %-36s %6d" % (q, v))
    print("    %-36s %6d de %d" % ("total", sum(s.values()), k))
    if sum(s.values()) != k or any(any(f["relleno"]) for f in F.FICHEROS.values()):
        mal.append("no cuadra el total, o el relleno no son ceros")
    for m in mal:
        print("  MAL: " + m)
    print("  OK: ni un byte de la cinta sin explicar" if not mal else "  %d fallos" % len(mal))
    return 1 if mal else 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(comprueba() if sys.argv[1:] == ["comprueba"] else genera())
