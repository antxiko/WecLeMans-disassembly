"""El juego ejecutado (tools/maquina.py): lo que dice la web, comprobado. Necesita numpy, PIL y la BIOS de un MSX1."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import partida as P  # noqa: E402
import sonidos as S  # noqa: E402

V = P.VUELTA


def bcd(g, a, n=3):
    return int(bytes(g.mem[a:a + n])[::-1].hex())


def vram(g):
    return bytes(g.vram[:0x1800]), bytes(g.vram[0x2000:0x3800])


class Imagenes(unittest.TestCase):
    """Lo que dibuja tools/formatos.py desde la cinta, contra la VRAM"""

    def test_titulo(self):
        g = P.en_el_menu()
        for a, b in zip(vram(g), F.vram_titulo()):
            self.assertEqual(a[:0x800], b[:0x800])

    def test_mapa(self):
        g = E.en_marcha(20)
        g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = 0, 0
        g.hasta_pc(0x02F7)                                    # el mapa puesto, sin los rotulos
        for a, b in zip(vram(g), F.vram_mapa()):
            self.assertEqual(a[:0x1100], b[:0x1100])

    def test_final(self):
        g = E.en_marcha(20)
        g.mem[P.FIN] = 0xFF
        g.hasta_pc(0x96C3)
        g.hasta_pc(0x9779)                                    # la imagen puesta, sin los tiempos
        for a, b in zip(vram(g), F.vram_final()):
            self.assertEqual(a, b)


class Pista(unittest.TestCase):
    def test_los_tramos_son_los_de_la_cinta(self):
        """300 tramos corriendo: lo que el juego pone 31 por delante, en las cuatro tiras, es lo que lee formatos.py"""
        p, _ = F.pista()
        g = P.carrera()
        n, k = 0, None
        mal = 0
        while n < 300:
            g.pulsa(*P.conduce(g))
            g.hasta_pc(V)
            if not g.mem[P.PASO]:
                continue
            s = g.mem[P.SEG]
            v = lambda q: g.mem[P.PISTA + (s + 31 + q) % 256]  # noqa: E731
            t = (v(0), v(32), v(96), v(64))
            if k is None:                                     # al empezar hay 34 puestos y el coche esta en el 2
                k = 33
            k += 1
            c, h, i, d = p[k % len(p)]
            if n and t != (c & 255, h & 255, i, d):
                mal += 1
            n += 1
        self.assertEqual(mal, 0)

    def test_velocidades(self):
        """248 y 165 en llano, que el marcador ensenia como 217 y 144"""
        g = P.carrera()
        for corta, tope in ((True, 165), (False, 248)):
            g = P.carrera()
            m = 0
            for k in range(140):
                g.pulsa(P.GAS, *(() if corta or k != 40 else (P.CAMBIO,)))
                g.hasta_pc(V)
                g.pon(P.X, [P.CENTRO, 0])
                for q in range(24):
                    g.mem[P.RIVALES + 32 * q + 8] = 0
                if g.mem[P.PISTA + (g.mem[P.SEG] + 32) % 256] == 0:
                    m = max(m, g.mem[P.VEL])
            self.assertLessEqual(abs(m - tope), 5, (corta, m))

    def test_la_curva_empuja(self):
        """Tres veces la curva por la velocidad, entre 256, en cada vuelta del bucle"""
        for c, v in ((4, 200), (6, 170), (-6, 248)):
            g = P.carrera()
            g.hasta_pc(0x21DA)
            g.mem[P.PISTA + g.mem[P.SEG]], g.mem[P.VEL] = c & 255, v
            g.pon(P.X - 1, [0, P.CENTRO, 0])
            g.pon(0x8F4C, [0, 0])
            g.hasta_pc(0x3BEE)
            self.assertAlmostEqual((g.w(P.X) * 256 + g.mem[P.X - 1]) / 256 - P.CENTRO, 3 * c * v / 256, delta=0.05)

    def test_el_tiempo(self):
        """Un segundo del reloj son 12,5 vueltas del bucle: algo menos de segundo y medio de verdad"""
        g = E.en_marcha(40)
        t0, d0, n = g.ciclos, bcd(g, P.TIEMPO, 1) * 10 + (g.mem[P.TIEMPO + 1] >> 4), 200
        for _ in range(n):
            g.pulsa(*P.conduce(g))
            g.hasta_pc(V)
        d = d0 - bcd(g, P.TIEMPO, 1) * 10 - (g.mem[P.TIEMPO + 1] >> 4)
        self.assertEqual(d, 160)
        r = d / 10 / ((g.ciclos - t0) / E.HZ)
        self.assertTrue(0.62 < r < 0.75, r)


class Puertas(unittest.TestCase):
    def pasa(self, metas, segundos):
        """Pasa una puerta de verdad con ese tiempo, y devuelve el que queda justo despues"""
        g = E.pon_tramo(E.en_marcha(60), 505)
        g.mem[P.METAS] = metas
        while True:
            g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = segundos, 0
            g.pulsa(*P.conduce(g))
            if g.hasta_pc(0x06D1, 0x06DD, 0x06CB, V) != V:
                return g

    def test_cada_prorroga(self):
        for k, s in enumerate(F.prorrogas(), 1):
            g = self.pasa(k, 0x10)
            self.assertEqual(bcd(g, P.TIEMPO, 1), 10 + s, k)
            self.assertEqual(g.pc, 0x06DD if k % 3 == 0 else 0x06D1)

    def test_por_encima_de_99_se_pierden_cien(self):
        self.assertEqual(bcd(self.pasa(1, 0x50), P.TIEMPO, 1), 7)

    def test_la_duodecima_acaba(self):
        self.assertEqual(self.pasa(12, 0x10).pc, 0x06CB)


class CarreraEntera(unittest.TestCase):
    def test_el_crono_empieza_antes_de_la_meta(self):
        """Se pone a cero unos 35 tramos antes de la puerta"""
        g = E.pon_tramo(E.en_marcha(110), 1800)
        n = None
        for _ in range(200):
            v = g.mem[P.VUELTAS]
            g.pulsa(*P.conduce(g))
            if g.hasta_pc(0x06B4, V) != V:
                break
            if n is not None:
                n += g.mem[P.PASO]
            elif g.mem[P.VUELTAS] != v:
                n = 0
        self.assertIn(n, (34, 35, 36))

    def test_se_acaba_y_los_puntos(self):
        """Cuatro vueltas conduciendo con teclas; el reloj se rellena escribiendo en la memoria"""
        g = E.carrera_entera()
        self.assertEqual((g.mem[P.FIN], g.mem[P.METAS], g.mem[P.VUELTAS]), (0xFF, 12, 4))
        puntos, t, d = bcd(g, 0xE8F1), bcd(g, P.TIEMPO, 1), g.mem[P.TIEMPO + 1] >> 4
        self.assertEqual(puntos % 60, 0)
        self.assertEqual(puntos // 60, 4 * 1862 + 2)
        record = bcd(g, 0x4038)
        self.assertEqual(record, puntos)
        g.hasta_pc(0x97F3)
        self.assertEqual(bcd(g, 0xE8F1), puntos + 10000 * t + 1000 * d)      # el cartel dice * 1000
        self.assertEqual(bcd(g, 0x4038), record)                             # y TOP no se entera
        self.assertGreater(bcd(g, 0x8F40), 40000)                             # YOUR LAP TIME: las cuatro vueltas juntas, 64000 son 640 segundos
        self.assertEqual(bcd(g, 0x403B), 64000)

    def test_la_prima_pierde_lo_que_se_lleva(self):
        g = E.en_marcha(30)
        g.pon(0xE8F1, [0x80, 0x55, 0x00])
        g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1], g.mem[P.FIN] = 0x57, 0x90, 0xFF
        g.hasta_pc(0x972C)
        g.pon(0xE8F1, [0x80, 0x55, 0x00])
        g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = 0x57, 0x90
        g.hasta_pc(0x97F3)
        self.assertEqual(bcd(g, 0xE8F1), 5580 + 579000 - 10000)

    def test_el_mapa_cuenta_dos_decimas_por_casilla(self):
        g = E.en_marcha(30)
        g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = 0, 0
        g.hasta_pc(0x083F)
        g.mem[P.VUELTAS], g.mem[P.CASILLA] = 1, 0
        g.hasta_pc(0x0BBD)
        self.assertEqual(bcd(g, 0xE8F4, 2), 136)


class Rivales(unittest.TestCase):
    def test_tamanios_que_no_se_usan(self):
        """En toda una carrera, 0x3CF1 solo elige los tamanios pares"""
        g = P.carrera()
        visto = set()
        for _ in range(400):
            g.pulsa(*P.conduce(g))
            while g.hasta_pc(0x3D00, V) != V:
                visto.add((g.z.ix, g.mem[g.z.ix + 3]))
        lejos = {n for _x, n in visto}
        self.assertTrue(max(lejos) <= 11 and len(lejos) > 8, lejos)
        self.assertEqual({2 * (n & 254) // 2 for n in lejos}, {0, 2, 4, 6, 8, 10})

    def test_doce_y_uno_mas_en_cada_puerta(self):
        g = P.carrera()
        self.assertEqual(sum(g.mem[P.RIVALES + 32 * k + 8] & 1 for k in range(24)), 12)
        g = E.carrera_entera()
        self.assertEqual(sum(g.mem[P.RIVALES + 32 * k + 8] & 1 for k in range(24)), 23)

    def test_velocidad_de_los_rivales(self):
        g = E.carrera_entera()
        v = [g.mem[P.RIVALES + 32 * k] for k in range(23)]
        self.assertTrue(140 <= min(v) and max(v) <= 200, v)


class Ranuras(unittest.TestCase):
    def test_escribe_en_ffff(self):
        """La imagen se prepara en 0xF000-0xFFFF: su ultimo byte es el registro de las ranuras secundarias"""
        g, n = P.carrera(), 0
        for _ in range(300):
            g.pulsa(*P.conduce(g))
            g.escrita[0xFFFF] = 0
            g.hasta_pc(V)
            n += g.escrita[0xFFFF]
        self.assertGreater(n, 100)


class Sonido(unittest.TestCase):
    def test_todos_suenan(self):
        import psg_sintesis
        for n, (q, k, _c) in S.SONIDOS.items():
            cu, v = S.graba(q, k)
            self.assertFalse(psg_sintesis.sonido_mudo(cu), n)
            self.assertEqual(v is not None, n in ("musica_menu", "musica_mapa"), n)

    def test_solo_se_piden_tres_efectos(self):
        import re
        with open(os.path.join(RAIZ, "src", "juego.asm"), encoding="utf-8") as f:
            t = f.read()
        antes = re.findall(r"((?:.*\n){2}).*call (?:nz,|z,)?pon_efecto", t)
        self.assertEqual(sorted(re.findall(r"ld a,0(\d\d)h|xor a", "".join(antes))), ["", "01", "04"])


if __name__ == "__main__":
    unittest.main()
