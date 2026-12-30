"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402

ORG = {"cargador1": 0x9200, "cargador2": 0x9200, "cargador3": 0x9200, "arranque": 0xF000, "restos": 0xD25D, "juego": 0}


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cinta(unittest.TestCase):
    def test_la_cinta_se_monta(self):
        """Con los trozos sale el sha256 de la original. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in tuple(ORG):
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            self.assertEqual(hashlib.sha256(monta_cinta.monta(d)).hexdigest(), monta_cinta.SHA)
        finally:
            shutil.rmtree(d)


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, org in ORG.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_el_liston(self):
        """El de la serie: 40 % de instrucciones comentadas como minimo, y 0 rutinas flojas."""
        import subprocess
        for m in ORG:
            t = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", m + ".asm")], capture_output=True, text=True, check=True).stdout
            self.assertGreaterEqual(float(re.search(r"([0-9.]+) %\s*$", t)[1]), 40.0, m)
            self.assertRegex(t, r"---- 0 rutinas por debajo del 10 %")

    def test_los_comentarios_dicen_algo(self):
        """Ninguno se queda en "vuelve", "lo aparta" o "avanza"."""
        for m in ORG:
            t = [ln.split(" ", 2)[2] for ln in lee("src", m + ".notes").splitlines() if ln.startswith("C ")]
            self.assertEqual([x for x in t if x in ("vuelve", "lo aparta", "lo recupera", "avanza en la tabla", "cero", "es cero?")], [], m)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in ORG:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_segunda_linea(self):
        for m in ORG:
            self.assertRegex(lee("src", m + ".asm").splitlines()[1], r"^; WEC LE MANS - MSX \(Imagine Software\) - ")

    def test_nada_de_mas(self):
        self.assertEqual({os.path.basename(x)[:-4] for x in glob.glob(os.path.join(RAIZ, "src", "*.asm"))}, set(ORG))

    def test_nada_de_otros_juegos(self):
        malos = ["guillermo" + " tell", "living" + "stone", "last" + " mission", "goo" + "dy", "gonz" + "zalezz", "cor" + "sarios", "cosa " + "nostra", "cosmic" + " sheriff", "turbo" + " girl", "mega" + "nova", "phan" + "tis", "hun" + "dra", "nona" + "med", "jai" + " alai", "opera" + " soft", "con" + "sola"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f) and "contenido_web" not in f and not f.endswith("z80msx.dll"):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotRegex(t, r"\b%s\b" % re.escape(x), os.path.basename(f))


class Datos(unittest.TestCase):
    def test_la_vuelta_cierra(self):
        """1.862 tramos en curvas y cuestas, 931 parejas a cada lado, 68 casillas del mapa, y se acaba a la altura a la que se empieza"""
        p, m = F.pista()
        self.assertEqual((len(p), len(m), m[-1]), (1862, 68, 1862))
        for a in (F.IZQUIERDA, F.DERECHA):
            self.assertEqual(sum(n for _v, n in F.tira(a)), 931)
        self.assertEqual(sum(n for v, n in F.tira(F.CUESTAS)), 1862)
        self.assertEqual(sum(q[1] for q in p), 0)
        self.assertEqual([k for k, q in enumerate(p) if q[2] == F.PUERTA], [4, 518, 1254])

    def test_el_camino_del_mapa_cierra(self):
        c = F.camino()
        self.assertEqual((len(c), len(set(c)), c[0], c[-1]), (68, 67, (12, 15), (13, 15)))     # el paso 43 es arriba y abajo a la vez: no se mueve

    def test_prorrogas(self):
        """Los once bytes que parecen WIXUHTUHSTG son segundos en BCD"""
        self.assertEqual(bytes(F.M[0x070B:0x0716]), b"WIXUHTUHSTG")
        self.assertEqual(F.prorrogas(), [57, 49, 58, 55, 48, 54, 55, 48, 53, 54, 47])
        self.assertNotRegex(lee("src", "juego.asm"), r"ld \w+,0070bh")

    def test_el_margen(self):
        """A 248 sin levantar el pie, las cuatro vueltas son 615 segundos del reloj; entre lo que hay al empezar y las prorrogas, 644"""
        p, _ = F.pista()
        t = 4 * len(p) * 256 / 248 / 12.5
        cerradas = sum(abs(q[0]) == 6 for q in p)
        extra = 4 * cerradas * 256 * (1 / 170 - 1 / 248) / 12.5
        self.assertEqual((round(t), round(66.1 + sum(F.prorrogas())), cerradas, round(extra)), (615, 644, 142, 22))

    def test_textos(self):
        self.assertEqual([F.rotulo(a)[2] for a in (0x0A0B, 0x0A47, 0x0A63, 0x0A7A, 0x9816)], ["EXTENDED PLAY!", "PREPARE TO START", "ARRIVAL DISTANCE", "DRIVER RETIRE", "CONGRATULATIONS"])
        self.assertIn("CODING BY JOHN MULLINS AT SENTIENT SOFTWARE", F.creditos())
        self.assertEqual(F.records()[0], (200000, "JON", "4602"))
        self.assertEqual(F.records()[9][:2], (100000, "AWP"))

    def test_imagenes_comprimidas_acaban_justo(self):
        self.assertEqual([F.descomprime(*x)[1] for x in ((0x0D83, 0x900, 4), (0x1CF2, 544, 255), (0x1DE3, 544, 255), (0xA70B, 0x1B00, 0x32))], [0x11C2, 0x1DE3, 0x1E4F, 0xAF73])

    def test_el_cargador_solo_mira_ranuras_primarias(self):
        for n in "123":
            self.assertNotIn("0ffffh", lee("src", "cargador%s.asm" % n))


if __name__ == "__main__":
    unittest.main()
