# El programa en BASIC

El BASIC dirige: carga, monta cada pantalla, reparte los hombres y toca las melodías. Cada paso del juego es una llamada al código máquina (línea 450). Son 178 líneas, tal como salen de la cinta (`tools/basic.py`), con lo que hace cada una.

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

    1 '*************************

Adorno de la ficha.

    2 '*  DIZZY BALL      MSX  *

El título: DIZZY BALL, para MSX.

    3 '*Copyright(C)1984       *

El copyright, de 1984.

    4 '*         by PONY INC.  *

A nombre de PONY INC.

    5 '* Written by M.FUKUMOTO *

El autor, según la cinta: M.FUKUMOTO.

    6 '*            59年3月21日   *

La fecha: 21 de marzo del año 59 de la era Showa, 1984.

    7 '* K28X5056              *

K28X5056, seguramente la referencia del producto.

    8 '*           P O N Y C A *

"P O N Y C A", la marca.

    9 '*************************

Adorno de la ficha.

    10 CLEAR50,&HE000

50 bytes para cadenas, y la memoria desde 0xE000 reservada para el código máquina.

    20 M1$="V10L4O4CEGO5CCCC"

La musiquilla de pantalla nueva y de final de partida, primera voz.

    30 M2$="V10L4O4EGO5CEEEE"

Segunda voz.

    40 M3$="V10L4O5CO4BAGFEDCCCC"

La continuación del final de partida, primera voz.

    50 M4$="V10L4O3RCRCRCRCCCC"

Segunda voz.

    60 AD=&HF100

0xF100: las variables del código máquina van con POKE desde aquí.

    70 POKEAD+&H70,0

El récord a 0, byte bajo.

    80 POKEAD+&H71,0

Byte alto.

    90 POKEAD+&H48,0

Los puntos a 0, byte bajo.

    100 POKEAD+&H49,0

Byte alto.

    110 DEFUSR1=&HE713

USR1: pintar el tablero.

    120 DEFUSR2=&HE530

USR2: montar la cueva.

    130 DEFUSR3=&HE583

USR3: montar las rocas.

    140 DEFUSR4=&HE5DE

USR4: pintar un dibujo de 2 x 2 losetas.

    150 DEFUSR5=&HE73C

USR5: pintar los puntos.

    160 DEFUSR6=&HE754

USR6: mirar el récord y pintarlo.

    170 DEFUSR7=&HE7A4

USR7: sumar uno al número de pantalla y pintarlo.

    180 DEFUSR8=&HE800

USR8: un paso de la partida.

    190 DEFUSR9=&H90

USR9: GICINI, la rutina de la BIOS que calla el sonido.

    200 CLS:LOCATE0,5:PRINT" DIZZY BALL":PRINT

En la pantalla de texto, el título.

    210 PRINT"しばらく おまちください。"

"Un momento, por favor.".

    220 BLOAD"CAS:"

Carga el fichero siguiente de la cinta, DATA-1: los dibujos.

    230 SCREEN2:COLOR2,,10:CLS

SCREEN 2, tinta verde y borde amarillo.

    240 PLAYM1$,M2$

Suena la musiquilla.

    250 DEFUSR=&HEF00:A=USR(0)

Monta la pantalla con la rutina de 0xEF00, que acaba de entrar con DATA-1.

    260 FORI=0TO31:VPOKE&H1880+I,&HE0+I:NEXT

En la fila 4, las losetas E0 a FF, donde se escribirá el aviso.

    270 FORI=0TO31:VPOKE&H1A40+I,&HE0+I:NEXT

Y en la fila 18, las del tercio de abajo, para el copyright.

    280 OPEN"GRP:"AS#1

Para poder escribir letras en SCREEN 2.

    290 LINE(0,56)-(255,63),1,BF

Borra los dibujos de las losetas E0 a FF del tercio de arriba: son las que se ven en la fila 4.

    300 PSET(64,56),1:COLOR6:PRINT#1,"しばらく おまちください。"

Escribe en ellas "Un momento, por favor.".

    310 LINE(0,184)-(255,191),1,BF

Borra las E0 a FF del tercio de abajo: se ven en la fila 18.

    320 PSET(16,184),1:COLOR3:PRINT#1,"Copyright(C)1984 by PONY INC."

Y escribe el copyright.

    330 VA=&H194E:VPOKEVA,4:VPOKEVA+1,5:VPOKEVA+&H20,6:VPOKEVA+&H21,7

Una bola azul en medio de la pantalla.

    340 FORI=0TO2000:NEXT:BLOAD"CAS:"

Una pausa, y carga DATA-2, el juego, encima de los dibujos.

    350 LINE(0,56)-(255,63),1,BF

Borra el aviso de espera.

    360 PSET(65,56),1:COLOR2:PRINT#1,"PUSH SPACE KEY"

Escribe "PUSH SPACE KEY" en su sitio.

    370 POKEAD+&H45,&HFF

El azar, desde el último byte de la ROM: byte bajo.

    380 POKEAD+&H46,&H3F

Byte alto.

    390 GOSUB530:A=USR6(0)

Espera en la demostración hasta que se pulsa espacio; después mira el récord.

    400 POKEAD+&H48,0

Los puntos a 0, byte bajo.

    410 POKEAD+&H49,0

Byte alto.

    420 DEFUSR=&HE030:A=USR(0):A=USR5(0)

Pinta el marcador a cero.

    430 A=USR7(0):A=USR9(0)

Pantalla siguiente: suma uno al número y calla el sonido.

    440 ONC0GOSUB910,970,1040,700

Monta la pantalla que toca, de cuatro distintas.

    450 A=USR8(0):R=PEEK(&HF17F)

Un paso de la partida. R dice si ha pasado algo.

    460 IF R=0THEN450

Nada: otro paso.

    470 A=USR9(0)

Calla el sonido.

    480 ON R GOSUB1240,1240,1290

1, muerto; 2, sin tiempo; 3, pantalla acabada.

    490 A=USR9(0):GOSUB1120

Calla el sonido y pinta los hombres que quedan.

    500 IF C2=1THEN GOSUB1370:GOTO 390

Sin hombres: final de partida, y a la demostración.

    510 IF R=3THEN430

Pantalla acabada: a la siguiente.

    520 GOTO 440

Si no, la misma pantalla otra vez, montada de nuevo.

    530 '---START-------------

Separación.

    540 DEFUSR=&HE030:A=USR(0):GOSUB1440

Saca las cifras de los puntos y prepara la demostración.

    550 A=USR9(0)

Calla el sonido.

    560 IF STRIG(0)THEN POKE AD+&H56,0:GOTO 590

Con la barra de espacio se empieza: ya no es la demostración.

    570 GOSUB1660

Un paso de la demostración.

    580 GOTO 550

Y otra vez.

    590 POKEAD+&H45,&HFF

El azar vuelve a empezar, byte bajo.

    600 POKEAD+&H46,&H3F

Byte alto.

    610 POKEAD+&H50,0

El número de pantalla a 0.

    620 BOY=3:BF=0:C2=0

Tres hombres, sin hombre extra todavía.

    630 C0=1:CI=0

La primera de las cuatro pantallas, en la primera vuelta.

    640 GOSUB1120:RETURN

Pinta los hombres.

    650 '-- LOCATION1---------

Separación.

    660 H=8-CI:IF H=<3THEN H=3

Las filas de la cueva: 8, y una menos por cada vuelta, hasta 3.

    670 POKEAD+&H6A,H:A=USR2(0):POKE&HF047,&H51

Monta la cueva y pone al hombre en la fila 2, columna 7.

    680 POKEMA,MC:POKEMB,MC

El bicho de esta pantalla, en uno o dos sitios.

    690 GOTO 720

Lo demás es igual en todas.

    700 '-- LOCATION2 --------

Separación.

    710 A=USR3(0):POKE&HF127,&H51:CI=CI+1

Monta las rocas, pone al hombre abajo y suma una vuelta.

    720 POKEAD+&H40,0

La cuenta de pasos a 0.

    730 POKEAD+&H5B,0

Sin salto a medias.

    740 POKEAD+&H5C,&H51

El hombre mira a la izquierda.

    750 POKEAD+&H5D,&H10

0xF110: el taladro no está en ningún sitio.

    760 POKEAD+&H5E,&HF0

El otro byte.

    770 POKEAD+&H5F,3

Faltan tres faroles.

    780 POKEAD+&H61,0

Sin mariposa.

    790 POKEAD+&H63,0

Sin surtidores.

    800 POKEAD+&H65,0

Sin araña.

    810 POKEAD+&H66,129

129 de tiempo.

    820 POKEAD+&H7F,0

No ha pasado nada todavía.

    830 DEFUSR=&HE4AE:A=USR(0)

Prepara la barra del tiempo.

    840 DEFUSR=&HE729:A=USR(0)

La pinta.

    850 A=USR1(0)

Pinta el tablero.

    860 FORI=0TO20:M=INT(RND(1)*7)

Veintiuna notas al azar: un número del 0 al 6...

    870 M$="S8M500L20O5"+CHR$(M+&H41)

...que es una letra de la A a la G.

    880 PLAY M$:NEXT

La toca.

    890 IFPLAY(0)=-1THEN890

Espera a que acaben.

    900 RETURN

Y a jugar.

    910 '--- C0=1 -------------

Separación.

    920 MC=&H81:MA=&HF0ED:MB=MA

Una mariposa en la fila 7, columna 13.

    930 GOSUB650

La cueva.

    940 POKEAD+&H60,&HED

Dónde está la mariposa, byte bajo.

    950 POKEAD+&H61,&HF0

Byte alto.

    960 RETURN

Vuelve.

    970 '--- C0=2 -------------

Separación.

    980 MC=&HA3:MA=&HF121:MB=&HF12E

Dos surtidores en la fila de abajo, columnas 1 y 14.

    990 GOSUB650

La cueva.

    1000 POKEAD+&H60,&HED

Y la mariposa, que aquí no se ve hasta el primer paso.

    1010 POKEAD+&H61,&HF0

Byte alto.

    1020 POKEAD+&H63,1

Hay surtidores.

    1030 RETURN

Vuelve.

    1040 '--- C0=3 -------------

Separación.

    1050 MC=&HB1:MA=&HF128:MB=MA

Una araña en la fila de abajo, columna 8.

    1060 GOSUB650

La cueva.

    1070 POKEAD+&H64,&H28

Dónde está la araña, byte bajo.

    1080 POKEAD+&H65,&HF1

Byte alto.

    1090 POKEAD+&H60,&HED

Y la mariposa.

    1100 POKEAD+&H61,&HF0

Byte alto.

    1110 RETURN

Vuelve.

    1120 '---- MAN -----------

Separación.

    1130 FORI=0TO5

Borra el sitio de los hombres: seis columnas...

    1140 VPOKE&H1AD8+I,&H6A

...de la fila 22, con el color del marco.

    1150 VPOKE&H1AD8+I+&H20,&H6A

Y de la 23.

    1160 NEXT

La columna siguiente.

    1170 IF BOY=<0THENC2=1:GOTO1230

Sin hombres, final de partida.

    1180 FORI=0TOBOY-2:IFBOY=1THEN1230

Los de reserva: todos menos el que juega.

    1190 POKEAD+&H6B,&HAA

El dibujo del hombre, desde la loseta AA.

    1200 POKEAD+&H6C,&HD8+I*2

Cada uno, dos columnas más allá.

    1210 POKEAD+&H6D,&H1A

Fila 22.

    1220 A=USR4(0):NEXT

Lo pinta, y a por otro.

    1230 RETURN

Vuelve.

    1240 '--R=1 or R=2 ---------

Separación.

    1250 FORI=5TO3STEP-1:PLAY"S14M500L64O"+STR$(I)+"BAGFEDC":NEXT

Tres escalas hacia abajo, cada una una octava más grave.

    1260 IF PLAY(0)=-1THEN1260

Espera a que acaben.

    1270 BOY=BOY-1:IF BOY=0THEN C2=1

Un hombre menos; si era el último, final de partida.

    1280 FORI=0TO500:NEXT:GOTO 1340

Una pausa, y a mirar si toca hombre extra.

    1290 '-- R=3 --------------

Separación.

    1300 DEFUSR=&HE044:A=USR(0):A=USR5(0)

Dos mil puntos, y los pinta.

    1310 C0=C0+1:IFC0=5THENC0=1

La pantalla siguiente; tras la cuarta, la primera.

    1320 PLAYM1$,M2$

La musiquilla.

    1330 IF PLAY(0)=-1THEN1330

Espera a que acabe.

    1340 SC=PEEK(&HF148)+PEEK(&HF149)*256

Los puntos, en decenas.

    1350 IFBF=0ANDSC>1000THENBOY=BOY+1:BF=1:C2=0:PLAY"V10L28O6CEGCEGCEG":FORI=0TO1000:NEXT

Al pasar de 10.000 puntos, un hombre más, una sola vez, y su musiquilla.

    1360 RETURN

Vuelve.

    1370 '--- GAME OVER---------

Separación.

    1380 PLAYM1$,M2$:PLAY M3$,M4$

La música del final de partida.

    1390 A=USR6(0)

Mira el récord y lo pinta.

    1400 POKEAD+&H48,0

Los puntos a 0, byte bajo.

    1410 POKEAD+&H49,0

Byte alto.

    1420 IF PLAY(0)=-1THEN1420

Espera a que acabe la música.

    1430 RETURN

Vuelve.

    1440 '--- DEMO 1 ---------

Separación.

    1450 POKEAD+&H6A,7

La demostración: una cueva de siete filas.

    1460 A=USR2(0)

La monta.

    1470 POKE&HF047,&H51

El hombre, en la fila 2, columna 7.

    1480 POKEAD+&H5B,0

Sin salto a medias.

    1490 A=USR1(0)

Pinta el tablero.

    1500 POKEAD+&H56,&HFF

Es la demostración.

    1510 POKEAD+&H66,&H7F

127 de tiempo.

    1520 POKEAD+&H61,&HF0

La mariposa, byte alto.

    1530 POKEAD+&H60,&HED

Byte bajo: fila 7, columna 13.

    1540 POKEAD+&H63,0

Sin surtidores.

    1550 POKEAD+&H65,0

Sin araña.

    1560 POKEAD+&H68,&HFF

El guion, desde el final: byte bajo.

    1570 POKEAD+&H69,&HE9

Byte alto: 0xE9FF.

    1580 POKEAD+&H48,0

Los puntos a 0, byte bajo.

    1590 POKEAD+&H49,0

Byte alto.

    1600 POKEAD+&H5F,3

Faltan tres faroles.

    1610 POKEAD+&H5D,&H10

El taladro no está en ningún sitio.

    1620 POKEAD+&H5C,&H61

El hombre mira a la derecha.

    1630 POKEAD+&H7F,0

No ha pasado nada todavía.

    1640 POKEAD+&H5E,&HF0

El otro byte del taladro.

    1650 RETURN

Vuelve.

    1660 '--- DEMO 2 ----

Separación.

    1670 A=USR8(0):R=PEEK(&HF17F):IFR=0THEN RETURN

Un paso de la demostración; si no ha pasado nada, vuelve.

    1680 FORI=0TO1000:NEXT:GOSUB1440:DEFUSR=&HE030:A=USR(0):A=USR5(0)

Si no, una pausa y la demostración desde el principio.

    1690 DEFUSR=&HE8AF:A=USR(0):RETURN

Y pone el cartel de PUSH SPACE KEY.
