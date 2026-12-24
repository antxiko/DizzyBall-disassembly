; Dizzy Ball (PONY INC., 1984) para MSX, en cinta: el programa en BASIC, fichero BALL, 178 lineas
; Cada linea: donde empieza la siguiente, su numero, lo que dice (partido aqui en ordenes) y un 0.
; El mismo programa, solo en texto: src/ball.bas. El codigo maquina: src/dizzyball.asm; los dibujos: src/titulo.asm
; Generado por tools/programa.py
;
; LAS VARIABLES (el BASIC solo mira las dos primeras letras)
;   A    lo que devuelven las USR; no se usa
;   AD   0xF100, desde donde se cuentan los POKE
;   BF   1 si ya se ha dado el hombre extra
;   BO   BOY: los hombres que quedan, con el que juega
;   C0   que pantalla de las cuatro, de 1 a 4
;   C2   1 si se acaba la partida
;   CI   la vuelta, desde 0: sube cada vez que se monta la pantalla 4
;   H    las filas de la cueva
;   I    cuentas
;   M    la nota al azar
;   M$   la orden de musica de esa nota
;   M1$  la musiquilla de pantalla nueva, primera voz
;   M2$  la misma, segunda voz
;   M3$  el resto de la musica del final de partida, primera voz
;   M4$  la misma, segunda voz
;   MA   donde va
;   MB   donde va el segundo; si no hay, el mismo sitio
;   MC   el bicho de la pantalla
;   R    que ha pasado en el paso: 0 nada, 1 muerto, 2 sin tiempo, 3 pantalla acabada
;   SC   los puntos, en decenas
;   VA   la direccion de la bola de la espera

	org 0c001h


; ===== LA FICHA =====
; Adorno de la ficha
l1:	defw l1_fin,1		;c001   1
	defb 03ah,08fh,0e6h,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah	;c005   '*************************
	defb 02ah,02ah,02ah,02ah	;c01d
	defb 000h
l1_fin:
; El titulo: DIZZY BALL, para MSX
l2:	defw l2_fin,2		;c022   2
	defb 03ah,08fh,0e6h,02ah,020h,020h,044h,049h,05ah,05ah,059h,020h,042h,041h,04ch,04ch,020h,020h,020h,020h,020h,020h,04dh,053h	;c026   '*  DIZZY BALL      MSX  *
	defb 058h,020h,020h,02ah	;c03e
	defb 000h
l2_fin:
; El copyright, de 1984
l3:	defw l3_fin,3		;c043   3
	defb 03ah,08fh,0e6h,02ah,043h,06fh,070h,079h,072h,069h,067h,068h,074h,028h,043h,029h,031h,039h,038h,034h,020h,020h,020h,020h	;c047   '*Copyright(C)1984       *
	defb 020h,020h,020h,02ah	;c05f
	defb 000h
l3_fin:
; A nombre de PONY INC.
l4:	defw l4_fin,4		;c064   4
	defb 03ah,08fh,0e6h,02ah,020h,020h,020h,020h,020h,020h,020h,020h,020h,062h,079h,020h,050h,04fh,04eh,059h,020h,049h,04eh,043h	;c068   '*         by PONY INC.  *
	defb 02eh,020h,020h,02ah	;c080
	defb 000h
l4_fin:
; El autor, segun la cinta: M.FUKUMOTO
l5:	defw l5_fin,5		;c085   5
	defb 03ah,08fh,0e6h,02ah,020h,057h,072h,069h,074h,074h,065h,06eh,020h,062h,079h,020h,04dh,02eh,046h,055h,04bh,055h,04dh,04fh	;c089   '* Written by M.FUKUMOTO *
	defb 054h,04fh,020h,02ah	;c0a1
	defb 000h
l5_fin:
; La fecha: 21 de marzo del ano 59 de la era Showa, 1984
l6:	defw l6_fin,6		;c0a6   6
	defb 03ah,08fh,0e6h,02ah,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,035h,039h,001h,048h,033h,001h,041h,032h	;c0aa   '*            59年3月21日   *
	defb 031h,001h,047h,020h,020h,020h,02ah	;c0c2
	defb 000h
l6_fin:
; K28X5056, seguramente la referencia del producto
l7:	defw l7_fin,7		;c0ca   7
	defb 03ah,08fh,0e6h,02ah,020h,04bh,032h,038h,058h,035h,030h,035h,036h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	;c0ce   '* K28X5056              *
	defb 020h,020h,020h,02ah	;c0e6
	defb 000h
l7_fin:
; "P O N Y C A", la marca
l8:	defw l8_fin,8		;c0eb   8
	defb 03ah,08fh,0e6h,02ah,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,050h,020h,04fh,020h,04eh,020h,059h,020h,043h	;c0ef   '*           P O N Y C A *
	defb 020h,041h,020h,02ah	;c107
	defb 000h
l8_fin:
; Adorno de la ficha
l9:	defw l9_fin,9		;c10c   9
	defb 03ah,08fh,0e6h,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah,02ah	;c110   '*************************
	defb 02ah,02ah,02ah,02ah	;c128
	defb 000h
l9_fin:

; ===== PREPARATIVOS =====
; 50 bytes para cadenas, y la memoria desde 0xE000 reservada para el codigo maquina
l10:	defw l10_fin,10		;c12d   10
	defb 092h,00fh,032h,02ch,00ch,000h,0e0h	;c131   CLEAR50,&HE000
	defb 000h
l10_fin:
; La musiquilla de pantalla nueva y de final de partida, primera voz
l20:	defw l20_fin,20		;c139   20
	defb 04dh,031h,024h,0efh,022h,056h,031h,030h,04ch,034h,04fh,034h,043h,045h,047h,04fh,035h,043h,043h,043h,043h,022h	;c13d   M1$="V10L4O4CEGO5CCCC"
	defb 000h
l20_fin:
; Segunda voz
l30:	defw l30_fin,30		;c154   30
	defb 04dh,032h,024h,0efh,022h,056h,031h,030h,04ch,034h,04fh,034h,045h,047h,04fh,035h,043h,045h,045h,045h,045h,022h	;c158   M2$="V10L4O4EGO5CEEEE"
	defb 000h
l30_fin:
; La continuacion del final de partida, primera voz
l40:	defw l40_fin,40		;c16f   40
	defb 04dh,033h,024h,0efh,022h,056h,031h,030h,04ch,034h,04fh,035h,043h,04fh,034h,042h,041h,047h,046h,045h,044h,043h,043h,043h	;c173   M3$="V10L4O5CO4BAGFEDCCCC"
	defb 043h,022h	;c18b
	defb 000h
l40_fin:
; Segunda voz
l50:	defw l50_fin,50		;c18e   50
	defb 04dh,034h,024h,0efh,022h,056h,031h,030h,04ch,034h,04fh,033h,052h,043h,052h,043h,052h,043h,052h,043h,043h,043h,043h,022h	;c192   M4$="V10L4O3RCRCRCRCCCC"
	defb 000h
l50_fin:
; 0xF100: las variables del codigo maquina van con POKE desde aqui
l60:	defw l60_fin,60		;c1ab   60
	defb 041h,044h,0efh,00ch,000h,0f1h	;c1af   AD=&HF100
	defb 000h
l60_fin:
; El record a 0, byte bajo
l70:	defw l70_fin,70		;c1b6   70
	defb 098h,041h,044h,0f1h,00ch,070h,000h,02ch,011h	;c1ba   POKEAD+&H70,0
	defb 000h
l70_fin:
; Byte alto
l80:	defw l80_fin,80		;c1c4   80
	defb 098h,041h,044h,0f1h,00ch,071h,000h,02ch,011h	;c1c8   POKEAD+&H71,0
	defb 000h
l80_fin:
; Los puntos a 0, byte bajo
l90:	defw l90_fin,90		;c1d2   90
	defb 098h,041h,044h,0f1h,00ch,048h,000h,02ch,011h	;c1d6   POKEAD+&H48,0
	defb 000h
l90_fin:
; Byte alto
l100:	defw l100_fin,100		;c1e0   100
	defb 098h,041h,044h,0f1h,00ch,049h,000h,02ch,011h	;c1e4   POKEAD+&H49,0
	defb 000h
l100_fin:
; USR1: pintar el tablero
l110:	defw l110_fin,110		;c1ee   110
	defb 097h,0ddh,012h,0efh,00ch,013h,0e7h	;c1f2   DEFUSR1=&HE713
	defb 000h
l110_fin:
; USR2: montar la cueva
l120:	defw l120_fin,120		;c1fa   120
	defb 097h,0ddh,013h,0efh,00ch,030h,0e5h	;c1fe   DEFUSR2=&HE530
	defb 000h
l120_fin:
; USR3: montar las rocas
l130:	defw l130_fin,130		;c206   130
	defb 097h,0ddh,014h,0efh,00ch,083h,0e5h	;c20a   DEFUSR3=&HE583
	defb 000h
l130_fin:
; USR4: pintar un dibujo de 2 x 2 losetas
l140:	defw l140_fin,140		;c212   140
	defb 097h,0ddh,015h,0efh,00ch,0deh,0e5h	;c216   DEFUSR4=&HE5DE
	defb 000h
l140_fin:
; USR5: pintar los puntos
l150:	defw l150_fin,150		;c21e   150
	defb 097h,0ddh,016h,0efh,00ch,03ch,0e7h	;c222   DEFUSR5=&HE73C
	defb 000h
l150_fin:
; USR6: mirar el record y pintarlo
l160:	defw l160_fin,160		;c22a   160
	defb 097h,0ddh,017h,0efh,00ch,054h,0e7h	;c22e   DEFUSR6=&HE754
	defb 000h
l160_fin:
; USR7: sumar uno al numero de pantalla y pintarlo
l170:	defw l170_fin,170		;c236   170
	defb 097h,0ddh,018h,0efh,00ch,0a4h,0e7h	;c23a   DEFUSR7=&HE7A4
	defb 000h
l170_fin:
; USR8: un paso de la partida
l180:	defw l180_fin,180		;c242   180
	defb 097h,0ddh,019h,0efh,00ch,000h,0e8h	;c246   DEFUSR8=&HE800
	defb 000h
l180_fin:
; USR9: GICINI, la rutina de la BIOS que calla el sonido
l190:	defw l190_fin,190		;c24e   190
	defb 097h,0ddh,01ah,0efh,00ch,090h,000h	;c252   DEFUSR9=&H90
	defb 000h
l190_fin:

; ===== LA CARGA =====
; En la pantalla de texto, el titulo
l200:	defw l200_fin,200		;c25a   200
	defb 09fh,03ah	;c25e   CLS:
	defb 0d8h,011h,02ch,016h,03ah	;c260   LOCATE0,5:
	defb 091h,022h,020h,044h,049h,05ah,05ah,059h,020h,042h,041h,04ch,04ch,022h,03ah	;c265   PRINT" DIZZY BALL":
	defb 091h	;c274   PRINT
	defb 000h
l200_fin:
; "Un momento, por favor."
l210:	defw l210_fin,210		;c276   210
	defb 091h,022h,09ch,0eah,0deh,0f7h,098h,020h,095h,0efh,0e1h,098h,0e0h,0deh,09bh,092h,0a1h,022h	;c27a   PRINT"しばらく おまちください。"
	defb 000h
l210_fin:
; Carga el fichero siguiente de la cinta, DATA-1: los dibujos
l220:	defw l220_fin,220		;c28d   220
	defb 0cfh,022h,043h,041h,053h,03ah,022h	;c291   BLOAD"CAS:"
	defb 000h
l220_fin:
; SCREEN 2, tinta verde y borde amarillo
l230:	defw l230_fin,230		;c299   230
	defb 0c5h,013h,03ah	;c29d   SCREEN2:
	defb 0bdh,013h,02ch,02ch,00fh,00ah,03ah	;c2a0   COLOR2,,10:
	defb 09fh	;c2a7   CLS
	defb 000h
l230_fin:
; Suena la musiquilla
l240:	defw l240_fin,240		;c2a9   240
	defb 0c1h,04dh,031h,024h,02ch,04dh,032h,024h	;c2ad   PLAYM1$,M2$
	defb 000h
l240_fin:
; Monta la pantalla con la rutina de 0xEF00, que acaba de entrar con DATA-1
l250:	defw l250_fin,250		;c2b6   250
	defb 097h,0ddh,0efh,00ch,000h,0efh,03ah	;c2ba   DEFUSR=&HEF00:
	defb 041h,0efh,0ddh,028h,011h,029h	;c2c1   A=USR(0)
	defb 000h
l250_fin:
; En la fila 4, las losetas E0 a FF, donde se escribira el aviso
l260:	defw l260_fin,260		;c2c8   260
	defb 082h,049h,0efh,011h,0d9h,00fh,01fh,03ah	;c2cc   FORI=0TO31:
	defb 0c6h,00ch,080h,018h,0f1h,049h,02ch,00ch,0e0h,000h,0f1h,049h,03ah	;c2d4   VPOKE&H1880+I,&HE0+I:
	defb 083h	;c2e1   NEXT
	defb 000h
l260_fin:
; Y en la fila 18, las del tercio de abajo, para el copyright
l270:	defw l270_fin,270		;c2e3   270
	defb 082h,049h,0efh,011h,0d9h,00fh,01fh,03ah	;c2e7   FORI=0TO31:
	defb 0c6h,00ch,040h,01ah,0f1h,049h,02ch,00ch,0e0h,000h,0f1h,049h,03ah	;c2ef   VPOKE&H1A40+I,&HE0+I:
	defb 083h	;c2fc   NEXT
	defb 000h
l270_fin:
; Para poder escribir letras en SCREEN 2
l280:	defw l280_fin,280		;c2fe   280
	defb 0b0h,022h,047h,052h,050h,03ah,022h,041h,053h,023h,012h	;c302   OPEN"GRP:"AS#1
	defb 000h
l280_fin:
; Borra los dibujos de las losetas E0 a FF del tercio de arriba: son las que se ven en la fila 4
l290:	defw l290_fin,290		;c30e   290
	defb 0afh,028h,011h,02ch,00fh,038h,029h,0f2h,028h,00fh,0ffh,02ch,00fh,03fh,029h,02ch,012h,02ch,042h,046h	;c312   LINE(0,56)-(255,63),1,BF
	defb 000h
l290_fin:
; Escribe en ellas "Un momento, por favor."
l300:	defw l300_fin,300		;c327   300
	defb 0c2h,028h,00fh,040h,02ch,00fh,038h,029h,02ch,012h,03ah	;c32b   PSET(64,56),1:
	defb 0bdh,017h,03ah	;c336   COLOR6:
	defb 091h,023h,012h,02ch,022h,09ch,0eah,0deh,0f7h,098h,020h,095h,0efh,0e1h,098h,0e0h,0deh,09bh,092h,0a1h,022h	;c339   PRINT#1,"しばらく おまちください。"
	defb 000h
l300_fin:
; Borra las E0 a FF del tercio de abajo: se ven en la fila 18
l310:	defw l310_fin,310		;c34f   310
	defb 0afh,028h,011h,02ch,00fh,0b8h,029h,0f2h,028h,00fh,0ffh,02ch,00fh,0bfh,029h,02ch,012h,02ch,042h,046h	;c353   LINE(0,184)-(255,191),1,BF
	defb 000h
l310_fin:
; Y escribe el copyright
l320:	defw l320_fin,320		;c368   320
	defb 0c2h,028h,00fh,010h,02ch,00fh,0b8h,029h,02ch,012h,03ah	;c36c   PSET(16,184),1:
	defb 0bdh,014h,03ah	;c377   COLOR3:
	defb 091h,023h,012h,02ch,022h,043h,06fh,070h,079h,072h,069h,067h,068h,074h,028h,043h,029h,031h,039h,038h,034h,020h,062h,079h	;c37a   PRINT#1,"Copyright(C)1984 by PONY INC."
	defb 020h,050h,04fh,04eh,059h,020h,049h,04eh,043h,02eh,022h	;c392
	defb 000h
l320_fin:
; Una bola azul en medio de la pantalla
l330:	defw l330_fin,330		;c39e   330
	defb 056h,041h,0efh,00ch,04eh,019h,03ah	;c3a2   VA=&H194E:
	defb 0c6h,056h,041h,02ch,015h,03ah	;c3a9   VPOKEVA,4:
	defb 0c6h,056h,041h,0f1h,012h,02ch,016h,03ah	;c3af   VPOKEVA+1,5:
	defb 0c6h,056h,041h,0f1h,00ch,020h,000h,02ch,017h,03ah	;c3b7   VPOKEVA+&H20,6:
	defb 0c6h,056h,041h,0f1h,00ch,021h,000h,02ch,018h	;c3c1   VPOKEVA+&H21,7
	defb 000h
l330_fin:
; Una pausa, y carga DATA-2, el juego, encima de los dibujos
l340:	defw l340_fin,340		;c3cb   340
	defb 082h,049h,0efh,011h,0d9h,01ch,0d0h,007h,03ah	;c3cf   FORI=0TO2000:
	defb 083h,03ah	;c3d8   NEXT:
	defb 0cfh,022h,043h,041h,053h,03ah,022h	;c3da   BLOAD"CAS:"
	defb 000h
l340_fin:
; Borra el aviso de espera
l350:	defw l350_fin,350		;c3e2   350
	defb 0afh,028h,011h,02ch,00fh,038h,029h,0f2h,028h,00fh,0ffh,02ch,00fh,03fh,029h,02ch,012h,02ch,042h,046h	;c3e6   LINE(0,56)-(255,63),1,BF
	defb 000h
l350_fin:
; Escribe "PUSH SPACE KEY" en su sitio
l360:	defw l360_fin,360		;c3fb   360
	defb 0c2h,028h,00fh,041h,02ch,00fh,038h,029h,02ch,012h,03ah	;c3ff   PSET(65,56),1:
	defb 0bdh,013h,03ah	;c40a   COLOR2:
	defb 091h,023h,012h,02ch,022h,050h,055h,053h,048h,020h,053h,050h,041h,043h,045h,020h,04bh,045h,059h,022h	;c40d   PRINT#1,"PUSH SPACE KEY"
	defb 000h
l360_fin:

; ===== LA PARTIDA =====
; El azar, desde el ultimo byte de la ROM: byte bajo
l370:	defw l370_fin,370		;c422   370
	defb 098h,041h,044h,0f1h,00ch,045h,000h,02ch,00ch,0ffh,000h	;c426   POKEAD+&H45,&HFF
	defb 000h
l370_fin:
; Byte alto
l380:	defw l380_fin,380		;c432   380
	defb 098h,041h,044h,0f1h,00ch,046h,000h,02ch,00ch,03fh,000h	;c436   POKEAD+&H46,&H3F
	defb 000h
l380_fin:
; Espera en la demostracion hasta que se pulsa espacio; despues mira el record
l390:	defw l390_fin,390		;c442   390
	defb 08dh,00eh,012h,002h,03ah	;c446   GOSUB530:
	defb 041h,0efh,0ddh,017h,028h,011h,029h	;c44b   A=USR6(0)
	defb 000h
l390_fin:
; Los puntos a 0, byte bajo
l400:	defw l400_fin,400		;c453   400
	defb 098h,041h,044h,0f1h,00ch,048h,000h,02ch,011h	;c457   POKEAD+&H48,0
	defb 000h
l400_fin:
; Byte alto
l410:	defw l410_fin,410		;c461   410
	defb 098h,041h,044h,0f1h,00ch,049h,000h,02ch,011h	;c465   POKEAD+&H49,0
	defb 000h
l410_fin:
; Pinta el marcador a cero
l420:	defw l420_fin,420		;c46f   420
	defb 097h,0ddh,0efh,00ch,030h,0e0h,03ah	;c473   DEFUSR=&HE030:
	defb 041h,0efh,0ddh,028h,011h,029h,03ah	;c47a   A=USR(0):
	defb 041h,0efh,0ddh,016h,028h,011h,029h	;c481   A=USR5(0)
	defb 000h
l420_fin:
; Pantalla siguiente: suma uno al numero y calla el sonido
l430:	defw l430_fin,430		;c489   430
	defb 041h,0efh,0ddh,018h,028h,011h,029h,03ah	;c48d   A=USR7(0):
	defb 041h,0efh,0ddh,01ah,028h,011h,029h	;c495   A=USR9(0)
	defb 000h
l430_fin:
; Monta la pantalla que toca, de cuatro distintas
l440:	defw l440_fin,440		;c49d   440
	defb 095h,043h,030h,08dh,00eh,08eh,003h,02ch,00eh,0cah,003h,02ch,00eh,010h,004h,02ch,00eh,0bch,002h	;c4a1   ONC0GOSUB910,970,1040,700
	defb 000h
l440_fin:
; Un paso de la partida. R dice si ha pasado algo
l450:	defw l450_fin,450		;c4b5   450
	defb 041h,0efh,0ddh,019h,028h,011h,029h,03ah	;c4b9   A=USR8(0):
	defb 052h,0efh,0ffh,097h,028h,00ch,07fh,0f1h,029h	;c4c1   R=PEEK(&HF17F)
	defb 000h
l450_fin:
; Nada: otro paso
l460:	defw l460_fin,460		;c4cb   460
	defb 08bh,020h,052h,0efh,011h,0dah	;c4cf   IF R=0THEN
	defb 00eh,0c2h,001h	;c4d5   450
	defb 000h
l460_fin:
; Calla el sonido
l470:	defw l470_fin,470		;c4d9   470
	defb 041h,0efh,0ddh,01ah,028h,011h,029h	;c4dd   A=USR9(0)
	defb 000h
l470_fin:
; 1, muerto; 2, sin tiempo; 3, pantalla acabada
l480:	defw l480_fin,480		;c4e5   480
	defb 095h,020h,052h,020h,08dh,00eh,0d8h,004h,02ch,00eh,0d8h,004h,02ch,00eh,00ah,005h	;c4e9   ON R GOSUB1240,1240,1290
	defb 000h
l480_fin:
; Calla el sonido y pinta los hombres que quedan
l490:	defw l490_fin,490		;c4fa   490
	defb 041h,0efh,0ddh,01ah,028h,011h,029h,03ah	;c4fe   A=USR9(0):
	defb 08dh,00eh,060h,004h	;c506   GOSUB1120
	defb 000h
l490_fin:
; Sin hombres: final de partida, y a la demostracion
l500:	defw l500_fin,500		;c50b   500
	defb 08bh,020h,043h,032h,0efh,012h,0dah	;c50f   IF C2=1THEN
	defb 020h,08dh,00eh,05ah,005h,03ah	;c516    GOSUB1370:
	defb 089h,020h,00eh,086h,001h	;c51c   GOTO 390
	defb 000h
l500_fin:
; Pantalla acabada: a la siguiente
l510:	defw l510_fin,510		;c522   510
	defb 08bh,020h,052h,0efh,014h,0dah	;c526   IF R=3THEN
	defb 00eh,0aeh,001h	;c52c   430
	defb 000h
l510_fin:
; Si no, la misma pantalla otra vez, montada de nuevo
l520:	defw l520_fin,520		;c530   520
	defb 089h,020h,00eh,0b8h,001h	;c534   GOTO 440
	defb 000h
l520_fin:

; ===== LA ESPERA, CON LA DEMOSTRACION =====
; Separacion
l530:	defw l530_fin,530		;c53a   530
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,053h,054h,041h,052h,054h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c53e   '---START-------------
	defb 000h
l530_fin:
; Saca las cifras de los puntos y prepara la demostracion
l540:	defw l540_fin,540		;c557   540
	defb 097h,0ddh,0efh,00ch,030h,0e0h,03ah	;c55b   DEFUSR=&HE030:
	defb 041h,0efh,0ddh,028h,011h,029h,03ah	;c562   A=USR(0):
	defb 08dh,00eh,0a0h,005h	;c569   GOSUB1440
	defb 000h
l540_fin:
; Calla el sonido
l550:	defw l550_fin,550		;c56e   550
	defb 041h,0efh,0ddh,01ah,028h,011h,029h	;c572   A=USR9(0)
	defb 000h
l550_fin:
; Con la barra de espacio se empieza: ya no es la demostracion
l560:	defw l560_fin,560		;c57a   560
	defb 08bh,020h,0ffh,0a3h,028h,011h,029h,0dah	;c57e   IF STRIG(0)THEN
	defb 020h,098h,020h,041h,044h,0f1h,00ch,056h,000h,02ch,011h,03ah	;c586    POKE AD+&H56,0:
	defb 089h,020h,00eh,04eh,002h	;c592   GOTO 590
	defb 000h
l560_fin:
; Un paso de la demostracion
l570:	defw l570_fin,570		;c598   570
	defb 08dh,00eh,07ch,006h	;c59c   GOSUB1660
	defb 000h
l570_fin:
; Y otra vez
l580:	defw l580_fin,580		;c5a1   580
	defb 089h,020h,00eh,026h,002h	;c5a5   GOTO 550
	defb 000h
l580_fin:
; El azar vuelve a empezar, byte bajo
l590:	defw l590_fin,590		;c5ab   590
	defb 098h,041h,044h,0f1h,00ch,045h,000h,02ch,00ch,0ffh,000h	;c5af   POKEAD+&H45,&HFF
	defb 000h
l590_fin:
; Byte alto
l600:	defw l600_fin,600		;c5bb   600
	defb 098h,041h,044h,0f1h,00ch,046h,000h,02ch,00ch,03fh,000h	;c5bf   POKEAD+&H46,&H3F
	defb 000h
l600_fin:
; El numero de pantalla a 0
l610:	defw l610_fin,610		;c5cb   610
	defb 098h,041h,044h,0f1h,00ch,050h,000h,02ch,011h	;c5cf   POKEAD+&H50,0
	defb 000h
l610_fin:
; Tres hombres, sin hombre extra todavia
l620:	defw l620_fin,620		;c5d9   620
	defb 042h,04fh,059h,0efh,014h,03ah	;c5dd   BOY=3:
	defb 042h,046h,0efh,011h,03ah	;c5e3   BF=0:
	defb 043h,032h,0efh,011h	;c5e8   C2=0
	defb 000h
l620_fin:
; La primera de las cuatro pantallas, en la primera vuelta
l630:	defw l630_fin,630		;c5ed   630
	defb 043h,030h,0efh,012h,03ah	;c5f1   C0=1:
	defb 043h,049h,0efh,011h	;c5f6   CI=0
	defb 000h
l630_fin:
; Pinta los hombres
l640:	defw l640_fin,640		;c5fb   640
	defb 08dh,00eh,060h,004h,03ah	;c5ff   GOSUB1120:
	defb 08eh	;c604   RETURN
	defb 000h
l640_fin:

; ===== MONTAR LA CUEVA =====
; Separacion
l650:	defw l650_fin,650		;c606   650
	defb 03ah,08fh,0e6h,02dh,02dh,020h,04ch,04fh,043h,041h,054h,049h,04fh,04eh,031h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c60a   '-- LOCATION1---------
	defb 000h
l650_fin:
; Las filas de la cueva: 8, y una menos por cada vuelta, hasta 3
l660:	defw l660_fin,660		;c623   660
	defb 048h,0efh,019h,0f2h,043h,049h,03ah	;c627   H=8-CI:
	defb 08bh,020h,048h,0efh,0f0h,014h,0dah	;c62e   IF H=<3THEN
	defb 020h,048h,0efh,014h	;c635    H=3
	defb 000h
l660_fin:
; Monta la cueva y pone al hombre en la fila 2, columna 7
l670:	defw l670_fin,670		;c63a   670
	defb 098h,041h,044h,0f1h,00ch,06ah,000h,02ch,048h,03ah	;c63e   POKEAD+&H6A,H:
	defb 041h,0efh,0ddh,013h,028h,011h,029h,03ah	;c648   A=USR2(0):
	defb 098h,00ch,047h,0f0h,02ch,00ch,051h,000h	;c650   POKE&HF047,&H51
	defb 000h
l670_fin:
; El bicho de esta pantalla, en uno o dos sitios
l680:	defw l680_fin,680		;c659   680
	defb 098h,04dh,041h,02ch,04dh,043h,03ah	;c65d   POKEMA,MC:
	defb 098h,04dh,042h,02ch,04dh,043h	;c664   POKEMB,MC
	defb 000h
l680_fin:
; Lo demas es igual en todas
l690:	defw l690_fin,690		;c66b   690
	defb 089h,020h,00eh,0d0h,002h	;c66f   GOTO 720
	defb 000h
l690_fin:

; ===== MONTAR LAS ROCAS =====
; Separacion
l700:	defw l700_fin,700		;c675   700
	defb 03ah,08fh,0e6h,02dh,02dh,020h,04ch,04fh,043h,041h,054h,049h,04fh,04eh,032h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c679   '-- LOCATION2 --------
	defb 000h
l700_fin:
; Monta las rocas, pone al hombre abajo y suma una vuelta
l710:	defw l710_fin,710		;c692   710
	defb 041h,0efh,0ddh,014h,028h,011h,029h,03ah	;c696   A=USR3(0):
	defb 098h,00ch,027h,0f1h,02ch,00ch,051h,000h,03ah	;c69e   POKE&HF127,&H51:
	defb 043h,049h,0efh,043h,049h,0f1h,012h	;c6a7   CI=CI+1
	defb 000h
l710_fin:

; ===== LO QUE ES IGUAL EN TODAS LAS PANTALLAS =====
; La cuenta de pasos a 0
l720:	defw l720_fin,720		;c6af   720
	defb 098h,041h,044h,0f1h,00ch,040h,000h,02ch,011h	;c6b3   POKEAD+&H40,0
	defb 000h
l720_fin:
; Sin salto a medias
l730:	defw l730_fin,730		;c6bd   730
	defb 098h,041h,044h,0f1h,00ch,05bh,000h,02ch,011h	;c6c1   POKEAD+&H5B,0
	defb 000h
l730_fin:
; El hombre mira a la izquierda
l740:	defw l740_fin,740		;c6cb   740
	defb 098h,041h,044h,0f1h,00ch,05ch,000h,02ch,00ch,051h,000h	;c6cf   POKEAD+&H5C,&H51
	defb 000h
l740_fin:
; 0xF110: el taladro no esta en ningun sitio
l750:	defw l750_fin,750		;c6db   750
	defb 098h,041h,044h,0f1h,00ch,05dh,000h,02ch,00ch,010h,000h	;c6df   POKEAD+&H5D,&H10
	defb 000h
l750_fin:
; El otro byte
l760:	defw l760_fin,760		;c6eb   760
	defb 098h,041h,044h,0f1h,00ch,05eh,000h,02ch,00ch,0f0h,000h	;c6ef   POKEAD+&H5E,&HF0
	defb 000h
l760_fin:
; Faltan tres faroles
l770:	defw l770_fin,770		;c6fb   770
	defb 098h,041h,044h,0f1h,00ch,05fh,000h,02ch,014h	;c6ff   POKEAD+&H5F,3
	defb 000h
l770_fin:
; Sin mariposa
l780:	defw l780_fin,780		;c709   780
	defb 098h,041h,044h,0f1h,00ch,061h,000h,02ch,011h	;c70d   POKEAD+&H61,0
	defb 000h
l780_fin:
; Sin surtidores
l790:	defw l790_fin,790		;c717   790
	defb 098h,041h,044h,0f1h,00ch,063h,000h,02ch,011h	;c71b   POKEAD+&H63,0
	defb 000h
l790_fin:
; Sin arana
l800:	defw l800_fin,800		;c725   800
	defb 098h,041h,044h,0f1h,00ch,065h,000h,02ch,011h	;c729   POKEAD+&H65,0
	defb 000h
l800_fin:
; 129 de tiempo
l810:	defw l810_fin,810		;c733   810
	defb 098h,041h,044h,0f1h,00ch,066h,000h,02ch,00fh,081h	;c737   POKEAD+&H66,129
	defb 000h
l810_fin:
; No ha pasado nada todavia
l820:	defw l820_fin,820		;c742   820
	defb 098h,041h,044h,0f1h,00ch,07fh,000h,02ch,011h	;c746   POKEAD+&H7F,0
	defb 000h
l820_fin:
; Prepara la barra del tiempo
l830:	defw l830_fin,830		;c750   830
	defb 097h,0ddh,0efh,00ch,0aeh,0e4h,03ah	;c754   DEFUSR=&HE4AE:
	defb 041h,0efh,0ddh,028h,011h,029h	;c75b   A=USR(0)
	defb 000h
l830_fin:
; La pinta
l840:	defw l840_fin,840		;c762   840
	defb 097h,0ddh,0efh,00ch,029h,0e7h,03ah	;c766   DEFUSR=&HE729:
	defb 041h,0efh,0ddh,028h,011h,029h	;c76d   A=USR(0)
	defb 000h
l840_fin:
; Pinta el tablero
l850:	defw l850_fin,850		;c774   850
	defb 041h,0efh,0ddh,012h,028h,011h,029h	;c778   A=USR1(0)
	defb 000h
l850_fin:
; Veintiuna notas al azar: un numero del 0 al 6...
l860:	defw l860_fin,860		;c780   860
	defb 082h,049h,0efh,011h,0d9h,00fh,014h,03ah	;c784   FORI=0TO20:
	defb 04dh,0efh,0ffh,085h,028h,0ffh,088h,028h,012h,029h,0f3h,018h,029h	;c78c   M=INT(RND(1)*7)
	defb 000h
l860_fin:
; ...que es una letra de la A a la G
l870:	defw l870_fin,870		;c79a   870
	defb 04dh,024h,0efh,022h,053h,038h,04dh,035h,030h,030h,04ch,032h,030h,04fh,035h,022h,0f1h,0ffh,096h,028h,04dh,0f1h,00ch,041h	;c79e   M$="S8M500L20O5"+CHR$(M+&H41)
	defb 000h,029h	;c7b6
	defb 000h
l870_fin:
; La toca
l880:	defw l880_fin,880		;c7b9   880
	defb 0c1h,020h,04dh,024h,03ah	;c7bd   PLAY M$:
	defb 083h	;c7c2   NEXT
	defb 000h
l880_fin:
; Espera a que acaben
l890:	defw l890_fin,890		;c7c4   890
	defb 08bh,0c1h,028h,011h,029h,0efh,0f2h,012h,0dah	;c7c8   IFPLAY(0)=-1THEN
	defb 00eh,07ah,003h	;c7d1   890
	defb 000h
l890_fin:
; Y a jugar
l900:	defw l900_fin,900		;c7d5   900
	defb 08eh	;c7d9   RETURN
	defb 000h
l900_fin:

; ===== PANTALLA 1: LA MARIPOSA =====
; Separacion
l910:	defw l910_fin,910		;c7db   910
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,043h,030h,03dh,031h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c7df   '--- C0=1 -------------
	defb 02dh	;c7f7
	defb 000h
l910_fin:
; Una mariposa en la fila 7, columna 13
l920:	defw l920_fin,920		;c7f9   920
	defb 04dh,043h,0efh,00ch,081h,000h,03ah	;c7fd   MC=&H81:
	defb 04dh,041h,0efh,00ch,0edh,0f0h,03ah	;c804   MA=&HF0ED:
	defb 04dh,042h,0efh,04dh,041h	;c80b   MB=MA
	defb 000h
l920_fin:
; La cueva
l930:	defw l930_fin,930		;c811   930
	defb 08dh,00eh,08ah,002h	;c815   GOSUB650
	defb 000h
l930_fin:
; Donde esta la mariposa, byte bajo
l940:	defw l940_fin,940		;c81a   940
	defb 098h,041h,044h,0f1h,00ch,060h,000h,02ch,00ch,0edh,000h	;c81e   POKEAD+&H60,&HED
	defb 000h
l940_fin:
; Byte alto
l950:	defw l950_fin,950		;c82a   950
	defb 098h,041h,044h,0f1h,00ch,061h,000h,02ch,00ch,0f0h,000h	;c82e   POKEAD+&H61,&HF0
	defb 000h
l950_fin:
; Vuelve
l960:	defw l960_fin,960		;c83a   960
	defb 08eh	;c83e   RETURN
	defb 000h
l960_fin:

; ===== PANTALLA 2: LOS SURTIDORES =====
; Separacion
l970:	defw l970_fin,970		;c840   970
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,043h,030h,03dh,032h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c844   '--- C0=2 -------------
	defb 02dh	;c85c
	defb 000h
l970_fin:
; Dos surtidores en la fila de abajo, columnas 1 y 14
l980:	defw l980_fin,980		;c85e   980
	defb 04dh,043h,0efh,00ch,0a3h,000h,03ah	;c862   MC=&HA3:
	defb 04dh,041h,0efh,00ch,021h,0f1h,03ah	;c869   MA=&HF121:
	defb 04dh,042h,0efh,00ch,02eh,0f1h	;c870   MB=&HF12E
	defb 000h
l980_fin:
; La cueva
l990:	defw l990_fin,990		;c877   990
	defb 08dh,00eh,08ah,002h	;c87b   GOSUB650
	defb 000h
l990_fin:
; Y la mariposa, que aqui no se ve hasta el primer paso
l1000:	defw l1000_fin,1000		;c880   1000
	defb 098h,041h,044h,0f1h,00ch,060h,000h,02ch,00ch,0edh,000h	;c884   POKEAD+&H60,&HED
	defb 000h
l1000_fin:
; Byte alto
l1010:	defw l1010_fin,1010		;c890   1010
	defb 098h,041h,044h,0f1h,00ch,061h,000h,02ch,00ch,0f0h,000h	;c894   POKEAD+&H61,&HF0
	defb 000h
l1010_fin:
; Hay surtidores
l1020:	defw l1020_fin,1020		;c8a0   1020
	defb 098h,041h,044h,0f1h,00ch,063h,000h,02ch,012h	;c8a4   POKEAD+&H63,1
	defb 000h
l1020_fin:
; Vuelve
l1030:	defw l1030_fin,1030		;c8ae   1030
	defb 08eh	;c8b2   RETURN
	defb 000h
l1030_fin:

; ===== PANTALLA 3: LA ARANIA =====
; Separacion
l1040:	defw l1040_fin,1040		;c8b4   1040
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,043h,030h,03dh,033h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c8b8   '--- C0=3 -------------
	defb 02dh	;c8d0
	defb 000h
l1040_fin:
; Una arana en la fila de abajo, columna 8
l1050:	defw l1050_fin,1050		;c8d2   1050
	defb 04dh,043h,0efh,00ch,0b1h,000h,03ah	;c8d6   MC=&HB1:
	defb 04dh,041h,0efh,00ch,028h,0f1h,03ah	;c8dd   MA=&HF128:
	defb 04dh,042h,0efh,04dh,041h	;c8e4   MB=MA
	defb 000h
l1050_fin:
; La cueva
l1060:	defw l1060_fin,1060		;c8ea   1060
	defb 08dh,00eh,08ah,002h	;c8ee   GOSUB650
	defb 000h
l1060_fin:
; Donde esta la arana, byte bajo
l1070:	defw l1070_fin,1070		;c8f3   1070
	defb 098h,041h,044h,0f1h,00ch,064h,000h,02ch,00ch,028h,000h	;c8f7   POKEAD+&H64,&H28
	defb 000h
l1070_fin:
; Byte alto
l1080:	defw l1080_fin,1080		;c903   1080
	defb 098h,041h,044h,0f1h,00ch,065h,000h,02ch,00ch,0f1h,000h	;c907   POKEAD+&H65,&HF1
	defb 000h
l1080_fin:
; Y la mariposa
l1090:	defw l1090_fin,1090		;c913   1090
	defb 098h,041h,044h,0f1h,00ch,060h,000h,02ch,00ch,0edh,000h	;c917   POKEAD+&H60,&HED
	defb 000h
l1090_fin:
; Byte alto
l1100:	defw l1100_fin,1100		;c923   1100
	defb 098h,041h,044h,0f1h,00ch,061h,000h,02ch,00ch,0f0h,000h	;c927   POKEAD+&H61,&HF0
	defb 000h
l1100_fin:
; Vuelve
l1110:	defw l1110_fin,1110		;c933   1110
	defb 08eh	;c937   RETURN
	defb 000h
l1110_fin:

; ===== LOS HOMBRES DE RESERVA =====
; Separacion
l1120:	defw l1120_fin,1120		;c939   1120
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,02dh,020h,04dh,041h,04eh,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;c93d   '---- MAN -----------
	defb 000h
l1120_fin:
; Borra el sitio de los hombres: seis columnas...
l1130:	defw l1130_fin,1130		;c955   1130
	defb 082h,049h,0efh,011h,0d9h,016h	;c959   FORI=0TO5
	defb 000h
l1130_fin:
; ...de la fila 22, con el color del marco
l1140:	defw l1140_fin,1140		;c960   1140
	defb 0c6h,00ch,0d8h,01ah,0f1h,049h,02ch,00ch,06ah,000h	;c964   VPOKE&H1AD8+I,&H6A
	defb 000h
l1140_fin:
; Y de la 23
l1150:	defw l1150_fin,1150		;c96f   1150
	defb 0c6h,00ch,0d8h,01ah,0f1h,049h,0f1h,00ch,020h,000h,02ch,00ch,06ah,000h	;c973   VPOKE&H1AD8+I+&H20,&H6A
	defb 000h
l1150_fin:
; La columna siguiente
l1160:	defw l1160_fin,1160		;c982   1160
	defb 083h	;c986   NEXT
	defb 000h
l1160_fin:
; Sin hombres, final de partida
l1170:	defw l1170_fin,1170		;c988   1170
	defb 08bh,020h,042h,04fh,059h,0efh,0f0h,011h,0dah	;c98c   IF BOY=<0THEN
	defb 043h,032h,0efh,012h,03ah	;c995   C2=1:
	defb 089h,00eh,0ceh,004h	;c99a   GOTO1230
	defb 000h
l1170_fin:
; Los de reserva: todos menos el que juega
l1180:	defw l1180_fin,1180		;c99f   1180
	defb 082h,049h,0efh,011h,0d9h,042h,04fh,059h,0f2h,013h,03ah	;c9a3   FORI=0TOBOY-2:
	defb 08bh,042h,04fh,059h,0efh,012h,0dah	;c9ae   IFBOY=1THEN
	defb 00eh,0ceh,004h	;c9b5   1230
	defb 000h
l1180_fin:
; El dibujo del hombre, desde la loseta AA
l1190:	defw l1190_fin,1190		;c9b9   1190
	defb 098h,041h,044h,0f1h,00ch,06bh,000h,02ch,00ch,0aah,000h	;c9bd   POKEAD+&H6B,&HAA
	defb 000h
l1190_fin:
; Cada uno, dos columnas mas alla
l1200:	defw l1200_fin,1200		;c9c9   1200
	defb 098h,041h,044h,0f1h,00ch,06ch,000h,02ch,00ch,0d8h,000h,0f1h,049h,0f3h,013h	;c9cd   POKEAD+&H6C,&HD8+I*2
	defb 000h
l1200_fin:
; Fila 22
l1210:	defw l1210_fin,1210		;c9dd   1210
	defb 098h,041h,044h,0f1h,00ch,06dh,000h,02ch,00ch,01ah,000h	;c9e1   POKEAD+&H6D,&H1A
	defb 000h
l1210_fin:
; Lo pinta, y a por otro
l1220:	defw l1220_fin,1220		;c9ed   1220
	defb 041h,0efh,0ddh,015h,028h,011h,029h,03ah	;c9f1   A=USR4(0):
	defb 083h	;c9f9   NEXT
	defb 000h
l1220_fin:
; Vuelve
l1230:	defw l1230_fin,1230		;c9fb   1230
	defb 08eh	;c9ff   RETURN
	defb 000h
l1230_fin:

; ===== UN HOMBRE MENOS =====
; Separacion
l1240:	defw l1240_fin,1240		;ca01   1240
	defb 03ah,08fh,0e6h,02dh,02dh,052h,03dh,031h,020h,06fh,072h,020h,052h,03dh,032h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;ca05   '--R=1 or R=2 ---------
	defb 02dh	;ca1d
	defb 000h
l1240_fin:
; Tres escalas hacia abajo, cada una una octava mas grave
l1250:	defw l1250_fin,1250		;ca1f   1250
	defb 082h,049h,0efh,016h,0d9h,014h,0dch,0f2h,012h,03ah	;ca23   FORI=5TO3STEP-1:
	defb 0c1h,022h,053h,031h,034h,04dh,035h,030h,030h,04ch,036h,034h,04fh,022h,0f1h,0ffh,093h,028h,049h,029h,0f1h,022h,042h,041h	;ca2d   PLAY"S14M500L64O"+STR$(I)+"BAGFEDC":
	defb 047h,046h,045h,044h,043h,022h,03ah	;ca45
	defb 083h	;ca4c   NEXT
	defb 000h
l1250_fin:
; Espera a que acaben
l1260:	defw l1260_fin,1260		;ca4e   1260
	defb 08bh,020h,0c1h,028h,011h,029h,0efh,0f2h,012h,0dah	;ca52   IF PLAY(0)=-1THEN
	defb 00eh,0ech,004h	;ca5c   1260
	defb 000h
l1260_fin:
; Un hombre menos; si era el ultimo, final de partida
l1270:	defw l1270_fin,1270		;ca60   1270
	defb 042h,04fh,059h,0efh,042h,04fh,059h,0f2h,012h,03ah	;ca64   BOY=BOY-1:
	defb 08bh,020h,042h,04fh,059h,0efh,011h,0dah	;ca6e   IF BOY=0THEN
	defb 020h,043h,032h,0efh,012h	;ca76    C2=1
	defb 000h
l1270_fin:
; Una pausa, y a mirar si toca hombre extra
l1280:	defw l1280_fin,1280		;ca7c   1280
	defb 082h,049h,0efh,011h,0d9h,01ch,0f4h,001h,03ah	;ca80   FORI=0TO500:
	defb 083h,03ah	;ca89   NEXT:
	defb 089h,020h,00eh,03ch,005h	;ca8b   GOTO 1340
	defb 000h
l1280_fin:

; ===== PANTALLA ACABADA =====
; Separacion
l1290:	defw l1290_fin,1290		;ca91   1290
	defb 03ah,08fh,0e6h,02dh,02dh,020h,052h,03dh,033h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;ca95   '-- R=3 --------------
	defb 000h
l1290_fin:
; Dos mil puntos, y los pinta
l1300:	defw l1300_fin,1300		;caae   1300
	defb 097h,0ddh,0efh,00ch,044h,0e0h,03ah	;cab2   DEFUSR=&HE044:
	defb 041h,0efh,0ddh,028h,011h,029h,03ah	;cab9   A=USR(0):
	defb 041h,0efh,0ddh,016h,028h,011h,029h	;cac0   A=USR5(0)
	defb 000h
l1300_fin:
; La pantalla siguiente; tras la cuarta, la primera
l1310:	defw l1310_fin,1310		;cac8   1310
	defb 043h,030h,0efh,043h,030h,0f1h,012h,03ah	;cacc   C0=C0+1:
	defb 08bh,043h,030h,0efh,016h,0dah	;cad4   IFC0=5THEN
	defb 043h,030h,0efh,012h	;cada   C0=1
	defb 000h
l1310_fin:
; La musiquilla
l1320:	defw l1320_fin,1320		;cadf   1320
	defb 0c1h,04dh,031h,024h,02ch,04dh,032h,024h	;cae3   PLAYM1$,M2$
	defb 000h
l1320_fin:
; Espera a que acabe
l1330:	defw l1330_fin,1330		;caec   1330
	defb 08bh,020h,0c1h,028h,011h,029h,0efh,0f2h,012h,0dah	;caf0   IF PLAY(0)=-1THEN
	defb 00eh,032h,005h	;cafa   1330
	defb 000h
l1330_fin:
; Los puntos, en decenas
l1340:	defw l1340_fin,1340		;cafe   1340
	defb 053h,043h,0efh,0ffh,097h,028h,00ch,048h,0f1h,029h,0f1h,0ffh,097h,028h,00ch,049h,0f1h,029h,0f3h,01ch,000h,001h	;cb02   SC=PEEK(&HF148)+PEEK(&HF149)*256
	defb 000h
l1340_fin:
; Al pasar de 10.000 puntos, un hombre mas, una sola vez, y su musiquilla
l1350:	defw l1350_fin,1350		;cb19   1350
	defb 08bh,042h,046h,0efh,011h,0f6h,053h,043h,0eeh,01ch,0e8h,003h,0dah	;cb1d   IFBF=0ANDSC>1000THEN
	defb 042h,04fh,059h,0efh,042h,04fh,059h,0f1h,012h,03ah	;cb2a   BOY=BOY+1:
	defb 042h,046h,0efh,012h,03ah	;cb34   BF=1:
	defb 043h,032h,0efh,011h,03ah	;cb39   C2=0:
	defb 0c1h,022h,056h,031h,030h,04ch,032h,038h,04fh,036h,043h,045h,047h,043h,045h,047h,043h,045h,047h,022h,03ah	;cb3e   PLAY"V10L28O6CEGCEGCEG":
	defb 082h,049h,0efh,011h,0d9h,01ch,0e8h,003h,03ah	;cb53   FORI=0TO1000:
	defb 083h	;cb5c   NEXT
	defb 000h
l1350_fin:
; Vuelve
l1360:	defw l1360_fin,1360		;cb5e   1360
	defb 08eh	;cb62   RETURN
	defb 000h
l1360_fin:

; ===== FINAL DE PARTIDA =====
; Separacion
l1370:	defw l1370_fin,1370		;cb64   1370
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,047h,041h,04dh,045h,020h,04fh,056h,045h,052h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;cb68   '--- GAME OVER---------
	defb 02dh	;cb80
	defb 000h
l1370_fin:
; La musica del final de partida
l1380:	defw l1380_fin,1380		;cb82   1380
	defb 0c1h,04dh,031h,024h,02ch,04dh,032h,024h,03ah	;cb86   PLAYM1$,M2$:
	defb 0c1h,020h,04dh,033h,024h,02ch,04dh,034h,024h	;cb8f   PLAY M3$,M4$
	defb 000h
l1380_fin:
; Mira el record y lo pinta
l1390:	defw l1390_fin,1390		;cb99   1390
	defb 041h,0efh,0ddh,017h,028h,011h,029h	;cb9d   A=USR6(0)
	defb 000h
l1390_fin:
; Los puntos a 0, byte bajo
l1400:	defw l1400_fin,1400		;cba5   1400
	defb 098h,041h,044h,0f1h,00ch,048h,000h,02ch,011h	;cba9   POKEAD+&H48,0
	defb 000h
l1400_fin:
; Byte alto
l1410:	defw l1410_fin,1410		;cbb3   1410
	defb 098h,041h,044h,0f1h,00ch,049h,000h,02ch,011h	;cbb7   POKEAD+&H49,0
	defb 000h
l1410_fin:
; Espera a que acabe la musica
l1420:	defw l1420_fin,1420		;cbc1   1420
	defb 08bh,020h,0c1h,028h,011h,029h,0efh,0f2h,012h,0dah	;cbc5   IF PLAY(0)=-1THEN
	defb 00eh,08ch,005h	;cbcf   1420
	defb 000h
l1420_fin:
; Vuelve
l1430:	defw l1430_fin,1430		;cbd3   1430
	defb 08eh	;cbd7   RETURN
	defb 000h
l1430_fin:

; ===== PREPARAR LA DEMOSTRACION =====
; Separacion
l1440:	defw l1440_fin,1440		;cbd9   1440
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,044h,045h,04dh,04fh,020h,031h,020h,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh,02dh	;cbdd   '--- DEMO 1 ---------
	defb 000h
l1440_fin:
; La demostracion: una cueva de siete filas
l1450:	defw l1450_fin,1450		;cbf5   1450
	defb 098h,041h,044h,0f1h,00ch,06ah,000h,02ch,018h	;cbf9   POKEAD+&H6A,7
	defb 000h
l1450_fin:
; La monta
l1460:	defw l1460_fin,1460		;cc03   1460
	defb 041h,0efh,0ddh,013h,028h,011h,029h	;cc07   A=USR2(0)
	defb 000h
l1460_fin:
; El hombre, en la fila 2, columna 7
l1470:	defw l1470_fin,1470		;cc0f   1470
	defb 098h,00ch,047h,0f0h,02ch,00ch,051h,000h	;cc13   POKE&HF047,&H51
	defb 000h
l1470_fin:
; Sin salto a medias
l1480:	defw l1480_fin,1480		;cc1c   1480
	defb 098h,041h,044h,0f1h,00ch,05bh,000h,02ch,011h	;cc20   POKEAD+&H5B,0
	defb 000h
l1480_fin:
; Pinta el tablero
l1490:	defw l1490_fin,1490		;cc2a   1490
	defb 041h,0efh,0ddh,012h,028h,011h,029h	;cc2e   A=USR1(0)
	defb 000h
l1490_fin:
; Es la demostracion
l1500:	defw l1500_fin,1500		;cc36   1500
	defb 098h,041h,044h,0f1h,00ch,056h,000h,02ch,00ch,0ffh,000h	;cc3a   POKEAD+&H56,&HFF
	defb 000h
l1500_fin:
; 127 de tiempo
l1510:	defw l1510_fin,1510		;cc46   1510
	defb 098h,041h,044h,0f1h,00ch,066h,000h,02ch,00ch,07fh,000h	;cc4a   POKEAD+&H66,&H7F
	defb 000h
l1510_fin:
; La mariposa, byte alto
l1520:	defw l1520_fin,1520		;cc56   1520
	defb 098h,041h,044h,0f1h,00ch,061h,000h,02ch,00ch,0f0h,000h	;cc5a   POKEAD+&H61,&HF0
	defb 000h
l1520_fin:
; Byte bajo: fila 7, columna 13
l1530:	defw l1530_fin,1530		;cc66   1530
	defb 098h,041h,044h,0f1h,00ch,060h,000h,02ch,00ch,0edh,000h	;cc6a   POKEAD+&H60,&HED
	defb 000h
l1530_fin:
; Sin surtidores
l1540:	defw l1540_fin,1540		;cc76   1540
	defb 098h,041h,044h,0f1h,00ch,063h,000h,02ch,011h	;cc7a   POKEAD+&H63,0
	defb 000h
l1540_fin:
; Sin arana
l1550:	defw l1550_fin,1550		;cc84   1550
	defb 098h,041h,044h,0f1h,00ch,065h,000h,02ch,011h	;cc88   POKEAD+&H65,0
	defb 000h
l1550_fin:
; El guion, desde el final: byte bajo
l1560:	defw l1560_fin,1560		;cc92   1560
	defb 098h,041h,044h,0f1h,00ch,068h,000h,02ch,00ch,0ffh,000h	;cc96   POKEAD+&H68,&HFF
	defb 000h
l1560_fin:
; Byte alto: 0xE9FF
l1570:	defw l1570_fin,1570		;cca2   1570
	defb 098h,041h,044h,0f1h,00ch,069h,000h,02ch,00ch,0e9h,000h	;cca6   POKEAD+&H69,&HE9
	defb 000h
l1570_fin:
; Los puntos a 0, byte bajo
l1580:	defw l1580_fin,1580		;ccb2   1580
	defb 098h,041h,044h,0f1h,00ch,048h,000h,02ch,011h	;ccb6   POKEAD+&H48,0
	defb 000h
l1580_fin:
; Byte alto
l1590:	defw l1590_fin,1590		;ccc0   1590
	defb 098h,041h,044h,0f1h,00ch,049h,000h,02ch,011h	;ccc4   POKEAD+&H49,0
	defb 000h
l1590_fin:
; Faltan tres faroles
l1600:	defw l1600_fin,1600		;ccce   1600
	defb 098h,041h,044h,0f1h,00ch,05fh,000h,02ch,014h	;ccd2   POKEAD+&H5F,3
	defb 000h
l1600_fin:
; El taladro no esta en ningun sitio
l1610:	defw l1610_fin,1610		;ccdc   1610
	defb 098h,041h,044h,0f1h,00ch,05dh,000h,02ch,00ch,010h,000h	;cce0   POKEAD+&H5D,&H10
	defb 000h
l1610_fin:
; El hombre mira a la derecha
l1620:	defw l1620_fin,1620		;ccec   1620
	defb 098h,041h,044h,0f1h,00ch,05ch,000h,02ch,00ch,061h,000h	;ccf0   POKEAD+&H5C,&H61
	defb 000h
l1620_fin:
; No ha pasado nada todavia
l1630:	defw l1630_fin,1630		;ccfc   1630
	defb 098h,041h,044h,0f1h,00ch,07fh,000h,02ch,011h	;cd00   POKEAD+&H7F,0
	defb 000h
l1630_fin:
; El otro byte del taladro
l1640:	defw l1640_fin,1640		;cd0a   1640
	defb 098h,041h,044h,0f1h,00ch,05eh,000h,02ch,00ch,0f0h,000h	;cd0e   POKEAD+&H5E,&HF0
	defb 000h
l1640_fin:
; Vuelve
l1650:	defw l1650_fin,1650		;cd1a   1650
	defb 08eh	;cd1e   RETURN
	defb 000h
l1650_fin:

; ===== UN PASO DE LA DEMOSTRACION =====
; Separacion
l1660:	defw l1660_fin,1660		;cd20   1660
	defb 03ah,08fh,0e6h,02dh,02dh,02dh,020h,044h,045h,04dh,04fh,020h,032h,020h,02dh,02dh,02dh,02dh	;cd24   '--- DEMO 2 ----
	defb 000h
l1660_fin:
; Un paso de la demostracion; si no ha pasado nada, vuelve
l1670:	defw l1670_fin,1670		;cd37   1670
	defb 041h,0efh,0ddh,019h,028h,011h,029h,03ah	;cd3b   A=USR8(0):
	defb 052h,0efh,0ffh,097h,028h,00ch,07fh,0f1h,029h,03ah	;cd43   R=PEEK(&HF17F):
	defb 08bh,052h,0efh,011h,0dah	;cd4d   IFR=0THEN
	defb 020h,08eh	;cd52    RETURN
	defb 000h
l1670_fin:
; Si no, una pausa y la demostracion desde el principio
l1680:	defw l1680_fin,1680		;cd55   1680
	defb 082h,049h,0efh,011h,0d9h,01ch,0e8h,003h,03ah	;cd59   FORI=0TO1000:
	defb 083h,03ah	;cd62   NEXT:
	defb 08dh,00eh,0a0h,005h,03ah	;cd64   GOSUB1440:
	defb 097h,0ddh,0efh,00ch,030h,0e0h,03ah	;cd69   DEFUSR=&HE030:
	defb 041h,0efh,0ddh,028h,011h,029h,03ah	;cd70   A=USR(0):
	defb 041h,0efh,0ddh,016h,028h,011h,029h	;cd77   A=USR5(0)
	defb 000h
l1680_fin:
; Y pone el cartel de PUSH SPACE KEY
l1690:	defw l1690_fin,1690		;cd7f   1690
	defb 097h,0ddh,0efh,00ch,0afh,0e8h,03ah	;cd83   DEFUSR=&HE8AF:
	defb 041h,0efh,0ddh,028h,011h,029h,03ah	;cd8a   A=USR(0):
	defb 08eh	;cd91   RETURN
	defb 000h
l1690_fin:

; ===== EL FINAL =====
; No hay mas lineas
	defw 00000h		;cd93
