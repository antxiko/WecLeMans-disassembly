#!/usr/bin/env python3
"""Las imagenes quietas, dibujadas con los datos de la cinta (tools/formatos.py).  Uso: imagenes.py carpeta"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantalla  # noqa: E402
from vdp import PALETA  # noqa: E402

REGS = bytes([2, 0xE2, 6, 0xFF, 3, 0x38, 7, 0xF1])
TIPOS = {1: ("1, a la derecha", "1, turn right"), 2: ("2, a la izquierda", "2, turn left"), 3: ("3, curvas", "3, bends"), 4: ("4, bujias", "4, spark plugs"), 5: ("5, arbol", "5, tree"), 6: ("6, 24 horas", "6, 24 hours")}
HIERBA, NEGRO = PALETA[10], PALETA[1]


def letra(n):
    for f in ("C:/Windows/Fonts/consolab.ttf", "DejaVuSansMono-Bold.ttf"):
        try:
            return ImageFont.truetype(f, n)
        except OSError:
            continue
    return ImageFont.load_default()


def de_vram(p, c, filas=24):
    v = bytearray(0x4000)
    v[:0x1800], v[0x2000:0x3800] = p, c
    v[0x1800:0x1B00] = bytes(range(256)) * 3
    r = bytearray(REGS)
    r[7] = 1
    return pantalla.pinta(v, r).convert("RGB").crop((0, 0, 256, filas * 8))


def de_puntos(d, escala=2, colores=(None, HIERBA, NEGRO)):
    im = Image.new("RGBA", (len(d[0]), len(d)))
    for y, f in enumerate(d):
        for x, v in enumerate(f):
            if v:
                im.putpixel((x, y), tuple(colores[v]) + (255,))
    return im.resize((im.width * escala, im.height * escala), Image.NEAREST)


def hoja(filas, titulo_ancho=150, escala=2, fondo=(255, 255, 255), colores=(None, HIERBA, NEGRO)):
    """filas: [(rotulo, [(dibujo, pie)])]; cada dibujo, a escala"""
    f = letra(15)
    im = []
    for r, ds in filas:
        v = [(de_puntos(d, escala, colores), p) for d, p in ds]
        im.append((r, v, max(i.height for i, _ in v) + 26, sum(max(i.width, 24) + 14 for i, _ in v)))
    w, h = titulo_ancho + max(x[3] for x in im) + 6, sum(x[2] for x in im) + 6
    o = Image.new("RGB", (w, h), fondo)
    d, y = ImageDraw.Draw(o), 4
    for r, v, alto, _ in im:
        d.text((8, y + alto // 2 - 16), r, (0, 0, 0), font=f)
        x = titulo_ancho
        for i, p in v:
            o.paste(i, (x, y + alto - 24 - i.height), i)
            d.text((x, y + alto - 22), p, (110, 110, 110), font=letra(13))
            x += max(i.width, 24) + 14
        y += alto
    return o


def planta(en):
    """El circuito sobre el camino del mapa del juego: cada una de sus 68 casillas con los tramos que le tocan, entre una marca 0xFF y la siguiente"""
    p, marcas = F.pista()
    cam, e = F.camino(), 58
    x0, x1, y0, y1 = min(c[0] for c in cam), max(c[0] for c in cam), min(c[1] for c in cam), max(c[1] for c in cam)
    W, H = (x1 - x0) * e + 200, (y1 - y0) * e + 400
    o = Image.new("RGB", (W, H), (222, 208, 135))
    d, f, g = ImageDraw.Draw(o), letra(36), letra(30)
    n = len(p)
    desde = [0] + marcas[:-1]
    casilla = {}
    for k, (a, b) in enumerate(zip(desde, marcas)):
        for t in range(a, b):
            casilla[t] = k + (t - a) / (b - a)

    def q(t):
        c = casilla[t % n]
        i, r = int(c) % 68, c - int(c)
        (ax, ay), (bx, by) = cam[i], cam[(i + 1) % 68]
        return 100 + (ax + (bx - ax) * r - x0) * e, 270 + (ay + (by - ay) * r - y0) * e
    h, alt = 0, []
    for _c, s, *_ in p:
        h -= s
        alt.append(h)
    lo, hi = min(alt), max(alt)
    d.line([(100 + (c[0] - x0) * e, 270 + (c[1] - y0) * e) for c in cam + cam[:1]], fill=(30, 30, 30), width=30, joint="curve")
    for t in range(n):
        c, z = p[t][0], (alt[t] - lo) / (hi - lo)
        (ax, ay), (bx, by) = q(t), q(t + 1)
        for u, col in ((0, (int(60 + 180 * z), int(150 - 80 * z), int(210 - 170 * z))),):
            d.line([ax, ay, bx, by], fill=col, width=22)
        if c:
            d.line([ax, ay, bx, by], fill=(255, 255, 255) if c > 0 else (0, 0, 0), width=1 + abs(c))
    for t in range(n):
        for lado in (2, 3):
            v = p[t][lado]
            if not v or v == F.PUERTA:
                continue
            (ax, ay), (bx, by) = q(t), q(t + 1)
            m = math.hypot(bx - ax, by - ay) or 1
            s = 1 if lado == 2 else -1
            cx, cy = ax + s * (by - ay) / m * 24, ay - s * (bx - ax) / m * 24
            col = {1: (200, 30, 30), 2: (200, 30, 30), 3: (30, 60, 200), 4: (140, 40, 160), 5: (20, 110, 30), 6: (0, 0, 0)}[v]
            d.ellipse([cx - 2.5, cy - 2.5, cx + 2.5, cy + 2.5], fill=col)
    for i, t in enumerate(k for k in range(n) if p[k][2] == F.PUERTA):
        (ax, ay), (bx, by) = q(t), q(t + 2)
        m = math.hypot(bx - ax, by - ay)
        u, v = (by - ay) / m * 32, -(bx - ax) / m * 32
        d.line([ax - u, ay - v, ax + u, ay + v], fill=(255, 255, 255), width=10)
        d.line([ax - u, ay - v, ax + u, ay + v], fill=(200, 0, 0), width=5)
        r = (("salida y meta", "control 1", "control 2"), ("start and finish", "checkpoint 1", "checkpoint 2"))[en][i]
        d.text((ax - (120 if i < 2 else 330), ay + (38 if i < 2 else -18)), r, (140, 0, 0), font=f)
    for t in range(20, n, 140):
        (ax, ay), (bx, by) = q(t), q(t + 2)
        m = math.hypot(bx - ax, by - ay) or 1
        u, v = (bx - ax) / m, (by - ay) / m
        d.polygon([(ax + u * 13, ay + v * 13), (ax - v * 8, ay + u * 8), (ax + v * 8, ay - u * 8)], fill=(255, 230, 0), outline=(0, 0, 0))
    for y, t in enumerate((("pista: azul, lo mas bajo; rojo, lo mas alto",
                            "linea blanca: curva a la derecha; negra: a la izquierda; gruesa: cerrada",
                            "puntos: verde, arboles; rojo, flechas; azul, curvas; morado, bujias; negro, 24 horas"),
                           ("track: blue, the lowest; red, the highest",
                            "white line: bend to the right; black: to the left; thick: tight",
                            "dots: green, trees; red, arrows; blue, bends; purple, spark plugs; black, 24 hours"))[en]):
        d.text((20, 16 + 40 * y), t, (0, 0, 0), font=g)
    return o


def perfil(en):
    """La vuelta entera, estirada en siete filas: curva, altura, y lo que hay a cada lado"""
    p, marcas = F.pista()
    por, e = 266, 5
    filas, alto = (len(p) + por - 1) // por, 190
    o = Image.new("RGB", (por * e + 90, filas * alto + 104), (255, 255, 255))
    d, f, g = ImageDraw.Draw(o), letra(13), letra(15)
    h, alt = 0, []
    for _c, s, *_ in p:
        h -= s
        alt.append(h)
    lo, hi = min(alt), max(alt)
    for k, t in enumerate((("verde: la altura. Banda: la curva, roja a la derecha y azul a la izquierda", "letras, los lados: A arbol, < > flechas, S curvas, B bujias, W 24 horas"),
                           ("green: height. Band: the bend, red to the right and blue to the left", "letters, both sides: A tree, < > arrows, S bends, B spark plugs, W 24 hours"))[en]):
        d.text((10, 10 + 36 * k), t, (0, 0, 0), font=letra(26))
    LET = {1: ">", 2: "<", 3: "S", 4: "B", 5: "A", 6: "W"}
    for r in range(filas):
        y = 104 + r * alto
        x0 = 80
        d.text((6, y + 20), "%d" % (r * por), (0, 0, 0), font=g)
        for t, yy in ((("altura", "height")[en], 44), (("izq.", "left")[en], 108), (("curva", "curve")[en], 127), (("der.", "right")[en], 148)):
            d.text((6, y + yy), t, (120, 120, 120), font=f)
        for k in range(r * por, min(len(p), (r + 1) * por)):
            x = x0 + (k - r * por) * e
            c, _s, iz, de = p[k]
            z = int(90 * (alt[k] - lo) / (hi - lo))
            d.rectangle([x, y + 100 - z, x + e - 1, y + 102], fill=(150, 190, 120))
            q = abs(c) * 32
            d.rectangle([x, y + 126, x + e - 1, y + 142], fill=(255, 235 - q, 235 - q) if c > 0 else (235 - q, 235 - q, 255) if c < 0 else (235, 235, 235))
            for v, yy in ((iz, 108), (de, 146)):
                if v == F.PUERTA:
                    d.rectangle([x, y + 6, x + 3, y + 164], fill=(200, 0, 0))
                elif v:
                    d.text((x, y + yy), LET[v], (0, 0, 0), font=letra(12))
        for m in marcas:
            if r * por <= m < (r + 1) * por:
                x = x0 + (m - r * por) * e
                d.line([x, y + 164, x, y + 171], fill=(0, 0, 0), width=2)
    return o


def guarda(im, d, n, reducida=None):
    im.save(os.path.join(d, n + ".png"), optimize=True)
    if reducida:
        im.resize((reducida, round(im.height * reducida / im.width)), Image.BOX).save(os.path.join(d, n + "_peq.png"), optimize=True)


def main(d):
    os.makedirs(d, exist_ok=True)
    x2 = lambda im: im.resize((im.width * 2, im.height * 2), Image.NEAREST)  # noqa: E731
    guarda(x2(de_vram(*F.vram_titulo(), 9)), d, "titulo")
    guarda(x2(de_vram(*F.vram_mapa(), 17)), d, "mapa_del_juego")
    guarda(x2(de_vram(*F.vram_final())), d, "final")
    for en, s in ((0, ""), (1, "_en")):
        guarda(planta(en), d, "circuito" + s, 760)
        guarda(perfil(en), d, "vuelta_estirada" + s, 760)
        filas = [("%s" % TIPOS[t][en], [(F.objeto(n, t), str(n)) for n in range(11)]) for t in range(1, 7)]
        guarda(hoja(filas, 170), d, "objetos" + s)
        guarda(hoja([(("rival", "rival")[en], [(F.objeto(n, 0), str(n)) for n in range(11)])], 80, 3), d, "rival" + s)
        azul = (None, PALETA[10], PALETA[4])
        v = [(("llano", "flat")[en], range(4)), (("cuesta abajo", "downhill")[en], range(4, 8)), (("cuesta arriba", "uphill")[en], range(8, 12))]
        guarda(hoja([(t, [(F.vista_coche(k), "") for k in q]) for t, q in v], 140, 3, colores=azul), d, "coche" + s)
    guarda(hoja([("", [(x, "") for x, _ in F.trompos()])], 10, 2, colores=(None, PALETA[10], PALETA[4])), d, "choque")
    gente = [(F.parejas(0x9883 + 384 * k, 48, 4), "") for k in range(8)]
    piloto = [(F.parejas(F.w(0xA483 + 2 * k), 20, 4), "") for k in range(4)]
    guarda(hoja([("", gente), ("", piloto)], 10, 2), d, "gente")
    guarda(hoja([("", [(F.palanca(k), "") for k in range(5)])], 10, 4), d, "palanca")


if __name__ == "__main__":
    main(sys.argv[1])
