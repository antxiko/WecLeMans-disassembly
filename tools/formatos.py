"""Los datos de WEC Le Mans leidos de la cinta: textos, imagenes comprimidas, el circuito, los dibujos y la partitura. Sin numpy ni PIL."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "work", "juego.raw"), "rb") as _f:
    M = _f.read()
CURVAS, CUESTAS, IZQUIERDA, DERECHA = 0x5FE5, 0x60BE, 0x6144, 0x61B7
NIVELES, COCHE, TROMPOS = 0x5FCF, 0x4382, 0x3C69
PUERTA = 15
COLORES = tuple(M[0x0292:0x029A])                              # de los ocho del Spectrum a los del MSX
GRANDES = "ACDEFGHILNOPRSTUVXY!"                                # el orden de las letras de 16 x 16 (0x1842)


def w(a):
    return M[a] | M[a + 1] << 8


def descomprime(a, n, marca):
    """n bytes desde a: la marca, un valor y cuantas veces (0 son 256)"""
    o = bytearray()
    while len(o) < n:
        v, a = M[a], a + 1
        if v == marca:
            v, c, a = M[a], M[a + 1], a + 2
            o += bytes([v]) * (c or 256)
        else:
            o.append(v)
    return bytes(o[:n]), a


def atributo(v):
    return COLORES[v & 7] << 4 | COLORES[v >> 3 & 7]


def vram_titulo():
    """(puntos, colores) de la cabecera, como los deja 0x022A: 64 lineas de 32 bytes y 256 casillas"""
    d, _ = descomprime(0x0D83, 2048 + 256, 4)
    p = bytearray(0x1800)
    for y in range(64):
        for x in range(32):
            p[(y >> 3) * 256 + x * 8 + (y & 7)] = d[y * 32 + x]
    return bytes(p), b"".join(bytes([atributo(v)]) * 8 for v in d[2048:]) + bytes(0x1000)


def vram_final():
    """La pantalla final: 192 lineas que van por columnas, y 768 atributos (0x96C3)"""
    d, _ = descomprime(0xA70B, 0x1800 + 768, 0x32)
    p = bytearray(0x1800)
    for x in range(32):
        for y in range(192):
            p[(y >> 3) * 256 + x * 8 + (y & 7)] = d[x * 192 + y]
    return bytes(p), b"".join(bytes([atributo(v)]) * 8 for v in d[0x1800:])


def vram_mapa():
    """El circuito de 0x029A: 17 filas de casillas. El juego saca 768 y las 224 ultimas, que ya son otros datos, no las pinta"""
    n, c = descomprime(0x1CF2, 544, 0xFF)[0], descomprime(0x1DE3, 544, 0xFF)[0]
    p, q = bytearray(0x1800), bytearray(0x1800)
    for k in range(17 * 32):
        p[k * 8:k * 8 + 8] = M[0x1B82 + n[k] * 8:0x1B82 + n[k] * 8 + 8]
        q[k * 8:k * 8 + 8] = bytes([atributo(c[k])]) * 8
    return bytes(p), bytes(q)


def camino():
    """Las 68 casillas del camino del mapa: (columna, fila). Sale de la 12, 15 (0x2F60)"""
    x, y, o = 0x60 >> 3, 0x0F, []
    for k in range(68):
        o.append((x, y))
        b = M[0x0B8C + k // 2]
        b = b & 15 if k % 2 == 0 else b >> 4
        y += (b >> 1 & 1) - (b & 1)
        x += (b >> 2 & 1) - (b >> 3 & 1)
    return o


def tira(a):
    """[(valor, cuantos)] hasta el 0 del final; 0xFF, las marcas del mapa, sale como None"""
    o = []
    while M[a]:
        o.append((None, 0) if M[a] == 0xFF else (M[a] & 15, (M[a] >> 4) + 1))
        a += 1
    return o


def curva(v):
    """Lo que 0x317C guarda: el doble de los bits 1 a 3, positivo (a la derecha) si el bit 0 esta a uno"""
    return 2 * (v >> 1) * (1 if v & 1 else -1)


def pista():
    """Los 1.862 tramos de una vuelta: (curva, cuesta, objeto a la izquierda, objeto a la derecha), y en que tramo empieza cada casilla del mapa"""
    c, marcas = [], []
    for v, n in tira(CURVAS):
        if v is None:
            marcas.append(len(c))
        else:
            c += [curva(v)] * n
    h = [v - 8 for v, n in tira(CUESTAS) for _ in range(n)]
    lados = []
    for a in (IZQUIERDA, DERECHA):
        s = []
        for v, n in tira(a):
            for _ in range(n):
                s += [v, 0]                                   # uno de cada dos tramos va vacio (0x31AB)
        lados.append(s)
    return list(zip(c, h, *lados)), marcas


def ficha(nivel, tipo):
    """(altura, margen a la derecha, margen a la izquierda, los cuatro dibujos) de un tipo a una distancia: 0, la mas cercana"""
    a = w(NIVELES + 2 * nivel) + 11 * tipo
    return M[a], M[a + 1], M[a + 2], [w(a + 3 + 2 * k) for k in range(4)]


def parejas(a, lineas, ancho):
    """[[0 fondo, 1 cian o amarillo, 2 negro]] de un dibujo de parejas mascara y dibujo"""
    o = []
    for y in range(lineas):
        f = []
        for x in range(ancho):
            m, d = M[a + 2 * (y * ancho + x)], M[a + 2 * (y * ancho + x) + 1]
            f += [2 if d >> b & 1 else 0 if m >> b & 1 else 1 for b in range(7, -1, -1)]
        o.append(f)
    return o


def dibujo(a):
    """El que lleva delante cuantas lineas y cuantos bytes"""
    return parejas(a + 2, M[a], M[a + 1])


def objeto(nivel, tipo, corrido=0):
    return dibujo(ficha(nivel, tipo)[3][corrido])


def vista_coche(n):
    """Las doce: 0-3 en llano, 4-7 cuesta abajo y 8-11 cuesta arriba"""
    return parejas(COCHE + n * 384 + (2 if n > 3 else 0), 32, 6)


def trompos():
    """Los siete dibujos del choque, en orden: (dibujo, columna)"""
    o = []
    for k in range(7):
        a = TROMPOS + 5 * k
        n = (16 - M[a + 3]) * 2
        d = parejas(w(a), M[a + 2], n)
        o.append(([f[::-1] for f in d] if M[a + 4] else d, M[a + 3]))
    return o


def palanca(k):
    """24 lineas de dos bytes sin mascara (0x4350)"""
    o = []
    for y in range(24):
        b = M[0x9410 + 48 * k + 2 * y:][:2]
        o.append([2 if v >> q & 1 else 1 for v in b for q in range(7, -1, -1)])
    return o


def rotulo(a):
    """(X, Y, texto, siguiente) de un texto en letras grandes"""
    x, y, t, a = M[a], M[a + 1], "", a + 2
    while True:
        c = M[a] & 127
        t += " " if c == 26 else GRANDES[c]
        a += 1
        if M[a - 1] & 128:
            return x, y, t, a


def texto(a):
    x, y, t, a = M[a], M[a + 1], "", a + 2
    while True:
        t += chr(M[a] & 127)
        a += 1
        if M[a - 1] & 128:
            return x, y, t, a


def creditos():
    return M[0x0A95:0x0B8B].decode("ascii")


def records():
    """[(puntos, distancia, iniciales)]"""
    o = []
    for k in range(10):
        r = M[0x3FE8 + 8 * k:0x3FF0 + 8 * k]
        o.append((int(r[2::-1].hex()), r[5:8].decode("ascii").strip("\0"), r[3:5].hex()))
    return o


def prorrogas():
    return [int("%02X" % v) for v in M[0x070B:0x0716]]
