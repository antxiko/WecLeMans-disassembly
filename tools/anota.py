#!/usr/bin/env python3
"""Hace src/<modulo>.notes con lo escrito a mano (src/<modulo>.mano) y los nombres de las variables (src/variables.txt).

Lo escrito a mano manda. Lo demas se comenta solo y solo cuando dice algo: la llamada o el salto, con lo que hace la rutina; el acceso a una
variable, con su nombre; lo que va con IX, con el campo de la ficha; los puertos; y las tiras desenrolladas, con la linea o la columna que toca.
Uso: anota.py              escribe las notas
     anota.py --cuenta     ademas dice cuantos comentarios son a mano, repetidos en tiras y automaticos
"""
import json
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
from z80trace import Tracer  # noqa: E402

S, W = os.path.join(RAIZ, "src"), os.path.join(RAIZ, "work")
ORG = {"cargador1": 0x9200, "cargador2": 0x9200, "cargador3": 0x9200, "arranque": 0xF000, "restos": 0xD25D, "juego": 0}
RIVAL = {0: "su velocidad", 1: "por donde va dentro del tramo", 2: "su tramo", 3: "la linea de la pantalla donde va", 4: "su X", 5: "su X, byte alto", 6: "a cuantos tramos esta", 7: "la parte de tramo",
         8: "sus marcas", 9: "su carril"}
MARCAS = {0: "en carrera", 1: "ya ha arrancado del todo", 2: "a la vista", 3: "cambiando de carril"}
CANAL = {0: "marcas del canal", 1: "por donde va el patron", 2: "por donde va el patron, byte alto", 3: "la lista de patrones", 4: "la lista, byte alto", 5: "por donde va la lista", 6: "por donde va la lista, byte alto",
         7: "lo que se ha corrido el tono", 8: "lo que se ha corrido, byte alto", 9: "el arpegio", 0xA: "el arpegio, byte alto", 0xB: "por donde va el arpegio", 0xC: "por donde va el arpegio, byte alto",
         0xD: "lo que se corre el tono cada vez", 0xE: "cuanto tarda en correrse", 0xF: "el ritmo de la envolvente", 0x10: "lo que queda de la nota", 0x11: "lo que duran las notas", 0x12: "la nota", 0x13: "el volumen",
         0x14: "la envolvente", 0x15: "la envolvente, byte alto", 0x16: "por donde va la envolvente", 0x17: "por donde va la envolvente, byte alto", 0x18: "el volumen de este paso", 0x19: "lo que queda de este paso",
         0x1A: "la anchura del vibrato", 0x1B: "el paso del vibrato", 0x1C: "por donde va el vibrato", 0x1D: "si hay vibrato", 0x1E: "si el canal lleva ruido", 0x1F: "si cede ante los efectos", 0x20: "el transporte de este patron",
         0x21: "las veces que falta el patron", 0x22: "el patron que se repite", 0x23: "el patron que se repite, byte alto", 0x24: "los bits de su canal en el mezclador"}
SPRITE = {0: "Y", 1: "X", 2: "dibujo", 3: "color", 4: "Y del segundo", 5: "X del segundo", 6: "dibujo del segundo", 7: "color del segundo"}
PERSONA = {0: "su X", 1: "su linea", 2: "adonde va", 3: "su dibujo", 4: "lo que espera", 5: "0xFF mientras anda"}
BORDES = {0: "el borde izquierdo", 1: "el borde izquierdo, byte alto", 0x2A: "el borde derecho", 0x2B: "el borde derecho, byte alto"}
LISTA = {0: "a cuantos tramos esta el rival", 1: "la parte de tramo", 2: "que rival es", 3: "que linea"}
CAMPOS = [(0x0792, 0x07D3, "ix", {0: "la espera de esta letra"}), (0x0716, 0x0787, "ix", {-1: "la espera de la ultima letra"}), (0x97F3, 0x9807, "ix", {-1: "la espera de la ultima letra"}),
          (0x020C, 0x022A, "ix", {0: "la fila de la tecla", 1: "su bit"}), (0x0CDE, 0x0D83, "ix", {-1: "la distancia, byte bajo", 0: "la ficha del record", 1: "la distancia, byte alto"}),
          (0x0BCA, 0x0C5F, "ix", {0: "la letra elegida"}), (0x3AC3, 0x3B20, "ix", SPRITE), (0x083F, 0x08EB, "ix", {0: "dos pasos del camino"}), (0x083F, 0x08EB, "iy", {0: "el color de esta vuelta"}),
          (0x31FE, 0x3430, "ix", {0: "la linea del suelo en esta distancia"}), (0x3430, 0x34D9, "ix", {0: "el rumbo", 1: "el rumbo, byte alto"}), (0x3430, 0x34D9, "iy", {0: "el factor de perspectiva"}),
          (0x34D9, 0x3592, "ix", {0: "el borde a esta distancia", 1: "el borde, byte alto"}), (0x34D9, 0x3592, "iy", {0: "la linea del suelo en esta distancia", 0x1F: "lo que se va a un lado"}),
          (0x3592, 0x361D, "iy", {0: "la cuesta de este tramo"}), (0x3EF5, 0x3F3E, "ix", {0: "los puntos de la rueda izquierda", 3: "los de la derecha"}), (0x3CD2, 0x3D14, "ix", LISTA), (0x23E6, 0x2435, "ix", {0: "a cuantos tramos esta el rival"}),
          (0x2435, 0x2445, "ix", {0: "a cuantos tramos esta el rival"}), (0x2268, 0x232E, "iy", {0x38: "hasta que linea tapan las cuestas"}), (0x23E6, 0x2602, "iy", {0: "la linea del suelo a esta distancia", 0x38: "hasta que linea tapan las cuestas"}),
          (0x3CD2, 0x3D14, "iy", {0x38: "hasta que linea tapan las cuestas"}), (0x4043, 0x413B, "iy", {0: "la linea del suelo a esta distancia", 0x38: "hasta que linea tapan las cuestas"}), (0x5E49, 0x5F57, "iy", {0: "la linea del suelo a esta distancia"}),
          (0x2445, 0x2602, "ix", BORDES), (0x4043, 0x413B, "ix", BORDES), (0x5CA2, 0x5D3C, "ix", BORDES), (0x5E49, 0x5F57, "ix", BORDES), (0x3816, 0x3FD0, "ix", RIVAL), (0x5D7E, 0x5DB2, "ix", RIVAL),
          (0x9551, 0x963E, "ix", PERSONA), (0xAFC7, 0xB638, "ix", CANAL)]
PUERTO = {0x98: "a la VRAM", 0x99: "al VDP", 0xA0: "elige el registro del PSG", 0xA1: "su valor", 0xA2: "lo que hay en el registro 14", 0xA8: "las ranuras de las cuatro paginas", 0xA9: "las teclas de esa fila", 0xAA: "la fila del teclado"}
MOTIVO = {0x20: "no: ", 0x28: "si: ", 0x30: "no: ", 0x38: "si: "}


def corta(t):
    t = re.split(r"[.:;(,]", t)[0].strip()
    return t[0].lower() + t[1:] if t[1:2].islower() else t


class Modulo:
    def __init__(self, m):
        self.m, self.org = m, ORG[m]
        with open(os.path.join(W, m + ".raw"), "rb") as f:
            self.raw = f.read()
        with open(os.path.join(W, m + ".trace.json"), encoding="utf-8") as f:
            self.tr = json.load(f)
        self.t, self.ins = Tracer(self.raw, self.org), []
        for k, a, b in self.tr["blocks"]:
            while k == "c" and a < b:
                self.ins.append(a)
                a += self.t.ilen(a)
        self.k = {a: i for i, a in enumerate(self.ins)}
        self.ent = set(self.tr["entries"])

    def b(self, a, i=0):
        a += i - self.org
        return self.raw[a] if 0 <= a < len(self.raw) else 0

    def w(self, a, i=0):
        return self.b(a, i) | self.b(a, i + 1) << 8

    def s(self, a, n):
        return bytes(self.raw[a - self.org:a - self.org + n])


def lee(n):
    with open(os.path.join(S, n), encoding="utf-8") as f:
        return [x.rstrip("\n") for x in f if x.strip() and not x.startswith("#")]


def reparte(lineas, mod):
    com, resto = {}, []
    for ln in lineas:
        if ln[0] not in "C=":
            resto.append(ln)
            continue
        _c, a, t = ln.split(" ", 2)
        a = int(a, 16)
        if a not in mod.k:
            raise SystemExit("%s: %04X no es el principio de una instruccion: %s" % (mod.m, a, t))
        ent = 0
        for i, c in enumerate(t.split("|") if ln[0] == "=" else [t]):
            x = mod.ins[mod.k[a] + i]
            if i and x != mod.ins[mod.k[a] + i - 1] + mod.t.ilen(mod.ins[mod.k[a] + i - 1]):
                raise SystemExit("%s: la tira de %04X se sale del codigo" % (mod.m, a))
            ent += x in mod.ent
            if c.strip():
                com[x] = c.strip()
    return resto, com


def tiras(mod):
    """El codigo desenrollado: el mismo comentario, con la linea o la columna que toca en cada paso."""
    out = {}
    fila = col = 0
    for a in [x for x in mod.ins if 0x2602 <= x < 0x2E1B]:
        if mod.s(a, 2) == b"\xed\xa3":
            out[a] = "casilla %d, linea %d" % (col, fila)
            fila = (fila + 1) % 8
            col += fila == 0
            if col == 31:
                col = 0
        elif mod.s(a, 3) == b"\x7c\xe6\xf8":
            out[a] = "vuelve a la primera linea"
    n = 0
    for a in [x for x in mod.ins if 0x2E58 <= x < 0x303D]:
        if mod.s(a, 2) == b"\xed\x59":
            out[a] = "la casilla %d" % n
            n += 1
        elif mod.b(a) == 0x7D and mod.s(a, 3) == b"\x7d\xd3\x99":
            out[a] = "el sitio de la siguiente" if n else "el sitio"
    base = [0x361D, 0x3638, 0x365A, 0x3683, 0x36B3, 0x36EA, 0x25BC, 0x377B]
    for i, a in enumerate(mod.ins):
        if mod.s(a, 5) == b"\xe1\x1a\xa5\xb4\x12":
            c = "un byte"
            for t, q in zip(("L la mascara y H el dibujo", "lo que ya hay", "abre el hueco", "pone el dibujo"), (0, 1, 2, 3)):
                out[mod.ins[i + q]] = t
        elif mod.s(a, 7) == b"\xc1\x1a\x69\xa6\x68\xb6\x12":
            for t, q in zip(("C la mascara y B el dibujo", "lo que ya hay", "la mascara...", "...al reves", "el dibujo...", "...al reves"), range(6)):
                out[mod.ins[i + q]] = t
        elif mod.s(a, 2) == b"\x14\xc2":
            out[a] = "la linea de debajo"
        elif mod.b(a) == 0xF5 and mod.s(a, 2) == b"\xf5\x7d":
            pass
    del base
    for a in [x for x in mod.ins if 0x20C4 <= x < 0x2122 or 0x3B67 <= x < 0x3B9C]:
        if mod.s(a, 2) == b"\xed\xa3":
            out[a] = "un byte de la letra"
    for x, y, t in ((0x32D2, 0x330F, "hierba"), (0x331A, 0x3357, "asfalto"), (0x3369, 0x33A4, "hierba")):
        n = 0
        for a in mod.ins:
            if x <= a < y and mod.b(a) == 0x12:
                n += 1
                out[a] = "%s, byte %d" % (t, n)
    for a in [x for x in mod.ins if 0x3B28 <= x < 0x3B60]:
        if mod.b(a) == 0xD1:
            out[a] = "dos lineas de la letra"
    n = 0
    for a in [x for x in mod.ins if 0x22EE <= x < 0x2310]:
        out[a] = "columna %d, o el salto al principio de la tira" % n
        n += 1
    return out


def automatico(mod, rut, va):
    out = {}
    for a in mod.ins:
        op, n, c = mod.b(a), mod.t.ilen(a), None
        op2 = mod.b(a, 1) if n > 1 else 0
        w = mod.w(a, 1) if n == 3 and op not in (0xDD, 0xFD, 0xED) else mod.w(a, 2) if n == 4 and (op == 0xED or op2 in (0x21, 0x22, 0x2A)) else None
        if op in (0xC3, 0xCD) or op & 0xC7 in (0xC2, 0xC4):
            c = rut.get(w)
            if c and op not in (0xC3, 0xCD):
                c = {0xC2: "no: ", 0xCA: "si: ", 0xD2: "no: ", 0xDA: "si: ", 0xC4: "si no: ", 0xCC: "si lo es: ", 0xDC: "si toca: "}.get(op, "") + c
        elif op in (0x18, 0x20, 0x28, 0x30, 0x38):
            c = rut.get(a + 2 + (op2 ^ 0x80) - 0x80)
            if c:
                c = MOTIVO.get(op, "") + c
        elif w is not None and op not in (0x01, 0x31):
            guarda = op in (0x32, 0x22) or op == 0xED and op2 & 0xCF == 0x43 or op2 == 0x22 and op in (0xDD, 0xFD)
            numero = op in (0x11, 0x21) and w < 0x200
            if w in va and not numero:
                c = ("guarda " if guarda else "") + va[w]
            elif w in rut and op in (0x11, 0x21) and not numero:
                c = rut[w]
        elif op in (0xDD, 0xFD) and n >= 3:
            r, d = "ix" if op == 0xDD else "iy", mod.b(a, 2)
            d -= 256 * (d > 127)
            t = next((t for x, y, q, t in CAMPOS if x <= a < y and q == r), {}) if mod.m == "juego" else {}
            c = t.get(d)
            if c and op2 == 0xCB:
                q = mod.b(a, 3)
                bit = q >> 3 & 7
                nom = MARCAS.get(bit) if t is RIVAL else None
                c = {1: "%s?", 2: "ya no: %s", 3: "desde ahora, %s"}[q >> 6] % nom if nom else {1: "mira el bit %d de: %s", 2: "quita el bit %d de: %s", 3: "pone el bit %d de: %s"}[q >> 6] % (bit, c)
            elif c and op2 == 0x36:
                c = "%s: %d" % (c, mod.b(a, 3))
            elif c and 0x70 <= op2 < 0x78:
                c = "guarda " + c
            elif c and op2 in (0x34, 0x35):
                c = "%s, uno %s" % (c, "mas" if op2 == 0x34 else "menos")
        elif op in (0xD3, 0xDB):
            c = PUERTO.get(op2)
            if op == 0xDB and op2 == 0x98:
                c = "de la VRAM"
        elif op == 0x27:
            c = "en BCD"
        elif op == 0xD9:
            c = "los otros registros"
        elif mod.s(a, 4) in (b"\x7b\xc6\x20\x5f", b"\xc6\x20\x5f\x16"):
            c = "tras 16 lineas, el byte bajo pasa a las 16 siguientes"
        elif mod.s(a, 5) == b"\x85\x6f\x8c\x95\x67" or mod.s(a, 5) == b"\x6f\x8c\x95\x67\x7e":
            c = "suma A a HL"
        elif mod.s(a, 2) == b"\xed\xb0":
            c = "lo copia"
        if c:
            out[a] = c
    return out


def etiquetas(mod, lineas):
    con = {int(x.split()[1], 16): x.split()[2] for x in lineas if x[0] == "L"}
    usados, out, base, n = set(con.values()), [], None, 0
    for a in mod.ins:
        if a in con:
            base, n = con[a], 0
        elif a in mod.ent and base:
            n += 1
            while "%s_%d" % (base, n) in usados:
                n += 1
            out.append("L 0x%04x %s_%d" % (a, base, n))
            usados.add("%s_%d" % (base, n))
    return out


def procesa():
    va, hecho = {int(x[:4], 16): x[5:] for x in lee("variables.txt")}, {}
    for m in ORG:
        mod = Modulo(m)
        L, com = reparte(lee(m + ".mano"), mod)
        r = {int(p[1], 16): corta(p[3]) for p in (x.split(" ", 3) for x in L) if p[0] == "L"}
        d = {int(p[1], 16): corta(p[4]) for p in (x.split(" ", 4) for x in L) if p[0] == "D"} if m == "juego" else {}
        d.update({a - 0xBB08 + 0xE100: t for a, t in d.items() if a in (0xBB08, 0xC008, 0xC108)})
        d.update(va)
        auto, rep = automatico(mod, r, d if m == "juego" else {}), tiras(mod) if m == "juego" else {}
        hecho[m] = mod, L, com, rep, auto
    return hecho


def main():
    tot = [0, 0, 0, 0]
    for m, (mod, L, com, rep, auto) in procesa().items():
        todo = dict(auto)
        todo.update(rep)
        todo.update(com)
        q = [len(mod.ins), len(com), len(set(rep) - set(com)), len(set(auto) - set(com) - set(rep))]
        tot = [x + y for x, y in zip(tot, q)]
        if "--cuenta" in sys.argv:
            print("%-10s %5d instrucciones: %4d comentadas a mano, %4d en tiras repetidas, %4d automaticas" % (m, *q))
        L = L + ["C 0x%04x %s" % x for x in sorted(todo.items())] + etiquetas(mod, L)
        with open(os.path.join(S, m + ".notes"), "w", encoding="utf-8", newline="\n") as f:
            f.write("# Generado por tools/anota.py a partir de src/%s.mano. No se edita.\n" % m + "\n".join(L) + "\n")
    if "--cuenta" in sys.argv:
        print("%-10s %5d instrucciones: %4d a mano (%.1f %%), %4d en tiras (%.1f %%), %4d automaticas (%.1f %%)" % ("total", tot[0], tot[1], 100 * tot[1] / tot[0], tot[2], 100 * tot[2] / tot[0], tot[3], 100 * tot[3] / tot[0]))


if __name__ == "__main__":
    main()
