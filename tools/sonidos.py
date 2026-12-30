#!/usr/bin/env python3
"""Las musicas y los efectos: se ejecuta el motor de sonido del juego (0xB09A), se apunta lo que escribe en el PSG y se sintetiza.

En los menus el motor lo llama la interrupcion, 50 veces por segundo; en la carrera lo llama el bucle, y ritmo_en_carrera() mide cuantas veces.
Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402
from maquina import HZ  # noqa: E402

PON_MUSICA, PON_EFECTO, TOCA, CALLA = 0xAFC7, 0xB63A, 0xB09A, 0xB15E
HAY_MUSICA, HAY_EFECTO, ESTADO = 0xB638, 0xB639, (0xB02A, 0xB134)
# nombre: (musica o efecto, numero, si suena en la carrera)
SONIDOS = {"musica_menu": ("m", 0, False), "musica_mapa": ("m", 1, False), "tiempo_agotado": ("m", 2, False), "vuelta": ("m", 4, True), "puerta": ("m", 3, True),
           "cuenta_atras": ("e", 0, False), "derrape": ("e", 1, True), "golpe": ("e", 4, True), "suelto_2": ("e", 2, True), "suelto_3": ("e", 3, True), "suelto_5": ("e", 5, True), "suelto_6": ("e", 6, True)}


def ritmo_en_carrera(vueltas=60):
    """(llamadas al motor de sonido por segundo, vueltas del bucle por segundo) corriendo"""
    g = P.carrera()
    for _ in range(60):
        g.pulsa(*P.conduce(g))
        g.hasta_pc(P.VUELTA)
    t, n, k = g.ciclos, 0, 0
    while k < vueltas:
        g.pulsa(*P.conduce(g))
        if g.hasta_pc(TOCA, P.VUELTA) == TOCA:
            n += 1
        else:
            k += 1
    s = (g.ciclos - t) / HZ
    return n / s, k / s


def graba(que, n, tope=50 * 400):
    """([escrituras de cada paso], por cual vuelve a empezar o None)"""
    g = P.en_el_menu()
    g.z.iff = 0
    g.llama_en_pila(CALLA)
    g.al_psg()
    g.llama_en_pila(PON_MUSICA if que == "m" else PON_EFECTO, a=n)
    out, vistos = [], {}
    for k in range(tope):
        e = bytes(g.mem[ESTADO[0]:ESTADO[1]]) + bytes(g.mem[0xB33E:0xB33F])
        if que == "m":
            if e in vistos:
                a, m = vistos[e], k - vistos[e]
                while a and out[a - 1] == out[a - 1 + m]:
                    a -= 1
                return out[:a + m], a
            vistos[e] = k
        g.llama_en_pila(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
        if not g.mem[HAY_MUSICA] and not g.mem[HAY_EFECTO]:
            return out + [[]] * 5, None
    return out, None


def motor(segundos=14):
    """El coche desde parado, con el cambio a los 7 segundos: lo que el juego manda al PSG, cuadro a cuadro"""
    g = P.carrera()
    g.al_psg()
    out, t0 = [], g.ciclos
    while g.ciclos - t0 < segundos * HZ:
        s = (g.ciclos - t0) / HZ
        g.pulsa(*(P.conduce(g) if s < 7 or s > 7.4 or g.mem[P.MARCHA] else (P.GAS, P.CAMBIO)))
        g.un_cuadro()
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
    return out


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)
    corre, bucle = ritmo_en_carrera()
    print("en la carrera, el motor de sonido va a %.1f veces por segundo y el bucle a %.2f" % (corre, bucle))
    for n, (que, k, dentro) in SONIDOS.items():
        cu, v = graba(que, k)
        hz = corre if dentro else 50
        todo, fundido = desarrolla(cu, v, hz=hz, fundido=4.0)
        w = sintetiza(todo, hz=hz, psg0={7: 0xBF})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=hz)
        print("%-16s %6.2f s, vuelve a %s, %d bytes" % (n, len(cu) / hz, v, os.path.getsize(os.path.join(d, n + ".mp3"))))
    cu = motor()
    a_mp3(sintetiza(cu, hz=50, psg0={7: 0xBF}), os.path.join(d, "motor.mp3"), 0, hz=50)
    print("motor %.1f s" % (len(cu) / 50))


if __name__ == "__main__":
    main(sys.argv[1])
