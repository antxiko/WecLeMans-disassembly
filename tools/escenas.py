#!/usr/bin/env python3
"""Los GIF: el juego en nuestro emulador, con teclas; donde hace falta se escribe la memoria, y aqui se ve que.  Uso: escenas.py carpeta [nombre...]

En la carrera, una imagen por vuelta del bucle (0x2148), con lo que hay en la VRAM; en lo demas, una por cuadro que cambia. El tiempo es el del MSX.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np  # noqa: E402
import pantalla  # noqa: E402
import partida as P  # noqa: E402
from maquina import HZ  # noqa: E402


class Graba:
    def __init__(self, g):
        self.g, self.v = g, []

    def pon(self, pix):
        t = self.g.ciclos / HZ
        if self.v and np.array_equal(self.v[-1][1], pix):
            return
        self.v.append((t, pix))

    def cuadros(self, n, hasta=None):
        for _ in range(n):
            self.g.un_cuadro()
            self.pon(np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256).copy())
            if hasta and hasta(self.g):
                break

    def vueltas(self, n, teclas=None, hasta=None, antes=None):
        for k in range(n):
            if antes:
                antes(self.g, k)
            self.g.pulsa(*(teclas(self.g) if callable(teclas) else teclas or ()))
            if self.g.hasta_pc(P.VUELTA, 0x21A9, 0x21BB) != P.VUELTA:
                break
            self.pon(pantalla.con_sprites(self.g.vram, self.g.vr))
            if hasta and hasta(self.g):
                break

    def guarda(self, ruta, corte=(0, 0, 256, 192), escala=2, final=1.5):
        ims, dur = [], []
        fin = self.g.ciclos / HZ
        for (t, p), (u, _q) in zip(self.v, self.v[1:] + [(max(fin, self.v[-1][0] + .02) + final, None)]):
            ims.append(pantalla.a_imagen(p, escala).crop([c * escala for c in corte]))
            dur.append((t, u))
        t0 = dur[0][0]
        cs = [max(2, round((b - t0) * 100) - round((a - t0) * 100)) for a, b in dur]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * c for c in cs], loop=0, optimize=False, disposal=1)
        return len(ims), sum(cs) / 100


def en_marcha(n=100):
    g = P.carrera()
    for _ in range(n):
        g.pulsa(*P.conduce(g))
        g.hasta_pc(P.VUELTA)
    return g


def pon_tramo(g, tramo):
    """Coloca la lectura de los datos de la pista de modo que el coche quede en ese tramo de la vuelta. Los rivales se retiran."""
    import formatos as F
    p, marcas = F.pista()
    base = (tramo & ~1) - 2 + (g.mem[P.SEG] & 1)
    s = g.mem[P.SEG]
    for k in range(32):
        c, h, i, d = p[(base + k) % len(p)]
        for q, v in ((0, c), (32, h), (64, d), (96, i)):
            g.mem[P.PISTA + (s + k + q) % 256] = v & 255
    n = (base + 31) % len(p)                                  # lo ultimo que esta puesto; el lector sigue por el tramo siguiente
    for a, ptr, cuenta, paso in ((F.CURVAS, 0xE8F9, 0xE8E9, 1), (F.CUESTAS, 0xE8FB, 0xE8EA, 1), (F.DERECHA, 0x8F37, 0x8F3A, 2), (F.IZQUIERDA, 0x8F35, 0x8F39, 2)):
        t = 0
        while True:
            v = F.M[a]
            largo = 0 if v == 255 and paso == 1 and ptr == 0xE8F9 else ((v >> 4) + 1) * paso
            if t + largo > n:
                break
            t, a = t + largo, a + 1
        g.mem[ptr], g.mem[ptr + 1] = a & 255, a >> 8
        g.mem[cuenta] = ((t + largo - n - 1) // paso) << 4 | F.M[a] & 15
    g.mem[P.CASILLA] = sum(m <= n for m in marcas)
    for k in range(24):
        g.mem[P.RIVALES + 32 * k + 8] = 0
    return g


def menu(d):
    r = Graba(P.en_el_menu())
    r.cuadros(260)
    return r


def teclas_nuevas(d):
    g = P.en_el_menu()
    g.pulsa("3")
    g.hasta_pc(0x018E)
    g.pulsa()
    r = Graba(g)
    r.cuadros(30)
    for t in ("O", "P", "A", "Q", "espacio"):
        g.pulsa(t)
        r.cuadros(8)
        g.pulsa()
        r.cuadros(25)
    return r


def salida(d):
    g = P.con_teclado()
    P.elige(g, "0", P.CARRERA)
    r = Graba(g)
    r.cuadros(600, lambda q: q.pc and q.w(P.X) == 0xF0 and q.mem[P.TIEMPO] == 0x66 and q.vr[1] & 0x40 and q.w(0xE8F9) > 0x5FE5)
    while g.hasta_pc(P.VUELTA, 0x0180) != P.VUELTA:
        r.cuadros(1)
    r.vueltas(75, P.conduce)
    return r


def carrera(d):
    r = Graba(en_marcha(60))
    r.vueltas(330, P.conduce)
    return r


def curva_y_cuesta(d):
    g = pon_tramo(en_marcha(110), 380)
    g.mem[P.METAS], g.mem[P.TIEMPO] = 1, 0x40
    r = Graba(g)
    r.vueltas(230, P.conduce)
    return r


def puerta(d):
    g = pon_tramo(en_marcha(110), 495)
    g.mem[P.METAS], g.mem[P.TIEMPO] = 1, 0x20
    r = Graba(g)
    r.vueltas(75, P.conduce)
    return r


def vuelta_completa(d):
    g = pon_tramo(en_marcha(110), 1840)
    g.mem[P.METAS], g.mem[P.TIEMPO] = 3, 0x20
    r = Graba(g)
    r.vueltas(85, P.conduce)
    return r


def choque(d):
    g = pon_tramo(en_marcha(110), 640)
    r = Graba(g)
    r.vueltas(30, P.conduce)
    for _ in range(200):                                      # el coche gira hacia el lado de los carteles hasta que da
        r.vueltas(1, (P.IZQ, P.GAS))
        if g.mem[P.CHOQUE]:
            break
    r.vueltas(70, (P.GAS,))
    return r


def adelanta(d):
    """El coche se queda detras de los rivales de la parrilla y adelanta"""
    g = en_marcha(40)
    r = Graba(g)
    r.vueltas(160, P.conduce)
    return r


def cambio(d):
    g = P.carrera()
    r = Graba(g)
    k = [0]

    def t(q):
        k[0] += 1
        return (P.GAS, P.CAMBIO) if k[0] % 24 == 12 else (P.GAS,)
    r.vueltas(80, t)
    return r


def agotado(d):
    g = en_marcha(100)
    g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = 0x01, 0x00
    r = Graba(g)
    r.vueltas(60, P.conduce)
    g.pulsa()
    r.cuadros(230)
    return r


def mapa(d):
    g = en_marcha(60)
    g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1], g.mem[P.VUELTAS], g.mem[P.CASILLA] = 0, 0, 2, 30
    g.hasta_pc(0x083F)
    r = Graba(g)
    r.cuadros(400)
    return r


def iniciales(d):
    g = en_marcha(60)
    g.mem[P.TIEMPO], g.mem[P.TIEMPO + 1] = 0, 0
    g.pon(0xE8F1, [0x40, 0x35, 0x17])
    g.hasta_pc(0x083F)
    g.pulsa("espacio")
    g.hasta_pc(0x0BAF)
    g.pulsa()
    g.hasta_pc(0x0BF0)
    r = Graba(g)
    r.cuadros(20)
    for n in (12, 18, 23):
        for _ in range(100):
            if g.z.c == n:
                break
            g.pulsa(P.DER if n < 14 else P.IZQ)
            r.cuadros(1)
        g.pulsa()
        r.cuadros(8)
        g.pulsa(P.CAMBIO)
        r.cuadros(6)
        g.pulsa()
        r.cuadros(8)
    r.cuadros(60)
    return r


def carrera_entera():
    """Las cuatro vueltas, conduciendo con teclas; cuando quedan menos de 20 segundos se escribe 60 en el reloj"""
    if "entera" not in P.BASE:
        g = P.carrera()
        while True:
            if g.mem[P.TIEMPO] < 0x20:
                g.mem[P.TIEMPO] = 0x60
            g.pulsa(*P.conduce(g))
            if g.hasta_pc(P.VUELTA, 0x21BB) != P.VUELTA:
                break
        g.pulsa()
        P.BASE["entera"] = g.guarda()
    return P.BASE["g"].vuelve(P.BASE["entera"])


def final(d):
    g = carrera_entera()
    g.hasta_pc(0x9500)
    r = Graba(g)
    for _ in range(4000):
        p = g.hasta_pc(0x2602, 0x96C3)
        r.pon(pantalla.con_sprites(g.vram, g.vr))
        if p == 0x96C3:
            break
    return r


def felicidades(d):
    g = carrera_entera()
    g.hasta_pc(0x97F3)
    r = Graba(g)
    r.cuadros(230)
    return r


LISTA = [menu, teclas_nuevas, salida, carrera, curva_y_cuesta, puerta, vuelta_completa, choque, adelanta, cambio, agotado, mapa, iniciales, final, felicidades]


def main(d, *cuales):
    os.makedirs(d, exist_ok=True)
    for f in LISTA:
        if cuales and f.__name__ not in cuales:
            continue
        r = f(d)
        n, s = r.guarda(os.path.join(d, f.__name__ + ".gif"))
        print("%-16s %4d imagenes, %6.1f s, %d KB" % (f.__name__, n, s, os.path.getsize(os.path.join(d, f.__name__ + ".gif")) // 1024))


if __name__ == "__main__":
    main(*sys.argv[1:])
