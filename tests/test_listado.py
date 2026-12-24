"""Lo que se comprueba con la cinta y los listados, sin numpy ni PIL ni emulador."""
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import basic as B  # noqa: E402
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402
import programa  # noqa: E402
import textos  # noqa: E402


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def codigo(nombre):
    """Los bytes que dice el comentario de cada defb del listado, por direccion."""
    r = {}
    for l in lee("src", nombre).split("\n"):
        m = re.match(r"\tdefb ([0-9a-fh,]+)\t+;\s?([0-9a-f]{4})", l)
        if m:
            for i, x in enumerate(m.group(1).split(",")):
                r[int(m.group(2), 16) + i] = int(x.rstrip("h"), 16)
    return r


class Cinta(unittest.TestCase):
    def test_tres_ficheros_y_nada_mas(self):
        f = F.FICHEROS
        self.assertEqual([(n, x["tipo"], len(x["datos"]), len(x["relleno"])) for n, x in f.items()],
                         [("BALL", "basic", 3476, 8), ("DATA-1", "binario", 4096, 0), ("DATA-2", "binario", 2560, 0)])
        self.assertEqual({(f[n]["carga"], f[n]["ejecuta"]) for n in ("DATA-1", "DATA-2")}, {(0xE000, 0xE000)})

    def test_se_vuelve_a_montar(self):
        self.assertEqual(monta_cinta.monta(F.PROG, F.DATA1[:2560], F.JUEGO), F.lee_cinta())

    def test_es_para_16_kb(self):
        """Las direcciones de linea guardadas en la cinta empiezan en 0xC001 y son todas buenas."""
        ls, fin = B.lineas(F.PROG)
        self.assertEqual((ls[0][0], fin, len(ls)), (0xC001, 0xCD93, 178))

    def test_data1_empieza_con_un_trozo_de_data2(self):
        n = next(i for i in range(2560) if F.DATA1[i] != F.DATA2[i])
        self.assertEqual(n, 0x300)


class Listados(unittest.TestCase):
    def test_el_nombre_en_la_cabecera(self):
        for n in ("dizzyball.asm", "titulo.asm", "ball.asm"):
            self.assertIn("Dizzy Ball", "\n".join(lee("src", n).split("\n")[:30]), n)

    def test_datos_iguales_que_la_cinta(self):
        d = codigo("titulo.asm")
        self.assertEqual(bytes(d[a] for a in range(0xE000, 0xEA00)), F.DATA1[:2560])
        d = codigo("dizzyball.asm")
        self.assertTrue(all(F.B(a)[0] == v for a, v in d.items()))

    def test_el_basic_da_sus_bytes(self):
        self.assertEqual(B.programa(lee("src", "ball.bas")), F.PROG)

    def test_cada_linea_y_cada_variable_explicadas(self):
        for _, n, b in B.lineas(F.PROG)[0]:
            self.assertTrue(programa.explica(n, 0) and programa.explica(n, 1), n)
            self.assertLessEqual(programa.variables(b), set(programa.VARIABLES), n)

    def test_mas_de_la_mitad_comentado(self):
        ls = [l for l in lee("src", "dizzyball.asm").split("\n") if re.match(r"\t.*;[0-9a-f]{4}", l) and "\tdefb" not in l]
        c = [l for l in ls if ";" in re.split(r";[0-9a-f]{4}", l, maxsplit=1)[1]]
        self.assertEqual(len(ls), 1231)
        self.assertGreater(len(c) / len(ls), 0.5)

    def test_ninguna_rutina_sin_nombre(self):
        self.assertNotRegex(lee("src", "dizzyball.asm"), r"\bL_[0-9A-F]{4}\b")

    def test_las_usr_del_basic_son_entradas(self):
        t = "\n".join(B.texto(b) for _, _, b in B.lineas(F.PROG)[0])
        usr = {int(x, 16) for x in re.findall(r"DEFUSR\d?=&H([0-9A-F]+)", t)} - {0x90}
        e = {int(x, 16) for x in re.findall(r"^0x([0-9A-F]{4})   # USR", lee("src", "dizzyball.entries"), re.M)}
        self.assertEqual(usr, e)

    def test_lo_que_no_llama_nadie(self):
        """Ni una referencia, ni relativa ni absoluta, a los trozos que el listado da por no llamados."""
        with open(os.path.join(RAIZ, "work", "dizzyball.trace.json"), encoding="utf-8") as f:
            self.assertTrue(json.load(f)["blocks"])
        for a in (0xE7A0, 0xE7C4, 0xE8A0):
            w = a.to_bytes(2, "little")
            self.assertNotIn(w, F.JUEGO)
            self.assertNotIn(w, F.PROG)
            for i in range(0xE000, 0xEFB0):
                if F.B(i)[0] in (0x10, 0x18, 0x20, 0x28, 0x30, 0x38):
                    d = F.B(i + 1)[0]
                    self.assertNotEqual(i + 2 + (d - 256 if d > 127 else d), a, hex(i))


class Juego(unittest.TestCase):
    def test_textos_traducidos(self):
        self.assertEqual([t[:2] for t in textos.tabla()], textos.textos())
        self.assertTrue(all(e and i for _, _, e, i in textos.tabla()))

    def test_seis_sonidos_sin_canal_a(self):
        s = [F.B(0xE900 + 16 * i, 16) for i in range(6)]
        self.assertEqual([x[5] for x in s], [0] * 6)                   # el volumen de A
        self.assertTrue(all(x[13:] == bytes(3) for x in s))

    def test_guion_de_la_demostracion(self):
        g = [(F.B(a)[0], F.B(a - 1)[0]) for a in range(0xE9FF, 0xE95F, -2)]
        self.assertEqual(len(g), 80)
        self.assertLessEqual({d for d, _ in g}, {0, 1, 2, 3, 5, 7, 8})
        self.assertLessEqual({t for _, t in g}, {0, 1})

    def test_cuatro_faroles_y_bastan_tres(self):
        self.assertEqual(F.texto(770), "POKEAD+&H5F,3")
        self.assertEqual(F.B(0xE54D, 2), b"\x06\x04")                  # ld b,4

    def test_nada_de_otro_juego(self):
        malas = re.compile("chiemi|butamaru|hori |eggerland|puzzle|konami|namcot", re.I)
        for d in ("src", "tools"):
            for n in os.listdir(os.path.join(RAIZ, d)):
                if n.endswith((".py", ".asm", ".notes", ".bas", ".tsv", ".c", ".entries", ".sh")):
                    self.assertIsNone(malas.search(lee(d, n)), n)


if __name__ == "__main__":
    unittest.main()
