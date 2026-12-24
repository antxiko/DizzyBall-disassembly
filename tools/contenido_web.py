#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Dizzy Ball'
EDITOR = 'Pony'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/DizzyBall-disassembly'
SHA1 = 'dd8d611ec695234d9b680bb5fbb58bbf66be7a87'
TAM = 4096
CODIGO = 2388
DATOS = 1708
RUTINAS = 226
INSTRUCCIONES = 1231
COMENTARIOS = 638


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Dizzy Ball</em> es un juego de Pony de 1984, con la marca Ponyca, para MSX. Todos los derechos sobre el juego siguen '
       'siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>Dizzy Ball</em> is a 1984 Pony (Ponyca) game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Dizzy Ball - desensamblado comentado',
        'claim': 'Un hombre con un taladro, una lluvia de bolas y cuatro faroles en el fondo de una cueva. Cabe en un MSX de '
                 '<b>16 KB</b> cargando el juego encima de sus propios dibujos. Aqu&iacute; est&aacute; entero: el BASIC, '
                 'l&iacute;nea a l&iacute;nea, y el c&oacute;digo m&aacute;quina. Y sus secretos: <b>una fila que mata sin que '
                 'nada te toque</b> y una demostraci&oacute;n que juega por el r&eacute;cord.',
        'ficha': ['Pony, marca Ponyca - <b>(c) 1984</b>',
                  'por <b>M. Fukumoto</b>',
                  'cinta de <b>10.248 bytes</b>',
                  'para <b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>dd8d611e...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los dibujos de la cinta</b>, y las '
                 'partidas est&aacute;n jugadas con las teclas en un emulador nuestro, sin cambiar nada de la memoria.'},
 'en': {'titulo': 'Dizzy Ball - commented disassembly',
        'claim': 'A man with a drill, a rain of balls and four lanterns at the bottom of a cave. It fits in a <b>16 KB</b> MSX '
                 'by loading the game on top of its own drawings. Here it is whole: the BASIC, line by line, and the machine '
                 'code. And its secrets: <b>a row that kills without anything touching you</b> and a demo that plays for the '
                 'record.',
        'ficha': ['Pony, Ponyca label - <b>(c) 1984</b>',
                  'by <b>M. Fukumoto</b>',
                  '<b>10,248-byte</b> tape',
                  'for <b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>dd8d611e...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'drawings</b>, and the games are played with the keys on an emulator of ours, with nothing changed in memory.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the drill, the balls, the four screens and the seven ways to die',
   'el taladro, las bolas, las cuatro pantallas y las siete maneras de morir'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'everything on the board, and the caves',
   'todo lo que hay en el tablero, y las cuevas'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'five tunes and six effects, in MP3',
   'cinco melod&iacute;as y seis efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'what it writes, who signs it and the versions going round',
   'lo que escribe, qui&eacute;n lo firma y las versiones que circulan')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   "the row that kills, the demo's record and the game that repeats itself",
   'la fila que mata, el r&eacute;cord de la demostraci&oacute;n y la partida que se repite')],
 [('THE-PROGRAM.html',
   'EL-PROGRAMA.html',
   'The BASIC program',
   'El programa en BASIC',
   'all 178 lines, with what each one does',
   'las 178 l&iacute;neas, con lo que hace cada una'),
  ('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the tape, the 16 KB, one step and chance',
   'rehacer la cinta, los 16 KB, un paso y el azar')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
