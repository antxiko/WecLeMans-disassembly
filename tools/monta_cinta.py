#!/usr/bin/env python3
"""La cinta (un TSX), en las dos direcciones.

  prepara   de la cinta a los binarios que se desensamblan, cada uno en la direccion donde se ejecuta:
              cargador1, 2 y 3  0x9200-0x925C: el principio de cada BIN, que busca la RAM y copia su trozo
              arranque          0xF000-0xF0A3: los ultimos bytes del tercer BIN, que copian lo que falta y entran en el juego
              restos            0xD25D-0xD300: los ultimos bytes de los dos primeros BIN, iguales, que no se copian
              juego             0x0000-0xC7FF: el juego, de los tres BIN
  monta     de lo ensamblado (work/monta/*.bin) y src/cinta.json a la cinta entera, y mira que su sha256 es el de la original
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = "7c64a1b103a55ef49be28a2757e82a49afff11475d5493e8c4a68084247e06b0"
TEXTO, NOMBRE = b"\xEA" * 10 + b"wec   ", b"\xD0" * 10 + b"WEC1  "
CAB = 0x5D                                                    # lo que mide el cargador de cada BIN
TROZOS = (0, 0x4000), (0x4000, 0x8000), (0x8000, 0xC800)      # que parte del juego lleva cada uno


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques():
    """{numero de bloque del TSX: datos}"""
    return {n: lee(W, "cinta", "block%02d.raw" % n) for n in range(4, 12)}


def cabecera(n):
    a, b = TROZOS[n]
    return struct.pack("<HHH", 0x9200, 0x9200 + CAB + b - a + 0xA3, 0x9200)


def prepara():
    b = bloques()
    assert b[4] == TEXTO and b[6] == b[8] == b[10] == NOMBRE
    bins = [b[7], b[9], b[11]]
    assert all(x[:6] == cabecera(n) for n, x in enumerate(bins))
    bins = [x[6:] for x in bins]
    n = [CAB + y - x for x, y in TROZOS]
    assert bins[0][n[0]:] == bins[1][n[1]:]
    for nombre, d in (("cargador1", bins[0][:CAB]), ("cargador2", bins[1][:CAB]), ("cargador3", bins[2][:CAB]), ("arranque", bins[2][n[2]:]),
                      ("restos", bins[0][n[0]:]), ("juego", b"".join(x[CAB:m] for x, m in zip(bins, n)))):
        with open(os.path.join(W, nombre + ".raw"), "wb") as f:
            f.write(d)


def monta(d):
    p = lee(d, "juego.bin")
    datos = {4: TEXTO, 5: lee(W, "cinta", "block05.raw"), 6: NOMBRE, 8: NOMBRE, 10: NOMBRE}
    for n, (x, y) in enumerate(TROZOS):
        datos[7 + 2 * n] = cabecera(n) + lee(d, "cargador%d.bin" % (n + 1)) + p[x:y] + lee(d, "restos.bin" if n < 2 else "arranque.bin")
    with open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8") as f:
        man = json.load(f)
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for n, b in enumerate(man["blocks"]):
        head, pay = bytes.fromhex(b["head"]), datos.get(n, b"")
        out.append(b["id"])
        if b["id"] == 0x4B:
            out += struct.pack("<I", len(head) + len(pay))
        out += head + pay
    return bytes(out)


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    t = monta(sys.argv[2])
    h = hashlib.sha256(t).hexdigest()
    print("  cinta: %d bytes  %s  %s" % (len(t), h, "IDENTICA a la original" if h == SHA else "DISTINTA"))
    return h != SHA


if __name__ == "__main__":
    sys.exit(main())
