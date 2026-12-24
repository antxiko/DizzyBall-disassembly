; ==========================================================================
; Dizzy Ball (PONY INC., 1984) para MSX, en cinta: el codigo maquina del juego
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0e000


; ======================================================================
; CODIGO 0xe000..0xe017  (23 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; DIZZY BALL: el codigo maquina, de 0xE000 a 0xEFFF, como esta en la memoria al jugar.
; Lo dirige el programa en BASIC (src/ball.asm), que llama a estas rutinas con USR.
; De 0xE000 a 0xE9FF es DATA-2, el tercer fichero de la cinta; de 0xEA00 a 0xEFFF, lo que queda de DATA-1.
;
; EL TABLERO: 10 filas de 16 casillas en 0xF000, con 32 bytes de una fila a la siguiente (los 16 de la derecha no son casillas).
; Cada casilla es un byte: lo de la izquierda dice que hay y lo de la derecha, como se dibuja.
; 00 vacia   01 recien vaciada   11 12 bola azul   21 22 bola amarilla   31 32 bola roja
; 40 41 algo que se acaba de romper   51 52 el hombre mirando a la izquierda   61 62 a la derecha   71 72 dandose la vuelta
; 81 82 83 mariposa   91 farol   A1 A2 bocanada   A3 surtidor   B1 arania   B2 lo que escupe la arania   D1 roca   C1 C3 C5 C7 el taladro
;
; LAS VARIABLES
; F140 cuenta de pasos, hacia atras; F141 sus 4 bits de abajo; F142 los 3; F143 los 2; F144 el 1
; F145-F146 por que byte de la ROM va el azar; F147 el ultimo byte leido
; F148-F149 los puntos, en decenas; F14A-F14F sus seis cifras; F150 la pantalla; F151-F152 sus dos cifras
; F153 que bola se esta moviendo; F154-F155 por que casilla va el repaso del tablero
; F156 FF en la demostracion, 0 jugando; F157 el disparo; F158 la direccion
; F159-F15A la casilla del hombre; F15B la segunda mitad del salto; F15C como se dibuja el hombre
; F15D-F15E la casilla donde esta el taladro; F15F los faroles que faltan
; F160-F161 la mariposa; F162 como se dibuja; F163 1 si hay surtidores; F164-F165 la arania
; F166 el tiempo; F168-F169 por donde va el guion de la demostracion; F16A las filas de la cueva
; F16B que dibujo pintar; F16C-F16D donde; F170-F171 el record, en decenas
; F17E contra que ha chocado el hombre; F17F 1 muerto, 2 sin tiempo, 3 pantalla acabada; F180-F19F la barra del tiempo
; ----------------------------------------------------------------------
cuenta_paso:		; Descuenta un paso y deja aparte sus bits de abajo, para lo que pasa cada 16, 8, 4 o 2 pasos
	ld hl,0f140h		;e000   ; la cuenta de pasos
	ld a,(hl)			;e003
	dec a			;e004   ; hacia atras; tras el 0, el 255
	ld (hl),a			;e005
	and 00fh		;e006   ; uno de cada 16 pasos vale 0
	inc hl			;e008
	ld (hl),a			;e009   ; en 0xF141
	and 007h		;e00a   ; uno de cada 8
	inc hl			;e00c
	ld (hl),a			;e00d   ; en 0xF142
	and 003h		;e00e   ; uno de cada 4
	inc hl			;e010
	ld (hl),a			;e011   ; en 0xF143
	and 001h		;e012   ; uno si y otro no
	inc hl			;e014
	ld (hl),a			;e015   ; en 0xF144
	ret			;e016

; ----------------------------------------------------------------------
; DATOS hueco_1: un cero entre dos rutinas
;   0xe017..0xe018  (1 bytes)
DATA_hueco_1:
	defb 000h	; e017

; ======================================================================
; CODIGO 0xe018..0xe02b  (19 bytes)
; ======================================================================


azar:		; Un numero al azar en A: el byte siguiente de la BIOS del ordenador, leyendola hacia atras desde 0x3FFF
	ld hl,(0f145h)		;e018   ; por donde va
	ld a,h			;e01b   ; ha llegado al principio?
	or l			;e01c
	jr nz,azar_lee		;e01d   ; todavia no
	ld hl,03000h		;e01f   ; si: sigue desde 0x3000
azar_lee:
	dec hl			;e022   ; el byte de antes
	ld (0f145h),hl		;e023   ; y ahi se queda para la proxima
	ld a,(hl)			;e026   ; el byte de la ROM es el numero
	ld (0f147h),a		;e027
	ret			;e02a

; ----------------------------------------------------------------------
; DATOS hueco_2: cinco ceros entre dos rutinas
;   0xe02b..0xe030  (5 bytes)
DATA_hueco_2:
	defb 000h,000h,000h,000h,000h	; e02b

; ======================================================================
; CODIGO 0xe030..0xe09f  (111 bytes)
; ======================================================================


puntos_0:		; No suma nada: solo pone al dia las cifras
	ld de,00000h		;e030   ; nada
	jr suma_puntos		;e033   ; de aqui a 0xE042, todas acaban en la misma suma
puntos_1:		; Diez puntos: una bola azul rota
	ld de,00001h		;e035   ; diez puntos (los puntos van en decenas)
	jr suma_puntos		;e038
puntos_5:		; Cincuenta puntos: una bola amarilla
	ld de,00005h		;e03a   ; cincuenta
	jr suma_puntos		;e03d
puntos_20:		; Doscientos puntos: un farol
	ld de,00014h		;e03f   ; doscientos
	jr suma_puntos		;e042
puntos_200:		; Dos mil puntos: la pantalla acabada. La llama el BASIC, linea 1300
	ld de,000c8h		;e044   ; dos mil
suma_puntos:		; Suma DE y saca las cifras
	ld hl,(0f148h)		;e047   ; los puntos de antes
	add hl,de			;e04a
	ld (0f148h),hl		;e04b   ; los de ahora
	ld hl,0f14ah		;e04e   ; donde van las cifras
	push hl			;e051
	ld hl,(0f148h)		;e052   ; lo que hay que partir en cifras
	ld de,02710h		;e055   ; diezmiles
	call cuantas_veces		;e058   ; cuantas veces cabe
	ex de,hl			;e05b   ; DE, lo que sobra
	pop hl			;e05c
	ld (hl),b			;e05d   ; la primera cifra
	push hl			;e05e
	ex de,hl			;e05f
	ld de,003e8h		;e060   ; millares
	call cuantas_veces		;e063
	ex de,hl			;e066
	pop hl			;e067
	inc hl			;e068
	ld (hl),b			;e069   ; la segunda
	push hl			;e06a
	ex de,hl			;e06b
	ld de,00064h		;e06c   ; centenas
	call cuantas_veces		;e06f
	ex de,hl			;e072
	pop hl			;e073
	inc hl			;e074
	ld (hl),b			;e075   ; la tercera
	push hl			;e076
	ex de,hl			;e077
	ld de,0000ah		;e078   ; decenas
	call cuantas_veces		;e07b
	ex de,hl			;e07e
	pop hl			;e07f
	inc hl			;e080
	ld (hl),b			;e081   ; la cuarta
	push hl			;e082
	ex de,hl			;e083
	ld de,00001h		;e084   ; unidades
	call cuantas_veces		;e087
	ex de,hl			;e08a
	pop hl			;e08b
	inc hl			;e08c
	ld (hl),b			;e08d   ; la quinta
	inc hl			;e08e
	ld b,000h		;e08f   ; y la sexta, siempre un 0: por eso los puntos van de diez en diez
	ld (hl),b			;e091   ; la sexta cifra
	ret			;e092
cuantas_veces:		; Cuantas veces cabe DE en HL: B, y en HL lo que sobra
	ld b,000h		;e093   ; la cuenta
resta_otra:
	and a			;e095
resta_de:
	sbc hl,de		;e096   ; le quita DE
	jr c,se_ha_pasado		;e098   ; ya no cabia
	inc b			;e09a   ; una vez mas
	jr resta_de		;e09b
se_ha_pasado:
	add hl,de			;e09d   ; devuelve lo que quito de mas
	ret			;e09e

; ----------------------------------------------------------------------
; DATOS hueco_3: un cero entre dos rutinas
;   0xe09f..0xe0a0  (1 bytes)
DATA_hueco_3:
	defb 000h	; e09f

; ======================================================================
; CODIGO 0xe0a0..0xe0f3  (83 bytes)
; ======================================================================


suena_rueda:		; Los seis sonidos: cada entrada elige sus trece bytes. Este, una bola que rueda de lado
	ld hl,0e900h		;e0a0   ; una bola rueda
	jr suena		;e0a3   ; de aqui a 0xE0B7, todas al mismo sitio
suena_rompe:		; Una bola rota
	ld hl,0e910h		;e0a5   ; una bola rota
	jr suena		;e0a8
suena_farol:		; Un farol cogido
	ld hl,0e920h		;e0aa   ; un farol
	jr suena		;e0ad
suena_salto:		; Un salto
	ld hl,0e930h		;e0af   ; un salto
	jr suena		;e0b2
suena_muerte:		; El hombre pierde
	ld hl,0e940h		;e0b4   ; el final del hombre
	jr suena		;e0b7
suena_paso:		; Los pasos
	ld hl,0e950h		;e0b9   ; los pasos
suena:		; Escribe trece registros del PSG con los bytes de HL, del 13 al 1
	ld b,00dh		;e0bc   ; trece registros
suena_registro:
	ld a,(hl)			;e0be   ; lo que se escribe
	ld e,a			;e0bf
	ld a,b			;e0c0   ; en que registro: primero la forma del volumen, el 13
	call 00093h		;e0c1   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;e0c4   ; el byte siguiente es para el registro de antes
	djnz suena_registro		;e0c5
	ret			;e0c7
suelta_bola:		; En una columna al azar de la fila de arriba pone una bola, o un hueco si no toca bola
	call azar		;e0c8   ; al azar
	and 00fh		;e0cb   ; una columna de las 16
	ld hl,0f000h		;e0cd   ; la fila de arriba
	ld d,000h		;e0d0   ; la columna, en 16 bits
	ld e,a			;e0d2
	add hl,de			;e0d3   ; HL, la casilla
	ld a,(0f140h)		;e0d4   ; la cuenta de pasos
	and 01fh		;e0d7   ; un paso de cada 32
	jr nz,prueba_amarilla		;e0d9
	ld a,032h		;e0db   ; una bola roja
	jr suelta_fin		;e0dd
prueba_amarilla:
	and 00fh		;e0df   ; otro de cada 32
	jr nz,prueba_azul		;e0e1
	ld a,022h		;e0e3   ; una amarilla
	jr suelta_fin		;e0e5
prueba_azul:
	and 007h		;e0e7   ; dos de cada 32
	jr nz,no_toca_bola		;e0e9
	ld a,012h		;e0eb   ; una azul
	jr suelta_fin		;e0ed
no_toca_bola:
	ld a,000h		;e0ef   ; los otros 28 pasos, nada
suelta_fin:
	ld (hl),a			;e0f1   ; lo escribe sin mirar que habia. Si estaba el hombre, lo borra
	ret			;e0f2

; ----------------------------------------------------------------------
; DATOS hueco_4: cinco ceros entre dos rutinas
;   0xe0f3..0xe0f8  (5 bytes)
DATA_hueco_4:
	defb 000h,000h,000h,000h,000h	; e0f3

; ======================================================================
; CODIGO 0xe0f8..0xe127  (47 bytes)
; ======================================================================


fuera_tablero:		; Si HL se sale del tablero, A dice por donde: 1 derecha, 2 izquierda, 3 arriba, 4 abajo; 0, esta dentro
	ld a,l			;e0f8
	bit 4,a		;e0f9   ; la mitad de la fila que no es tablero?
	jr z,fuera_arriba		;e0fb   ; no
	and 00fh		;e0fd   ; la primera de esa mitad?
	jr nz,fuera_izquierda		;e0ff
	ld a,001h		;e101   ; se ha salido por la derecha
	ret			;e103
fuera_izquierda:
	cp 00fh		;e104   ; la ultima?
	jr nz,fuera_arriba		;e106
	ld a,002h		;e108   ; por la izquierda de la fila de abajo
	ret			;e10a
fuera_arriba:
	ld de,0f000h		;e10b   ; donde empieza el tablero
	push hl			;e10e
	and a			;e10f
	sbc hl,de		;e110   ; antes?
	pop hl			;e112
	jr nc,fuera_abajo		;e113
	ld a,003h		;e115   ; por arriba
	ret			;e117
fuera_abajo:
	ld de,0f130h		;e118   ; el final de la ultima fila
	push hl			;e11b
	and a			;e11c
	sbc hl,de		;e11d
	pop hl			;e11f
	jr c,dentro_tablero		;e120
	ld a,004h		;e122   ; por abajo
	ret			;e124
dentro_tablero:
	xor a			;e125   ; dentro
	ret			;e126

; ----------------------------------------------------------------------
; DATOS hueco_5: un cero entre dos rutinas
;   0xe127..0xe128  (1 bytes)
DATA_hueco_5:
	defb 000h	; e127

; ======================================================================
; CODIGO 0xe128..0xe13d  (21 bytes)
; ======================================================================


cifras_pantalla:		; Las dos cifras del numero de pantalla
	ld hl,0f151h		;e128   ; donde van
	push hl			;e12b
	ld hl,(0f150h)		;e12c   ; el numero de pantalla
	ld h,000h		;e12f   ; solo un byte
	ld de,0000ah		;e131   ; decenas
	call cuantas_veces		;e134
	ex de,hl			;e137
	pop hl			;e138
	ld (hl),b			;e139   ; la primera cifra
	inc hl			;e13a
	ld (hl),e			;e13b   ; lo que sobra, la segunda
	ret			;e13c

; ----------------------------------------------------------------------
; DATOS hueco_6: tres ceros entre dos rutinas
;   0xe13d..0xe140  (3 bytes)
DATA_hueco_6:
	defb 000h,000h,000h	; e13d

; ======================================================================
; CODIGO 0xe140..0xe216  (214 bytes)
; ======================================================================


mira_casilla:		; Mete en A por la derecha un 0 si una bola puede pasar a la casilla HL, y un 1 si no
	rlca			;e140   ; hace sitio para otra respuesta
	push af			;e141
	ld a,(hl)			;e142   ; que hay
	and 0f0h		;e143   ; lo que hay, sin como se dibuja
	jr z,mira_borde		;e145   ; vacia: se puede
	cp 050h		;e147   ; el hombre no para a las bolas
	jr z,mira_borde		;e149
	cp 060h		;e14b   ; mire a donde mire
	jr z,mira_borde		;e14d
	cp 070h		;e14f
	jr nz,mira_ocupada		;e151
mira_borde:
	push hl			;e153
	call fuera_tablero		;e154   ; esta dentro del tablero?
	pop hl			;e157
	and a			;e158   ; no: no se puede
	jr nz,mira_ocupada		;e159
	pop af			;e15b
	res 0,a		;e15c   ; un 0, libre
	ret			;e15e
mira_ocupada:
	pop af			;e15f
	set 0,a		;e160   ; un 1, ocupada
	ret			;e162
mueve_bola:		; Mueve la bola de HL: abajo si puede; si no, rueda a un lado. E: 0 quieta, 1 cae, 2 rueda
	xor a			;e163   ; cinco respuestas, una por casilla
	dec hl			;e164   ; la de la izquierda
	call mira_casilla		;e165
	ld de,00020h		;e168   ; una fila son 32 bytes
	add hl,de			;e16b
	call mira_casilla		;e16c   ; abajo a la izquierda
	inc hl			;e16f
	call mira_casilla		;e170   ; la de abajo
	inc hl			;e173
	call mira_casilla		;e174   ; abajo a la derecha
	and a			;e177
	ld de,00020h		;e178   ; una fila
	sbc hl,de		;e17b   ; sube una fila
	call mira_casilla		;e17d   ; la de la derecha
	dec hl			;e180   ; otra vez en la bola
	ld e,a			;e181   ; las cinco respuestas
	bit 2,a		;e182   ; la de abajo, libre?
	jr nz,prueba_izquierda		;e184
	ld a,005h		;e186   ; 5: cae
	jr hace_movimiento		;e188
prueba_izquierda:
	and 018h		;e18a   ; izquierda y abajo a la izquierda, libres las dos?
	jr z,prueba_derecha		;e18c
	ld a,e			;e18e   ; por la izquierda no puede
	and 003h		;e18f   ; y las dos de la derecha?
	jr nz,bola_quieta		;e191
	ld a,003h		;e193   ; 3: rueda a la derecha
	jr hace_movimiento		;e195
bola_quieta:
	ld a,000h		;e197   ; no puede moverse
	jr hace_movimiento		;e199
prueba_derecha:
	ld a,e			;e19b
	and 003h		;e19c   ; por la izquierda si; y por la derecha?
	jr z,a_cara_o_cruz		;e19e
	ld a,007h		;e1a0   ; 7: rueda a la izquierda
	jr hace_movimiento		;e1a2
a_cara_o_cruz:
	push hl			;e1a4
	call azar		;e1a5   ; puede a los dos lados: al azar
	pop hl			;e1a8
	and 001h		;e1a9   ; par o impar
	jr z,a_la_izquierda		;e1ab
	ld a,003h		;e1ad   ; a la derecha
	jr hace_movimiento		;e1af
a_la_izquierda:
	ld a,007h		;e1b1   ; a la izquierda
hace_movimiento:
	push hl			;e1b3   ; la casilla que deja
	ld de,00020h		;e1b4   ; una fila son 32 bytes
	cp 003h		;e1b7   ; a la derecha?
	jr nz,hace_caer		;e1b9
	inc hl			;e1bb   ; una casilla a la derecha
	push hl			;e1bc
	call suena_rueda		;e1bd   ; suena que rueda
	pop hl			;e1c0
	ld e,002h		;e1c1   ; al rodar se dibuja aplastada
	jr deja_bola		;e1c3
hace_caer:
	cp 005h		;e1c5   ; abajo?
	jr nz,hace_izquierda		;e1c7
	add hl,de			;e1c9   ; una fila mas abajo
	ld e,001h		;e1ca   ; al caer, redonda
	jr deja_bola		;e1cc
hace_izquierda:
	cp 007h		;e1ce   ; a la izquierda?
	jr nz,no_se_mueve		;e1d0
	dec hl			;e1d2   ; una a la izquierda
	push hl			;e1d3
	call suena_rueda		;e1d4
	pop hl			;e1d7
	ld e,002h		;e1d8   ; tambien aplastada
	jr deja_bola		;e1da
no_se_mueve:
	pop hl			;e1dc   ; se queda donde esta
	ret			;e1dd
deja_bola:
	ld a,(0f153h)		;e1de   ; de que color es
	or e			;e1e1   ; y como se dibuja
	ld (hl),a			;e1e2   ; la bola, en su casilla nueva
	pop hl			;e1e3
	ld a,001h		;e1e4   ; la que deja, recien vaciada
	ld (hl),a			;e1e6   ; 01, que en el paso siguiente pasa a 0
	ret			;e1e7
casilla_anterior:		; El repaso del tablero, de la ultima casilla a la primera. A = FF cuando ya no quedan
	ld hl,(0f154h)		;e1e8   ; por donde va
	ld de,0f000h		;e1eb   ; donde empieza el tablero
	dec hl			;e1ee   ; la de antes
	ld a,l			;e1ef
	and 01fh		;e1f0   ; ha pasado a la fila de arriba?
	cp 01fh		;e1f2
	jr nz,casilla_vale		;e1f4
	ld a,l			;e1f6
	and 0efh		;e1f7   ; si: a su ultima casilla, la 15, saltando las 16 que no son tablero
	ld l,a			;e1f9
	push hl			;e1fa
	sbc hl,de		;e1fb   ; se ha pasado de la primera?
	pop hl			;e1fd
	jr nc,casilla_vale		;e1fe
	ld a,0ffh		;e200   ; se acabo
	ret			;e202
casilla_vale:
	xor a			;e203   ; A = 0: hay casilla
	ld (0f154h),hl		;e204   ; y se apunta
	ret			;e207
vacia_tablero:		; Todas las casillas a 0
	ld hl,0f130h		;e208   ; detras de la ultima
	ld (0f154h),hl		;e20b
vacia_otra:
	call casilla_anterior		;e20e
	and a			;e211
	ret nz			;e212   ; ya estan todas
	ld (hl),a			;e213   ; a 0
	jr vacia_otra		;e214   ; otra

; ----------------------------------------------------------------------
; DATOS hueco_7: dos FF entre dos rutinas
;   0xe216..0xe218  (2 bytes)
DATA_hueco_7:
	defb 0ffh,0ffh	; e216

; ======================================================================
; CODIGO 0xe218..0xe262  (74 bytes)
; ======================================================================


mueve_bolas:		; Limpia lo roto y mueve las bolas de abajo arriba; al acabar suelta otra
	ld hl,0f130h		;e218   ; detras de la ultima casilla
	ld (0f154h),hl		;e21b
limpia_otra:
	call casilla_anterior		;e21e
	and a			;e221
	jr nz,bolas_desde_abajo		;e222   ; repasado entero
	ld a,(hl)			;e224   ; que hay
	cp 001h		;e225   ; la que se vacio en el paso anterior
	jr z,limpia_esta		;e227
	and 0f0h		;e229
	cp 040h		;e22b   ; lo que se rompio en el paso anterior
	jr nz,limpia_otra		;e22d
limpia_esta:
	ld (hl),000h		;e22f   ; ahora si queda vacia
	jr limpia_otra		;e231   ; otra
bolas_desde_abajo:
	ld hl,0f110h		;e233   ; la fila de abajo no se mira: ahi las bolas ya no pueden caer
	ld (0f154h),hl		;e236
bolas_otra:
	call casilla_anterior		;e239
	and a			;e23c
	jr nz,bolas_fin		;e23d   ; ya estan todas
	ld a,(hl)			;e23f   ; que hay
	and 0f0h		;e240
	ld (0f153h),a		;e242   ; el color de la bola
	cp 010h		;e245   ; azul?
	jr z,bolas_mueve		;e247
	cp 020h		;e249   ; amarilla?
	jr z,bolas_mueve		;e24b
	cp 030h		;e24d   ; o roja?
	jr nz,bolas_otra		;e24f
bolas_mueve:
	call mueve_bola		;e251   ; a ver a donde va
	ld a,e			;e254   ; como se ha movido
	cp 002h		;e255   ; ha rodado?
	jr nz,bolas_otra		;e257
	call casilla_anterior		;e259   ; si: se salta la siguiente, para no mover la misma bola dos veces cuando va a la izquierda
	jr bolas_otra		;e25c   ; otra
bolas_fin:
	call suelta_bola		;e25e   ; y una bola nueva, si toca
	ret			;e261

; ----------------------------------------------------------------------
; DATOS hueco_8: un cero entre dos rutinas
;   0xe262..0xe263  (1 bytes)
DATA_hueco_8:
	defb 000h	; e262

; ======================================================================
; CODIGO 0xe263..0xe33d  (218 bytes)
; ======================================================================


mueve_hombre:		; Saltar, caer, darse la vuelta y andar
	ld hl,(0f159h)		;e263   ; donde esta
	ld a,001h		;e266   ; 01, recien vaciada
	ld (hl),a			;e268   ; deja su casilla vacia. Al final del paso se vuelve a escribir
	ld a,(0f15bh)		;e269   ; esta a mitad de un salto?
	and a			;e26c
	jr z,mira_suelo		;e26d   ; no
	ld c,a			;e26f
	xor a			;e270   ; si: hace la segunda mitad y se acabo el salto
	ld (0f15bh),a		;e271   ; a cero: no hay tercera mitad
	ld de,00020h		;e274
	sbc hl,de		;e277   ; una fila arriba
	nop			;e279
	nop			;e27a
	nop			;e27b
	ld a,c			;e27c
	cp 002h		;e27d   ; salto a la derecha?
	jr nz,salto_izquierda		;e27f
	inc hl			;e281   ; una columna a la derecha
	jr salto_llega		;e282
salto_izquierda:
	cp 003h		;e284   ; o a la izquierda?
	jr nz,salto_llega		;e286
	dec hl			;e288   ; una columna a la izquierda
salto_llega:
	jr trampolin		;e289   ; a ver si cabe
mira_suelo:
	push hl			;e28b
	ld de,00020h		;e28c   ; la casilla de abajo
	or a			;e28f
	add hl,de			;e290
	ld b,h			;e291   ; BC, la de debajo de los pies
	ld c,l			;e292
	push hl			;e293
	call fuera_tablero		;e294   ; es el suelo del tablero?
	pop hl			;e297
	and a			;e298
	jr nz,con_suelo		;e299
	ld a,(hl)			;e29b   ; que hay debajo
	and 0f0h		;e29c   ; sin como se dibuja
	jr z,cae_hombre		;e29e   ; nada
	cp 0c0h		;e2a0   ; el taladro tampoco sostiene
	jr nz,con_suelo		;e2a2
cae_hombre:
	pop hl			;e2a4
cae_una:
	ld h,b			;e2a5   ; cae una fila, este tocando lo que este tocando
	ld l,c			;e2a6
	jr a_ver_si_cabe		;e2a7   ; a ver si cabe ahi
con_suelo:
	pop hl			;e2a9
	ld a,(0f157h)		;e2aa   ; apretado el disparo?
	and a			;e2ad
	jr nz,cae_una		;e2ae   ; si: no se anda. Prueba a bajar, y no cabe
	ld a,(0f158h)		;e2b0   ; la direccion
	cp 000h		;e2b3
	ret z			;e2b5   ; ninguna
	cp 001h		;e2b6   ; arriba: salto hacia arriba
	jr z,anda_o_salta		;e2b8
	cp 002h		;e2ba   ; arriba a la derecha
	jr nz,quiere_derecha		;e2bc
	ld e,060h		;e2be   ; para eso hay que mirar a la derecha
	jr mira_lado_salta		;e2c0
quiere_derecha:
	cp 003h		;e2c2   ; derecha
	jr nz,quiere_izquierda		;e2c4
	ld e,060h		;e2c6   ; mirando a la derecha
	jr mira_lado_salta		;e2c8
quiere_izquierda:
	cp 007h		;e2ca   ; izquierda
	jr nz,quiere_salto_izquierda		;e2cc
	ld e,050h		;e2ce   ; mirando a la izquierda
	jr mira_lado_salta		;e2d0
quiere_salto_izquierda:
	cp 008h		;e2d2   ; arriba a la izquierda. Las tres de abajo no hacen nada
	ret nz			;e2d4
	ld e,050h		;e2d5   ; mirando a la izquierda
mira_lado_salta:
	jr mira_a_ese_lado		;e2d7
trampolin:
	jr a_ver_si_cabe		;e2d9   ; un salto que le pilla lejos a 0xE289
mira_a_ese_lado:
	ld a,(0f15ch)		;e2db   ; hacia donde mira
	and 0f0h		;e2de
	cp e			;e2e0   ; ya mira hacia ahi?
	jr z,anda_o_salta		;e2e1
	cp 050h		;e2e3   ; miraba a la izquierda
	jr nz,vuelta_izquierda		;e2e5
	ld a,071h		;e2e7   ; dandose la vuelta hacia la derecha
	jr guarda_vuelta		;e2e9
vuelta_izquierda:
	ld a,072h		;e2eb   ; dandose la vuelta hacia la izquierda
guarda_vuelta:
	ld (0f15ch),a		;e2ed   ; darse la vuelta cuesta un paso entero
	jr hombre_llega		;e2f0
anda_o_salta:
	ld a,(0f158h)		;e2f2   ; a donde
	cp 003h		;e2f5   ; derecha
	jr nz,anda_izquierda		;e2f7
	inc hl			;e2f9   ; una columna
	jr a_ver_si_cabe		;e2fa
anda_izquierda:
	cp 007h		;e2fc   ; izquierda
	jr nz,salta		;e2fe
	dec hl			;e300   ; una columna
	jr a_ver_si_cabe		;e301
salta:
	cp 008h		;e303   ; arriba a la izquierda?
	jr nz,empieza_salto		;e305
	ld a,003h		;e307   ; ese salto es el 3; el de la derecha, el 2; el recto, el 1
empieza_salto:
	ld (0f15bh),a		;e309   ; la otra mitad, en el paso siguiente
	ld de,00020h		;e30c
	or a			;e30f
	sbc hl,de		;e310   ; una fila arriba
	push hl			;e312
	call suena_salto		;e313   ; el sonido del salto
	pop hl			;e316
a_ver_si_cabe:
	ld a,(hl)			;e317   ; que hay en la casilla nueva
	and 0f0h		;e318   ; sin como se dibuja
	cp 080h		;e31a   ; una mariposa: se puede entrar, y se pierde
	jr z,cabe_o_no		;e31c
	and a			;e31e
	ret nz			;e31f   ; ocupada: se queda donde estaba
cabe_o_no:
	push hl			;e320
	call fuera_tablero		;e321   ; y dentro del tablero?
	pop hl			;e324
	and a			;e325
	ret nz			;e326
hombre_llega:
	ld (0f159h),hl		;e327   ; la casilla nueva
	ld a,(0f158h)		;e32a   ; y a donde iba
	and a			;e32d
	ret z			;e32e   ; sin direccion, el mismo dibujo
	ld a,(0f15ch)		;e32f
	and 0f0h		;e332
	cp 070h		;e334   ; dandose la vuelta?
	ret z			;e336
	set 1,a		;e337   ; el dibujo de andar
	ld (0f15ch),a		;e339   ; 52 o 62
	ret			;e33c

; ----------------------------------------------------------------------
; DATOS hueco_9: un cero entre dos rutinas
;   0xe33d..0xe33e  (1 bytes)
DATA_hueco_9:
	defb 000h	; e33d

; ======================================================================
; CODIGO 0xe33e..0xe57a  (572 bytes)
; ======================================================================


taladra:		; Con el disparo: da un golpe de taladro en la casilla de al lado
	ld de,00020h		;e33e   ; una fila
	ld hl,(0f159h)		;e341   ; donde esta el hombre
	ld a,(0f158h)		;e344   ; hacia donde
	cp 001h		;e347   ; arriba
	jr nz,taladra_abajo		;e349
	or a			;e34b
	sbc hl,de		;e34c   ; la casilla de encima
	jr taladra_casilla		;e34e
taladra_abajo:
	cp 005h		;e350   ; abajo
	jr nz,taladra_derecha		;e352
	or a			;e354
	add hl,de			;e355   ; la de debajo de los pies
	jr taladra_casilla		;e356
taladra_derecha:
	cp 003h		;e358   ; derecha
	jr nz,taladra_izquierda		;e35a
	inc hl			;e35c   ; la de la derecha
	jr taladra_mira_lado		;e35d
taladra_izquierda:
	cp 007h		;e35f   ; izquierda. En diagonal no se puede
	ret nz			;e361
	dec hl			;e362   ; la de la izquierda
taladra_mira_lado:
	ld c,a			;e363   ; la direccion
	ld a,(0f15ch)		;e364
	and 0f0h		;e367
	cp 070h		;e369   ; dandose la vuelta: vale
	jr z,taladra_casilla		;e36b
	cp 050h		;e36d   ; si mira a la izquierda
	jr nz,taladra_mira_derecha		;e36f
	ld a,c			;e371
	cp 007h		;e372   ; solo taladra a la izquierda
	ret nz			;e374
	jr taladra_casilla		;e375
taladra_mira_derecha:
	ld a,c			;e377
	cp 003h		;e378   ; y si mira a la derecha, solo a la derecha
	ret nz			;e37a
taladra_casilla:
	push hl			;e37b
	call fuera_tablero		;e37c   ; es del tablero?
	pop hl			;e37f
	and a			;e380
	ret nz			;e381
	ld a,(hl)			;e382   ; que hay
	and 0f0h		;e383
	cp 000h		;e385   ; nada?
	jr nz,taladra_farol		;e387
	ld a,(0f158h)		;e389   ; la direccion...
	or 0c0h		;e38c   ; ...con una C delante: el taladro, dibujado hacia ese lado
	jr taladra_escribe		;e38e   ; la casilla queda vacia al acabar el paso
taladra_farol:
	cp 090h		;e390   ; un farol?
	jr nz,taladra_azul		;e392
	push hl			;e394
	call puntos_20		;e395   ; doscientos puntos
	call suena_farol		;e398   ; su sonido
	call tiempo_lleno		;e39b   ; el tiempo, al maximo
	ld a,(0f15fh)		;e39e   ; uno menos
	and a			;e3a1   ; si ya no faltaba ninguno, ahi se queda
	jr z,farol_roto		;e3a2
	dec a			;e3a4
	ld (0f15fh),a		;e3a5   ; y ya faltan menos
farol_roto:
	ld a,041h		;e3a8   ; un aspa donde estaba el farol
	jr taladra_saca_casilla		;e3aa
taladra_azul:
	cp 010h		;e3ac   ; una bola azul?
	jr nz,taladra_amarilla		;e3ae
	push hl			;e3b0
	call puntos_1		;e3b1   ; diez puntos
	call tiempo_8		;e3b4   ; 8 de tiempo
	jr bola_rota		;e3b7
taladra_amarilla:
	cp 020h		;e3b9   ; una amarilla? Las rojas, las rocas y los bichos no se rompen
	ret nz			;e3bb
	push hl			;e3bc
	call puntos_5		;e3bd   ; cincuenta puntos
	call tiempo_32		;e3c0   ; 32 de tiempo
bola_rota:
	call suena_rompe		;e3c3   ; su sonido
	ld a,040h		;e3c6   ; la bola deshecha
taladra_saca_casilla:
	pop hl			;e3c8
taladra_escribe:
	ld (hl),a			;e3c9   ; lo que se ve en el sitio del golpe
	ld (0f15dh),hl		;e3ca   ; y donde ha sido
	ret			;e3cd
mueve_mariposa:		; La mariposa revolotea en las cuatro filas de encima de la ultima y borra lo que pisa
	ld hl,(0f160h)		;e3ce   ; donde esta
	ld a,001h		;e3d1   ; 01, recien vaciada
	ld (hl),a			;e3d3   ; deja su casilla vacia
	ld a,h			;e3d4   ; sin mariposa, la direccion apunta a la ROM y lo escrito se pierde
	and a			;e3d5
	ret z			;e3d6
	ld a,(0f142h)		;e3d7   ; la cuenta de 8 pasos
	bit 0,a		;e3da   ; un paso si y otro no...
	jr z,alas_cerradas		;e3dc
	ld a,082h		;e3de   ; ...a medio cerrar
	jr mariposa_dibujo		;e3e0
alas_cerradas:
	bit 1,a		;e3e2   ; uno de cada cuatro
	jr z,alas_abiertas		;e3e4
	ld a,083h		;e3e6   ; cerradas
	jr mariposa_dibujo		;e3e8
alas_abiertas:
	ld a,081h		;e3ea   ; y si no, abiertas
mariposa_dibujo:
	ld (0f162h),a		;e3ec   ; con el que se escribira
	ld a,(0f142h)		;e3ef   ; se mueve uno de cada 8 pasos
	and a			;e3f2
	jr nz,mariposa_filas		;e3f3
	push hl			;e3f5
	call azar		;e3f6   ; a donde, al azar
	pop hl			;e3f9
	ld de,00020h		;e3fa
	and 007h		;e3fd   ; un numero del 0 al 7
	jr z,mariposa_filas		;e3ff   ; 0: se queda
	cp 001h		;e401   ; 1: abajo
	jr nz,mariposa_arriba		;e403
	add hl,de			;e405   ; una fila abajo
	jr mariposa_filas		;e406
mariposa_arriba:
	cp 002h		;e408   ; 2: arriba
	jr nz,mariposa_izquierda		;e40a
	or a			;e40c
	sbc hl,de		;e40d   ; una fila arriba
	jr mariposa_filas		;e40f
mariposa_izquierda:
	dec hl			;e411   ; del 3 al 7: a la izquierda
	ld a,l			;e412
	and 01fh		;e413   ; ha salido por la izquierda?
	cp 01fh		;e415
	jr nz,mariposa_filas		;e417
	res 4,l		;e419   ; vuelve a entrar por la derecha
mariposa_filas:
	push hl			;e41b
	ld de,0f0a0h		;e41c   ; la fila 5
	or a			;e41f
	sbc hl,de		;e420   ; mas arriba no va
	pop hl			;e422
	jr c,mariposa_no_va		;e423
	push hl			;e425
	ld de,0f120h		;e426   ; la ultima fila
	or a			;e429
	sbc hl,de		;e42a   ; ni mas abajo
	pop hl			;e42c
	jr c,mariposa_llega		;e42d
mariposa_no_va:
	ld hl,(0f160h)		;e42f   ; se queda donde estaba
mariposa_llega:
	ld (0f160h),hl		;e432   ; su casilla nueva
	ld a,(0f162h)		;e435
	ld (hl),a			;e438   ; la escribe sin mirar que habia
	ret			;e439
surtidores:		; Las bocanadas de los dos surtidores, por turno: ocho pasos una y ocho la otra
	ld a,(0f163h)		;e43a   ; hay surtidores en esta pantalla?
	and a			;e43d
	ret z			;e43e
	ld a,(0f141h)		;e43f   ; la cuenta de 16 pasos
	bit 1,a		;e442   ; bocanada baja?
	jr z,bocanada_alta		;e444
	ld c,0a1h		;e446   ; si
	jr que_surtidor		;e448
bocanada_alta:
	bit 2,a		;e44a   ; o alta?
	jr z,sin_bocanada		;e44c
	ld c,0a2h		;e44e   ; si
	jr que_surtidor		;e450
sin_bocanada:
	ld c,001h		;e452   ; ni una ni otra: la casilla se vacia
que_surtidor:
	bit 3,a		;e454   ; a cual de los dos le toca
	ld a,c			;e456
	jr nz,surtidor_derecho		;e457
	ld (0f101h),a		;e459   ; encima del de la izquierda, columna 1
	ret			;e45c
surtidor_derecho:
	ld (0f10eh),a		;e45d   ; encima del de la derecha, columna 14
	ret			;e460
mueve_arania:		; La arania va por la fila de abajo detras del hombre y escupe hacia arriba
	ld hl,(0f164h)		;e461   ; donde esta
	ld de,00020h		;e464   ; una fila
	ld a,h			;e467   ; no hay
	and a			;e468
	ret z			;e469
	ld a,(0f140h)		;e46a   ; la cuenta de pasos
	bit 4,a		;e46d   ; 16 pasos se mueve y 16 escupe
	jr nz,arania_anda		;e46f
	bit 2,a		;e471   ; cuatro pasos si y cuatro no
	jr z,arania_limpia		;e473
	ld a,0b2h		;e475   ; lo que escupe
	jr arania_encima		;e477
arania_limpia:
	and 003h		;e479   ; uno de cada cuatro pasos no toca la casilla
	cp 003h		;e47b
	ret z			;e47d
	ld a,001h		;e47e   ; y los otros tres la vacia
arania_encima:
	or a			;e480
	sbc hl,de		;e481   ; la casilla de encima
	ld (hl),a			;e483   ; lo escupido o el hueco, sin mirar que habia. Si estaba el hombre, lo borra
	ret			;e484
arania_anda:
	and 007h		;e485   ; da un paso de cada 8
	ret nz			;e487
	ld (hl),001h		;e488   ; deja su casilla
	ld a,(0f159h)		;e48a   ; la columna del hombre
	and 00fh		;e48d
	ld c,a			;e48f
	ld a,l			;e490   ; y la de la arania
	and 00fh		;e491
	ld d,h			;e493   ; DE, donde esta ahora
	ld e,l			;e494
	cp c			;e495
	jr z,arania_choca		;e496   ; misma columna: quieta
	jr c,arania_derecha		;e498   ; el hombre esta a la derecha
	dec hl			;e49a   ; a la izquierda: dos menos y una mas
	dec hl			;e49b
arania_derecha:
	inc hl			;e49c   ; una a la derecha
arania_choca:
	ld a,(hl)			;e49d   ; que hay ahi
	cp 091h		;e49e   ; un farol?
	jr z,arania_espera		;e4a0
	cp 0b1h		;e4a2   ; u otra arania
	jr nz,arania_llega		;e4a4
arania_espera:
	ld h,d			;e4a6   ; no pasa: se queda
	ld l,e			;e4a7
arania_llega:
	ld (0f164h),hl		;e4a8   ; su casilla nueva
	ld (hl),0b1h		;e4ab   ; la escribe. A las bolas les pasa por encima
	ret			;e4ad
gasta_tiempo:		; Uno menos de tiempo, y la barra
	ld hl,0f166h		;e4ae
	ld a,(hl)			;e4b1   ; cuanto queda
	and a			;e4b2
	jr z,tiempo_baja		;e4b3   ; nada: no baja mas
	dec a			;e4b5   ; un paso menos
tiempo_baja:
	ld (hl),a			;e4b6
	jr barra_tiempo		;e4b7   ; y la barra
tiempo_8:		; Ocho pasos mas: una bola azul
	ld e,008h		;e4b9   ; ocho
	jr suma_tiempo		;e4bb
tiempo_32:		; Treinta y dos mas: una bola amarilla
	ld e,020h		;e4bd   ; treinta y dos
	jr suma_tiempo		;e4bf
tiempo_lleno:		; El tiempo al maximo, 255: un farol
	ld hl,0f166h		;e4c1
	ld a,0ffh		;e4c4   ; el maximo
	ld (hl),a			;e4c6
	jr barra_tiempo		;e4c7
suma_tiempo:
	ld hl,0f166h		;e4c9
	ld a,(hl)			;e4cc
	or a			;e4cd
	add a,e			;e4ce   ; mas los nuevos
	jr nc,tiempo_guarda		;e4cf
	ld a,0ffh		;e4d1   ; sin pasarse de 255
tiempo_guarda:
	ld (hl),a			;e4d3
barra_tiempo:		; Reparte el tiempo en 32 trozos de 8 como mucho, para la barra
	ld hl,0f180h		;e4d4   ; los 32 trozos
	ld e,a			;e4d7   ; E, lo que falta por repartir
barra_otro:
	ld a,e			;e4d8
	or a			;e4d9
	sub 008h		;e4da   ; caben 8?
	jr nc,barra_entero		;e4dc
	ld a,e			;e4de   ; no: el trozo es lo que queda
	ld e,000h		;e4df   ; y para los siguientes, nada
	jr barra_pone		;e4e1
barra_entero:
	ld e,a			;e4e3
	ld a,008h		;e4e4   ; un trozo entero
barra_pone:
	nop			;e4e6
	nop			;e4e7
	ld (hl),a			;e4e8   ; el trozo, de 0 a 8
	ld a,l			;e4e9
	and 01fh		;e4ea
	cp 01fh		;e4ec   ; era el ultimo?
	ret z			;e4ee
	inc hl			;e4ef
	jr barra_otro		;e4f0   ; el siguiente
hombre_quieto:		; Tras dibujarlo andando o girando, el hombre vuelve a su dibujo quieto
	ld a,(0f15ch)		;e4f2   ; como esta
	cp 071h		;e4f5   ; estaba girando a la derecha
	jr nz,quieto_vuelta_izquierda		;e4f7
	ld a,061h		;e4f9   ; ya mira a la derecha
	jr quieto_guarda		;e4fb
quieto_vuelta_izquierda:
	cp 072h		;e4fd   ; girando a la izquierda
	jr nz,quieto_anda_izquierda		;e4ff
	ld a,051h		;e501   ; ya mira a la izquierda
	jr quieto_guarda		;e503
quieto_anda_izquierda:
	cp 052h		;e505   ; andando a la izquierda
	jr nz,quieto_anda_derecha		;e507
	ld a,051h		;e509   ; parado
	jr quieto_guarda		;e50b
quieto_anda_derecha:
	cp 062h		;e50d   ; andando a la derecha
	ret nz			;e50f
	ld a,061h		;e510   ; parado
quieto_guarda:
	ld (0f15ch),a		;e512
	ret			;e515
guion_demo:		; Las teclas de la demostracion: parejas de direccion y disparo, desde 0xE9FF hacia atras
	ld hl,(0f168h)		;e516   ; por donde va
	ld a,l			;e519
	cp 060h		;e51a   ; ha gastado las 80 parejas?
	jr nc,guion_lee		;e51c
	ld l,0ffh		;e51e   ; si: otra vez desde 0xE9FF
	ld h,0e9h		;e520
guion_lee:
	ld a,(hl)			;e522   ; un byte
	ld (0f158h),a		;e523   ; la direccion
	dec hl			;e526
	ld a,(hl)			;e527   ; y otro
	ld (0f157h),a		;e528   ; el disparo
	dec hl			;e52b
	ld (0f168h),hl		;e52c   ; para el paso siguiente
	ret			;e52f
monta_cueva:		; Las pantallas 1, 2 y 3 de cada vuelta: bolas azules con una cueva en medio y cuatro faroles abajo
	call vacia_tablero		;e530   ; todo vacio
	ld de,00010h		;e533   ; de la columna 15 a la fila siguiente
	ld hl,0f020h		;e536   ; desde la segunda fila
	ld b,009h		;e539   ; nueve filas
	ld a,011h		;e53b   ; bolas azules
cueva_fila:
	push bc			;e53d
	ld b,010h		;e53e   ; dieciseis casillas
cueva_bola:
	ld (hl),a			;e540   ; una bola
	inc hl			;e541
	djnz cueva_bola		;e542
	pop bc			;e544
	add hl,de			;e545   ; la fila siguiente: saltos de 32
	djnz cueva_fila		;e546
	ld hl,0f120h		;e548   ; la fila de abajo
	ld a,091h		;e54b   ; un farol
	ld b,004h		;e54d   ; cuatro, uno de cada cinco columnas
cueva_farol:
	ld (hl),a			;e54f   ; en las columnas 0, 5, 10 y 15
	inc hl			;e550
	inc hl			;e551
	inc hl			;e552
	inc hl			;e553
	inc hl			;e554
	djnz cueva_farol		;e555
	ld de,00014h		;e557   ; de la columna 13 a la 2 de la fila siguiente
	ld hl,0f022h		;e55a   ; segunda fila, columna 2
	ld a,(0f16ah)		;e55d   ; cuantas filas: el BASIC pone 8, y una menos por cada vuelta, hasta 3
	ld b,a			;e560
	xor a			;e561   ; a cero
hueco_fila:
	push bc			;e562
	ld b,00ch		;e563   ; doce casillas
hueco_casilla:
	ld (hl),a			;e565   ; vaciada
	inc hl			;e566
	djnz hueco_casilla		;e567
	pop bc			;e569
	add hl,de			;e56a
	djnz hueco_fila		;e56b
	ld ix,0f140h		;e56d   ; las variables
	ld (ix+019h),047h		;e571   ; el hombre empieza en la fila 2, columna 7
	ld (ix+01ah),0f0h		;e575   ; 0xF047
	ret			;e579

; ----------------------------------------------------------------------
; DATOS hueco_10: un cero entre dos rutinas
;   0xe57a..0xe57b  (1 bytes)
DATA_hueco_10:
	defb 000h	; e57a

; ======================================================================
; CODIGO 0xe57b..0xe7f8  (637 bytes)
; ======================================================================


fila_alterna:		; Escribe A en ocho casillas, una si y otra no
	ld b,008h		;e57b   ; ocho
alterna_otra:
	ld (hl),a			;e57d
	inc hl			;e57e   ; se salta una
	inc hl			;e57f   ; y pone la otra
	djnz alterna_otra		;e580
	ret			;e582
monta_rocas:		; La pantalla 4 de cada vuelta: cuatro filas de rocas al tresbolillo, cuatro faroles y una fila de bolas arriba
	call vacia_tablero		;e583   ; todo vacio
	ld a,0d1h		;e586   ; una roca
	ld hl,0f020h		;e588   ; fila 1, columnas pares
	call fila_alterna		;e58b
	ld hl,0f061h		;e58e   ; fila 3, columnas impares
	call fila_alterna		;e591
	ld hl,0f0a0h		;e594   ; fila 5, pares
	call fila_alterna		;e597
	ld hl,0f0e1h		;e59a   ; fila 7, impares
	call fila_alterna		;e59d
	ld a,091h		;e5a0   ; un farol
	ld hl,0f061h		;e5a2   ; fila 3, columna 1, en vez de una roca
	ld (hl),a			;e5a5
	ld hl,0f06dh		;e5a6   ; fila 3, columna 13
	ld (hl),a			;e5a9
	ld hl,0f120h		;e5aa   ; fila de abajo, columna 0
	ld (hl),a			;e5ad
	ld hl,0f12fh		;e5ae   ; fila de abajo, columna 15
	ld (hl),a			;e5b1
	ld hl,0f000h		;e5b2   ; la fila de arriba
	ld a,011h		;e5b5   ; bolas azules
	ld b,010h		;e5b7   ; las dieciseis
rocas_bola:
	ld (hl),a			;e5b9
	inc hl			;e5ba
	djnz rocas_bola		;e5bb
	ld ix,0f140h		;e5bd
	ld (ix+019h),027h		;e5c1   ; el hombre, abajo, en la columna 7
	ld (ix+01ah),0f1h		;e5c5   ; 0xF127
	ld (ix+01bh),000h		;e5c9   ; sin salto a medias
	ld (ix+01ch),051h		;e5cd   ; mirando a la izquierda
	ld hl,(0f159h)		;e5d1   ; la casilla del hombre
	ld (hl),051h		;e5d4   ; y ya en su casilla
	ret			;e5d6
pinta_loseta:		; Escribe la loseta A en la direccion HL de la pantalla, y A pasa a la siguiente
	push af			;e5d7   ; WRTVRM no respeta A
	call 0004dh		;e5d8   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;e5db
	inc a			;e5dc   ; la siguiente
	ret			;e5dd
pinta_casilla:		; Un dibujo de 2 x 2 losetas seguidas: la primera, en 0xF16B; donde, en 0xF16C. Es la USR4
	ld de,0001fh		;e5de   ; a la fila de debajo
	ld hl,(0f16ch)		;e5e1   ; donde
	ld a,(0f16bh)		;e5e4   ; la primera loseta
	call pinta_loseta		;e5e7   ; arriba a la izquierda
	inc hl			;e5ea
	call pinta_loseta		;e5eb   ; arriba a la derecha
	add hl,de			;e5ee   ; en la fila de losetas de debajo
	call pinta_loseta		;e5ef   ; abajo a la izquierda
	inc hl			;e5f2
	call pinta_loseta		;e5f3   ; abajo a la derecha
	ret			;e5f6
donde_se_pinta:		; Pasa la casilla del repaso a su sitio en la pantalla
	ld de,00040h		;e5f7   ; el tablero empieza en la tercera fila de losetas
	ld hl,(0f154h)		;e5fa   ; la casilla
	ld a,h			;e5fd
	cp 0f0h		;e5fe   ; filas 0 a 7?
	jr z,pinta_tercio		;e600
	ld h,01ah		;e602   ; las dos de abajo, en el ultimo tercio
	jr pinta_dobla		;e604
pinta_tercio:
	bit 7,l		;e606   ; de la fila 4 a la 7?
	jr nz,pinta_tercio_2		;e608
	ld h,018h		;e60a   ; las cuatro primeras
	jr pinta_dobla		;e60c
pinta_tercio_2:
	ld h,019h		;e60e   ; las cuatro del medio
pinta_dobla:
	res 7,l		;e610   ; fuera lo que ya se ha contado
	rlc l		;e612   ; dos losetas por casilla, y dos filas por fila
	add hl,de			;e614
	ld (0f16ch),hl		;e615   ; ahi se pinta
	ret			;e618
que_dibujo:		; De lo que hay en la casilla a su primera loseta
	ld hl,(0f154h)		;e619   ; la casilla del repaso
	ld a,(hl)			;e61c   ; lo que hay
dibujo_de_a:		; La misma cuenta, con lo que venga en A
	cp 000h		;e61d
	jr nz,dib_01		;e61f
	ld a,000h		;e621   ; vacia: negra
	jr dibujo_salta		;e623
dib_01:
	cp 001h		;e625
	jr nz,dib_11		;e627
	ld a,000h		;e629   ; recien vaciada: negra
	jr dibujo_salta		;e62b
dib_11:
	cp 011h		;e62d
	jr nz,dib_12		;e62f
	ld a,004h		;e631   ; bola azul
	jr dibujo_salta		;e633
dib_12:
	cp 012h		;e635
	jr nz,dib_21		;e637
	ld a,008h		;e639   ; bola azul, aplastada
	jr dibujo_salta		;e63b
dib_21:
	cp 021h		;e63d
	jr nz,dib_22		;e63f
	ld a,00ch		;e641   ; bola amarilla
	jr dibujo_salta		;e643
dib_22:
	cp 022h		;e645
	jr nz,dib_31		;e647
	ld a,010h		;e649   ; amarilla, aplastada
	jr dibujo_salta		;e64b
dib_31:
	cp 031h		;e64d
	jr nz,dib_32		;e64f
	ld a,014h		;e651   ; bola roja
	jr dibujo_salta		;e653
dib_32:
	cp 032h		;e655
	jr nz,dib_40		;e657
	ld a,018h		;e659   ; roja, aplastada
	jr dibujo_salta		;e65b
dib_40:
	cp 040h		;e65d
	jr nz,dib_41		;e65f
	ld a,01ch		;e661   ; una bola que se deshace
	jr dibujo_salta		;e663
dib_41:
	cp 041h		;e665
	jr nz,dib_51		;e667
	ld a,020h		;e669   ; un farol que desaparece
	jr dibujo_salta		;e66b
dib_51:
	cp 051h		;e66d
	jr nz,dib_52		;e66f
	ld a,040h		;e671   ; el hombre, a la izquierda
	jr dibujo_salta		;e673
dib_52:
	cp 052h		;e675
	jr nz,dib_61		;e677
	ld a,044h		;e679   ; andando a la izquierda
	jr dibujo_salta		;e67b
dib_61:
	cp 061h		;e67d
	jr nz,dib_62		;e67f
	ld a,048h		;e681   ; a la derecha
	jr dibujo_salta		;e683
dib_62:
	cp 062h		;e685
	jr nz,dib_71		;e687
	ld a,04ch		;e689   ; andando a la derecha
	jr dibujo_salta		;e68b
dib_71:
	cp 071h		;e68d
	jr nz,dib_72		;e68f
	ld a,050h		;e691   ; dandose la vuelta
dibujo_salta:		; Otro trampolin hasta 0xE70F
	jr dibujo_guarda		;e693
dib_72:
	cp 072h		;e695
	jr nz,dib_81		;e697
	ld a,050h		;e699   ; el mismo dibujo hacia el otro lado
	jr dibujo_guarda		;e69b
dib_81:
	cp 081h		;e69d
	jr nz,dib_82		;e69f
	ld a,034h		;e6a1   ; la mariposa, alas abiertas
	jr dibujo_guarda		;e6a3
dib_82:
	cp 082h		;e6a5
	jr nz,dib_83		;e6a7
	ld a,038h		;e6a9   ; a medio cerrar
	jr dibujo_guarda		;e6ab
dib_83:
	cp 083h		;e6ad
	jr nz,dib_91		;e6af
	ld a,03ch		;e6b1   ; cerradas
	jr dibujo_guarda		;e6b3
dib_91:
	cp 091h		;e6b5
	jr nz,dib_D1		;e6b7
	ld a,024h		;e6b9   ; el farol
	jr dibujo_guarda		;e6bb
dib_D1:
	cp 0d1h		;e6bd
	jr nz,dib_A1		;e6bf
	ld a,028h		;e6c1   ; la roca
	jr dibujo_guarda		;e6c3
dib_A1:
	cp 0a1h		;e6c5
	jr nz,dib_A2		;e6c7
	ld a,058h		;e6c9   ; la bocanada baja
	jr dibujo_guarda		;e6cb
dib_A2:
	cp 0a2h		;e6cd
	jr nz,dib_A3		;e6cf
	ld a,05ch		;e6d1   ; la alta
	jr dibujo_guarda		;e6d3
dib_A3:
	cp 0a3h		;e6d5
	jr nz,dib_B1		;e6d7
	ld a,054h		;e6d9   ; el surtidor
	jr dibujo_guarda		;e6db
dib_B1:
	cp 0b1h		;e6dd
	jr nz,dib_B2		;e6df
	ld a,02ch		;e6e1   ; la arania
	jr dibujo_guarda		;e6e3
dib_B2:
	cp 0b2h		;e6e5
	jr nz,dib_C1		;e6e7
	ld a,030h		;e6e9   ; lo que escupe
	jr dibujo_guarda		;e6eb
dib_C1:
	cp 0c1h		;e6ed
	jr nz,dib_C3		;e6ef
	ld a,0aeh		;e6f1   ; el taladro hacia arriba
	jr dibujo_guarda		;e6f3
dib_C3:
	cp 0c3h		;e6f5
	jr nz,dib_C5		;e6f7
	ld a,0b2h		;e6f9   ; hacia la derecha
	jr dibujo_guarda		;e6fb
dib_C5:
	cp 0c5h		;e6fd
	jr nz,dib_C7		;e6ff
	ld a,0b6h		;e701   ; hacia abajo
	jr dibujo_guarda		;e703
dib_C7:
	cp 0c7h		;e705
	jr nz,dib_nada		;e707
	ld a,0bah		;e709   ; hacia la izquierda
	jr dibujo_guarda		;e70b
dib_nada:
	ld a,000h		;e70d   ; lo que no este en la lista, negro
dibujo_guarda:
	ld (0f16bh),a		;e70f   ; la primera loseta
	ret			;e712
pinta_tablero:		; Las 160 casillas, una a una, de la ultima a la primera. Es la USR1
	ld hl,0f130h		;e713   ; detras de la ultima
	ld (0f154h),hl		;e716
pinta_otra:
	call casilla_anterior		;e719
	and a			;e71c
	ret nz			;e71d   ; ya estan todas
	call que_dibujo		;e71e   ; que se pinta
	call donde_se_pinta		;e721   ; donde
	call pinta_casilla		;e724   ; las cuatro losetas
	jr pinta_otra		;e727   ; y la siguiente
pinta_barra:		; La barra del tiempo, en la segunda fila de la pantalla
	ld de,0f180h		;e729   ; los 32 trozos
	ld hl,01820h		;e72c   ; fila 1, columna 0
	ld b,020h		;e72f   ; treinta y dos
barra_loseta:
	ld a,(de)			;e731
	or 0a0h		;e732   ; de la loseta A0, vacia, a la A8, llena
	call 0004dh		;e734   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;e737
	inc hl			;e738
	djnz barra_loseta		;e739
	ret			;e73b
pinta_puntos:		; Los puntos. Es la USR5
	ld hl,01813h		;e73c   ; fila 0, columna 19
	jr pinta_cifras		;e73f
pinta_record:
	ld hl,01806h		;e741   ; fila 0, columna 6
pinta_cifras:
	ld de,0f14ah		;e744   ; las seis cifras
	ld b,006h		;e747   ; seis
cifra_otra:
	ld a,(de)			;e749
	or 060h		;e74a   ; de la loseta 60, el 0, a la 69, el 9
	call 0004dh		;e74c   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;e74f
	inc hl			;e750
	djnz cifra_otra		;e751
	ret			;e753
mira_record:		; Si los puntos pasan del record, son el record; y lo pinta. Es la USR6
	ld hl,(0f148h)		;e754   ; los puntos
	ld de,(0f170h)		;e757   ; el record
	push hl			;e75b
	or a			;e75c
	sbc hl,de		;e75d   ; cual es mayor?
	pop hl			;e75f
	jr c,no_es_record		;e760
	ld (0f170h),hl		;e762   ; record nuevo
	jr record_pinta		;e765   ; a pintarlo
no_es_record:
	ex de,hl			;e767   ; el de antes
record_pinta:
	ld (0f148h),hl		;e768   ; para sacar las cifras lo deja donde los puntos: el BASIC los pone luego a 0
	call puntos_0		;e76b   ; saca las cifras del record
	call pinta_record		;e76e   ; y las pinta
	ret			;e771
mira_choque:		; Si en la casilla del hombre ya no esta el, ha muerto. Cualquier cosa vale, hasta una casilla vacia
	ld hl,(0f159h)		;e772   ; donde esta
	ld a,(hl)			;e775   ; que hay ahora
	ld (0f17eh),a		;e776   ; para el parpadeo de despues
	and 0f0h		;e779
	cp 050h		;e77b   ; sigue ahi, mirando a la izquierda
	ret z			;e77d
	cp 060h		;e77e   ; a la derecha
	ret z			;e780
	cp 070h		;e781   ; o dandose la vuelta
	ret z			;e783
	ld a,001h		;e784   ; 1: ha muerto
	ld (0f17fh),a		;e786   ; lo mira el BASIC en la linea 450
	ret			;e789
mira_tiempo:		; Si el primer trozo de la barra esta a 0, se acabo el tiempo
	ld a,(0f180h)		;e78a   ; el primer trozo
	and a			;e78d
	ret nz			;e78e
	ld a,002h		;e78f   ; 2: sin tiempo
	ld (0f17fh),a		;e791   ; lo mismo
	ret			;e794
mira_faroles:		; Si no falta ningun farol, pantalla acabada
	ld a,(0f15fh)		;e795   ; los que faltan: el BASIC pone 3, aunque en la pantalla hay 4
	and a			;e798
	ret nz			;e799
	ld a,003h		;e79a   ; 3: acabada
	ld (0f17fh),a		;e79c   ; lo mismo
	ret			;e79f
pantalla_sin_sumar:		; Pondria el numero de pantalla sin sumar. No la llama nadie
	ld e,000h		;e7a0   ; cero
	jr pantalla_suma		;e7a2
otra_pantalla:		; Suma uno al numero de pantalla y lo pinta. Es la USR7
	ld e,001h		;e7a4   ; una mas
pantalla_suma:
	ld a,(0f150h)		;e7a6   ; el numero de pantalla
	or a			;e7a9
	add a,e			;e7aa
	ld (0f150h),a		;e7ab   ; guardado
	call cifras_pantalla		;e7ae   ; sus dos cifras
	ld hl,0181dh		;e7b1   ; fila 0, columna 29
	ld de,0f151h		;e7b4
	ld b,002h		;e7b7
pantalla_cifra:
	ld a,(de)			;e7b9
	or 060h		;e7ba   ; de la loseta 60 a la 69
	call 0004dh		;e7bc   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;e7bf
	inc hl			;e7c0
	djnz pantalla_cifra		;e7c1
	ret			;e7c3
espera_larga:		; Una pausa de 65.025 vueltas. No la llama nadie
	ld b,0ffh		;e7c4   ; 255 vueltas de...
espera_larga_1:
	push bc			;e7c6
	ld b,0ffh		;e7c7   ; ...255 vueltas
espera_larga_2:
	and a			;e7c9
	djnz espera_larga_2		;e7ca
	pop bc			;e7cc
	djnz espera_larga_1		;e7cd
	ret			;e7cf
parpadea:		; Pinta el dibujo de A en la casilla del hombre y espera un poco
	call dibujo_de_a		;e7d0   ; su primera loseta
	call pinta_casilla		;e7d3   ; en la pantalla
	ld b,0ffh		;e7d6   ; una pausa corta
parpadea_espera:
	and a			;e7d8
	djnz parpadea_espera		;e7d9
	ret			;e7db
muerte:		; El hombre y lo que lo ha matado, uno encima de otro, 255 veces
	ld hl,(0f159h)		;e7dc   ; la casilla del hombre
	ld (0f154h),hl		;e7df
	call donde_se_pinta		;e7e2   ; en que parte de la pantalla
	ld b,0ffh		;e7e5   ; 255 veces
muerte_otra:
	push bc			;e7e7
	ld a,(0f15ch)		;e7e8   ; el hombre
	call parpadea		;e7eb
	ld a,(0f17eh)		;e7ee   ; y lo que habia en su casilla
	call parpadea		;e7f1
	pop bc			;e7f4
	djnz muerte_otra		;e7f5
	ret			;e7f7

; ----------------------------------------------------------------------
; DATOS hueco_11: ocho ceros entre dos rutinas
;   0xe7f8..0xe800  (8 bytes)
DATA_hueco_11:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; e7f8  ........

; ======================================================================
; CODIGO 0xe800..0xe89a  (154 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; UN PASO DE LA PARTIDA. El BASIC la llama una y otra vez (linea 450) hasta que 0xF17F deja de ser 0.
; ----------------------------------------------------------------------
paso:		; Todo lo que se mueve en un paso, en este orden. Es la USR8
	call mueve_mariposa		;e800   ; la mariposa
	call surtidores		;e803   ; los surtidores
	call mueve_arania		;e806   ; la arania
	call gasta_tiempo		;e809   ; un paso menos de tiempo
	call cuenta_paso		;e80c   ; la cuenta de pasos
	call mueve_bolas		;e80f   ; las bolas
	call mira_choque		;e812   ; algo ha caido encima del hombre?
	ld a,(0f17fh)		;e815   ; si ha muerto...
	and a			;e818
	jr nz,paso_tablero		;e819   ; ...ya no se mueve
	ld a,(0f156h)		;e81b   ; es la demostracion?
	cp 0ffh		;e81e
	jr nz,lee_teclas		;e820
	call guion_demo		;e822   ; entonces, las teclas del guion
	jr paso_hombre		;e825   ; y las obedece igual que las del teclado
lee_teclas:
	call 000d5h		;e827   ; BIOS GTSTCK - Returns the joystick status | GTSTCK con A = 0: las flechas del teclado
	ld (0f158h),a		;e82a   ; la direccion: 0 ninguna, 1 arriba, y en el sentido del reloj hasta 8
	ld a,(0f156h)		;e82d
	call 000d8h		;e830   ; BIOS GTTRIG - Returns current trigger status | GTTRIG con A = 0: la barra de espacio
	ld (0f157h),a		;e833   ; FF si esta apretada
paso_hombre:
	call mueve_hombre		;e836   ; salta, cae o anda
	ld a,(0f157h)		;e839   ; con el disparo apretado...
	and a			;e83c
	jr z,paso_suena		;e83d
	call taladra		;e83f   ; ...taladra
	jr paso_pinta		;e842
paso_suena:
	ld a,(0f158h)		;e844
	cp 003h		;e847   ; a la derecha
	jr z,paso_anda		;e849
	cp 007h		;e84b   ; o a la izquierda
	jr nz,paso_pinta		;e84d
paso_anda:
	call suena_paso		;e84f   ; suenan los pasos, ande o no
paso_pinta:
	ld a,(0f15ch)		;e852   ; como se dibuja el hombre
	ld hl,(0f159h)		;e855   ; la casilla del hombre
	ld (hl),a			;e858   ; el hombre, en su casilla
	call pinta_barra		;e859   ; la barra del tiempo
	call pinta_puntos		;e85c   ; los puntos
	call mira_tiempo		;e85f   ; queda tiempo?
	call mira_faroles		;e862   ; quedan faroles?
paso_tablero:
	call pinta_tablero		;e865   ; el tablero entero
paso_acaba:
	ld a,(0f17fh)		;e868   ; ha pasado algo?
	and a			;e86b
	jr z,paso_espera		;e86c
	cp 003h		;e86e   ; pantalla acabada: el BASIC se encarga
	ret z			;e870
	call suena_muerte		;e871   ; ha muerto, o no le queda tiempo
	call muerte		;e874   ; el parpadeo
	ret			;e877
paso_espera:
	ld b,004h		;e878   ; lo que marca la velocidad del juego: cuatro veces 255 vueltas
espera_otra:
	push bc			;e87a
	ld b,0ffh		;e87b
espera_vuelta:
	and a			;e87d
	djnz espera_vuelta		;e87e
	pop bc			;e880
	djnz espera_otra		;e881
	call hombre_quieto		;e883   ; el hombre, parado
	call pinta_tablero		;e886   ; y otra vez el tablero entero: cada paso son dos imagenes
	ld hl,(0f15dh)		;e889   ; donde ha dado el taladro
	ld a,l			;e88c
	cp 010h		;e88d   ; 0xF110: en ningun sitio
	jr z,al_cartel		;e88f
	xor a			;e891
	ld (hl),a			;e892   ; la casilla se vacia, pero sin pintarla: el taladro se ve hasta el paso siguiente
	ld a,010h		;e893   ; ya no hay taladro
	ld (0f15dh),a		;e895   ; no hay taladro que quitar
al_cartel:
	jr $+23		;e898   ; en la demostracion, el cartel

; ----------------------------------------------------------------------
; DATOS hueco_12: seis ceros entre dos rutinas
;   0xe89a..0xe8a0  (6 bytes)
DATA_hueco_12:
	defb 000h,000h,000h,000h,000h,000h	; e89a

; ======================================================================
; CODIGO 0xe8a0..0xe8c6  (38 bytes)
; ======================================================================


copia_del_taladro:		; Las mismas instrucciones que 0xE889-0xE897, sin nadie que las llame. Detras iria el cartel
	ld hl,(0f15dh)		;e8a0   ; lo mismo que 0xE889
	ld a,l			;e8a3
	cp 010h		;e8a4
	jr z,cartel_demo		;e8a6
	xor a			;e8a8
	ld (hl),a			;e8a9
	ld a,010h		;e8aa
	ld (0f15dh),a		;e8ac   ; lo mismo que 0xE895
cartel_demo:		; En la demostracion escribe PUSH SPACE KEY encima del tablero
	ld a,(0f156h)		;e8af   ; es la demostracion?
	cp 0ffh		;e8b2
	ret nz			;e8b4   ; no
	ld b,010h		;e8b5   ; dieciseis losetas
	ld hl,01897h		;e8b7   ; fila 4, columna 23, y hacia la izquierda
	ld a,0f6h		;e8ba   ; las que dibujo el BASIC en la linea 360
cartel_loseta:
	push af			;e8bc
	call 0004dh		;e8bd   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;e8c0
	dec hl			;e8c1
	dec a			;e8c2   ; las losetas, de la F6 a la E7
	djnz cartel_loseta		;e8c3
	ret			;e8c5

; ----------------------------------------------------------------------
; DATOS resto_1: E7, CD 3C E7, CD 54 E7: el final de una rutina borrada que
;   llamaba a 0xE73C y a 0xE754. Aqui no llega nadie
;   0xe8c6..0xe8ce  (8 bytes)
DATA_resto_1:
	defb 0e7h,0cdh,03ch,0e7h,0cdh,054h,0e7h,0ffh	; e8c6  ..<..T..

; ----------------------------------------------------------------------
; DATOS resto_2: FF hasta donde llegaba
;   0xe8ce..0xe8d4  (6 bytes)
DATA_resto_2:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; e8ce

; ----------------------------------------------------------------------
; DATOS hueco_13: ceros hasta los sonidos
;   0xe8d4..0xe900  (44 bytes)
DATA_hueco_13:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e8d4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e8e4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e8f4  ............

; ----------------------------------------------------------------------
; DATOS son_rueda: una bola que rueda
;   0xe900..0xe910  (16 bytes)

; ----------------------------------------------------------------------
; LOS SEIS SONIDOS. Trece bytes para los registros del PSG, del 13 al 1; los tres que sobran hasta 16, a cero.
; El orden: forma del volumen (13), su velocidad (12 y 11), volumenes de C, B y A (10, 9 y 8; 0x10 = el que marca la forma),
; canales abiertos (7), ruido (6), y las notas de C, B y A (5 a 1; falta el 0, que nadie escribe).
; No importa que falte: los seis llevan el volumen de A a 0, y las notas 0 y 1 son del canal A.
; ----------------------------------------------------------------------
DATA_son_rueda:
	defb 000h,004h,000h,010h,000h,000h,039h,000h,002h,000h,000h,000h,000h,000h,000h,000h	; e900  ......9.........

; ----------------------------------------------------------------------
; DATOS son_rompe: una bola rota
;   0xe910..0xe920  (16 bytes)
DATA_son_rompe:
	defb 000h,008h,000h,010h,000h,000h,01bh,000h,003h,050h,000h,000h,000h,000h,000h,000h	; e910  .........P......

; ----------------------------------------------------------------------
; DATOS son_farol: un farol cogido
;   0xe920..0xe930  (16 bytes)
DATA_son_farol:
	defb 00eh,001h,001h,010h,010h,000h,039h,000h,000h,016h,000h,013h,000h,000h,000h,000h	; e920  ......9.........

; ----------------------------------------------------------------------
; DATOS son_salto: un salto
;   0xe930..0xe940  (16 bytes)
DATA_son_salto:
	defb 004h,005h,000h,010h,010h,000h,039h,000h,000h,019h,000h,014h,000h,000h,000h,000h	; e930  ......9.........

; ----------------------------------------------------------------------
; DATOS son_muerte: el final del hombre
;   0xe940..0xe950  (16 bytes)
DATA_son_muerte:
	defb 000h,0ffh,000h,010h,010h,000h,009h,000h,00dh,000h,00fh,000h,000h,000h,000h,000h	; e940  ................

; ----------------------------------------------------------------------
; DATOS son_paso: los pasos
;   0xe950..0xe960  (16 bytes)
DATA_son_paso:
	defb 000h,009h,000h,010h,010h,000h,039h,000h,000h,016h,000h,013h,000h,000h,000h,000h	; e950  ......9.........

; ----------------------------------------------------------------------
; DATOS guion: LA DEMOSTRACION: 80 parejas (disparo, direccion) que se leen de
;   la ultima a la primera
;   0xe960..0xea00  (160 bytes)
DATA_guion:
	defb 001h,001h,001h,003h,001h,003h,001h,003h,001h,001h,001h,003h,001h,003h,001h,001h	; e960  ................
	defb 000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,003h	; e970  ................
	defb 001h,001h,001h,003h,001h,003h,001h,003h,000h,000h,000h,000h,000h,000h,000h,002h	; e980  ................
	defb 001h,001h,001h,003h,001h,001h,001h,003h,000h,001h,000h,000h,000h,000h,000h,003h	; e990  ................
	defb 001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h	; e9a0  ................
	defb 001h,007h,001h,007h,001h,007h,001h,007h,001h,001h,001h,001h,001h,001h,001h,001h	; e9b0  ................
	defb 001h,007h,001h,007h,001h,007h,001h,005h,001h,007h,000h,000h,000h,000h,000h,008h	; e9c0  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,007h,001h,007h,001h,007h,001h,007h	; e9d0  ................
	defb 001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h,001h,007h	; e9e0  ................
	defb 001h,000h,000h,007h,000h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e9f0  ................

; ----------------------------------------------------------------------
; DATOS col_farol_roto: losetas 20-23: el aspa que deja un farol
;   0xea00..0xea20  (32 bytes)

; ----------------------------------------------------------------------
; LOS COLORES de las losetas 20 a BF. Son la continuacion de los de 0xE900, que DATA-2 ya ha pisado.
; Los lee una vez la rutina de 0xEF00, antes de cargar DATA-2; despues no los usa nadie.
; ----------------------------------------------------------------------
DATA_col_farol_roto:
	defb 071h,071h,071h,071h,071h,071h,017h,017h	; ea00  qqqqqq..
	defb 071h,071h,071h,071h,071h,071h,071h,071h	; ea08  qqqqqqqq
	defb 017h,071h,071h,071h,071h,071h,071h,001h	; ea10  .qqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,001h	; ea18  qqqqqqq.

; ----------------------------------------------------------------------
; DATOS col_farol: losetas 24-27: el farol
;   0xea20..0xea40  (32 bytes)
DATA_col_farol:
	defb 0b1h,0b1h,051h,0f1h,051h,051h,053h,031h	; ea20  ..Q.QQS1
	defb 0a1h,001h,041h,0f1h,041h,041h,031h,031h	; ea28  ..A.AA11
	defb 053h,051h,051h,0f1h,0d1h,0b1h,0b1h,001h	; ea30  SQQ.....
	defb 031h,041h,041h,0f1h,0d1h,001h,0a1h,001h	; ea38  1AA.....

; ----------------------------------------------------------------------
; DATOS col_roca: losetas 28-2B: la roca
;   0xea40..0xea60  (32 bytes)
DATA_col_roca:
	defb 031h,0c1h,0c1h,096h,069h,069h,069h,069h	; ea40  1...iiii
	defb 031h,031h,0c1h,091h,091h,091h,091h,091h	; ea48  11......
	defb 016h,061h,061h,061h,001h,001h,001h,001h	; ea50  .aaa....
	defb 091h,061h,061h,061h,001h,001h,001h,001h	; ea58  .aaa....

; ----------------------------------------------------------------------
; DATOS col_arania: losetas 2C-2F: la arania
;   0xea60..0xea80  (32 bytes)
DATA_col_arania:
	defb 081h,081h,081h,081h,081h,081h,081h,081h	; ea60  ........
	defb 081h,081h,081h,081h,081h,081h,081h,081h	; ea68  ........
	defb 081h,081h,081h,081h,081h,081h,081h,001h	; ea70  ........
	defb 081h,081h,081h,081h,081h,081h,081h,001h	; ea78  ........

; ----------------------------------------------------------------------
; DATOS col_escupe: losetas 30-33: lo que escupe
;   0xea80..0xeaa0  (32 bytes)
DATA_col_escupe:
	defb 091h,091h,081h,081h,081h,081h,081h,081h	; ea80  ........
	defb 081h,081h,091h,091h,081h,081h,081h,081h	; ea88  ........
	defb 081h,061h,061h,061h,061h,001h,001h,001h	; ea90  .aaaa...
	defb 081h,081h,061h,061h,061h,081h,081h,081h	; ea98  ..aaa...

; ----------------------------------------------------------------------
; DATOS col_mariposa_1: losetas 34-37: la mariposa, alas abiertas
;   0xeaa0..0xeac0  (32 bytes)
DATA_col_mariposa_1:
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eaa0  aaa.....
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eaa8  aaa.....
	defb 041h,071h,001h,041h,0f1h,071h,071h,071h	; eab0  Aq.A.qqq
	defb 041h,071h,001h,041h,0f1h,071h,071h,071h	; eab8  Aq.A.qqq

; ----------------------------------------------------------------------
; DATOS col_mariposa_2: losetas 38-3B: a medio cerrar
;   0xeac0..0xeae0  (32 bytes)
DATA_col_mariposa_2:
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eac0  aaa.....
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eac8  aaa.....
	defb 041h,071h,001h,041h,0f1h,071h,071h,071h	; ead0  Aq.A.qqq
	defb 041h,071h,001h,041h,0f1h,071h,071h,071h	; ead8  Aq.A.qqq

; ----------------------------------------------------------------------
; DATOS col_mariposa_3: losetas 3C-3F: cerradas
;   0xeae0..0xeb00  (32 bytes)
DATA_col_mariposa_3:
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eae0  aaa.....
	defb 061h,061h,061h,0f1h,0f1h,0f1h,0f1h,0f1h	; eae8  aaa.....
	defb 041h,071h,001h,041h,0f1h,071h,0f1h,071h	; eaf0  Aq.A.q.q
	defb 041h,071h,001h,041h,0f1h,071h,0f1h,071h	; eaf8  Aq.A.q.q

; ----------------------------------------------------------------------
; DATOS col_hombre_izq: losetas 40-43: el hombre, a la izquierda
;   0xeb00..0xeb20  (32 bytes)
DATA_col_hombre_izq:
	defb 0c1h,0c1h,0fch,0f1h,0f1h,0f1h,0f1h,015h	; eb00  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,051h	; eb08  .......Q
	defb 051h,051h,051h,051h,051h,0b1h,081h,081h	; eb10  QQQQQ...
	defb 051h,051h,051h,051h,051h,0b1h,081h,081h	; eb18  QQQQQ...

; ----------------------------------------------------------------------
; DATOS col_hombre_izq_2: losetas 44-47: andando a la izquierda
;   0xeb20..0xeb40  (32 bytes)
DATA_col_hombre_izq_2:
	defb 001h,0c1h,0c1h,0fch,0f1h,0f1h,0f1h,0f1h	; eb20  ........
	defb 001h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; eb28  ........
	defb 051h,051h,051h,051h,081h,081h,001h,001h	; eb30  QQQQ....
	defb 051h,051h,051h,051h,081h,081h,001h,001h	; eb38  QQQQ....

; ----------------------------------------------------------------------
; DATOS col_hombre_der: losetas 48-4B: a la derecha
;   0xeb40..0xeb60  (32 bytes)
DATA_col_hombre_der:
	defb 0c1h,0c1h,01ch,01ch,0c1h,0c1h,01ch,051h	; eb40  .......Q
	defb 0c1h,0c1h,0fch,0f1h,0f1h,0f1h,0f1h,051h	; eb48  .......Q
	defb 051h,051h,051h,051h,051h,0b1h,081h,081h	; eb50  QQQQQ...
	defb 051h,051h,051h,051h,051h,0b1h,081h,081h	; eb58  QQQQQ...

; ----------------------------------------------------------------------
; DATOS col_hombre_der_2: losetas 4C-4F: andando a la derecha
;   0xeb60..0xeb80  (32 bytes)
DATA_col_hombre_der_2:
	defb 001h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; eb60  ........
	defb 001h,0c1h,0c1h,0fch,0f1h,0f1h,0f1h,0f1h	; eb68  ........
	defb 051h,051h,051h,051h,081h,081h,081h,001h	; eb70  QQQQ....
	defb 051h,051h,051h,051h,081h,081h,001h,001h	; eb78  QQQQ....

; ----------------------------------------------------------------------
; DATOS col_hombre_vuelta: losetas 50-53: dandose la vuelta
;   0xeb80..0xeba0  (32 bytes)
DATA_col_hombre_vuelta:
	defb 0c1h,0c1h,0f1h,0f1h,0f1h,0f1h,0f1h,051h	; eb80  .......Q
	defb 0c1h,0c1h,0f1h,0f1h,0f1h,0f1h,0f1h,051h	; eb88  .......Q
	defb 051h,051h,051h,051h,051h,0b1h,081h,081h	; eb90  QQQQQ...
	defb 051h,051h,051h,051h,051h,081h,081h,001h	; eb98  QQQQQ...

; ----------------------------------------------------------------------
; DATOS col_surtidor: losetas 54-57: el surtidor
;   0xeba0..0xebc0  (32 bytes)
DATA_col_surtidor:
	defb 021h,021h,021h,021h,021h,031h,031h,031h	; eba0  !!!!!111
	defb 021h,021h,021h,021h,031h,031h,031h,031h	; eba8  !!!!1111
	defb 031h,031h,031h,0c1h,0c1h,0c1h,0c1h,0c1h	; ebb0  111.....
	defb 031h,031h,031h,0c1h,0c1h,0c1h,0c1h,001h	; ebb8  111.....

; ----------------------------------------------------------------------
; DATOS col_bocanada_1: losetas 58-5B: la bocanada baja
;   0xebc0..0xebe0  (32 bytes)
DATA_col_bocanada_1:
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; ebc0  ........
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; ebc8  ........
	defb 001h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebd0  ........
	defb 001h,0a1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebd8  ........

; ----------------------------------------------------------------------
; DATOS col_bocanada_2: losetas 5C-5F: la alta
;   0xebe0..0xec00  (32 bytes)
DATA_col_bocanada_2:
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebe0  ........
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebe8  ........
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebf0  ........
	defb 0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h,0b1h	; ebf8  ........

; ----------------------------------------------------------------------
; DATOS col_cifras: losetas 60-69: las cifras, del 0 al 9
;   0xec00..0xec50  (80 bytes)
DATA_col_cifras:
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec00  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec08  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec10  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec18  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec20  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec28  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec30  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec38  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec40  ........
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,00ah	; ec48  ........

; ----------------------------------------------------------------------
; DATOS col_marco: loseta 6A: el marco, liso
;   0xec50..0xec58  (8 bytes)
DATA_col_marco:
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; ec50  ........

; ----------------------------------------------------------------------
; DATOS col_sobra_0: loseta 6B: no se escribe
;   0xec58..0xec60  (8 bytes)
DATA_col_sobra_0:
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; ec58  ........

; ----------------------------------------------------------------------
; DATOS col_high: losetas 6C-6F: HIGH
;   0xec60..0xec80  (32 bytes)
DATA_col_high:
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,00ah	; ec60  jjjjjjj.
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,00ah	; ec68  jjjjjjj.
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,00ah	; ec70  jjjjjjj.
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,00ah	; ec78  jjjjjjj.

; ----------------------------------------------------------------------
; DATOS col_score: losetas 70-74: SCORE
;   0xec80..0xeca8  (40 bytes)
DATA_col_score:
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,00ah	; ec80  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,00ah	; ec88  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,00ah	; ec90  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,00ah	; ec98  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; eca0  ........

; ----------------------------------------------------------------------
; DATOS col_s: loseta 75: la S del numero de pantalla
;   0xeca8..0xecb0  (8 bytes)
DATA_col_s:
	defb 0cah,0cah,0cah,0cah,0cah,0cah,0cah,00ah	; eca8  ........

; ----------------------------------------------------------------------
; DATOS col_sobra_5: losetas 76-77: no se escriben
;   0xecb0..0xecc0  (16 bytes)
DATA_col_sobra_5:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ecb0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ecb8  ........

; ----------------------------------------------------------------------
; DATOS col_ponyca: losetas 78-83: el emblema de Ponyca, 6 x 2
;   0xecc0..0xed20  (96 bytes)
DATA_col_ponyca:
	defb 00ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ecc0  .jjjjjjj
	defb 00ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ecc8  .jjjjjjj
	defb 00ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ecd0  .jjjjjjj
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ecd8  jjjjjjjj
	defb 00ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ece0  .jjjjjjj
	defb 00ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; ece8  .jjjjjjj
	defb 06ah,06ah,00ah,01ah,01ah,01ah,01ah,01ah	; ecf0  jj......
	defb 06ah,06ah,00ah,01ah,01ah,01ah,01ah,01ah	; ecf8  jj......
	defb 06ah,06ah,01ah,01ah,01ah,01ah,01ah,01ah	; ed00  jj......
	defb 06ah,06ah,06ah,01ah,01ah,01ah,01ah,01ah	; ed08  jjj.....
	defb 06ah,06ah,01ah,01ah,01ah,01ah,01ah,01ah	; ed10  jj......
	defb 06ah,06ah,00ah,01ah,01ah,01ah,01ah,01ah	; ed18  jj......

; ----------------------------------------------------------------------
; DATOS col_dizzy_1: losetas 84-90: DIZZY BALL, la fila de arriba
;   0xed20..0xed88  (104 bytes)
DATA_col_dizzy_1:
	defb 0cdh,06dh,061h,061h,016h,081h,081h,091h	; ed20  .maa....
	defb 0cdh,0cdh,061h,061h,016h,018h,081h,091h	; ed28  ..aa....
	defb 0cdh,06dh,061h,061h,016h,081h,081h,091h	; ed30  .maa....
	defb 0cdh,0cdh,061h,061h,016h,081h,081h,091h	; ed38  ..aa....
	defb 0dah,0dah,061h,061h,061h,081h,081h,091h	; ed40  ..aaa...
	defb 0dah,0dah,061h,061h,061h,081h,081h,091h	; ed48  ..aaa...
	defb 0dah,0dah,061h,061h,061h,08fh,08fh,09fh	; ed50  ..aaa...
	defb 0dah,0dah,061h,061h,061h,081h,081h,091h	; ed58  ..aaa...
	defb 0cdh,06dh,061h,061h,016h,081h,081h,091h	; ed60  .maa....
	defb 0cdh,0cdh,061h,061h,016h,018h,081h,091h	; ed68  ..aa....
	defb 0cdh,06dh,061h,061h,016h,081h,081h,091h	; ed70  .maa....
	defb 0cdh,0cdh,061h,061h,016h,081h,081h,091h	; ed78  ..aa....
	defb 0dah,0dah,061h,061h,061h,081h,081h,091h	; ed80  ..aaa...

; ----------------------------------------------------------------------
; DATOS col_sobra: loseta 91: una loseta que no se escribe
;   0xed88..0xed90  (8 bytes)
DATA_col_sobra:
	defb 0dah,0dah,061h,061h,061h,081h,081h,091h	; ed88  ..aaa...

; ----------------------------------------------------------------------
; DATOS col_dizzy_2: losetas 92-9E: DIZZY BALL, la de abajo
;   0xed90..0xedf8  (104 bytes)
DATA_col_dizzy_2:
	defb 091h,081h,081h,016h,061h,016h,0cdh,0cdh	; ed90  ....a...
	defb 091h,081h,081h,016h,061h,016h,06dh,0cdh	; ed98  ....a.m.
	defb 091h,081h,081h,016h,061h,016h,06dh,0cdh	; eda0  ....a.m.
	defb 091h,081h,081h,016h,016h,016h,0cdh,0cdh	; eda8  ........
	defb 091h,081h,081h,061h,061h,061h,0dah,0dah	; edb0  ...aaa..
	defb 091h,081h,081h,061h,061h,061h,0dah,0dah	; edb8  ...aaa..
	defb 0e9h,0e8h,0e8h,061h,061h,061h,0dah,0dah	; edc0  ...aaa..
	defb 091h,018h,018h,061h,061h,061h,0dah,0dah	; edc8  ...aaa..
	defb 091h,081h,081h,016h,061h,016h,0cdh,0cdh	; edd0  ....a...
	defb 091h,081h,081h,016h,061h,016h,06dh,06dh	; edd8  ....a.mm
	defb 091h,081h,081h,016h,061h,016h,06dh,0cdh	; ede0  ....a.m.
	defb 091h,081h,081h,016h,016h,016h,06dh,0cdh	; ede8  ......m.
	defb 091h,081h,081h,061h,061h,061h,0dah,0dah	; edf0  ...aaa..

; ----------------------------------------------------------------------
; DATOS col_sobra_2: loseta 9F: una loseta que no se escribe
;   0xedf8..0xee00  (8 bytes)
DATA_col_sobra_2:
	defb 091h,081h,081h,061h,061h,061h,0dah,0dah	; edf8  ...aaa..

; ----------------------------------------------------------------------
; DATOS col_barra: losetas A0-A8: la barra del tiempo, de vacia a llena
;   0xee00..0xee48  (72 bytes)
DATA_col_barra:
	defb 0a1h,0a1h,001h,001h,001h,001h,0d1h,001h	; ee00  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee08  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee10  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee18  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee20  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee28  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee30  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee38  ........
	defb 0a1h,0a1h,001h,001h,0d1h,0d1h,0d1h,001h	; ee40  ........

; ----------------------------------------------------------------------
; DATOS col_sobra_3: loseta A9: una loseta que no se escribe
;   0xee48..0xee50  (8 bytes)
DATA_col_sobra_3:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ee48  ........

; ----------------------------------------------------------------------
; DATOS col_reserva: losetas AA-AD: el hombre de reserva
;   0xee50..0xee70  (32 bytes)
DATA_col_reserva:
	defb 0a1h,031h,031h,021h,0e1h,0e1h,0f1h,0f1h	; ee50  .11!....
	defb 0a1h,031h,031h,021h,021h,021h,0c1h,0c1h	; ee58  .11!!!..
	defb 0f1h,0b1h,0d1h,071h,071h,071h,071h,0a1h	; ee60  ...qqqq.
	defb 0c1h,001h,041h,041h,041h,041h,041h,0a1h	; ee68  ..AAAAA.

; ----------------------------------------------------------------------
; DATOS col_taladro_arriba: losetas AE-B1: el taladro hacia arriba
;   0xee70..0xee90  (32 bytes)
DATA_col_taladro_arriba:
	defb 001h,001h,001h,001h,001h,001h,0f1h,0f1h	; ee70  ........
	defb 001h,001h,001h,001h,001h,001h,001h,071h	; ee78  .......q
	defb 071h,071h,071h,071h,0a1h,0a1h,0a1h,0a1h	; ee80  qqqq....
	defb 071h,071h,071h,071h,0a1h,0a1h,0a1h,0a1h	; ee88  qqqq....

; ----------------------------------------------------------------------
; DATOS col_taladro_derecha: losetas B2-B5: hacia la derecha
;   0xee90..0xeeb0  (32 bytes)
DATA_col_taladro_derecha:
	defb 001h,001h,001h,001h,001h,001h,0a1h,07ah	; ee90  .......z
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; ee98  ........
	defb 07ah,07ah,0a1h,001h,001h,001h,001h,001h	; eea0  zz......
	defb 0f1h,001h,001h,001h,001h,001h,001h,001h	; eea8  ........

; ----------------------------------------------------------------------
; DATOS col_taladro_abajo: losetas B6-B9: hacia abajo
;   0xeeb0..0xeed0  (32 bytes)
DATA_col_taladro_abajo:
	defb 0a1h,0a1h,0a1h,0a1h,071h,071h,071h,071h	; eeb0  ....qqqq
	defb 0a1h,0a1h,0a1h,0a1h,071h,071h,071h,071h	; eeb8  ....qqqq
	defb 0f1h,0f1h,0f1h,001h,001h,001h,001h,001h	; eec0  ........
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; eec8  ........

; ----------------------------------------------------------------------
; DATOS col_taladro_izquierda: losetas BA-BD: hacia la izquierda
;   0xeed0..0xeef0  (32 bytes)
DATA_col_taladro_izquierda:
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; eed0  ........
	defb 001h,001h,001h,001h,001h,001h,0a1h,07ah	; eed8  .......z
	defb 0f1h,001h,001h,001h,001h,001h,001h,001h	; eee0  ........
	defb 07ah,07ah,0a1h,001h,001h,001h,001h,001h	; eee8  zz......

; ----------------------------------------------------------------------
; DATOS col_sobra_4: losetas BE-BF: dos losetas que no se escriben
;   0xeef0..0xef00  (16 bytes)
DATA_col_sobra_4:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; eef0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; eef8  ........

; ======================================================================
; CODIGO 0xef00..0xefb1  (177 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; LA PANTALLA. Es de DATA-1 y se ejecuta una sola vez, antes de cargar DATA-2 (linea 250 del BASIC).
; Los dibujos y los colores que lee estan en src/titulo.asm.
; ----------------------------------------------------------------------
monta_pantalla:		; Sube las 192 losetas a los tres tercios de SCREEN 2 y escribe los rotulos fijos
	ld a,000h		;ef00   ; la loseta 0, negra
	ld hl,01800h		;ef02
	ld bc,00300h		;ef05   ; las 24 filas
	call 00056h		;ef08   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e300h		;ef0b   ; los dibujos de las losetas
	ld de,00000h		;ef0e   ; el tercio de arriba
	ld bc,00600h		;ef11   ; 192 de 8 bytes
	call 0005ch		;ef14   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e300h		;ef17
	ld de,00800h		;ef1a   ; el del medio
	ld bc,00600h		;ef1d
	call 0005ch		;ef20   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e300h		;ef23
	ld de,01000h		;ef26   ; el de abajo
	ld bc,00600h		;ef29
	call 0005ch		;ef2c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e900h		;ef2f   ; los colores
	ld de,02000h		;ef32   ; arriba
	ld bc,00600h		;ef35
	call 0005ch		;ef38   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e900h		;ef3b
	ld de,02800h		;ef3e   ; en medio
	ld bc,00600h		;ef41
	call 0005ch		;ef44   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e900h		;ef47
	ld de,03000h		;ef4a   ; abajo
	ld bc,00600h		;ef4d
	call 0005ch		;ef50   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,06ah		;ef53   ; la loseta lisa del marco
	ld bc,00040h		;ef55   ; dos filas
	ld hl,01800h		;ef58   ; las dos de arriba
	call 00056h		;ef5b   ; BIOS FILVRM - Fills VRAM with value
	ld a,06ah		;ef5e
	ld bc,00040h		;ef60   ; otras dos
	ld hl,01ac0h		;ef63   ; las dos de abajo
	call 00056h		;ef66   ; BIOS FILVRM - Fills VRAM with value
	jr rotulos		;ef69   ; salta por encima de la rutina de los rotulos
losetas_seguidas:		; B losetas seguidas, desde la D, en la direccion HL
	ld a,d			;ef6b
	call 0004dh		;ef6c   ; BIOS WRTVRM - Writes data in VRAM
	inc d			;ef6f   ; la loseta siguiente
	inc hl			;ef70   ; en la columna siguiente
	djnz losetas_seguidas		;ef71
	ret			;ef73
rotulos:
	ld d,06ch		;ef74   ; desde la loseta 6C
	ld hl,01801h		;ef76   ; fila 0, columna 1
	ld b,004h		;ef79   ; HIGH
	call losetas_seguidas		;ef7b   ; las cuatro
	ld hl,0180dh		;ef7e   ; columna 13
	ld b,005h		;ef81   ; SCORE
	call losetas_seguidas		;ef83   ; las cinco
	inc a			;ef86   ; la 75, una S
	ld hl,0181bh		;ef87   ; columna 27: el numero de pantalla
	call 0004dh		;ef8a   ; BIOS WRTVRM - Writes data in VRAM
	ld d,078h		;ef8d   ; desde la 78, el emblema de Ponyca
	ld hl,01ac1h		;ef8f   ; fila 22, columna 1
	ld b,006h		;ef92   ; seis losetas
	call losetas_seguidas		;ef94   ; la mitad de arriba
	ld hl,01ae1h		;ef97   ; y otras seis debajo
	ld b,006h		;ef9a
	call losetas_seguidas		;ef9c   ; la de abajo
	ld hl,01ac9h		;ef9f   ; el rotulo DIZZY BALL, columna 9
	ld b,00dh		;efa2   ; trece losetas
	call losetas_seguidas		;efa4   ; la primera fila
	inc d			;efa7   ; se salta la 91
	ld hl,01ae9h		;efa8   ; la segunda fila del rotulo
	ld b,00dh		;efab
	call losetas_seguidas		;efad   ; la segunda
	ret			;efb0

; ----------------------------------------------------------------------
; DATOS relleno: FF hasta el final del fichero
;   0xefb1..0xf000  (79 bytes)
DATA_relleno:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; efb1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; efc1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; efd1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; efe1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; eff1  ...............
