#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'WEC Le Mans'
EDITOR = 'Imagine Software'
ANIO = 1988
REPOSITORIO = 'https://github.com/antxiko/WecLeMans-disassembly'
SHA1 = '4bd4106a22e34f71bbbee550ee14832d2c8ce33f'
TAM = 51807
CODIGO = 14463
DATOS = 37344
RUTINAS = 676
INSTRUCCIONES = 8585
COMENTARIOS = 3582


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>WEC Le Mans</em> es un juego de Imagine Software de 1988, basado en la recreativa de Konami, para MSX. Todos los '
       'derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y '
       'documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>WEC Le Mans</em> is a 1988 Imagine Software game for the MSX. All rights in the game remain with their holders. This '
       'is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'WEC Le Mans - desensamblado comentado',
        'claim': 'Las 24 horas de Le Mans en cuatro vueltas y contra un reloj muy justo: <b>a fondo sobran 29 segundos en toda '
                 'la carrera</b>. Aqu&iacute; est&aacute; <b>el circuito entero</b>, c&oacute;mo se dibuja la carretera y por '
                 'qu&eacute; <b>el final paga diez veces lo que anuncia</b>.',
        'ficha': ['Imagine Software - <b>1988</b>',
                  '<b>un</b> jugador',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>4bd4106a...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'WEC Le Mans - commented disassembly',
        'claim': 'The 24 hours of Le Mans in four laps, against a very tight clock: <b>flat out there are 29 seconds to spare in '
                 'the whole race</b>. Here is <b>the entire circuit</b>, how the road is drawn, and why <b>the ending pays ten '
                 'times what it promises</b>.',
        'ficha': ['Imagine Software - <b>1988</b>',
                  '<b>one</b> player',
                  '<b>tape</b>',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>4bd4106a...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'keys, gears and rules', 'teclas, marchas y reglas'),
  ('THE-CIRCUIT.html',
   'EL-CIRCUITO.html',
   'The circuit',
   'El circuito',
   'bends, hills and checkpoints',
   'curvas, cuestas y controles'),
  ('HOW-TO-WIN.html',
   'COMO-SE-GANA.html',
   'How to win',
   'C&oacute;mo se gana',
   'times, points and rivals',
   'tiempos, puntos y rivales'),
  ('THE-DRAWINGS.html',
   'LOS-DIBUJOS.html',
   'The drawings',
   'Los dibujos',
   'cars, boards and the crowd',
   'coches, carteles y el p&uacute;blico'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'five tunes, the engine and four effects never heard',
   'cinco m&uacute;sicas, el motor y cuatro efectos que no suenan'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'everything it says', 'todo lo que dice, traducido')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the generous bonus, and more',
   'la prima generosa, y m&aacute;s')],
 [('HOW-THE-TRACK-IS-DRAWN.html',
   'COMO-SE-DIBUJA-LA-PISTA.html',
   'How the track is drawn',
   'C&oacute;mo se dibuja la pista',
   'from four strings of bytes to a road',
   'de cuatro tiras de bytes a una carretera'),
  ('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
