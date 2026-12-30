"""El juego en el emulador: el menu, la carrera y un conductor que solo pulsa teclas."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from maquina import Maquina, VUELTA  # noqa: E402

MENU, CARRERA = 0x00A8, 0x213B
VEL, X, FRAC, SEG, PASO = 0xE8EB, 0xE8ED, 0xE8E5, 0xE8E6, 0xE8E8     # velocidad, sitio a lo ancho, por donde va y si acaba de cambiar de tramo
GIRO, MARCHA, CHOQUE, VUELVE = 0x8F4D, 0x8F3D, 0x8F25, 0x8F2E
TIEMPO, METAS, FIN, VUELTAS, CASILLA = 0x8F31, 0xE8FF, 0x8F3B, 0x8F3F, 0x8F4A
RIVALES, PISTA = 0xEA16, 0xED00
IZQ, DER, FRENO, GAS, CAMBIO = "I", "P", "Z", "Q", "espacio"          # las teclas de fabrica (0x20BA)
CENTRO = 0xF0
BASE = {}


def en_el_menu():
    if "menu" not in BASE:
        g = BASE["g"] = Maquina().carga()
        g.hasta_pc(MENU)
        for _ in range(20):
            g.un_cuadro()
        BASE["menu"] = g.guarda()
    g = BASE["g"].vuelve(BASE["menu"])
    g.pulsa()
    return g


def elige(g, tecla, donde):
    g.pulsa(tecla)
    g.hasta_pc(donde)
    g.pulsa()


def con_teclado():
    g = en_el_menu()
    elige(g, "2", 0x00EE)
    g.hasta_pc(MENU)
    return g


def carrera():
    """La primera vuelta del bucle de la carrera: han pasado el PREPARE TO START y la cuenta atras"""
    if "carrera" not in BASE:
        g = con_teclado()
        elige(g, "0", CARRERA)
        g.hasta_pc(VUELTA)
        BASE["carrera"] = g.guarda()
    g = BASE["g"].vuelve(BASE["carrera"])
    g.pulsa()
    return g


def rivales(g):
    """[(tramos que nos saca, carril de 0 a 255, velocidad)]"""
    yo, o = g.w(FRAC), []
    for k in range(24):
        a = RIVALES + 32 * k
        if g.mem[a + 8] & 1:
            d = (g.w(a + 1) - yo) & 0xFFFF
            o.append(((d - 65536 * (d > 32767)) / 256, g.mem[a + 9], g.mem[a]))
    return o


def curva(g, n=0):
    c = g.mem[PISTA + (g.mem[SEG] + n) % 256]                  # lo que viene esta en los 31 tramos siguientes
    return c - 256 * (c > 127)


def conduce(g):
    """Lo que hay que pulsar en esta vuelta: por el carril con menos coches delante, compensando la curva y frenando si no se puede"""
    x, giro, vel = g.w(X), g.mem[GIRO], g.mem[VEL]
    giro -= 256 * (giro > 127)
    cerca = [(d, 320 - 0.856 * c, v) for d, c, v in rivales(g) if -0.5 < d < 5]

    def coste(t):
        return abs(t - CENTRO) / 200 + abs(t - x) / 100 + sum(6 * (5.5 - d) / 5 for d, q, _v in cerca if abs(t - q) < 62)
    meta = min(range(0x80, 0x168, 8), key=coste)
    lleva = curva(g) * vel * 3 / 256                          # lo que la curva empuja en cada vuelta (0x21DA)
    quiere = max(-12, min(12, max(-10, min(10, (meta - x) / 4)) - lleva))
    t = []
    if quiere > giro + 1.5:
        t.append(IZQ)
    elif quiere < giro - 1.5:
        t.append(DER)
    peor = max(abs(curva(g, n)) for n in range(4))
    if peor * vel * 3 / 256 > 10.5:                           # la direccion da 12 como mucho
        t.append(FRENO)
    elif vel < 0xF8:
        t.append(GAS)
    if vel >= 0x90 and not g.mem[MARCHA] or vel < 0x50 and g.mem[MARCHA]:
        t.append(CAMBIO)
    return t
