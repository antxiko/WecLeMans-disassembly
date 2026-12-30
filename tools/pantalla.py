#!/usr/bin/env python3
"""La pantalla del TMS9918 en SCREEN 2, pintada con numpy: patrones (0x0000), nombres (0x1800), colores (0x2000). Los registros mandan. con_sprites() anade los de 16 x 16, cuatro por linea."""
import numpy as np
from vdp import PALETA

_P = []
for _c in PALETA:
    _P += list(_c)
_P += [0] * (768 - len(_P))


def indices(vram, regs):
    v = np.frombuffer(bytes(vram), np.uint8)
    assert regs[0] & 2 and not regs[1] & 0x18, "no es SCREEN 2"
    fondo = regs[7] & 15
    if not regs[1] & 0x40:
        return np.full((192, 256), fondo, np.uint8)
    nom = v[(regs[2] & 15) * 0x400:][:768].astype(int)
    idx = (np.arange(768) // 256) * 256 + nom
    pat = v[((regs[4] & 4) << 11) + (idx & ((regs[4] & 3) << 8 | 255))[:, None] * 8 + np.arange(8)]
    col = v[((regs[3] & 0x80) << 6) + (idx & ((regs[3] & 0x7F) << 3 | 7))[:, None] * 8 + np.arange(8)]
    bits = np.unpackbits(pat[:, :, None], axis=2)
    pix = np.where(bits, (col >> 4)[:, :, None], (col & 15)[:, :, None])
    pix = np.where(pix == 0, fondo, pix).astype(np.uint8)
    pix = pix.reshape(24, 32, 8, 8).transpose(0, 2, 1, 3).reshape(192, 256)
    return pix


def con_sprites(vram, regs):
    pix = indices(vram, regs).copy()
    at, d = (regs[5] & 0x7F) << 7, (regs[6] & 7) << 11
    en_linea, puesto = [0] * 192, np.zeros((192, 256), bool)
    for s in range(32):
        y, x, n, c = vram[at + 4 * s:at + 4 * s + 4]
        if y == 208:
            break
        x -= 32 * (c >> 7)
        for f in range(16):
            q = (y + 1 + f) & 255
            if q >= 192:
                continue
            en_linea[q] += 1
            if en_linea[q] > 4:
                continue
            b = vram[d + (n & 0xFC) * 8 + f] << 8 | vram[d + (n & 0xFC) * 8 + f + 16]
            for k in range(16):
                if b & 0x8000 >> k and 0 <= x + k < 256 and not puesto[q, x + k]:
                    puesto[q, x + k] = True
                    if c & 15:
                        pix[q, x + k] = c & 15
    return pix


def a_imagen(pix, escala=1):
    from PIL import Image
    im = Image.fromarray(np.asarray(pix, np.uint8), "P")
    im.putpalette(_P)
    return im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im


def pinta(vram, regs, escala=1):
    return a_imagen(indices(vram, regs), escala)
