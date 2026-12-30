; ==========================================================================
; WEC LE MANS - MSX (Imagine Software) - el juego
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l00ffh:	equ 0x000ff
l0d18h:	equ 0x00d18
l2310h:	equ 0x02310
l25e6h:	equ 0x025e6
l3523h:	equ 0x03523

; ----------------------------------------------------------------------
; DATOS relleno_0: Restos: 0xFF, ceros y 0xFF en bloques de 16
;   0x0000..0x0038  (56 bytes)
DATA_relleno_0:
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0000  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0010  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0020  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 0030  ........

; ======================================================================
; CODIGO 0x0038..0x01ec  (436 bytes)
; ======================================================================


vector_int:		; La interrupcion del Z80: la BIOS no esta, aqui hay RAM
	jp interrupcion		;0038   ; la musica

; ----------------------------------------------------------------------
; =====  Arranque, menu y texto que corre  =====
; ----------------------------------------------------------------------
arranca:		; Copia las tablas a 0xE100 y empieza
	di			;003b   ; el juego entero va casi siempre sin interrupciones
	ld hl,0bb08h		;003c   ; las letras, las montanias y las tablas de perspectiva
	ld de,0e100h		;003f   ; a la RAM alta, por encima de la pila
	ld bc,00c00h		;0042   ; copia 3.072 bytes: lo que pasa de 0xECFF se pisa luego
	ldir		;0045   ; 0xBB08-0xC707 a 0xE100-0xECFF
otra_vez:		; Menu, carrera, records, y otra vez al menu
	ld sp,0e000h		;0047   ; la pila, desde 0xDFFF hacia abajo
	call menu		;004a   ; el menu, hasta que se elige empezar
	call calla		;004d   ; calla la musica del menu
	call carrera		;0050   ; la carrera, hasta que se acaba el tiempo o se gana
	call records		;0053   ; los records
	jr otra_vez		;0056   ; menu
menu:		; Dibuja el menu y espera
	ld hl,0e000h		;0058   ; las teclas y el texto que corre usan esta pagina
	ld de,0e001h		;005b
	ld bc,l00ffh		;005e   ; 255 bytes mas
	ld (hl),000h		;0061
	ldir		;0063   ; 256 bytes a cero
	call apaga		;0065   ; pantalla apagada
	call pon_pantalla		;0068   ; SCREEN 2
	call apaga		;006b   ; pantalla apagada
	xor a			;006e
	ld (08f33h),a		;006f   ; guarda 0xFF: el texto ha dado la vuelta, toca ensenar los records
	call dibuja_titulo		;0072   ; descomprime WEC LE MANS a la parte de arriba
	call pinta_opciones		;0075   ; las cuatro lineas del menu
	ld hl,03700h		;0078
	call a_vram		;007b   ; prepara el VDP para escribir en HL
	ld a,0d1h		;007e
	ld bc,pinta_opciones_1+1		;0080
	call llena_vram		;0083   ; BC bytes iguales
	ld hl,00a95h		;0086   ; el texto que corre en el menu
	ld (08f1dh),hl		;0089   ; guarda por donde va el texto que corre
	xor a			;008c
	ld (08f1fh),a		;008d   ; guarda cuantos puntos ha corrido el texto
	ld (08f20h),a		;0090   ; guarda lo que espera el texto que corre
	call pon_musica		;0093   ; la musica 0, la del menu
	call enciende		;0096   ; pantalla encendida
vuelta_del_menu:		; Una vuelta: el azar, el texto, los mandos y las teclas
	ld a,(08f33h)		;0099   ; el texto ha llegado al final?
	or a			;009c
	jr z,vuelta_del_menu_1		;009d   ; no
	call tabla_de_records		;009f   ; ensenia la tabla de records
	call espera_boton		;00a2   ; hasta que se pulsa o pasa el rato
	jp menu		;00a5   ; y repite el menu desde cero
vuelta_del_menu_1:
	call azar		;00a8   ; el azar corre mientras se espera, asi cada partida es distinta
	call corre_texto		;00ab   ; el texto de abajo
	call lee_palanca		;00ae   ; el mando que este elegido
	and 001h		;00b1   ; el boton de cambio
	ret nz			;00b3   ; si, a correr
	ld c,000h		;00b4   ; fila 0 del teclado: del 0 al 7
	call lee_fila		;00b6   ; la fila C del teclado
	rra			;00b9   ; bit 0, la tecla 0
	ret nc			;00ba   ; la 0 empieza la partida
	and 007h		;00bb   ; quedan las teclas 1, 2 y 3
	cp 007h		;00bd   ; ninguna pulsada?
	jr z,vuelta_del_menu		;00bf   ; y otra vuelta
	ld bc,003ffh		;00c1   ; C sera el numero de la tecla
vuelta_del_menu_2:
	inc c			;00c4   ; una mas
	rra			;00c5   ; esta tecla?
	jr c,vuelta_del_menu_2		;00c6   ; no, la siguiente
	ld a,c			;00c8
	cp 002h		;00c9   ; es la 3, definir teclas?
	call z,define_teclas		;00cb   ; si; vuelve con el teclado elegido
	ld (04042h),a		;00ce   ; lo elegido
	add a,a			;00d1   ; x 2, son palabras
	ld hl,0095dh		;00d2   ; las rutinas de leer los mandos
	call hl_mas_a		;00d5   ; suma A a HL
	ld e,(hl)			;00d8   ; byte bajo
	inc hl			;00d9
	ld d,(hl)			;00da   ; byte alto
	ld (02047h),de		;00db   ; cambia el jp de 0x2046
	call pinta_opciones		;00df   ; resalta la opcion elegida
	jr vuelta_del_menu		;00e2   ; sigue en el menu
llena_vram:		; BC bytes iguales, los que diga A
	ld e,a			;00e4   ; lo aparta: hace falta A para la cuenta
llena_vram_1:
	ld a,e			;00e5   ; el byte que se repite
	out (098h),a		;00e6   ; a la VRAM
	dec bc			;00e8   ; uno menos
	ld a,b			;00e9
	or c			;00ea   ; queda alguno?
	jr nz,llena_vram_1		;00eb
	ret			;00ed
pinta_opciones:		; Las cuatro lineas del menu, con la elegida en negro sobre amarillo
	ld b,004h		;00ee   ; cuatro lineas
	ld hl,00985h		;00f0   ; los textos
	ld a,(04042h)		;00f3   ; con que se juega: 0 palanca, 1 teclado
	ld c,a			;00f6
pinta_opciones_1:
	ld a,004h		;00f7   ; cuatro menos las que faltan: su numero
	sub b			;00f9
	cp c			;00fa   ; es la elegida?
	ld a,0a1h		;00fb   ; amarillo sobre negro
	jr nz,pinta_opciones_2		;00fd
L_00FF:
	ld a,01ah		;00ff   ; la elegida, negro sobre amarillo
pinta_opciones_2:
	ld (03ba6h),a		;0101   ; guarda el color de las letras
	call escribe_en		;0104   ; escribe el texto; HL queda en el siguiente
	djnz pinta_opciones_1		;0107
	ret			;0109
corre_texto:		; El texto de abajo, un punto a la izquierda
	push af			;010a
	push bc			;010b
	push de			;010c
	push hl			;010d
	call espera_cuadro		;010e   ; espera al cuadro siguiente
	call un_punto		;0111   ; un punto
	call un_punto		;0114   ; y otro: corre dos por cuadro
	ld hl,01700h		;0117   ; la ultima linea de letras de la pantalla
	call a_vram		;011a   ; prepara el VDP para escribir en HL
	ld c,098h		;011d
	ld b,000h		;011f
	ld hl,0e000h		;0121
vuelca_linea:		; Los 256 bytes de la linea, a la VRAM
	outi		;0124   ; un byte, y B uno menos
	nop			;0126   ; tiempo para el VDP
	jp nz,vuelca_linea		;0127   ; hasta los 256
	pop hl			;012a
	pop de			;012b
	pop bc			;012c
	pop af			;012d
	ret			;012e
un_punto:		; Gira las ocho filas de la linea un punto a la izquierda
	ld hl,0e0f8h		;012f   ; la columna 31, mas la letra que esta por entrar
	ld b,008h		;0132   ; ocho filas de puntos
un_punto_1:
	push bc			;0134
	push hl			;0135
	ld b,01fh		;0136   ; 32 columnas
un_punto_2:
	rl (hl)		;0138   ; un punto a la izquierda; el que sale, al acarreo
	ex af,af'			;013a   ; guarda el acarreo
	ld a,l			;013b
	sub 008h		;013c   ; la columna anterior esta 8 bytes antes
	ld l,a			;013e
	ex af,af'			;013f   ; recupera el acarreo
	djnz un_punto_2		;0140
	pop hl			;0142
	inc l			;0143
	pop bc			;0144
	djnz un_punto_1		;0145
	ld hl,08f1fh		;0147   ; cuenta los puntos corridos
	inc (hl)			;014a
	ld a,(hl)			;014b
	and 007h		;014c
	jr nz,un_punto_8		;014e   ; cada ocho entra otra letra
un_punto_3:
	ld hl,08f20h		;0150   ; esperando al final del texto?
	ld a,(hl)			;0153
	or a			;0154
	jr z,un_punto_5		;0155   ; no
	dec (hl)			;0157   ; uno menos
	jr nz,un_punto_4		;0158
	ld a,0ffh		;015a   ; se ha acabado la espera
	ld (08f33h),a		;015c   ; al menu le toca ensenar los records
un_punto_4:
	ld a,020h		;015f   ; mientras, entran espacios
	jr un_punto_7		;0161
un_punto_5:
	ld hl,(08f1dh)		;0163   ; la letra que toca
	ld a,(hl)			;0166
	cp 0ffh		;0167   ; 0xFF: se acabo el texto
	jr nz,un_punto_6		;0169
	ld hl,00a95h		;016b   ; vuelve al principio
	ld (08f1dh),hl		;016e   ; guarda por donde va el texto que corre
	ld a,028h		;0171   ; 40 espacios de espera
	ld (08f20h),a		;0173   ; guarda lo que espera el texto que corre
	jr un_punto_3		;0176
un_punto_6:
	inc hl			;0178
	ld (08f1dh),hl		;0179   ; guarda por donde va el texto que corre
un_punto_7:
	call mete_letra		;017c   ; la letra que entra por la derecha en el texto que corre
un_punto_8:
	ret			;017f
espera_cuadro:		; Hasta que llega la interrupcion del VDP
	push af			;0180   ; la guarda: aqui se cuenta con A
	ei			;0181   ; tiene que poder llegar
	xor a			;0182   ; la interrupcion la pone a 0xFF
	ld (0064fh),a		;0183   ; guarda la interrupcion ya ha pasado
espera_cuadro_1:
	ld a,(0064fh)		;0186   ; la interrupcion ya ha pasado
	or a			;0189
	jr z,espera_cuadro_1		;018a
	pop af			;018c
	ret			;018d
define_teclas:		; Pide las cinco teclas y las guarda en 0x20BA
	call corre_texto		;018e   ; espera a que se suelte el 3
	call hay_tecla		;0191   ; alguna tecla?
	jr nc,define_teclas		;0194   ; no: pide las cinco teclas y las guarda en 0x20BA
	ld a,031h		;0196
	ld (03ba6h),a		;0198   ; guarda el color de las letras
	call borra_centro		;019b   ; el tercio de en medio de la pantalla y parte de otro
	ld hl,009cfh		;019e   ; el rotulo, y despues los cinco nombres
	call escribe_en		;01a1   ; un texto con su X y su Y delante
	ld b,005h		;01a4   ; izquierda, derecha, freno, gas y cambio
	ld ix,020bah		;01a6   ; fila y bit de cada una
define_teclas_1:
	ld a,031h		;01aa   ; verde claro sobre negro
	ld (03ba6h),a		;01ac   ; guarda el color de las letras
	call escribe_en		;01af   ; ENTER KEY FOR, y lo que toque
define_teclas_2:
	call corre_texto		;01b2   ; que el texto no se pare
	call guarda_tecla		;01b5   ; una tecla
	jr nc,define_teclas_2		;01b8   ; todavia no
define_teclas_3:
	call corre_texto		;01ba   ; el texto de abajo
	call hay_tecla		;01bd   ; hasta que la suelte
	jr nc,define_teclas_3		;01c0
	djnz define_teclas_1		;01c2
	call borra_centro		;01c4   ; borra las letras
	ld a,001h		;01c7   ; queda elegido el teclado
	ret			;01c9
borra_centro:		; El tercio de en medio de la pantalla y parte de otro
	ld hl,00b00h		;01ca
	call a_vram		;01cd   ; prepara el VDP para escribir en HL
	ld bc,00700h		;01d0
	call llena_de_ceros		;01d3   ; BC ceros a la VRAM
	ld hl,02b00h		;01d6
	call a_vram		;01d9   ; prepara el VDP para escribir en HL
	ld bc,00700h		;01dc
	call llena_de_ceros		;01df   ; BC ceros a la VRAM
	ret			;01e2
llena_de_ceros:		; BC ceros a la VRAM
	xor a			;01e3
	out (098h),a		;01e4   ; a la VRAM
	dec bc			;01e6
	ld a,b			;01e7
	or c			;01e8
	jr nz,llena_de_ceros		;01e9   ; no: BC ceros a la VRAM
	ret			;01eb

; ----------------------------------------------------------------------
; DATOS borrado_suelto: Codigo que nadie llama: borraria 32 bytes desde HL + 1
;   hacia atras metiendolos en la pila
;   0x01ec..0x020c  (32 bytes)
DATA_borrado_suelto:
	defb 0f3h,0e5h,0edh,073h,008h,002h,023h,0f9h,021h,000h,000h,0e5h,0e5h,0e5h,0e5h,0e5h	; 01ec  ...s..#.!.......
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,031h,000h,000h,0e1h,0c9h	; 01fc  ...........1....

; ======================================================================
; CODIGO 0x020c..0x0292  (134 bytes)
; ======================================================================


guarda_tecla:		; Si hay una pulsada, su fila y su bit, en IX
	push bc			;020c   ; B lleva las que faltan
	ld c,008h		;020d   ; nueve filas, de la 8 a la 0
guarda_tecla_1:
	call lee_fila		;020f   ; lee la fila C
	cp 0ffh		;0212   ; ninguna?
	jr nz,guarda_tecla_2		;0214   ; hay una
	dec c			;0216   ; la fila anterior
	jp p,guarda_tecla_1		;0217
	pop bc			;021a
	or a			;021b
	ret			;021c
guarda_tecla_2:
	ld (ix+000h),c		;021d   ; la fila
	ld (ix+001h),a		;0220   ; el bit, a cero
	inc ix		;0223
	inc ix		;0225
	pop bc			;0227
	scf			;0228
	ret			;0229   ; avisa: hay tecla
dibuja_titulo:		; Descomprime WEC LE MANS a la parte de arriba
	call borra_pantalla		;022a   ; pantalla en blanco
	exx			;022d   ; los otros registros
	ld b,000h		;022e   ; sin repeticion a medias
	ld hl,00d83h		;0230   ; la imagen, comprimida
	exx			;0233   ; los otros registros
	ld hl,00000h		;0234   ; desde el principio de la VRAM
	ld b,040h		;0237   ; 64 lineas
dibuja_titulo_1:
	push bc			;0239   ; columna 0 de esta linea
	push hl			;023a
dibuja_titulo_2:
	call byte_descomprimido		;023b   ; el byte siguiente de la imagen
	call a_vram		;023e   ; su sitio en la VRAM
	out (098h),a		;0241   ; a la VRAM
	ld a,l			;0243   ; la casilla de la derecha esta 8 bytes mas alla
	add a,008h		;0244
	ld l,a			;0246
	jr nc,dibuja_titulo_2		;0247   ; hasta la 32
	pop hl			;0249
	pop bc			;024a
	call linea_de_abajo		;024b   ; una linea mas abajo
	djnz dibuja_titulo_1		;024e
	ld hl,02000h		;0250   ; los colores
	ld b,000h		;0253   ; 256 casillas
	call a_vram		;0255   ; prepara el VDP para escribir en HL
dibuja_titulo_3:
	call byte_descomprimido		;0258   ; un color para toda la casilla
	call color_del_spectrum		;025b   ; de los del Spectrum a los del MSX
	call ocho_iguales		;025e   ; las ocho lineas iguales
	djnz dibuja_titulo_3		;0261
	ret			;0263
ocho_iguales:		; Ocho veces A a la VRAM: el color de una casilla
	push bc			;0264
	ld b,008h		;0265
ocho_iguales_1:
	out (098h),a		;0267   ; a la VRAM
	nop			;0269
	nop			;026a
	djnz ocho_iguales_1		;026b
	pop bc			;026d
	ret			;026e
color_del_spectrum:		; Pasa el atributo de un Spectrum a un color del MSX
	push hl			;026f
	push af			;0270
	and 007h		;0271   ; los tres bits bajos: la tinta
	ld hl,00292h		;0273   ; los ocho colores del MSX
	call hl_mas_a		;0276   ; HL + A
	ld a,(hl)			;0279
	rrca			;027a   ; a la mitad alta
	rrca			;027b
	rrca			;027c
	rrca			;027d
	ld (0028fh),a		;027e   ; lo mete en el or de 0x028E
	pop af			;0281
	and 038h		;0282   ; los tres bits de en medio: el papel
	rrca			;0284
	rrca			;0285
	rrca			;0286
	ld hl,00292h		;0287   ; que color del MSX hace de cada uno de los ocho del Spectrum
	call hl_mas_a		;028a   ; HL + A
	ld a,(hl)			;028d
	or 000h		;028e   ; junta los dos
	pop hl			;0290
	ret			;0291

; ----------------------------------------------------------------------
; DATOS colores_msx: Que color del MSX hace de cada uno de los ocho del
;   Spectrum: negro, azul, rojo, magenta, verde, cian, amarillo y blanco
;   0x0292..0x029a  (8 bytes)
DATA_colores_msx:
	defb 001h,004h,006h,00dh,00ch,007h,00ah,00eh	; 0292  ........

; ======================================================================
; CODIGO 0x029a..0x04d5  (571 bytes)
; ======================================================================


pantalla_del_mapa:		; El circuito, con la vuelta y la distancia
	call pon_pantalla		;029a   ; SCREEN 2
	call borra_pantalla		;029d   ; puntos y colores
	ld a,0ffh		;02a0   ; aqui las repeticiones van marcadas con 0xFF
	ld (0032ch),a		;02a2   ; guarda el byte que marca una repeticion
	ld hl,0f000h		;02a5   ; los nombres de las casillas, a 0xF000
	exx			;02a8   ; los otros registros
	ld b,000h		;02a9
	ld hl,01cf2h		;02ab   ; el circuito
	exx			;02ae   ; los otros registros
	call descomprime		;02af   ; 768 bytes a HL
	exx			;02b2   ; los otros registros
	ld b,000h		;02b3
	ld hl,01de3h		;02b5   ; los colores del circuito
	exx			;02b8   ; los otros registros
	call descomprime		;02b9   ; 768 bytes a HL
	ld hl,00000h		;02bc
	ld (03b75h),hl		;02bf   ; guarda donde se escribe: X, o el byte bajo
	ld hl,01b82h		;02c2   ; los dibujos del mapa, en vez de las letras
	ld (03b71h),hl		;02c5   ; guarda donde estan los dibujos de las letras
	ld de,0f000h		;02c8   ; los nombres de las casillas
	ld ix,0f300h		;02cb   ; los colores
	ld c,011h		;02cf   ; 17 filas de casillas
pantalla_del_mapa_1:
	ld b,020h		;02d1   ; 32 columnas
pantalla_del_mapa_2:
	ld a,(ix+000h)		;02d3   ; el color de esta casilla
	inc ix		;02d6
	call color_del_spectrum		;02d8   ; pasa el atributo de un Spectrum a un color del MSX
	ld (03ba6h),a		;02db   ; el color para la rutina de las letras
	ld a,(de)			;02de   ; su dibujo
	add a,020h		;02df   ; la rutina de las letras resta 32
	inc de			;02e1
	call letra		;02e2   ; pinta la casilla
	djnz pantalla_del_mapa_2		;02e5
	ld a,(03b75h)		;02e7   ; 256 columnas ya son otra linea de letras
	or a			;02ea
	jr nz,pantalla_del_mapa_3		;02eb
	ld a,(03b76h)		;02ed   ; donde se escribe: Y, o el byte alto
	inc a			;02f0
	ld (03b76h),a		;02f1   ; guarda donde se escribe: Y, o el byte alto
pantalla_del_mapa_3:
	dec c			;02f4
	jr nz,pantalla_del_mapa_1		;02f5
	ld hl,0e100h		;02f7   ; vuelve a las letras
	ld (03b71h),hl		;02fa   ; guarda donde estan los dibujos de las letras
	ld a,004h		;02fd
	ld (0032ch),a		;02ff   ; y a la marca de repeticion de antes
	ld hl,00a63h		;0302   ; ARRIVAL DISTANCE
	call rotulo_en		;0305   ; la primera linea
	call rotulo_en		;0308   ; LAP
	xor a			;030b
	ld (03a2ah),a		;030c   ; guarda el signo, o la fila de la tabla de records
	call suma_vuelta		;030f   ; las vueltas, de momento a cero
	call vuelca_sprites		;0312   ; la tabla de sprites
	ret			;0315
descomprime:		; 768 bytes a HL
	ld bc,00300h		;0316
descomprime_1:
	call byte_descomprimido		;0319   ; el byte siguiente
	ld (hl),a			;031c
	inc hl			;031d
	dec bc			;031e
	ld a,b			;031f
	or c			;0320
	jr nz,descomprime_1		;0321
	ret			;0323
byte_descomprimido:		; El byte siguiente: suelto, o el repetido que toque
	exx			;0324   ; el puntero y la cuenta van en los otros registros
	ld a,b			;0325   ; queda algo por repetir?
	or a			;0326
	jr nz,byte_descomprimido_1		;0327   ; si
	ld a,(hl)			;0329   ; un byte
	inc hl			;032a
	cp 004h		;032b
	jr nz,byte_descomprimido_2		;032d   ; no es la marca
	ld e,(hl)			;032f   ; el que se repite
	inc hl			;0330
	ld b,(hl)			;0331   ; cuantas veces; 0 son 256
	inc hl			;0332
byte_descomprimido_1:
	ld a,e			;0333   ; el repetido
	dec b			;0334   ; una menos
byte_descomprimido_2:
	exx			;0335   ; los otros registros
	ret			;0336
borra_pantalla:		; Puntos y colores, a cero
	call quita_sprites		;0337   ; ningun sprite
	ld hl,02000h		;033a   ; los colores
	call a_vram		;033d   ; prepara el VDP para escribir en HL
	call seis_mil_ceros		;0340   ; 6
	ld hl,00000h		;0343   ; los puntos
	call a_vram		;0346   ; prepara el VDP para escribir en HL
	call seis_mil_ceros		;0349   ; 6
	ret			;034c
seis_mil_ceros:		; 6.144 ceros a la VRAM
	push af			;034d
	push bc			;034e
	ld bc,01800h		;034f   ; los tres tercios
seis_mil_ceros_1:
	xor a			;0352
	out (098h),a		;0353   ; a la VRAM
	dec bc			;0355
	ld a,b			;0356
	or c			;0357
	jr nz,seis_mil_ceros_1		;0358
	pop bc			;035a
	pop af			;035b
	ret			;035c
azar:		; Un numero al azar en A
	push de			;035d
	push hl			;035e
	ld de,(08f2fh)		;035f   ; la semilla
	ld h,e			;0363   ; 256 veces la semilla
	ld l,0fdh		;0364   ; mas 253
	ld a,d			;0366
	or a			;0367
	sbc hl,de		;0368   ; menos la semilla, dos veces
	sbc a,000h		;036a   ; con lo que se lleva
	sbc hl,de		;036c
	sbc a,000h		;036e
	ld e,a			;0370
	ld d,000h		;0371
	sbc hl,de		;0373   ; y otra vez lo que se ha llevado
	jr nc,azar_1		;0375
	inc hl			;0377
azar_1:
	ld (08f2fh),hl		;0378   ; la semilla siguiente: 254 veces la de antes mas 253, modulo 65.537
	ld a,l			;037b   ; el byte bajo es el numero
	pop hl			;037c
	pop de			;037d
	ret			;037e
linea_de_abajo:		; HL, de una linea de puntos de la VRAM a la de debajo
	inc l			;037f   ; otro byte de la casilla
	ld a,l			;0380
	and 007h		;0381   ; era el octavo?
	ret nz			;0383   ; no
	inc h			;0384   ; la fila de casillas de debajo
	ld a,l			;0385
	sub 008h		;0386
	ld l,a			;0388
	ret			;0389

; ----------------------------------------------------------------------
; =====  El marcador  =====
; ----------------------------------------------------------------------
pinta_marcador:		; Todas las cifras de arriba
	ld a,013h		;038a   ; negro sobre verde claro: el marcador solo cambia los puntos
	ld (03ba6h),a		;038c   ; guarda el color de las letras
	call pinta_record		;038f   ; TOP
	call pinta_puntos		;0392   ; SCORE
	call pinta_tiempo_vuelta		;0395   ; el tiempo de vuelta
	call pinta_velocidad		;0398   ; la velocidad
	call corre_reloj		;039b   ; el reloj
	ld hl,00488h		;039e   ; un punto en la pantalla
	ld (03b75h),hl		;03a1   ; guarda donde se escribe: X, o el byte bajo
	ld a,03eh		;03a4
	call letra_sin_color		;03a6   ; una letra
	ld a,0f4h		;03a9   ; blanco sobre azul
	ld (03ba6h),a		;03ab   ; guarda el color de las letras
	ret			;03ae
letra_sin_color:		; Una letra, solo sus puntos
	exx			;03af   ; los otros registros
	ld hl,(03b75h)		;03b0   ; donde se escribe: X, o el byte bajo
	srl h		;03b3   ; de X e Y a la casilla
	rr l		;03b5
	srl h		;03b7
	rr l		;03b9
	srl h		;03bb
	rr l		;03bd
	inc hl			;03bf
	ld de,01800h		;03c0
	add hl,de			;03c3   ; la tabla de nombres
	call a_vram		;03c4   ; prepara el VDP para escribir en HL
	sub 020h		;03c7
	out (098h),a		;03c9   ; la letra 32 es la 0
	ld a,(03b75h)		;03cb   ; donde se escribe: X, o el byte bajo
	add a,008h		;03ce
	ld (03b75h),a		;03d0   ; guarda donde se escribe: X, o el byte bajo
	exx			;03d3   ; los otros registros
	ret			;03d4
escribe_en:		; Un texto con su X y su Y delante
	call pon_xy		;03d5   ; el sitio donde se escribe
escribe:		; Letras hasta la que lleva el bit 7
	ld a,(hl)			;03d8
	and 07fh		;03d9
	call letra		;03db   ; una letra de 8 x 8 con su color
	bit 7,(hl)		;03de
	inc hl			;03e0
	jr z,escribe		;03e1   ; si: letras hasta la que lleva el bit 7
	ret			;03e3
rotulo_en:		; Un texto en letras grandes, a la VRAM
	call pon_xy		;03e4   ; el sitio donde se escribe
rotulo:		; Letras grandes hasta la que lleva el bit 7
	ld a,(hl)			;03e7
	and 07fh		;03e8
	call letra_grande		;03ea   ; una letra de 16 x 16
	bit 7,(hl)		;03ed
	inc hl			;03ef
	jr z,rotulo		;03f0   ; si: letras grandes hasta la que lleva el bit 7
	ret			;03f2
rotulo_en_ram_en:		; Un texto en letras grandes, a la pantalla que se prepara en 0xF000
	call pon_xy		;03f3   ; el sitio donde se escribe
rotulo_en_ram:		; Letras grandes hasta la que lleva el bit 7
	ld a,(hl)			;03f6
	and 07fh		;03f7
	call letra_grande_en_ram		;03f9   ; una letra de 16 x 16
	bit 7,(hl)		;03fc
	inc hl			;03fe
	jr z,rotulo_en_ram		;03ff   ; si: letras grandes hasta la que lleva el bit 7
	ret			;0401
prepara_pantalla:		; La pantalla de la carrera: sprites, letras, nombres y colores
	call apaga		;0402   ; apaga la pantalla mientras
	ld hl,03800h		;0405   ; los dibujos de los sprites
	call a_vram		;0408   ; prepara el VDP para escribir en HL
	ld hl,09050h		;040b   ; las cifras del reloj
	ld b,01eh		;040e   ; 30 de 16 x 16
prepara_pantalla_1:
	call dibuja_sprite		;0410   ; 32 bytes de un sprite de 16 x 16
	djnz prepara_pantalla_1		;0413
	xor a			;0415   ; el borde, negro
	call pon_borde		;0416   ; el color del borde
	ld hl,02800h		;0419   ; los colores: las dos franjas de arriba
	call a_vram		;041c   ; prepara el VDP para escribir en HL
	ld a,017h		;041f   ; blanco sobre cian: el cielo
	ld bc,00500h		;0421
	call llena_vram		;0424   ; BC bytes iguales
	ld a,01ah		;0427   ; negro sobre amarillo claro: el suelo
	ld bc,00b00h		;0429
	call llena_vram		;042c   ; BC bytes iguales
	ld a,006h		;042f
	ld (03d1ah),a		;0431   ; guarda la anchura del coche, para sus colores
	ld hl,03360h		;0434
	call colores_del_coche		;0437   ; azul oscuro sobre amarillo en el sitio del coche
	ld hl,00000h		;043a
	call a_vram		;043d   ; las letras del marcador
	ld hl,0e100h		;0440   ; las de 0xBB08
	ld bc,00800h		;0443
prepara_pantalla_2:
	ld a,(hl)			;0446
	out (098h),a		;0447   ; a la VRAM
	inc hl			;0449
	dec bc			;044a
	ld a,b			;044b
	or c			;044c
	jr nz,prepara_pantalla_2		;044d
	ld hl,01801h		;044f   ; la tabla de nombres de la carrera, 255 casillas
	call a_vram		;0452   ; prepara el VDP para escribir en HL
	ld hl,08f50h		;0455   ; que casilla va en cada sitio de la pantalla de la carrera
	ld bc,000ffh		;0458
prepara_pantalla_3:
	ld a,(hl)			;045b
	out (098h),a		;045c   ; a la VRAM
	inc hl			;045e
	dec bc			;045f
	ld a,b			;0460
	or c			;0461
	jr nz,prepara_pantalla_3		;0462
	ld hl,02000h		;0464   ; los colores del cielo, en 15 tramos
	call a_vram		;0467   ; prepara el VDP para escribir en HL
	ld hl,004d5h		;046a   ; los colores del cielo de arriba abajo
	ld b,00fh		;046d
prepara_pantalla_4:
	push bc			;046f
	ld c,(hl)			;0470   ; cuantos bytes
	inc hl			;0471
	ld a,(hl)			;0472   ; el color
	inc hl			;0473
	ld b,000h		;0474
	call llena_vram		;0476   ; seguidos
	pop bc			;0479
	djnz prepara_pantalla_4		;047a
	ld hl,01800h		;047c   ; la columna 0 se tapa: ocho filas con la casilla 255
	ld de,0001fh		;047f
	ld b,008h		;0482
prepara_pantalla_5:
	call a_vram		;0484   ; prepara el VDP para escribir en HL
	ld a,0ffh		;0487
	out (098h),a		;0489   ; a la VRAM
	inc l			;048b
	call a_vram		;048c   ; prepara el VDP para escribir en HL
	ld a,0ffh		;048f
	out (098h),a		;0491   ; a la VRAM
	add hl,de			;0493
	djnz prepara_pantalla_5		;0494
	ld hl,02800h		;0496
	ld de,000f8h		;0499   ; y su color, negro sobre negro
	ld b,010h		;049c
prepara_pantalla_6:
	push bc			;049e
	call a_vram		;049f   ; prepara el VDP para escribir en HL
	ld a,011h		;04a2
	call ocho_iguales		;04a4   ; ocho veces A a la VRAM
	ld bc,00008h		;04a7
	add hl,bc			;04aa
	call a_vram		;04ab   ; prepara el VDP para escribir en HL
	ld a,011h		;04ae
	call ocho_iguales		;04b0   ; ocho veces A a la VRAM
	add hl,de			;04b3
	pop bc			;04b4
	djnz prepara_pantalla_6		;04b5
	ld hl,02d10h		;04b7   ; la linea de color que separa el cielo del suelo, en el horizonte
	ld b,004h		;04ba
	ld e,017h		;04bc
prepara_pantalla_7:
	call linea_de_color		;04be   ; una linea de puntos
	call linea_de_abajo		;04c1   ; HL
	djnz prepara_pantalla_7		;04c4
	ld hl,020f0h		;04c6
	call a_vram		;04c9   ; prepara el VDP para escribir en HL
	ld a,0f7h		;04cc   ; el color de una casilla del marcador
	call ocho_iguales		;04ce   ; ocho veces A a la VRAM
	call enciende		;04d1   ; pantalla encendida
	ret			;04d4

; ----------------------------------------------------------------------
; DATOS cielo: Los colores del cielo de arriba abajo: color y cuantos bytes
;   0x04d5..0x04f3  (30 bytes)
DATA_cielo:
	defb 080h,0b4h	; 04d5
	defb 050h,0f4h	; 04d7
	defb 080h,0b4h	; 04d9
	defb 088h,0b4h	; 04db
	defb 080h,074h	; 04dd
	defb 0a0h,074h	; 04df
	defb 090h,0e7h	; 04e1
	defb 0f8h,0e7h	; 04e3
	defb 080h,011h	; 04e5
	defb 080h,011h	; 04e7
	defb 080h,011h	; 04e9
	defb 080h,011h	; 04eb
	defb 080h,011h	; 04ed
	defb 080h,011h	; 04ef
	defb 080h,011h	; 04f1

; ======================================================================
; CODIGO 0x04f3..0x064f  (348 bytes)
; ======================================================================


pinta_velocidad:		; SPEED: siete octavos de la velocidad
	ld hl,001c8h		;04f3   ; su sitio
	ld (03b75h),hl		;04f6   ; guarda donde se escribe: X, o el byte bajo
	ld a,(0e8ebh)		;04f9   ; la velocidad
	ld h,a			;04fc   ; A y E: la velocidad por 257
	ld l,000h		;04fd
	ld e,l			;04ff
	or a			;0500
	rra			;0501   ; entre 2
	rr e		;0502
	rra			;0504   ; entre 4
	rr e		;0505
	rra			;0507   ; entre 8
	rr e		;0508
	ld d,a			;050a
	or a			;050b   ; un octavo menos
	sbc hl,de		;050c   ; la parte entera: millas por hora
	ld a,h			;050e   ; C contara las centenas
	ld c,0ffh		;050f
	ld b,064h		;0511
pinta_velocidad_1:
	inc c			;0513   ; una centena menos
	sub b			;0514
	jr nc,pinta_velocidad_1		;0515
	add a,b			;0517
	ld b,a			;0518
	ld a,c			;0519
	add a,030h		;051a
	call letra_sin_color		;051c   ; a letra
	ld a,b			;051f
	ld b,00ah		;0520
	ld c,0ffh		;0522   ; las decenas
pinta_velocidad_2:
	inc c			;0524
	sub b			;0525
	jr nc,pinta_velocidad_2		;0526
	add a,b			;0528
	ld b,a			;0529
	ld a,c			;052a
	add a,030h		;052b   ; y las unidades
	call letra_sin_color		;052d   ; una letra
	ld a,b			;0530
	add a,030h		;0531
	jp letra_sin_color		;0533   ; una letra
pinta_tiempo_vuelta:		; LAP: segundos y decimas
	ld hl,000c8h		;0536   ; su sitio
	ld (03b75h),hl		;0539   ; guarda donde se escribe: X, o el byte bajo
	ld hl,0e8f8h		;053c   ; la cifra de las centenas
	ld a,(hl)			;053f
	call una_cifra		;0540   ; la mitad baja de A
	dec hl			;0543   ; los segundos
	ld a,(hl)			;0544
	call dos_cifras		;0545   ; un byte en BCD
	dec hl			;0548
	ld a,02eh		;0549   ; el punto decimal
	call letra		;054b   ; una letra de 8 x 8 con su color
	ld a,(hl)			;054e   ; las decimas
	jp cifra_alta		;054f   ; la mitad alta de A
pinta_record:		; TOP
	ld hl,00030h		;0552
	ld (03b75h),hl		;0555   ; guarda donde se escribe: X, o el byte bajo
	ld hl,0403ah		;0558   ; el record de puntos, las cifras altas
	jr seis_cifras		;055b   ; tres bytes en BCD
pinta_puntos:		; SCORE
	ld hl,00138h		;055d
	ld (03b75h),hl		;0560   ; guarda donde se escribe: X, o el byte bajo
	ld hl,0e8f3h		;0563   ; los puntos, las cifras altas
seis_cifras:		; Tres bytes en BCD, del alto al bajo
	ld a,(hl)			;0566
	call dos_cifras		;0567   ; un byte en BCD
	dec hl			;056a
	ld a,(hl)			;056b
	call dos_cifras		;056c   ; un byte en BCD
	dec hl			;056f
	ld a,(hl)			;0570
dos_cifras:		; Un byte en BCD
	call cifra_alta		;0571   ; la mitad alta de A
una_cifra:		; La mitad baja de A
	and 00fh		;0574
	add a,030h		;0576
	jp letra_sin_color		;0578   ; una letra
cifra_alta:		; La mitad alta de A
	push af			;057b
	rrca			;057c
	rrca			;057d
	rrca			;057e
	rrca			;057f
	call una_cifra		;0580   ; la mitad baja de A
	pop af			;0583
	ret			;0584
seis_cifras_color:		; Lo mismo, con el color de 0x3BA6
	ld a,(hl)			;0585
	call dos_cifras_color		;0586   ; dos cifras con color
	dec hl			;0589
	ld a,(hl)			;058a
	call dos_cifras_color		;058b   ; dos cifras con color
	dec hl			;058e
	ld a,(hl)			;058f
dos_cifras_color:		; Dos cifras con color
	call cifra_alta_color		;0590   ; la mitad alta de A
una_cifra_color:		; La mitad baja de A, con color
	and 00fh		;0593
	add a,030h		;0595
	jp letra		;0597   ; una letra de 8 x 8 con su color
cifra_alta_color:		; La mitad alta de A, con color
	push af			;059a
	rrca			;059b
	rrca			;059c
	rrca			;059d
	rrca			;059e
	call una_cifra_color		;059f   ; la mitad baja de A
	pop af			;05a2
	ret			;05a3
corre_reloj:		; Una decima menos, cuatro de cada cinco vueltas del bucle
	ld a,(08f2eh)		;05a4   ; 0xFF: vuelve solo al centro tras un choque
	or a			;05a7
	ret nz			;05a8   ; tras un choque el reloj se para
	ld a,(08f48h)		;05a9   ; cuenta de 0 a 4: la que hace 0 no corre el reloj
	inc a			;05ac
	ld (08f48h),a		;05ad   ; guarda cuenta de 0 a 4: la que hace 0 no corre el reloj
	cp 005h		;05b0   ; a la quinta
	jr nz,corre_reloj_1		;05b2   ; si no, resta una
	xor a			;05b4
	ld (08f48h),a		;05b5   ; la quinta no se cuenta
	ret			;05b8
corre_reloj_1:
	ld hl,08f32h		;05b9   ; las decimas
	ld a,(hl)			;05bc
	sub 010h		;05bd   ; una menos, en BCD
	daa			;05bf   ; en BCD
	ld (hl),a			;05c0
	dec hl			;05c1
	ld a,(hl)			;05c2   ; los segundos
	sbc a,000h		;05c3   ; lo que se lleva
	daa			;05c5   ; en BCD
	ld (hl),a			;05c6
	ld ix,01f72h		;05c7   ; los sprites de las cifras, en la RAM
	ld hl,01070h		;05cb   ; a 112 de lado y 16 de alto
	ld a,(08f31h)		;05ce   ; el tiempo que queda: segundos
	ld c,00fh		;05d1   ; blanco
	call dos_cifras_sprite		;05d3   ; dos cifras grandes
	ld hl,01898h		;05d6
	ld a,(08f32h)		;05d9   ; el tiempo que queda: decimas, en la mitad alta
	call cifra_alta_sprite		;05dc   ; las decimas, pequenias
	call vuelca_sprites		;05df   ; a la VRAM
	ret			;05e2
corre_vuelta:		; Una decima mas al tiempo de vuelta, cuatro de cada cinco
	ld a,(08f48h)		;05e3   ; la misma cuenta del reloj
	cp 004h		;05e6
	ret z			;05e8
	ld hl,0e8f6h		;05e9   ; las decimas
	ld a,010h		;05ec   ; una mas
	add a,(hl)			;05ee
	daa			;05ef   ; en BCD
	ld (hl),a			;05f0
	inc hl			;05f1
	ld a,(hl)			;05f2   ; los segundos
	adc a,000h		;05f3
	daa			;05f5   ; en BCD
	ld (hl),a			;05f6
	inc hl			;05f7
	ld a,(hl)			;05f8   ; las centenas
	adc a,000h		;05f9
	daa			;05fb   ; en BCD
	ld (hl),a			;05fc
	jp pinta_tiempo_vuelta		;05fd   ; LAP
suma_puntos:		; 60 puntos por cada tramo recorrido
	ld a,(0e8e8h)		;0600   ; 1 si acaba de entrar en otro tramo
	or a			;0603
	ret z			;0604   ; solo al entrar en un tramo
	ld hl,0e8f1h		;0605   ; los puntos
	ld a,(hl)			;0608
	add a,060h		;0609   ; 60 puntos, en BCD
	daa			;060b   ; en BCD
	ld (hl),a			;060c
	inc hl			;060d
	ld a,(hl)			;060e
	adc a,000h		;060f
	daa			;0611   ; en BCD
	ld (hl),a			;0612
	inc hl			;0613
	ld a,(hl)			;0614
	adc a,000h		;0615
	daa			;0617   ; en BCD
	ld (hl),a			;0618
	call pinta_puntos		;0619   ; a la pantalla
	ld hl,04038h		;061c   ; el record de ahora
	call compara_puntos		;061f   ; acarreo si la puntuacion llega a la de HL
	ret nc			;0622   ; sigue siendo mayor
	ld hl,(0e8f1h)		;0623   ; la puntuacion pasa a ser el record
	ld a,(0e8f3h)		;0626   ; los puntos, las cifras altas
	ld (04038h),hl		;0629   ; guarda el record de puntos
	ld (0403ah),a		;062c   ; guarda el record de puntos, las cifras altas
	jp pinta_record		;062f   ; TOP
interrupcion:		; La musica, y avisar de que ha pasado un cuadro
	push af			;0632
	push bc			;0633
	push de			;0634
	push hl			;0635
	push ix		;0636
	push iy		;0638
	call toca		;063a   ; una vez por cuadro
	ld a,0ffh		;063d
	ld (0064fh),a		;063f   ; guarda la interrupcion ya ha pasado
	in a,(099h)		;0642   ; leer el estado del VDP apaga la peticion
	pop iy		;0644
	pop ix		;0646
	pop hl			;0648
	pop de			;0649
	pop bc			;064a
	pop af			;064b
	ei			;064c
	reti		;064d

; ----------------------------------------------------------------------
; DATOS ha_pasado_un_cuadro: La interrupcion la pone a 0xFF
;   0x064f..0x0650  (1 bytes)
DATA_ha_pasado_un_cuadro:
	defb 000h	; 064f

; ======================================================================
; CODIGO 0x0650..0x070b  (187 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Las puertas de control  =====
; ----------------------------------------------------------------------
mira_puerta:		; Al pasar por la puerta da tiempo, y saca el rotulo
	ld hl,08f22h		;0650   ; cuanto le queda al rotulo de la prorroga
	ld a,(hl)			;0653
	or a			;0654   ; hay un rotulo puesto?
	jp z,mira_puerta_2		;0655
	dec (hl)			;0658   ; un cuadro menos
	jr nz,mira_puerta_4		;0659
	ld a,017h		;065b   ; negro sobre cian otra vez: lo borra
	call color_del_rotulo		;065d   ; el color de las dos filas del rotulo
	call entra_rival		;0660   ; un rival mas en la pista
mira_puerta_1:
	ld hl,0e8ffh		;0663   ; una puerta mas
	inc (hl)			;0666
	ret			;0667
mira_puerta_2:
	ld a,(0e8e8h)		;0668   ; 1 si acaba de entrar en otro tramo
	or a			;066b
	ret z			;066c   ; solo al entrar en un tramo
	ld a,(0e8e6h)		;066d   ; en que tramo va el coche
	add a,060h		;0670   ; los objetos de la izquierda, en el tramo del coche
	ld l,a			;0672
	ld h,0edh		;0673
	ld l,a			;0675
	ld a,(hl)			;0676
	cp 00fh		;0677   ; es la puerta?
	ret nz			;0679
	ld a,(0e8ffh)		;067a   ; las que se han pasado
	or a			;067d
	jr z,mira_puerta_1		;067e   ; la primera, la de salida, solo se cuenta
	ld a,014h		;0680   ; 20 vueltas de rotulo
	ld (08f22h),a		;0682   ; guarda cuanto le queda al rotulo de la prorroga
	ld c,004h		;0685   ; la musica 4
	ld a,(0e8ffh)		;0687   ; puertas de control pasadas
	cp 003h		;068a   ; a las 3, 6 y 9 puertas se completa una vuelta
	jr z,mira_puerta_3		;068c
	cp 006h		;068e
	jr z,mira_puerta_3		;0690
	cp 009h		;0692
	jr z,mira_puerta_3		;0694
	cp 00ch		;0696   ; y a las 12, la carrera
	jr z,mira_puerta_3		;0698
	dec c			;069a   ; en las demas, la musica 3
mira_puerta_3:
	ld a,c			;069b
	call pon_musica		;069c   ; la musica A
	ld a,(0e8ffh)		;069f   ; las puertas ya pasadas
	cp 00ch		;06a2   ; la duodecima vuelta a la salida: fin
	jr z,mira_puerta_5		;06a4   ; si
	add a,00ah		;06a6   ; la prorroga de esta puerta, en 0x070B
	ld l,a			;06a8
	adc a,007h		;06a9
	sub l			;06ab
	ld h,a			;06ac
	ld a,(hl)			;06ad
	ld hl,08f31h		;06ae   ; los segundos
	add a,(hl)			;06b1   ; en BCD, y lo que pase de 99 se pierde
	daa			;06b2   ; en BCD
	ld (hl),a			;06b3
mira_puerta_4:
	ld a,(0e8ffh)		;06b4   ; que rotulo toca
	ld c,002h		;06b7
	cp 003h		;06b9
	jr z,mira_puerta_8		;06bb
	inc c			;06bd
	cp 006h		;06be
	jr z,mira_puerta_8		;06c0
	inc c			;06c2
	cp 009h		;06c3
	jr z,mira_puerta_8		;06c5
	cp 00ch		;06c7
	jr nz,mira_puerta_6		;06c9   ; no es la ultima: el rotulo
mira_puerta_5:
	ld a,0ffh		;06cb   ; se ha acabado la carrera
	ld (08f3bh),a		;06cd   ; guarda 0xFF: carrera acabada
	ret			;06d0
mira_puerta_6:
	ld hl,00a0bh		;06d1   ; EXTENDED PLAY!
	call rotulo_en_ram_en		;06d4   ; un texto en letras grandes
mira_puerta_7:
	ld a,0d7h		;06d7   ; blanco sobre cian: que se vea
	call color_del_rotulo		;06d9   ; el color de las dos filas del rotulo
	ret			;06dc
mira_puerta_8:
	ld a,c			;06dd   ; el numero de la vuelta
	ld (006ebh),a		;06de   ; guarda el numero de la vuelta que empieza
	ld hl,00a1bh		;06e1   ; LAP, y el numero
	call rotulo_en_ram_en		;06e4   ; un texto en letras grandes
	ld hl,(03b75h)		;06e7   ; donde se escribe: X, o el byte bajo
	ld a,000h		;06ea
	call cifra_en_ram		;06ec   ; una cifra de 16 x 16
	jr mira_puerta_7		;06ef
color_del_rotulo:		; El color de las dos filas del rotulo
	ld hl,02810h		;06f1
	call a_vram		;06f4   ; prepara el VDP para escribir en HL
	ld bc,000e8h		;06f7
	call llena_vram		;06fa   ; BC bytes iguales
	ld hl,02910h		;06fd
	call a_vram		;0700   ; prepara el VDP para escribir en HL
	ld a,e			;0703
	ld bc,000e8h		;0704
	call llena_vram		;0707   ; BC bytes iguales
	ret			;070a

; ----------------------------------------------------------------------
; DATOS prorrogas: Segundos que da cada puerta, en BCD: 57, 49, 58, 55, 48,
;   54, 55, 48, 53, 54 y 47
;   0x070b..0x0716  (11 bytes)
DATA_prorrogas:
	defb 057h,049h,058h,055h,048h,054h,055h,048h,053h,054h,047h	; 070b  WIXUHTUHSTG

; ======================================================================
; CODIGO 0x0716..0x08eb  (469 bytes)
; ======================================================================


preparate:		; PREPARE TO START THE RACE, letra a letra
	ld hl,02c00h		;0716   ; el rotulo, en los colores
	call a_vram		;0719   ; prepara el VDP para escribir en HL
	ld a,0b1h		;071c   ; amarillo claro sobre negro
	ld bc,00400h		;071e
	call llena_vram		;0721   ; BC bytes iguales
	ld hl,01700h		;0724
	call a_vram		;0727   ; prepara el VDP para escribir en HL
	xor a			;072a
	ld bc,00100h		;072b   ; y en los puntos
	call llena_vram		;072e   ; BC bytes iguales
	call esperas_crecientes		;0731   ; 253 bytes en 0xFE00
preparate_1:
	call paso_del_preparate		;0734   ; cuatro cuadros
	ld a,(ix-001h)		;0737   ; hasta que ha salido la ultima
	or a			;073a
	jr nz,preparate_1		;073b
	call paso_del_preparate		;073d   ; cuatro cuadros
	ld b,019h		;0740   ; medio segundo mas
preparate_2:
	call espera_cuadro		;0742   ; hasta que llega la interrupcion del VDP
	djnz preparate_2		;0745
	ret			;0747
paso_del_preparate:		; Cuatro cuadros, y otro paso de las letras
	ld b,004h		;0748
paso_del_preparate_1:
	call espera_cuadro		;074a   ; hasta que llega la interrupcion del VDP
	djnz paso_del_preparate_1		;074d
	ld ix,0fe00h		;074f   ; la lista de esperas, debajo de la pantalla
	ld hl,00a47h		;0753   ; PREPARE TO START THE RACE
	call rotulo_que_sale		;0756   ; un paso del rotulo en el que cada letra gira hasta quedarse
	jp rotulo_que_sale		;0759   ; un paso del rotulo en el que cada letra gira hasta quedarse
a_boxes:		; DRIVER RETIRE TO THE PIT, letra a letra
	call esperas_crecientes		;075c   ; 253 bytes en 0xFE00
a_boxes_1:
	call paso_del_a_boxes		;075f   ; cinco cuadros
	ld a,(ix-001h)		;0762   ; la espera de la ultima letra
	or a			;0765
	jr nz,a_boxes_1		;0766
	call paso_del_a_boxes		;0768   ; cinco cuadros
	ld b,080h		;076b   ; 128 cuadros para leerlo
a_boxes_2:
	call espera_cuadro		;076d   ; hasta que llega la interrupcion del VDP
	djnz a_boxes_2		;0770
	ret			;0772
paso_del_a_boxes:		; Cinco cuadros, y otro paso de las letras
	ld b,005h		;0773
paso_del_a_boxes_1:
	call espera_cuadro		;0775   ; hasta que llega la interrupcion del VDP
	djnz paso_del_a_boxes_1		;0778
	ld ix,0fe00h		;077a
	ld hl,00a7ah		;077e
	call rotulo_que_sale		;0781   ; un paso del rotulo en el que cada letra gira hasta quedarse
	jp rotulo_que_sale		;0784   ; un paso del rotulo en el que cada letra gira hasta quedarse
esperas_crecientes:		; 253 bytes en 0xFE00: 3, 4, 5...
	ld hl,0fe00h		;0787
	ld a,003h		;078a
esperas_crecientes_1:
	ld (hl),a			;078c
	inc a			;078d
	inc l			;078e
	jr nz,esperas_crecientes_1		;078f
	ret			;0791
rotulo_que_sale:		; Un paso del rotulo en el que cada letra gira hasta quedarse
	call pon_xy		;0792   ; el sitio donde se escribe
letra_que_sale:		; Una letra: la suya, o una de las que giran
	ld a,(ix+000h)		;0795   ; lo que le falta
	or a			;0798
	jr z,letra_que_sale_4		;0799   ; ya esta puesta
	dec a			;079b   ; uno menos
	ld (ix+000h),a		;079c   ; guarda la espera de esta letra
	jr z,letra_que_sale_4		;079f   ; acaba de ponerse
	ld c,a			;07a1
	ld a,(hl)			;07a2
	cp 01ah		;07a3   ; es un espacio?
	jr z,letra_que_sale_4		;07a5
	cp 007h		;07a7   ; la I, que es estrecha, tiene sus propios dibujos de giro
	jr nz,letra_que_sale_2		;07a9
	ld a,c			;07ab
	cp 003h		;07ac   ; tres dibujos de giro
	jr c,letra_que_sale_1		;07ae
	ld a,003h		;07b0
letra_que_sale_1:
	neg		;07b2   ; los de la I, del 0x17 al 0x19
	add a,01ah		;07b4
	jr letra_que_sale_5		;07b6
letra_que_sale_2:
	ld a,c			;07b8
	cp 003h		;07b9
	jr c,letra_que_sale_3		;07bb
	ld a,003h		;07bd
letra_que_sale_3:
	neg		;07bf   ; los de las demas, del 0x14 al 0x16
	add a,017h		;07c1
	jr letra_que_sale_5		;07c3
letra_que_sale_4:
	ld a,(hl)			;07c5
letra_que_sale_5:
	and 07fh		;07c6   ; sin la marca del final
	call letra_grande		;07c8   ; una letra de 16 x 16
	bit 7,(hl)		;07cb
	inc ix		;07cd
	inc hl			;07cf
	jr z,letra_que_sale		;07d0   ; si: una letra
	ret			;07d2
pon_xy:		; El sitio donde se escribe, de dos bytes
	ld a,(hl)			;07d3
	ld (03b75h),a		;07d4   ; guarda donde se escribe: X, o el byte bajo
	inc hl			;07d7
	ld a,(hl)			;07d8
	ld (03b76h),a		;07d9   ; guarda donde se escribe: Y, o el byte alto
	inc hl			;07dc
	ret			;07dd
letra_grande:		; Una letra de 16 x 16, a la VRAM
	cp 01ah		;07de   ; es un espacio?
	jr nz,letra_grande_1		;07e0
	ld a,(03b75h)		;07e2   ; solo avanza
	add a,008h		;07e5
	ld (03b75h),a		;07e7   ; guarda donde se escribe: X, o el byte bajo
	ret			;07ea
letra_grande_1:
	push af			;07eb
	exx			;07ec   ; los otros registros
	ld bc,01842h		;07ed   ; los dibujos de las letras grandes
	ld de,(03b75h)		;07f0   ; donde se escribe: X, o el byte bajo
	call dibuja_letra_16		;07f4   ; una letra de 16 x 16
	pop af			;07f7
	cp 007h		;07f8   ; la I, que es estrecha?
	jr nz,letra_grande_2		;07fa
	ld a,l			;07fc
	sub 008h		;07fd
	ld l,a			;07ff
	jr letra_grande_3		;0800
letra_grande_2:
	cp 017h		;0802
	jr c,letra_grande_3		;0804   ; y sus giros, tambien
	ld a,l			;0806
	sub 008h		;0807
	ld l,a			;0809
letra_grande_3:
	ld (03b75h),hl		;080a   ; guarda donde se escribe: X, o el byte bajo
	exx			;080d   ; los otros registros
	ret			;080e
letra_grande_en_ram:		; Una letra de 16 x 16, a la pantalla que se prepara
	cp 01ah		;080f
	jr nz,letra_grande_en_ram_1		;0811
	ld a,(03b75h)		;0813   ; donde se escribe: X, o el byte bajo
	inc a			;0816
	ld (03b75h),a		;0817   ; guarda donde se escribe: X, o el byte bajo
	ret			;081a
letra_grande_en_ram_1:
	push af			;081b
	exx			;081c   ; los otros registros
	ld bc,01842h		;081d
	ld de,(03b75h)		;0820   ; donde se escribe: X, o el byte bajo
	call letra_en_ram		;0824   ; una letra de 16 x 16
	pop af			;0827
	cp 007h		;0828
	jr nz,letra_grande_en_ram_2		;082a
	ld a,l			;082c
	sub 008h		;082d
	ld l,a			;082f
	jr letra_grande_en_ram_3		;0830
letra_grande_en_ram_2:
	cp 017h		;0832
	jr c,letra_grande_en_ram_3		;0834
	ld a,l			;0836
	sub 008h		;0837
	ld l,a			;0839
letra_grande_en_ram_3:
	ld (03b75h),hl		;083a   ; guarda donde se escribe: X, o el byte bajo
	exx			;083d   ; los otros registros
	ret			;083e

; ----------------------------------------------------------------------
; =====  El recorrido hecho, pintado en el mapa  =====
; ----------------------------------------------------------------------
pinta_recorrido:		; Vueltas enteras y casillas sueltas, una a una
	ld b,000h		;083f
	ld h,b			;0841
	ld l,b			;0842
	ld (0e8f4h),hl		;0843   ; la distancia que se va sumando, a cero
	ld iy,008ebh		;0846   ; el color de cada vuelta
	ld ix,00b8ch		;084a   ; hacia donde sigue el camino
	ld hl,02f60h		;084e   ; la casilla de salida, en los colores
pinta_recorrido_1:
	ld c,(iy+000h)		;0851   ; el color de esta vuelta
	ld a,(08f3fh)		;0854   ; quedan vueltas enteras?
	or a			;0857
	jr z,pinta_recorrido_2		;0858
	dec a			;085a   ; una menos
	ld (08f3fh),a		;085b   ; guarda vueltas dadas
	ld a,044h		;085e   ; 68 casillas tiene una vuelta
	ld (08f49h),a		;0860   ; guarda casillas del mapa que faltan por pintar
	call pinta_casillas		;0863   ; tantas casillas como diga 0x8F49
	jr pinta_recorrido_1		;0866
pinta_recorrido_2:
	ld a,(08f4ah)		;0868   ; las casillas de la vuelta que no se acabo
	ld (08f49h),a		;086b   ; guarda casillas del mapa que faltan por pintar
	call pinta_casillas		;086e   ; tantas casillas como diga 0x8F49
	call espera_boton		;0871   ; espera a que se pulse
	ret			;0874
pinta_casillas:		; Tantas casillas como diga 0x8F49
	ld a,(08f49h)		;0875   ; casillas del mapa que faltan por pintar
	or a			;0878
	ret z			;0879   ; se acabo
	dec a			;087a   ; una menos
	ld (08f49h),a		;087b   ; guarda casillas del mapa que faltan por pintar
	call espera_cuadro		;087e   ; a una por cuadro
pinta_casillas_1:
	call pinta_casilla		;0881   ; suma distancia y pinta la casilla
	jr nc,pinta_casillas_1		;0884   ; si solo ha sumado distancia, otra vez
	call paso_del_camino		;0886   ; hacia donde se va
	rra			;0889   ; bit 0
	jr nc,pinta_casillas_2		;088a   ; no
	dec h			;088c   ; arriba
pinta_casillas_2:
	rra			;088d   ; bit 1
	jr nc,pinta_casillas_3		;088e   ; no
	inc h			;0890   ; abajo
pinta_casillas_3:
	rra			;0891   ; bit 2
	jr nc,pinta_casillas_4		;0892
	push af			;0894
	ld a,l			;0895   ; a la derecha, 8 bytes
	add a,008h		;0896
	ld l,a			;0898
	pop af			;0899
pinta_casillas_4:
	rra			;089a   ; bit 3
	jr nc,pinta_casillas_5		;089b
	ld a,l			;089d   ; a la izquierda
	sub 008h		;089e
	ld l,a			;08a0
pinta_casillas_5:
	jr pinta_casillas		;08a1   ; tantas casillas como diga 0x8F49
pinta_casilla:		; Una casilla del camino, del color de la vuelta
	call suma_distancia		;08a3   ; la distancia, una decima mas
	ld a,(0e8f4h)		;08a6   ; cada casilla son dos decimas
	and 001h		;08a9
	ret nz			;08ab   ; la impar no pinta
	call de_vram		;08ac   ; lee de la VRAM el color que tiene
	in a,(098h)		;08af   ; de la VRAM
	cp 01eh		;08b1   ; negro sobre gris: es una puerta?
	scf			;08b3
	ret z			;08b4
	call a_vram		;08b5   ; a escribir
	push bc			;08b8
	ld b,008h		;08b9   ; ocho lineas
pinta_casilla_1:
	ld a,c			;08bb
	out (098h),a		;08bc   ; a la VRAM
	djnz pinta_casilla_1		;08be
	pop bc			;08c0
	ret			;08c1
paso_del_camino:		; El medio byte siguiente de las direcciones
	ld a,(ix+000h)		;08c2   ; dos pasos del camino
	cp 0ffh		;08c5   ; 0xFF: ha dado la vuelta entera
	jr nz,paso_del_camino_1		;08c7   ; no
	ld ix,00b8ch		;08c9   ; desde el principio
	ld a,c			;08cd
	inc iy		;08ce   ; y con otro color
	ld c,(iy+000h)		;08d0   ; el color de esta vuelta
	ld b,000h		;08d3
	call suma_vuelta		;08d5   ; una vuelta mas en el numero grande
paso_del_camino_1:
	ld a,b			;08d8   ; pares e impares
	inc b			;08d9
	rra			;08da
	jr nc,paso_del_camino_2		;08db
	ld a,(ix+000h)		;08dd   ; la mitad alta
	rrca			;08e0
	rrca			;08e1
	rrca			;08e2
	rrca			;08e3
	inc ix		;08e4
	ret			;08e6
paso_del_camino_2:
	ld a,(ix+000h)		;08e7   ; dos pasos del camino
	ret			;08ea

; ----------------------------------------------------------------------
; DATOS colores_de_vuelta: El color del camino en cada vuelta: rojo oscuro,
;   azul, amarillo y verde
;   0x08eb..0x08ef  (4 bytes)
DATA_colores_de_vuelta:
	defb 006h,004h,00ah,00ch	; 08eb

; ======================================================================
; CODIGO 0x08ef..0x095d  (110 bytes)
; ======================================================================


suma_vuelta:		; El numero de la vuelta, en el mapa
	push bc			;08ef
	push de			;08f0
	push hl			;08f1
	push ix		;08f2
	ld hl,03f70h		;08f4   ; su sitio
	ld a,(03a2ah)		;08f7   ; el signo, o la fila de la tabla de records
	inc a			;08fa
	ld (03a2ah),a		;08fb   ; guarda el signo, o la fila de la tabla de records
	cp 005h		;08fe   ; a partir de cinco no cabe
	ld ix,01f72h		;0900   ; la tabla de sprites que se vuelca
	ld c,008h		;0904
	call nz,cifra_sprite		;0906   ; si no: una cifra de 16 x 32
	pop ix		;0909
	pop hl			;090b
	pop de			;090c
	pop bc			;090d
	ret			;090e
suma_distancia:		; Una casilla mas: decimas y unidades
	push bc			;090f
	push de			;0910
	push hl			;0911
	push ix		;0912
	ld hl,0e8f4h		;0914   ; la distancia, o casillas pintadas en el mapa
	ld a,(hl)			;0917
	add a,001h		;0918   ; una decima mas, en BCD
	daa			;091a   ; en BCD
	ld (hl),a			;091b
	inc hl			;091c
	ld a,(hl)			;091d
	adc a,000h		;091e
	daa			;0920   ; en BCD
	ld (hl),a			;0921
	and 00fh		;0922
	ld ix,01f7ah		;0924
	ld c,008h		;0928   ; rojo
	ld hl,04788h		;092a
	call nz,cifra_baja_sprite		;092d   ; las decenas, solo si no son cero
	ld hl,04798h		;0930
	ld a,(0e8f4h)		;0933   ; la distancia, o casillas pintadas en el mapa
	call cifra_alta_sprite		;0936   ; las unidades
	ld hl,00aa8h		;0939
	ld (03b75h),hl		;093c   ; guarda donde se escribe: X, o el byte bajo
	ld a,06eh		;093f
	ld (03ba6h),a		;0941   ; guarda el color de las letras
	ld a,03eh		;0944   ; el punto decimal
	call letra		;0946   ; una letra de 8 x 8 con su color
	ld hl,047b0h		;0949
	ld a,(0e8f4h)		;094c   ; la distancia, o casillas pintadas en el mapa
	and 00fh		;094f
	call cifra_baja_sprite		;0951   ; la mitad baja de A
	call vuelca_sprites		;0954   ; la tabla de sprites
	pop ix		;0957
	pop hl			;0959
	pop de			;095a
	pop bc			;095b
	ret			;095c

; ----------------------------------------------------------------------
; DATOS lee_mandos: Las rutinas que leen la palanca y el teclado
;   0x095d..0x0961  (4 bytes)
DATA_lee_mandos:
	defw 02049h,02079h	; 095d  -> lee_palanca lee_teclas

; ----------------------------------------------------------------------
; DATOS rotulos_marcador: Textos que ya nadie lee, porque van fijos en la
;   tabla de 0x8F50: TOP, SCORE, TIME, LAP=, SPEED y los tres trozos de MPH:
;   X, Y y letras; la ultima, con el bit 7
;   0x0961..0x0985  (36 bytes)
DATA_rotulos_marcador:
	defb 010h,000h,054h,04fh,0d0h,008h,001h,053h,043h,04fh,052h,0c5h,070h,000h,054h,049h	; 0961  ..TO...SCOR.p.TI
	defb 04dh,0c5h,0a8h,000h,04ch,041h,050h,0bdh,098h,001h,053h,050h,045h,045h,0c4h,0e0h	; 0971  M...LAP...SPEE..
	defb 001h,023h,024h,0a5h	; 0981

; ----------------------------------------------------------------------
; DATOS rotulos_menu: Las cuatro opciones y los nombres de las teclas
;   0x0985..0x0a0b  (134 bytes)
DATA_rotulos_menu:
	defb 030h,00bh,020h,031h,02eh,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh,020h,028h	; 0985  0. 1. JOYSTICK (
	defb 050h,04fh,052h,054h,020h,031h,029h,0a0h,030h,00dh,020h,032h,02eh,020h,04bh,045h	; 0995  PORT 1).0. 2. KE
	defb 059h,042h,04fh,041h,052h,044h,0a0h,030h,00fh,020h,033h,02eh,020h,044h,045h,046h	; 09a5  YBOARD.0. 3. DEF
	defb 049h,04eh,045h,020h,04bh,045h,059h,053h,0a0h,030h,011h,020h,030h,02eh,020h,053h	; 09b5  INE KEYS.0. 0. S
	defb 054h,041h,052h,054h,020h,047h,041h,04dh,045h,0a0h,020h,00dh,045h,04eh,054h,045h	; 09c5  TART GAME. .ENTE
	defb 052h,020h,04bh,045h,059h,020h,046h,04fh,0d2h,090h,00dh,04ch,045h,046h,0d4h,090h	; 09d5  R KEY FO...LEF..
	defb 00dh,052h,049h,047h,048h,0d4h,090h,00dh,042h,052h,041h,04bh,0c5h,090h,00dh,041h	; 09e5  .RIGH...BRAK...A
	defb 043h,043h,045h,04ch,045h,052h,041h,054h,0c5h,090h,00dh,043h,048h,041h,04eh,047h	; 09f5  CCELERAT...CHANG
	defb 045h,020h,047h,045h,041h,0d2h	; 0a05

; ----------------------------------------------------------------------
; DATOS rotulos_puerta: EXTENDED PLAY! y LAP, en el orden de las letras
;   grandes
;   0x0a0b..0x0a21  (22 bytes)
DATA_rotulos_puerta:
	defb 003h,0f0h,003h,011h,00eh,003h,009h,002h,003h,002h,01ah,00bh,008h,000h,012h,093h	; 0a0b  ................
	defb 00bh,0f0h,008h,000h,00bh,09ah	; 0a1b

; ----------------------------------------------------------------------
; DATOS rotulos_records: FAR OUT PLAYERS y SCORE DISTANCE NAME
;   0x0a21..0x0a47  (38 bytes)
DATA_rotulos_records:
	defb 048h,009h,046h,041h,052h,020h,04fh,055h,054h,020h,050h,04ch,041h,059h,045h,052h	; 0a21  H.FAR OUT PLAYER
	defb 0d3h,038h,00bh,053h,043h,04fh,052h,045h,020h,044h,049h,053h,054h,041h,04eh,043h	; 0a31  .8.SCORE DISTANC
	defb 045h,020h,04eh,041h,04dh,0c5h	; 0a41

; ----------------------------------------------------------------------
; DATOS rotulos_grandes: PREPARE TO START THE RACE, ARRIVAL DISTANCE, LAP y
;   DRIVER RETIRE TO THE PIT, en letras grandes
;   0x0a47..0x0a95  (78 bytes)
DATA_rotulos_grandes:
	defb 008h,00ch,00bh,00ch,003h,00bh,000h,00ch,003h,01ah,00eh,00ah,01ah,00dh,00eh,000h	; 0a47  ................
	defb 00ch,08eh,038h,00eh,00eh,006h,003h,01ah,00ch,000h,001h,083h,008h,001h,000h,00ch	; 0a57  ..8.............
	defb 00ch,007h,010h,000h,008h,01ah,002h,007h,00dh,00eh,000h,009h,001h,083h,038h,009h	; 0a67  ..............8.
	defb 008h,000h,08bh,020h,008h,002h,00ch,007h,010h,003h,00ch,01ah,00ch,003h,00eh,007h	; 0a77  ... ............
	defb 00ch,083h,040h,00ah,00eh,00ah,01ah,00eh,006h,003h,01ah,00bh,007h,08eh	; 0a87  ..@...........

; ----------------------------------------------------------------------
; DATOS creditos: El texto que corre en el menu, acabado en 0xFF
;   0x0a95..0x0b8c  (247 bytes)
DATA_creditos:
	defb 057h,045h,043h,020h,04ch,045h,020h,04dh,041h,04eh,053h,020h,02dh,020h,028h,043h,029h,020h,04bh,04fh,04eh,041h,04dh,049h,020h,031h,039h,038h,038h,020h,028h,043h	; 0a95  WEC LE MANS - (C) KONAMI 1988 (C
	defb 029h,020h,049h,04dh,041h,047h,049h,04eh,045h,020h,053h,04fh,046h,054h,057h,041h,052h,045h,020h,04ch,054h,044h,02eh,020h,031h,039h,038h,038h,020h,043h,04fh,044h	; 0ab5  ) IMAGINE SOFTWARE LTD. 1988 COD
	defb 049h,04eh,047h,020h,042h,059h,020h,04ah,04fh,048h,04eh,020h,04dh,055h,04ch,04ch,049h,04eh,053h,020h,041h,054h,020h,053h,045h,04eh,054h,049h,045h,04eh,054h,020h	; 0ad5  ING BY JOHN MULLINS AT SENTIENT 
	defb 053h,04fh,046h,054h,057h,041h,052h,045h,020h,049h,04eh,020h,041h,053h,053h,04fh,043h,049h,041h,054h,049h,04fh,04eh,020h,057h,049h,054h,048h,020h,04dh,049h,04bh	; 0af5  SOFTWARE IN ASSOCIATION WITH MIK
	defb 045h,020h,04ch,041h,04dh,042h,020h,041h,054h,020h,049h,04dh,041h,047h,049h,04eh,045h,02eh,020h,047h,052h,041h,050h,048h,049h,043h,053h,020h,042h,059h,020h,057h	; 0b15  E LAMB AT IMAGINE. GRAPHICS BY W
	defb 049h,04ch,04ch,049h,041h,04dh,020h,048h,041h,052h,042h,049h,053h,04fh,04eh,020h,028h,049h,04dh,041h,047h,049h,04eh,045h,029h,020h,041h,04eh,044h,020h,041h,04ch	; 0b35  ILLIAM HARBISON (IMAGINE) AND AL
	defb 049h,043h,04bh,020h,04dh,04fh,052h,052h,041h,04ch,04ch,020h,028h,053h,045h,04eh,054h,049h,045h,04eh,054h,029h,02eh,020h,04dh,055h,053h,049h,043h,020h,041h,04eh	; 0b55  ICK MORRALL (SENTIENT). MUSIC AN
	defb 044h,020h,046h,058h,020h,042h,059h,020h,04ah,04fh,04eh,041h,054h,048h,041h,04eh,020h,044h,055h,04eh,04eh,02eh,0ffh	; 0b75  D FX BY JONATHAN DUNN..

; ----------------------------------------------------------------------
; DATOS camino: El camino del mapa, medio byte por casilla: 1 arriba, 2 abajo,
;   4 a la derecha y 8 a la izquierda
;   0x0b8c..0x0baf  (35 bytes)
DATA_camino:
	defb 088h,088h,019h,099h,099h,019h,055h,045h,044h,044h,044h,044h,044h,044h,044h,044h	; 0b8c  ......UEDDDDDDDD
	defb 044h,044h,044h,044h,022h,0a3h,0aah,02ah,066h,0a6h,098h,088h,08ah,088h,088h,098h	; 0b9c  DDDD"..*f.......
	defb 088h,08ah,0ffh	; 0bac

; ======================================================================
; CODIGO 0x0baf..0x0d83  (468 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Los records  =====
; ----------------------------------------------------------------------
records:		; Si la puntuacion entra, pide las iniciales; ensenia la tabla
	call busca_puesto		;0baf   ; la mete en su sitio
	push af			;0bb2
	push de			;0bb3   ; la direccion de las iniciales
	call tabla_de_records		;0bb4   ; el titulo y los diez
	pop ix		;0bb7   ; a IX
	pop af			;0bb9
	call c,pide_iniciales		;0bba   ; si ha entrado, pide las iniciales
espera_boton:		; Hasta 256 cuadros, o hasta que se pulse el cambio
	ld b,000h		;0bbd
espera_boton_1:
	call espera_cuadro		;0bbf   ; hasta que llega la interrupcion del VDP
	call lee_mando		;0bc2   ; el jp lo cambia el menu
	rra			;0bc5
	ret c			;0bc6
	djnz espera_boton_1		;0bc7
	ret			;0bc9
pide_iniciales:		; Tres letras, con la palanca
	ld a,(03a2ah)		;0bca   ; que fila de la tabla
	ld h,a			;0bcd
	ld l,000h		;0bce
	ld de,02d18h		;0bd0   ; su sitio en los colores
	add hl,de			;0bd3
	call a_vram		;0bd4   ; prepara el VDP para escribir en HL
	ld b,0a0h		;0bd7   ; 160 bytes: 20 casillas
pide_iniciales_1:
	ld a,0b1h		;0bd9   ; la fila entera, resaltada
	out (098h),a		;0bdb   ; a la VRAM
	djnz pide_iniciales_1		;0bdd
	ld bc,00300h		;0bdf   ; tres letras, y C empieza en la A
	rrca			;0be2   ; el color al reves
	rrca			;0be3
	rrca			;0be4
	rrca			;0be5
	ld (03ba6h),a		;0be6   ; guarda el color de las letras
	call ocho_iguales		;0be9   ; la casilla marcada
	ld de,000a0h		;0bec
	add hl,de			;0bef
pide_iniciales_2:
	ei			;0bf0
	call espera_cuadro		;0bf1   ; cuatro cuadros por letra
	call espera_cuadro		;0bf4   ; hasta que llega la interrupcion del VDP
	call espera_cuadro		;0bf7   ; hasta que llega la interrupcion del VDP
	call espera_cuadro		;0bfa   ; hasta que llega la interrupcion del VDP
	call lee_mando		;0bfd   ; el jp lo cambia el menu
	rra			;0c00   ; bit 0: el cambio
	jr c,pide_iniciales_7		;0c01   ; la da por buena
	rra			;0c03   ; gas
	rra			;0c04   ; freno
	rra			;0c05   ; a la derecha
	jr nc,pide_iniciales_3		;0c06   ; no
	inc c			;0c08   ; la letra siguiente
	ld a,c			;0c09
	cp 01ch		;0c0a   ; 28 simbolos
	jr c,pide_iniciales_4		;0c0c
	ld c,000h		;0c0e   ; pasada la ultima, la primera
	jr pide_iniciales_4		;0c10
pide_iniciales_3:
	rra			;0c12   ; izquierda
	jr nc,pide_iniciales_2		;0c13   ; no
	dec c			;0c15   ; la anterior
	jp p,pide_iniciales_4		;0c16
	ld c,01bh		;0c19   ; antes de la primera, la ultima
pide_iniciales_4:
	push hl			;0c1b
	res 5,h		;0c1c   ; de los colores a los puntos
	ld (03b75h),hl		;0c1e   ; guarda donde se escribe: X, o el byte bajo
	ld a,c			;0c21
	cp 01bh		;0c22   ; el 27 es el espacio
	jr nz,pide_iniciales_5		;0c24
	ld a,0dfh		;0c26   ; mas 65 da 32
pide_iniciales_5:
	cp 01ah		;0c28   ; el 26 es el punto
	jr nz,pide_iniciales_6		;0c2a
	ld a,0edh		;0c2c
pide_iniciales_6:
	add a,041h		;0c2e   ; la A es la 65
	ld (ix+000h),a		;0c30   ; guarda la letra elegida
	call letra		;0c33   ; una letra de 8 x 8 con su color
	pop hl			;0c36
	jr pide_iniciales_2		;0c37
pide_iniciales_7:
	inc ix		;0c39   ; la letra siguiente
	call a_vram		;0c3b   ; prepara el VDP para escribir en HL
	ld a,0f1h		;0c3e   ; esta ya no se marca
	call ocho_iguales		;0c40   ; ocho veces A a la VRAM
	ld de,00008h		;0c43
	add hl,de			;0c46
	call a_vram		;0c47   ; prepara el VDP para escribir en HL
	ld a,01bh		;0c4a   ; y se marca la de al lado
	ld (03ba6h),a		;0c4c   ; guarda el color de las letras
	call ocho_iguales		;0c4f   ; ocho veces A a la VRAM
	ld c,000h		;0c52
	djnz pide_iniciales_2		;0c54
	call a_vram		;0c56   ; prepara el VDP para escribir en HL
	ld a,0b1h		;0c59
	call ocho_iguales		;0c5b   ; ocho veces A a la VRAM
	ret			;0c5e
busca_puesto:		; El primero de los diez que tenga menos puntos
	ld b,00ah		;0c5f   ; diez puestos
	ld hl,03fe8h		;0c61   ; el primero
busca_puesto_1:
	push bc			;0c64
	call compara_puntos		;0c65   ; los puntos llegan a los de esta fila?
	jr c,busca_puesto_2		;0c68
	ld bc,00008h		;0c6a
	add hl,bc			;0c6d
	pop bc			;0c6e
	djnz busca_puesto_1		;0c6f
	or a			;0c71   ; no entra: sin acarreo
	ret			;0c72
busca_puesto_2:
	pop bc			;0c73
	ld a,00ah		;0c74
	sub b			;0c76
	ld (03a2ah),a		;0c77   ; el numero de fila, para pintarla
	dec b			;0c7a   ; cuantos hay que bajar
	push hl			;0c7b
	jr z,busca_puesto_3		;0c7c   ; el ultimo no empuja a nadie
	ld a,b			;0c7e
	add a,a			;0c7f   ; por ocho
	add a,a			;0c80
	add a,a			;0c81
	ld c,a			;0c82
	ld b,000h		;0c83
	ld de,04037h		;0c85   ; el final de la tabla
	ld hl,0402fh		;0c88   ; un puesto mas abajo
	lddr		;0c8b
busca_puesto_3:
	pop de			;0c8d
	ld hl,0e8f1h		;0c8e   ; los puntos
	ld bc,00005h		;0c91   ; los puntos y la distancia
	ldir		;0c94   ; lo copia
	ld a,020h		;0c96   ; y las tres iniciales, en blanco
	ld (de),a			;0c98
	inc de			;0c99
	ld (de),a			;0c9a
	inc de			;0c9b
	ld (de),a			;0c9c
	dec de			;0c9d
	dec de			;0c9e
	scf			;0c9f   ; avisa: ha entrado
	ret			;0ca0
compara_puntos:		; Acarreo si la puntuacion llega a la de HL
	push hl			;0ca1
	ld de,0e8f1h		;0ca2   ; los puntos
	ld b,003h		;0ca5   ; tres bytes, del bajo al alto
	or a			;0ca7
compara_puntos_1:
	ld a,(de)			;0ca8   ; la puntuacion
	sbc a,(hl)			;0ca9   ; menos la de la tabla
	inc de			;0caa
	inc hl			;0cab   ; los dos, al byte siguiente
	djnz compara_puntos_1		;0cac
	ccf			;0cae   ; acarreo si no es menor
	pop hl			;0caf
	ret			;0cb0
tabla_de_records:		; El titulo y los diez
	call apaga		;0cb1   ; pantalla apagada
	call dibuja_titulo		;0cb4   ; descomprime WEC LE MANS a la parte de arriba
	ld a,0b1h		;0cb7
	ld (03ba6h),a		;0cb9   ; guarda el color de las letras
	ld hl,00a21h		;0cbc   ; FAR OUT PLAYERS
	call escribe_en		;0cbf   ; un texto con su X y su Y delante
	ld a,081h		;0cc2
	ld (03ba6h),a		;0cc4   ; guarda el color de las letras
	call escribe_en		;0cc7   ; SCORE DISTANCE NAME
	call los_diez		;0cca   ; puesto
	call enciende		;0ccd   ; pantalla encendida
	ret			;0cd0
linea_de_arriba:		; HL, de una linea de puntos de la VRAM a la de encima
	dec l			;0cd1   ; el byte anterior de la casilla
	ld a,l			;0cd2
	and 007h		;0cd3
	cp 007h		;0cd5   ; era el primero?
	ret nz			;0cd7   ; no
	dec h			;0cd8   ; la fila de casillas de encima
	ld a,l			;0cd9
	add a,008h		;0cda
	ld l,a			;0cdc
	ret			;0cdd
los_diez:		; Puesto, puntos, distancia e iniciales
	ld a,0f1h		;0cde
	ld (03ba6h),a		;0ce0   ; guarda el color de las letras
	ld ix,03fe8h		;0ce3   ; la tabla
	ld hl,l0d18h		;0ce7
	ld (03b75h),hl		;0cea   ; guarda donde se escribe: X, o el byte bajo
	ld b,00ah		;0ced
los_diez_1:
	push bc			;0cef
	call pinta_puesto		;0cf0   ; su numero
	call pinta_sus_puntos		;0cf3   ; seis cifras
	call pinta_su_distancia		;0cf6   ; con una cifra decimal
	call pinta_sus_iniciales		;0cf9   ; tres letras
	pop bc			;0cfc
	djnz los_diez_1		;0cfd
	ret			;0cff
pinta_puesto:		; Su numero, con un punto detras
	ld a,00bh		;0d00
	sub b			;0d02
	cp 00ah		;0d03
	ld c,a			;0d05
	jr nz,pinta_puesto_1		;0d06
	ld bc,00100h		;0d08   ; el 10 son dos cifras
	jr pinta_puesto_2		;0d0b
pinta_puesto_1:
	ld b,0f0h		;0d0d
pinta_puesto_2:
	ld a,b			;0d0f
	add a,030h		;0d10
	call letra		;0d12   ; una letra de 8 x 8 con su color
	ld a,c			;0d15
	add a,030h		;0d16
L_0D18:
	call letra		;0d18   ; una letra de 8 x 8 con su color
	ld a,02eh		;0d1b
	call letra		;0d1d   ; una letra de 8 x 8 con su color
	ld hl,03b75h		;0d20   ; donde se escribe: X, o el byte bajo
	ld a,(hl)			;0d23
	add a,008h		;0d24
	ld (hl),a			;0d26
	ret			;0d27
pinta_sus_puntos:		; Seis cifras
	inc ix		;0d28
	inc ix		;0d2a
	push ix		;0d2c
	pop hl			;0d2e
	inc ix		;0d2f
	call seis_cifras_color		;0d31   ; lo mismo
	ld hl,03b75h		;0d34   ; donde se escribe: X, o el byte bajo
	ld a,(hl)			;0d37
	add a,010h		;0d38
	ld (hl),a			;0d3a
	ret			;0d3b
pinta_su_distancia:		; Con una cifra decimal
	ld a,(ix+001h)		;0d3c   ; la distancia, byte alto
	inc ix		;0d3f
	and 00fh		;0d41
	jr nz,pinta_su_distancia_1		;0d43   ; sin ceros delante
	ld a,020h		;0d45
	call letra		;0d47   ; una letra de 8 x 8 con su color
	jr pinta_su_distancia_2		;0d4a
pinta_su_distancia_1:
	call una_cifra_color		;0d4c   ; la mitad baja de A
pinta_su_distancia_2:
	ld a,(ix-001h)		;0d4f   ; la distancia, byte bajo
	call cifra_alta_color		;0d52   ; la mitad alta de A
	ld a,02eh		;0d55
	call letra		;0d57   ; una letra de 8 x 8 con su color
	ld a,(ix-001h)		;0d5a   ; la distancia, byte bajo
	inc ix		;0d5d
	call una_cifra_color		;0d5f   ; la mitad baja de A
	ld hl,03b75h		;0d62   ; donde se escribe: X, o el byte bajo
	ld a,(hl)			;0d65
	add a,020h		;0d66
	ld (hl),a			;0d68
	ret			;0d69
pinta_sus_iniciales:		; Tres letras, y a la linea siguiente
	ld b,003h		;0d6a
pinta_sus_iniciales_1:
	ld a,(ix+000h)		;0d6c   ; la ficha del record
	call letra		;0d6f   ; una letra de 8 x 8 con su color
	inc ix		;0d72
	djnz pinta_sus_iniciales_1		;0d74
	ld a,018h		;0d76
	ld (03b75h),a		;0d78   ; guarda donde se escribe: X, o el byte bajo
	ld a,(03b76h)		;0d7b   ; donde se escribe: Y, o el byte alto
	inc a			;0d7e
	ld (03b76h),a		;0d7f   ; guarda donde se escribe: Y, o el byte alto
	ret			;0d82

; ----------------------------------------------------------------------
; DATOS titulo: La cabecera WEC LE MANS, comprimida: 2.048 bytes de puntos y
;   256 atributos de Spectrum. 4, valor y cuantos es una repeticion
;   0x0d83..0x11c2  (1087 bytes)
DATA_titulo:
	defb 004h,0ffh,00ah,0c0h,004h,000h,00dh,01fh,004h,0ffh,007h,004h,0aah,009h,0abh,038h	; 0d83  ...............8
	defb 00eh,000h,007h,001h,0ffh,0ffh,000h,0ffh,0ffh,080h,004h,000h,003h,02ah,004h,0aah	; 0d93  .............*..
	defb 007h,004h,055h,009h,056h,054h,015h,000h,00dh,081h,055h,055h,001h,055h,055h,040h	; 0da3  ..U.VT....UU.UU@
	defb 004h,000h,003h,004h,055h,008h,004h,0aah,009h,0ach,0aah,02bh,000h,00ah,082h,0aah	; 0db3  ....U......+....
	defb 0aah,002h,0aah,0aah,0a0h,004h,000h,003h,004h,0aah,008h,004h,055h,009h,058h,0d6h	; 0dc3  ............U.X.
	defb 035h,080h,015h,045h,050h,000h,005h,050h,00dh,050h,000h,000h,001h,004h,055h,008h	; 0dd3  5..EP..P.P....U.
	defb 004h,0aah,009h,0b0h,0aah,02ah,080h,01ah,0c2h,0a0h,000h,002h,0a0h,002h,0a0h,000h	; 0de3  .....*..........
	defb 000h,002h,004h,0aah,008h,004h,0ddh,009h,0f0h,05dh,017h,040h,01dh,0c3h,070h,000h	; 0df3  .........].@..p.
	defb 003h,070h,005h,0d8h,000h,000h,005h,004h,0ddh,008h,004h,077h,009h,060h,077h,01dh	; 0e03  .p.........w.`w.
	defb 0c0h,017h,041h,0d8h,000h,001h,0d8h,003h,070h,000h,000h,007h,004h,077h,008h,004h	; 0e13  ..A.....p....w..
	defb 0ddh,009h,0e0h,05dh,017h,040h,01dh,0c3h,070h,000h,003h,070h,001h,0d8h,000h,000h	; 0e23  ...].@..p..p....
	defb 00dh,004h,0ddh,008h,004h,077h,009h,040h,037h,00dh,0c0h,017h,041h,0dch,000h,001h	; 0e33  .....w.@7...A...
	defb 0dch,001h,074h,000h,000h,017h,004h,077h,008h,004h,0ddh,009h,0c0h,01dh,087h,060h	; 0e43  ..t....w.......`
	defb 01dh,0c1h,074h,000h,001h,074h,001h,0dch,000h,000h,01dh,004h,0ddh,008h,004h,077h	; 0e53  ..t..t.........w
	defb 009h,080h,037h,00dh,0c0h,017h,041h,0dch,000h,001h,0dch,001h,0fch,000h,000h,017h	; 0e63  ..7...A.........
	defb 004h,077h,008h,004h,0ffh,009h,080h,01fh,0c7h,0f0h,01fh,0c0h,0feh,000h,000h,0feh	; 0e73  .w..............
	defb 000h,0fch,000h,000h,03fh,004h,0ffh,011h,000h,01fh,0c7h,0f0h,01fh,0c0h,0feh,000h	; 0e83  ....?...........
	defb 000h,0feh,004h,000h,004h,03fh,004h,0ffh,011h,000h,01fh,0c7h,0f0h,01fh,0c0h,0ffh	; 0e93  .....?..........
	defb 0ffh,0f0h,0feh,004h,000h,004h,07fh,004h,0ffh,010h,0feh,000h,00fh,0e3h,0f8h,01fh	; 0ea3  ................
	defb 0c0h,07fh,0ffh,0f8h,07fh,004h,000h,004h,07fh,004h,0ffh,010h,0feh,000h,00fh,0e3h	; 0eb3  ................
	defb 0f8h,01fh,0c0h,07fh,0ffh,0f0h,07fh,004h,000h,004h,004h,0ffh,011h,0fch,000h,00fh	; 0ec3  ................
	defb 0e3h,0f8h,01fh,0c0h,07fh,000h,000h,07fh,004h,000h,004h,004h,0ffh,011h,0fch,000h	; 0ed3  ................
	defb 007h,0f1h,0fch,01fh,0c0h,03fh,080h,000h,03fh,080h,000h,000h,001h,004h,0ffh,011h	; 0ee3  .....?..?.......
	defb 0f8h,000h,007h,0f1h,0fch,01fh,0c0h,03fh,080h,000h,03fh,080h,01fh,0c0h,001h,004h	; 0ef3  .......?..?.....
	defb 0ffh,011h,0f8h,000h,003h,0f0h,0fch,01fh,0c0h,03fh,080h,000h,03fh,080h,00fh,0c0h	; 0f03  .........?..?...
	defb 003h,004h,0ffh,009h,004h,077h,008h,070h,000h,003h,0f8h,0feh,01fh,0c0h,01fh,0c0h	; 0f13  .....w.p........
	defb 000h,01fh,0c0h,00fh,0e0h,003h,004h,077h,009h,004h,0ddh,008h,0d0h,000h,003h,0d8h	; 0f23  .......w........
	defb 0dfh,03dh,0c0h,01dh,0c0h,000h,01dh,0c0h,00dh,0c0h,005h,004h,0ddh,009h,004h,077h	; 0f33  .=.............w
	defb 008h,060h,000h,003h,07fh,0f7h,0f7h,040h,017h,040h,000h,017h,040h,007h,060h,007h	; 0f43  .`.....@.@..@.`.
	defb 004h,077h,009h,004h,0ddh,008h,0e0h,000h,001h,004h,0ddh,003h,0c0h,00dh,0e0h,000h	; 0f53  .w..............
	defb 00dh,0e0h,005h,0c0h,00dh,004h,0ddh,009h,004h,077h,008h,040h,000h,001h,004h,077h	; 0f63  .........w.@...w
	defb 003h,040h,007h,060h,000h,007h,060h,007h,070h,00fh,004h,077h,009h,004h,0ddh,008h	; 0f73  .@.`..`.p..w....
	defb 0c0h,000h,001h,004h,0ddh,003h,0c0h,00dh,0c0h,000h,00dh,0c0h,005h,0d0h,01dh,004h	; 0f83  ................
	defb 0ddh,009h,004h,0aah,008h,080h,000h,000h,004h,0aah,003h,080h,002h,0a0h,000h,002h	; 0f93  ................
	defb 0a0h,002h,0a8h,01ah,004h,0aah,009h,004h,055h,008h,080h,000h,000h,004h,055h,003h	; 0fa3  ........U.....U.
	defb 040h,005h,050h,000h,005h,050h,005h,058h,035h,004h,055h,009h,004h,0aah,007h,0abh	; 0fb3  @.P..P.X5.U.....
	defb 004h,000h,003h,02ah,0aah,0aah,080h,002h,0aah,0aah,082h,0aah,0aah,0b0h,06ah,004h	; 0fc3  ...*..........j.
	defb 0aah,009h,004h,055h,007h,056h,004h,000h,003h,015h,055h,055h,000h,001h,055h,055h	; 0fd3  ...U.V....UU..UU
	defb 043h,055h,055h,061h,0d5h,004h,055h,009h,004h,0ffh,007h,0fch,004h,000h,003h,00fh	; 0fe3  CUUa..U.........
	defb 0ffh,0feh,000h,000h,07fh,0ffh,080h,0ffh,0ffh,0c3h,004h,0ffh,00ah,004h,000h,000h	; 0ff3  ................
	defb 004h,000h,006h,001h,0e0h,004h,000h,005h,01fh,0ffh,0ffh,0c0h,004h,000h,015h,001h	; 1003  ................
	defb 0f0h,004h,000h,005h,03fh,0ffh,0ffh,0e0h,004h,000h,015h,003h,0f0h,004h,000h,005h	; 1013  ....?...........
	defb 03fh,0ffh,0ffh,0f0h,004h,000h,015h,001h,0f8h,004h,000h,005h,07fh,01fh,0e3h,0f8h	; 1023  ?...............
	defb 004h,000h,015h,001h,0f8h,004h,000h,005h,07eh,00fh,0c1h,0f8h,004h,000h,015h,001h	; 1033  ........~.......
	defb 0f8h,004h,000h,005h,07eh,00fh,0c1h,0f8h,004h,000h,016h,0fch,004h,000h,005h,07eh	; 1043  ....~..........~
	defb 007h,0e0h,0fch,004h,000h,016h,0fch,004h,000h,005h,07eh,007h,0e0h,0fch,004h,000h	; 1053  ..........~.....
	defb 016h,0fch,000h,000h,07fh,0feh,000h,07eh,007h,0e0h,0fch,000h,0ffh,0fch,000h,07fh	; 1063  .......~........
	defb 0f0h,001h,0ffh,004h,000h,00eh,07eh,000h,000h,0ffh,0ffh,000h,07eh,003h,0f0h,07eh	; 1073  ......~.....~..~
	defb 001h,0ffh,0fch,000h,0ffh,0f8h,003h,0ffh,004h,000h,00eh,07eh,000h,000h,0ffh,0ffh	; 1083  ...........~....
	defb 000h,07eh,003h,0f0h,07eh,001h,0ffh,0fch,001h,0ffh,0f8h,003h,0ffh,004h,000h,00eh	; 1093  .~..~...........
	defb 07eh,000h,000h,07ch,03fh,080h,07eh,003h,0f0h,07eh,003h,0f0h,07eh,001h,0fch,0fch	; 10a3  ~..|?.~..~..~...
	defb 007h,0f0h,004h,000h,00eh,03fh,000h,000h,07eh,01fh,080h,07eh,001h,0f8h,03fh,003h	; 10b3  .....?..~..~..?.
	defb 0f0h,07eh,001h,0f8h,07ch,003h,0f0h,004h,000h,00eh,03fh,000h,000h,05ch,01dh,080h	; 10c3  .~..|.....?..\..
	defb 076h,001h,0d8h,01dh,001h,0d0h,076h,001h,070h,078h,003h,0f0h,004h,000h,00eh,03dh	; 10d3  v.....v.px.....=
	defb 000h,000h,037h,077h,040h,05ch,001h,070h,037h,003h,070h,01dh,001h,0d8h,06eh,001h	; 10e3  ..7w@\.p7.p...n.
	defb 0b8h,004h,000h,00eh,017h,000h,070h,01dh,0ddh,0c0h,076h,000h,0dch,01dh,081h,0d0h	; 10f3  ......p...v.....
	defb 037h,001h,070h,03ah,000h,0e8h,004h,000h,00eh,01dh,080h,0dch,037h,077h,040h,05ch	; 1103  7.p:........7w@\
	defb 000h,074h,017h,003h,070h,01dh,001h,0d8h,02eh,001h,0b8h,004h,000h,00eh,017h,040h	; 1113  .t..p..........@
	defb 074h,01dh,080h,000h,076h,000h,0dch,01dh,081h,0d0h,017h,081h,070h,03bh,000h,0ech	; 1123  t...v.......p;..
	defb 004h,000h,00eh,00dh,0c0h,05eh,01ah,080h,000h,02ah,000h,02ah,00ah,082h,0a0h,00ah	; 1133  .....^...*.*....
	defb 080h,0a8h,015h,000h,054h,004h,000h,00eh,00ah,0a0h,02ah,015h,000h,000h,054h,000h	; 1143  ....T.....*...T.
	defb 054h,005h,041h,050h,015h,001h,050h,00ah,000h,0a8h,004h,000h,00eh,005h,050h,056h	; 1153  T.AP..P.......PV
	defb 00ah,0a0h,000h,02ah,000h,02ah,00ah,082h,0a0h,00ah,082h,0a8h,015h,001h,056h,004h	; 1163  ...*.*........V.
	defb 000h,00eh,006h,0aah,0abh,00dh,055h,050h,054h,000h,015h,005h,061h,004h,055h,003h	; 1173  ......UPT...a.U.
	defb 050h,00ah,0aah,0aah,004h,000h,00eh,003h,055h,056h,006h,0aah,0b0h,02ah,000h,02ah	; 1183  P.......UV...*.*
	defb 002h,0a0h,004h,0aah,003h,0a8h,00dh,055h,054h,004h,000h,00fh,0ffh,0f8h,001h,0ffh	; 1193  .......UT.......
	defb 0e0h,03ch,000h,01fh,007h,0c0h,03fh,0ffh,0ffh,0f0h,00fh,0ffh,0f8h,004h,000h,007h	; 11a3  .<....?.........
	defb 004h,005h,020h,004h,045h,040h,004h,005h,040h,004h,045h,040h,004h,005h,020h	; 11b3  .. .E@..@.E@.. 

; ----------------------------------------------------------------------
; DATOS trompo_1: El coche girando, 29 lineas de 10 bytes: parejas de mascara
;   y dibujo
;   0x11c2..0x1406  (580 bytes)
DATA_trompo_1:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0feh,000h,01fh,01fh,0c7h,0c0h,0ffh,000h,0ffh,000h	; 11c2  ................
	defb 0ffh,000h,0ffh,000h,0f0h,000h,0ffh,000h,0ffh,000h,0f1h,001h,0e0h,0e0h,039h,038h	; 11d2  ..............98
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0cfh,00fh,00fh,000h,0feh,000h,00fh,00fh	; 11e2  ................
	defb 000h,000h,046h,046h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bfh,03fh,0f0h,0f0h	; 11f2  ..FF.........?..
	defb 0c1h,001h,0feh,0feh,09eh,09eh,071h,071h,0bfh,080h,0ffh,000h,0ffh,000h,0ffh,000h	; 1202  ......qq........
	defb 063h,063h,07fh,07fh,03eh,03eh,0fdh,0fdh,0e9h,0e9h,03ch,03ch,05fh,040h,0ffh,000h	; 1212  cc..>>....<<_@..
	defb 0ffh,000h,0ffh,000h,07fh,07fh,0abh,0abh,0d5h,0d5h,0fbh,0fbh,09dh,09dh,028h,028h	; 1222  ..............((
	defb 02eh,020h,000h,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,0feh,0feh,02bh,02bh,0f5h,0f5h	; 1232  . ..........++..
	defb 03ah,03ah,094h,094h,0b1h,0b1h,0ffh,0ffh,01fh,000h,0ffh,000h,0ffh,0ffh,0ffh,0ffh	; 1242  ::..............
	defb 0ffh,0ffh,0abh,0abh,07eh,07eh,09dh,09dh,05eh,05eh,000h,000h,0e7h,0e0h,0ffh,000h	; 1252  ....~~..^^......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,05dh,05dh,07fh,07fh,096h,096h,0f0h,0f0h,02ah,02ah	; 1262  ......]]......**
	defb 01bh,018h,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0feh,0feh,03bh,03bh,0ffh,0ffh,00fh,00fh	; 1272  ..........;;....
	defb 081h,081h,055h,055h,045h,044h,0ffh,000h,0ffh,0ffh,0fdh,0fdh,07fh,07fh,00fh,00fh	; 1282  ..UUED..........
	defb 0aah,0aah,0f8h,0f8h,00ah,00ah,0bfh,0bfh,0aah,0aah,0ffh,000h,0ffh,0ffh,0f7h,0f7h	; 1292  ................
	defb 0dfh,0dfh,000h,000h,07fh,07fh,000h,000h,055h,055h,0ffh,0ffh,0f1h,0f1h,07fh,000h	; 12a2  ........UU......
	defb 0ffh,0ffh,0dch,0dch,0f7h,0f7h,090h,090h,000h,000h,00ah,00ah,0abh,0abh,063h,063h	; 12b2  ..............cc
	defb 0b8h,0b8h,0bfh,080h,04fh,04fh,0f7h,0f7h,0fbh,0fbh,0a4h,0a4h,000h,000h,000h,000h	; 12c2  ....OO..........
	defb 017h,017h,0bfh,0bfh,0d0h,0d0h,05fh,040h,0bbh,03bh,0afh,0afh,0ffh,0ffh,0aah,0aah	; 12d2  ......_@.;......
	defb 0a5h,0a5h,025h,025h,04fh,04fh,07fh,07fh,0f8h,0f8h,0a7h,0a0h,0deh,01eh,05fh,05fh	; 12e2  ..%%OO........__
	defb 0edh,0edh,09bh,09bh,055h,055h,027h,027h,057h,057h,0ffh,0ffh,0e9h,0e9h,05bh,058h	; 12f2  ....UU''WW....[X
	defb 0afh,00fh,0e2h,0e2h,07eh,07eh,08eh,08eh,057h,057h,057h,057h,04eh,04eh,0f1h,0f1h	; 1302  ....~~..WWWWNN..
	defb 0f1h,0f1h,02dh,02ch,057h,047h,09fh,09fh,0efh,0efh,08bh,08bh,057h,057h,075h,075h	; 1312  ..-,WG......WWuu
	defb 05eh,05eh,0e2h,0e2h,0f4h,0f4h,0aah,0aah,023h,023h,0e2h,0e2h,057h,057h,092h,092h	; 1322  ^^......##..WW..
	defb 0a5h,0a5h,055h,055h,04ah,04ah,0e4h,0e4h,0b8h,0b8h,065h,065h,0dfh,0dfh,05dh,05dh	; 1332  ..UUJJ....ee..]]
	defb 0d6h,0d6h,084h,084h,000h,000h,000h,000h,01ah,01ah,0e6h,0e6h,0b4h,0b4h,011h,011h	; 1342  ................
	defb 033h,033h,09eh,09eh,032h,032h,0c0h,0c0h,000h,000h,000h,000h,03ah,03ah,071h,071h	; 1352  33..22......::qq
	defb 0bah,0bah,082h,082h,0deh,0deh,02fh,02fh,0e4h,0e4h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 1362  ......//........
	defb 0fbh,0fbh,07eh,07eh,03fh,03fh,055h,054h,077h,077h,0efh,0efh,08fh,08fh,07fh,07fh	; 1372  ..~~??UTww......
	defb 0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,079h,079h,06bh,06bh,0fbh,0f8h,0bdh,0bdh,077h,077h	; 1382  ......yykk....ww
	defb 0ebh,0ebh,080h,080h,000h,000h,000h,000h,00fh,00fh,0bfh,0bfh,0dfh,0dfh,0abh,0a8h	; 1392  ................
	defb 07fh,07fh,0fah,0fah,077h,077h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 13a2  ....ww..........
	defb 0bfh,0bfh,0f7h,0f0h,09fh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 13b2  ................
	defb 0ffh,0ffh,0eeh,0eeh,0ffh,0ffh,0cfh,0c0h,0abh,02bh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 13c2  .........+......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0bfh,080h,0d4h,000h,0bfh,0bfh	; 13d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0e9h,0e8h,07fh,000h	; 13e2  ................
	defb 0ffh,000h,04ah,00ah,0afh,0afh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,06ah,06ah	; 13f2  ..J...........jj
	defb 096h,080h,0ffh,000h	; 1402

; ----------------------------------------------------------------------
; DATOS trompo_2: El coche de lado, con KONAMI escrito, 35 lineas de 10 bytes
;   0x1406..0x16c2  (700 bytes)
DATA_trompo_2:
	defb 0ffh,000h,0ffh,000h,0feh,000h,007h,007h,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 1406  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,081h,001h,0f9h,0f9h,09fh,080h,0ffh,000h	; 1416  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e0h,000h,07eh,07eh,0aah,0aah	; 1426  ............~~..
	defb 0efh,0e0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0feh,000h,01fh,01fh	; 1436  ................
	defb 0aah,0aah,0aeh,0aeh,053h,050h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 1446  ....SP..........
	defb 0fdh,001h,0e0h,0e0h,099h,099h,095h,095h,02dh,02ch,0ffh,000h,0ffh,000h,0ffh,000h	; 1456  ........-,......
	defb 0ffh,000h,0ffh,000h,0fbh,003h,095h,095h,055h,055h,095h,095h,0fah,0fah,000h,000h	; 1466  ........UU......
	defb 07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,003h,0ddh,0ddh,050h,050h,07fh,07fh	; 1476  ............PP..
	defb 055h,055h,0ffh,0ffh,08fh,080h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,003h,0cah,0cah	; 1486  UU..............
	defb 08fh,08fh,09eh,09eh,0abh,0abh,0b0h,0b0h,073h,070h,0ffh,000h,0ffh,000h,0ffh,000h	; 1496  ........sp......
	defb 0fbh,003h,0e3h,0e3h,0ffh,0ffh,01fh,01fh,01fh,01fh,047h,047h,0fdh,0fch,0ffh,000h	; 14a6  ..........GG....
	defb 0ffh,000h,0ffh,000h,0fbh,003h,0ffh,0ffh,0f5h,0f5h,0bdh,0bdh,0bah,0bah,0b3h,0b3h	; 14b6  ................
	defb 0feh,0feh,0ffh,000h,0ffh,000h,0ffh,000h,0fdh,001h,0fdh,0fdh,0aah,0aah,0feh,0feh	; 14c6  ................
	defb 075h,075h,097h,097h,01fh,01fh,03fh,000h,0ffh,000h,0ffh,000h,0fdh,001h,0ffh,0ffh	; 14d6  uu....?.........
	defb 0d5h,0d5h,0feh,0feh,0abh,0abh,00eh,00eh,00fh,00fh,0cch,0c0h,01fh,000h,0ffh,000h	; 14e6  ................
	defb 0fdh,001h,0ffh,0ffh,0feh,0feh,00fh,00fh,0c5h,0c5h,054h,054h,07fh,07fh,0b3h,0b3h	; 14f6  ..........TT....
	defb 0efh,0e0h,0ffh,000h,0fdh,001h,0ffh,0ffh,0e0h,0e0h,003h,003h,08ah,08ah,07ch,07ch	; 1506  ..............||
	defb 0bfh,0bfh,0cdh,0cdh,057h,050h,0ffh,000h,0fdh,001h,0f7h,0f7h,0fch,0fch,054h,054h	; 1516  ....WP........TT
	defb 07eh,07eh,0ach,0ach,0f7h,0f7h,0fah,0fah,00bh,008h,0ffh,000h,0feh,000h,0f5h,0f5h	; 1526  ~~..............
	defb 073h,073h,0ebh,0ebh,081h,081h,03eh,03eh,04dh,04dh,0d4h,0d4h,00bh,008h,0ffh,000h	; 1536  ss....>>MM......
	defb 0feh,000h,0ebh,0ebh,0f0h,0f0h,03ah,03ah,001h,001h,0d8h,0d8h,0feh,0feh,0d4h,0d4h	; 1546  ......::........
	defb 005h,004h,0ffh,000h,0feh,000h,0ebh,0ebh,0b0h,0b0h,005h,005h,000h,000h,073h,073h	; 1556  ..............ss
	defb 03dh,03dh,028h,028h,005h,004h,0ffh,000h,0feh,000h,0ffh,0ffh,0b0h,0b0h,006h,006h	; 1566  ==((............
	defb 000h,000h,037h,037h,0f0h,0f0h,010h,010h,00eh,00eh,0ffh,000h,0ffh,000h,07bh,07bh	; 1576  ..77..........{{
	defb 0b4h,0b4h,00fh,00fh,040h,040h,01bh,01bh,000h,000h,002h,002h,0f2h,0f2h,0ffh,000h	; 1586  ....@@..........
	defb 0ffh,000h,07eh,07eh,0b5h,0b5h,0afh,0afh,080h,080h,01dh,01dh,080h,080h,005h,005h	; 1596  ..~~............
	defb 0ebh,0ebh,07fh,000h,0ffh,000h,0bch,03ch,0b5h,0b5h,0ebh,0ebh,05fh,05fh,008h,008h	; 15a6  .......<....__..
	defb 000h,000h,003h,003h,0b5h,0b5h,07fh,000h,0ffh,000h,0dch,01ch,0b6h,0b6h,0fah,0fah	; 15b6  ................
	defb 09fh,09fh,0cch,0cch,000h,000h,003h,003h,05dh,05dh,07fh,000h,0ffh,000h,0e4h,004h	; 15c6  ........]]......
	defb 0b6h,0b6h,0f7h,0f7h,033h,033h,0a4h,0a4h,000h,000h,003h,003h,011h,011h,07fh,000h	; 15d6  ....33..........
	defb 0ffh,000h,0e6h,006h,0b6h,0b6h,0f7h,0f7h,0a9h,0a9h,0dah,0dah,000h,000h,000h,000h	; 15e6  ................
	defb 007h,007h,07fh,000h,0ffh,000h,0c7h,007h,0b6h,0b6h,0f5h,0f5h,061h,061h,074h,074h	; 15f6  ............aatt
	defb 000h,000h,001h,001h,0f9h,0f9h,07fh,000h,0feh,000h,037h,037h,051h,051h,079h,079h	; 1606  ..........77QQyy
	defb 0b2h,0b2h,0ach,0ach,001h,001h,07eh,07eh,001h,001h,07fh,000h,0f9h,001h,0f7h,0f7h	; 1616  ......~~........
	defb 050h,050h,019h,019h,05eh,05eh,03dh,03dh,000h,000h,000h,000h,00fh,00fh,07fh,000h	; 1626  PP..^^==........
	defb 0f7h,007h,0fah,0fah,0f8h,0f8h,009h,009h,08fh,08fh,070h,070h,000h,000h,001h,001h	; 1636  ..........pp....
	defb 0f0h,0f0h,0ffh,000h,0efh,00fh,0fah,0fah,0ffh,0ffh,009h,009h,053h,053h,0c0h,0c0h	; 1646  ............SS..
	defb 003h,003h,0feh,0feh,01dh,01ch,0ffh,000h,0efh,00fh,0fdh,0fdh,0fbh,0fbh,0edh,0edh	; 1656  ................
	defb 0a8h,0a8h,007h,007h,0fch,0fch,001h,001h,0fbh,0f8h,0ffh,000h,0f7h,007h,0feh,0feh	; 1666  ................
	defb 0b7h,0b7h,0feh,0feh,0c0h,0c0h,000h,000h,001h,001h,0ffh,0ffh,0fbh,0f8h,0ffh,000h	; 1676  ................
	defb 0fbh,003h,0ffh,0ffh,0ffh,0ffh,0eeh,0eeh,0f8h,0f8h,01fh,01fh,02fh,02fh,0ffh,0ffh	; 1686  ............//..
	defb 0f7h,0f0h,0ffh,000h,0fch,000h,07fh,07fh,0ffh,0ffh,0f5h,0f5h,0ffh,0ffh,001h,001h	; 1696  ................
	defb 0ffh,0ffh,0ffh,0ffh,0cfh,0c0h,0ffh,000h,0ffh,000h,081h,001h,0ffh,0ffh,0ffh,0ffh	; 16a6  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,03fh,000h,0ffh,000h	; 16b6  ........?...

; ----------------------------------------------------------------------
; DATOS trompo_3: El coche de frente, 32 lineas de 6 bytes
;   0x16c2..0x1842  (384 bytes)
DATA_trompo_3:
	defb 0ffh,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0c0h,0f4h,004h,092h,092h	; 16c2  ................
	defb 024h,024h,051h,051h,092h,092h,02fh,020h,0f4h,004h,096h,096h,01ch,01ch,0d2h,0d2h	; 16d2  $$QQ../ ........
	defb 08eh,08eh,02fh,020h,0f6h,006h,04bh,04bh,014h,014h,0e2h,0e2h,094h,094h,06fh,060h	; 16e2  ../ ..KK......o`
	defb 0eeh,00eh,049h,049h,00fh,00fh,0f3h,0f3h,014h,014h,077h,070h,0eeh,00eh,000h,000h	; 16f2  ..II......wp....
	defb 03fh,03fh,0fch,0fch,000h,000h,077h,070h,0efh,00fh,0ffh,0ffh,0e0h,0e0h,007h,007h	; 1702  ??....wp........
	defb 0ffh,0ffh,0f7h,0f0h,0efh,00fh,0ffh,0ffh,09fh,09fh,0f9h,0f9h,0ffh,0ffh,077h,070h	; 1712  ..............wp
	defb 0efh,00fh,0ffh,0ffh,07fh,07fh,0d6h,0d6h,0ffh,0ffh,0f7h,0f0h,0efh,00fh,0feh,0feh	; 1722  ................
	defb 0e2h,0e2h,09fh,09fh,07fh,07fh,0f7h,0f0h,0dfh,01fh,0ffh,0ffh,0c1h,0c1h,045h,045h	; 1732  ..............EE
	defb 0ffh,0ffh,0fbh,0f8h,0dfh,01fh,0ffh,0ffh,07dh,07dh,0a2h,0a2h,0ffh,0ffh,0fbh,0f8h	; 1742  ........}}......
	defb 0ddh,01dh,056h,056h,0f5h,0f5h,0d1h,0d1h,07ah,07ah,0bbh,0b8h,0d8h,018h,003h,003h	; 1752  ..VV....zz......
	defb 0b9h,0b9h,0e1h,0e1h,0e0h,0e0h,01bh,018h,0d0h,010h,002h,002h,0c2h,0c2h,0d1h,0d1h	; 1762  ................
	defb 040h,040h,00bh,008h,0d8h,018h,029h,029h,0ffh,0ffh,067h,067h,0a8h,0a8h,01bh,018h	; 1772  @@....))..gg....
	defb 0d0h,010h,004h,004h,07dh,07dh,03fh,03fh,020h,020h,00bh,008h,0d8h,018h,000h,000h	; 1782  ....}}??  ......
	defb 00fh,00fh,0fah,0fah,000h,000h,01bh,018h,0b3h,033h,082h,082h,000h,000h,054h,054h	; 1792  .........3....TT
	defb 041h,041h,0cdh,0cch,0a4h,024h,000h,000h,000h,000h,000h,000h,000h,000h,025h,024h	; 17a2  AA...$........%$
	defb 0b3h,033h,0e2h,0e2h,000h,000h,000h,000h,047h,047h,0cdh,0cch,0a6h,026h,01ch,01ch	; 17b2  .3......GG...&..
	defb 000h,000h,000h,000h,038h,038h,065h,064h,0b6h,036h,02ah,02ah,000h,000h,000h,000h	; 17c2  ....88ed.6**....
	defb 054h,054h,06dh,06ch,0d5h,015h,0e6h,0e6h,000h,000h,000h,000h,067h,067h,0abh,0a8h	; 17d2  TTml........gg..
	defb 0d3h,013h,042h,042h,000h,000h,000h,000h,042h,042h,0cbh,0c8h,0e8h,008h,0e4h,0e4h	; 17e2  ..BB....BB......
	defb 000h,000h,000h,000h,027h,027h,017h,010h,0ech,00ch,018h,018h,000h,000h,000h,000h	; 17f2  ....''..........
	defb 018h,018h,037h,030h,0d7h,017h,000h,000h,000h,000h,000h,000h,000h,000h,0ebh,0e8h	; 1802  ..70............
	defb 0efh,00fh,0f5h,0f5h,040h,040h,005h,005h,0afh,0afh,0f7h,0f0h,0d7h,017h,0ffh,0ffh	; 1812  ....@@..........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ebh,0e8h,0abh,02bh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 1822  .........+......
	defb 0ffh,0ffh,0d5h,0d4h,0d5h,015h,05fh,05fh,0ffh,0ffh,0ffh,0ffh,0fah,0fah,0abh,0a8h	; 1832  ......__........

; ----------------------------------------------------------------------
; DATOS letras_grandes: 26 letras de 16 x 16: A C D E F G H I L N O P R T U V
;   X Y, el ! y las que hacen de giro
;   0x1842..0x1b82  (832 bytes)
DATA_letras_grandes:
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh,000h,0fch,0feh,0feh,0feh,0feh,09eh,01eh	; 1842  ......?.........
	defb 07eh,07ch,078h,077h,06fh,04fh,007h,000h,01eh,01eh,01eh,0feh,0feh,0feh,0fch,000h	; 1852  ~|xwoO..........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,078h,000h,0fch,0feh,0feh,0fch,000h,000h,000h	; 1862  .?...xxx........
	defb 078h,078h,078h,07fh,07fh,07fh,03fh,000h,000h,000h,000h,0fch,0feh,0feh,0fch,000h	; 1872  xxx...?.........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,078h,000h,0f8h,0fch,0feh,0feh,01eh,01eh,01eh	; 1882  .?...xxx........
	defb 078h,078h,078h,079h,07bh,07bh,031h,000h,01eh,01eh,01eh,0feh,0feh,0fch,0f8h,000h	; 1892  xxxy{{1.........
	defb 000h,03fh,07fh,07fh,07fh,078h,079h,07bh,000h,0fch,0feh,0feh,0fch,000h,0fch,0feh	; 18a2  .?...xy{........
	defb 07bh,079h,078h,07fh,07fh,07fh,03fh,000h,0feh,0fch,000h,0fch,0feh,0feh,0fch,000h	; 18b2  {yx...?.........
	defb 000h,03fh,07fh,07fh,07fh,078h,079h,07bh,000h,0fch,0feh,0feh,0fch,000h,0fch,0feh	; 18c2  .?...xy{........
	defb 07bh,079h,078h,078h,078h,078h,030h,000h,0feh,0fch,000h,000h,000h,000h,000h,000h	; 18d2  {yxxxx0.........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,078h,000h,0fch,0feh,0feh,0feh,01eh,00ch,000h	; 18e2  .?...xxx........
	defb 078h,078h,078h,07ch,07fh,07fh,03fh,000h,07ch,0feh,0feh,03eh,0feh,0feh,0fch,000h	; 18f2  xxx|..?.|..>....
	defb 000h,030h,078h,078h,078h,078h,07fh,07fh,000h,00ch,01eh,01eh,01eh,01eh,09eh,0deh	; 1902  .0xxxx..........
	defb 07fh,07fh,078h,078h,078h,078h,030h,000h,0deh,09eh,01eh,01eh,01eh,01eh,00ch,000h	; 1912  ..xxxx0.........
	defb 000h,03ch,07eh,07eh,07eh,07eh,07eh,07eh,000h,000h,000h,000h,000h,000h,000h,000h	; 1922  .<~~~~~~........
	defb 07eh,07eh,07eh,07eh,07eh,07eh,03ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1932  ~~~~~~<.........
	defb 000h,030h,078h,078h,078h,078h,078h,078h,000h,000h,000h,000h,000h,000h,000h,000h	; 1942  .0xxxxxx........
	defb 078h,078h,078h,07fh,07fh,07fh,03fh,000h,000h,000h,000h,0fch,0feh,0feh,0fch,000h	; 1952  xxx...?.........
	defb 000h,03fh,07fh,07bh,07bh,07bh,07bh,07bh,000h,08ch,0deh,0deh,0deh,0deh,0deh,0deh	; 1962  .?.{{{{{........
	defb 07bh,07bh,07bh,07bh,07bh,07bh,031h,000h,0deh,0deh,0deh,0deh,0deh,0feh,0fch,000h	; 1972  {{{{{{1.........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,078h,000h,0fch,0feh,0feh,0feh,01eh,01eh,01eh	; 1982  .?...xxx........
	defb 078h,078h,078h,07fh,07fh,07fh,03fh,000h,01eh,01eh,01eh,0feh,0feh,0feh,0fch,000h	; 1992  xxx...?.........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,079h,000h,0fch,0feh,0feh,0feh,01eh,01eh,0feh	; 19a2  .?...xxy........
	defb 07bh,07bh,079h,078h,078h,078h,030h,000h,0feh,0feh,0fch,000h,000h,000h,000h,000h	; 19b2  {{yxxx0.........
	defb 000h,03fh,07fh,07fh,07fh,078h,078h,07fh,000h,0fch,0feh,0feh,0feh,01eh,01eh,0feh	; 19c2  .?...xx.........
	defb 07fh,07fh,07fh,078h,078h,078h,030h,000h,0feh,0fch,0feh,01eh,01eh,01eh,00ch,000h	; 19d2  ...xxx0.........
	defb 000h,03fh,07fh,07fh,07fh,070h,07fh,07fh,000h,0fch,0feh,0feh,0fch,000h,0fch,0feh	; 19e2  .?...p..........
	defb 07fh,03fh,000h,03fh,07fh,07fh,03fh,000h,0feh,0feh,00eh,0feh,0feh,0feh,0fch,000h	; 19f2  .?.?..?.........
	defb 000h,03fh,07fh,07fh,03fh,003h,003h,003h,000h,0fch,0feh,0feh,0fch,0c0h,0c0h,0c0h	; 1a02  .?..?...........
	defb 003h,003h,003h,003h,003h,003h,001h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h	; 1a12  ................
	defb 000h,030h,078h,078h,078h,078h,078h,078h,000h,00ch,01eh,01eh,01eh,01eh,01eh,01eh	; 1a22  .0xxxxxx........
	defb 078h,078h,078h,07fh,07fh,07fh,03fh,000h,01eh,01eh,01eh,0feh,0feh,0feh,0fch,000h	; 1a32  xxx...?.........
	defb 000h,078h,07ch,03ch,03eh,01eh,01fh,00fh,000h,00ch,01eh,01eh,01eh,01eh,01eh,01eh	; 1a42  .x|<>...........
	defb 00fh,007h,007h,003h,003h,001h,000h,000h,09eh,09eh,0deh,0deh,0feh,0feh,0fch,000h	; 1a52  ................
	defb 000h,070h,078h,07ch,03eh,01fh,00fh,007h,000h,00eh,01eh,03eh,07ch,0f8h,0f0h,0e0h	; 1a62  .px|>......>|...
	defb 007h,00fh,01fh,03eh,07ch,078h,070h,000h,0e0h,0f0h,0f8h,07ch,03eh,01eh,00eh,000h	; 1a72  ...>|xp....|>...
	defb 000h,030h,078h,078h,078h,07fh,07fh,03fh,000h,00ch,01eh,01eh,01eh,0feh,0feh,0fch	; 1a82  .0xxx..?........
	defb 003h,003h,003h,003h,003h,003h,001h,000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h	; 1a92  ................
	defb 000h,001h,003h,003h,003h,003h,003h,003h,000h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 1aa2  ................
	defb 003h,003h,001h,000h,001h,003h,001h,000h,0c0h,0c0h,080h,000h,080h,0c0h,080h,000h	; 1ab2  ................
	defb 000h,07fh,07fh,077h,06eh,05dh,07fh,077h,000h,0feh,0f6h,06eh,0deh,0beh,0feh,0feh	; 1ac2  ...wn].w...n....
	defb 06eh,07dh,07ah,07dh,07bh,077h,07fh,000h,0feh,0feh,0feh,0fah,0f6h,0feh,0feh,000h	; 1ad2  n}z}{w..........
	defb 000h,007h,01fh,01fh,01eh,01dh,01bh,01fh,0f0h,0e8h,0ech,0cch,0a4h,0ach,06ch,0ech	; 1ae2  ..............l.
	defb 01fh,01fh,01ah,016h,01fh,01fh,007h,000h,0ech,06ch,0ech,0cch,0ach,0ach,0e8h,0f0h	; 1af2  .........l......
	defb 000h,007h,006h,005h,007h,007h,007h,006h,000h,0e0h,0e0h,0e0h,0e0h,0a0h,060h,0a0h	; 1b02  ..............`.
	defb 007h,007h,007h,007h,006h,005h,007h,000h,0e0h,0a0h,0e0h,060h,0e0h,0e0h,0e0h,000h	; 1b12  ...........`....
	defb 000h,07eh,076h,06eh,05eh,07ah,076h,07eh,000h,000h,000h,000h,000h,000h,000h,000h	; 1b22  .~vn^zv~........
	defb 06eh,07eh,07eh,06eh,05eh,07eh,07eh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1b32  n~~n^~~.........
	defb 018h,03ch,07ch,06ch,05ch,07ch,07ch,06ch,000h,000h,000h,000h,000h,000h,000h,000h	; 1b42  .<|l\||l........
	defb 05ch,07ch,07ch,07ch,05ch,07ch,03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h	; 1b52  \|||\|<.........
	defb 000h,03ch,02ch,03ch,034h,02ch,03ch,034h,000h,000h,000h,000h,000h,000h,000h,000h	; 1b62  .<,<4,<4........
	defb 03ch,03ch,034h,02ch,03ch,034h,03ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 1b72  <<4,<4<.........

; ----------------------------------------------------------------------
; DATOS casillas_mapa: 46 casillas de 8 x 8 para el circuito
;   0x1b82..0x1cf2  (368 bytes)
DATA_casillas_mapa:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 1b82  ........
	defb 000h,0ffh,085h,083h,085h,083h,085h,083h	; 1b8a  ........
	defb 000h,000h,001h,003h,007h,00fh,01fh,03fh	; 1b92  .......?
	defb 07fh,0c3h,083h,085h,083h,085h,0dbh,0ffh	; 1b9a  ........
	defb 0ffh,0c3h,083h,085h,083h,085h,0dbh,0ffh	; 1ba2  ........
	defb 085h,083h,085h,083h,085h,083h,085h,083h	; 1baa  ........
	defb 07fh,0c3h,083h,085h,083h,085h,0dbh,0feh	; 1bb2  ........
	defb 0fch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h	; 1bba  ........
	defb 085h,083h,085h,083h,085h,083h,085h,0ffh	; 1bc2  ........
	defb 003h,001h,000h,000h,000h,000h,000h,000h	; 1bca  ........
	defb 0ffh,0c3h,083h,085h,083h,085h,0dbh,0feh	; 1bd2  ........
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; 1bda  ........
	defb 000h,000h,000h,000h,000h,000h,000h,0ffh	; 1be2  ........
	defb 000h,000h,000h,000h,000h,000h,000h,080h	; 1bea  ........
	defb 0ffh,0c3h,083h,085h,083h,085h,0dbh,07fh	; 1bf2  ........
	defb 000h,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch	; 1bfa  ........
	defb 001h,001h,001h,001h,001h,001h,001h,001h	; 1c02  ........
	defb 080h,080h,080h,080h,080h,080h,080h,081h	; 1c0a  ........
	defb 03fh,01fh,00fh,007h,003h,001h,000h,000h	; 1c12  ?.......
	defb 0feh,0c3h,083h,085h,083h,085h,0dbh,07fh	; 1c1a  ........
	defb 081h,081h,081h,081h,081h,081h,081h,081h	; 1c22  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 1c2a  ........
	defb 038h,038h,038h,038h,038h,038h,038h,038h	; 1c32  88888888
	defb 01fh,01fh,01fh,01ch,01ch,01ch,01ch,01fh	; 1c3a  ........
	defb 0c0h,0c0h,0c0h,000h,000h,000h,000h,080h	; 1c42  ........
	defb 001h,000h,000h,000h,000h,000h,000h,000h	; 1c4a  ........
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h	; 1c52  ........
	defb 081h,000h,000h,000h,000h,000h,000h,000h	; 1c5a  ........
	defb 080h,000h,000h,000h,000h,000h,000h,000h	; 1c62  ........
	defb 038h,038h,038h,038h,038h,03fh,03fh,03fh	; 1c6a  88888???
	defb 01fh,01fh,01ch,01ch,01ch,0dfh,0dfh,0dfh	; 1c72  ........
	defb 080h,080h,000h,000h,000h,0c0h,0c0h,0c0h	; 1c7a  ........
	defb 000h,03fh,03fh,03fh,038h,038h,038h,038h	; 1c82  .???8888
	defb 000h,077h,077h,077h,077h,077h,077h,077h	; 1c8a  .wwwwwww
	defb 000h,0f7h,0f7h,037h,037h,037h,0f7h,0f7h	; 1c92  ...777..
	defb 000h,0eeh,0eeh,0eeh,00eh,00eh,00eh,00eh	; 1c9a  ........
	defb 000h,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh	; 1ca2  ........
	defb 000h,0feh,0feh,0feh,038h,038h,038h,038h	; 1caa  ....8888
	defb 0feh,0c3h,083h,085h,083h,085h,0dbh,0ffh	; 1cb2  ........
	defb 038h,038h,038h,038h,03fh,03fh,03fh,03fh	; 1cba  8888????
	defb 077h,077h,077h,077h,077h,077h,077h,077h	; 1cc2  wwwwwwww
	defb 0e7h,067h,077h,077h,077h,077h,077h,077h	; 1cca  .gwwwwww
	defb 00eh,00eh,00eh,00eh,0eeh,0efh,0efh,0efh	; 1cd2  ........
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh	; 1cda  ........
	defb 03fh,01fh,00fh,007h,003h,001h,000h,001h	; 1ce2  ?.......
	defb 0feh,0c3h,083h,085h,083h,085h,0dbh,0feh	; 1cea  ........

; ----------------------------------------------------------------------
; DATOS mapa_nombres: El circuito, comprimido: que casilla va en cada sitio
;   0x1cf2..0x1de3  (241 bytes)
DATA_mapa_nombres:
	defb 0ffh,000h,06bh,001h,0ffh,000h,018h,002h,003h,0ffh,004h,005h,005h,0ffh,004h,013h	; 1cf2  ..k.............
	defb 0ffh,000h,004h,002h,006h,007h,0ffh,000h,005h,008h,0ffh,000h,011h,009h,004h,0ffh	; 1d02  ................
	defb 000h,003h,002h,006h,007h,0ffh,000h,018h,002h,00ah,0ffh,000h,003h,003h,007h,0ffh	; 1d12  ................
	defb 000h,009h,00bh,00ch,00ch,00dh,0ffh,000h,00bh,002h,006h,007h,0ffh,000h,003h,00eh	; 1d22  ................
	defb 00fh,0ffh,000h,009h,010h,000h,000h,011h,0ffh,00ch,007h,00dh,000h,000h,002h,006h	; 1d32  ................
	defb 007h,0ffh,000h,004h,012h,013h,00fh,0ffh,000h,008h,010h,000h,000h,014h,0ffh,000h	; 1d42  ................
	defb 007h,015h,000h,001h,006h,007h,0ffh,000h,006h,012h,013h,00fh,0ffh,000h,007h,010h	; 1d52  ................
	defb 000h,000h,014h,0ffh,000h,007h,015h,000h,005h,007h,0ffh,000h,004h,016h,017h,018h	; 1d62  ................
	defb 000h,012h,013h,00fh,0ffh,000h,006h,019h,01ah,01ah,01bh,0ffh,01ah,007h,01ch,000h	; 1d72  ................
	defb 008h,00fh,0ffh,000h,004h,01dh,01eh,01fh,000h,000h,012h,013h,00fh,0ffh,000h,012h	; 1d82  ................
	defb 012h,013h,00fh,0ffh,000h,003h,020h,021h,022h,023h,024h,025h,012h,026h,0ffh,000h	; 1d92  ...... !"#$%.&..
	defb 013h,012h,013h,00fh,000h,000h,027h,028h,029h,02ah,02bh,016h,000h,00eh,00fh,0ffh	; 1da2  ......'()*+.....
	defb 000h,003h,001h,002h,006h,004h,013h,00fh,0ffh,000h,005h,002h,003h,004h,026h,00fh	; 1db2  ..............&.
	defb 02ch,02dh,0ffh,000h,009h,012h,00eh,0ffh,004h,003h,005h,006h,007h,000h,012h,00eh	; 1dc2  ,-..............
	defb 0ffh,004h,005h,00ah,007h,000h,012h,00eh,00ah,007h,0ffh,000h,00eh,008h,0ffh,000h	; 1dd2  ................
	defb 013h	; 1de2

; ----------------------------------------------------------------------
; DATOS mapa_colores: Los colores del circuito, comprimidos
;   0x1de3..0x1e4f  (108 bytes)
DATA_mapa_colores:
	defb 0ffh,046h,040h,0ffh,006h,020h,0ffh,070h,00bh,078h,0ffh,070h,01fh,078h,0ffh,070h	; 1de3  .F@.. .p.x.p.x.p
	defb 019h,0ffh,030h,006h,078h,0ffh,030h,012h,0ffh,070h,01fh,030h,0ffh,070h,005h,030h	; 1df3  ..0.x.0..p.0.p.0
	defb 0ffh,070h,01fh,030h,0ffh,070h,00ah,07ah,07ah,0ffh,070h,01eh,07ah,07ah,070h,0ffh	; 1e03  .p.0.p.zz.p.zzp.
	defb 07ah,007h,070h,070h,078h,0ffh,070h,013h,07ah,07ah,070h,0ffh,07ah,007h,070h,070h	; 1e13  z.ppx.p.zzp.z.pp
	defb 078h,0ffh,070h,005h,0ffh,072h,003h,0ffh,070h,017h,078h,0ffh,070h,005h,0ffh,072h	; 1e23  x.p..r..p.x.p..r
	defb 003h,0ffh,070h,01dh,0ffh,072h,006h,0ffh,070h,01ah,0ffh,072h,006h,0ffh,070h,006h	; 1e33  ..p..r..p..r..p.
	defb 078h,0ffh,070h,01fh,078h,0ffh,070h,01fh,078h,0ffh,070h,013h	; 1e43  x.p.x.p.x.p.

; ======================================================================
; CODIGO 0x1e4f..0x1eae  (95 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Sonido, VDP y mandos  =====
; ----------------------------------------------------------------------
pon_efecto:		; El efecto A
	jp empieza_efecto		;1e4f   ; copia la ficha del efecto A y lo dispara
pon_musica:		; La musica A
	jp empieza_musica		;1e52   ; prepara los tres canales con la musica A
calla:		; Fuera musica y efectos
	jp para_todo		;1e55   ; sin musica y sin efecto
mueve_palanca:		; La palanca del cambio va al otro lado
	ld a,(08f3dh)		;1e58   ; donde esta
	or a			;1e5b   ; en la corta?
	ld a,001h		;1e5c   ; hacia arriba
	jr z,mueve_palanca_1		;1e5e   ; si
	ld a,0ffh		;1e60   ; hacia abajo
mueve_palanca_1:
	ld (08f3ch),a		;1e62   ; guarda hacia donde se mueve la palanca del cambio
	ret			;1e65
ruido_motor:		; El motor, directo al PSG, si no suena otra cosa
	ld hl,0b638h		;1e66   ; hay musica
	ld a,(hl)			;1e69   ; ni musica
	inc hl			;1e6a
	or (hl)			;1e6b   ; ni efecto
	ret nz			;1e6c
	ld hl,01eaeh		;1e6d   ; siete registros
	ld bc,005fdh		;1e70   ; del 11 al 5
ruido_motor_1:
	push bc			;1e73   ; lo aparta: B lleva la cuenta
	ld a,(hl)			;1e74   ; que registro
	out (0a0h),a		;1e75   ; elige el registro del PSG
	inc hl			;1e77
	ld a,(hl)			;1e78   ; su valor
	out (0a1h),a		;1e79   ; su valor
	inc hl			;1e7b
	pop bc			;1e7c
	djnz ruido_motor_1		;1e7d
	ld a,(0e8ebh)		;1e7f   ; la velocidad
	or a			;1e82
	jr nz,ruido_motor_2		;1e83   ; se mueve
	ld a,008h		;1e85   ; parado, el canal A sin volumen
	out (0a0h),a		;1e87   ; elige el registro del PSG
	xor a			;1e89
	out (0a1h),a		;1e8a   ; su valor
	ret			;1e8c
ruido_motor_2:
	srl a		;1e8d   ; entre 4
	srl a		;1e8f
	sub 03fh		;1e91   ; 63 menos eso: cuanto mas rapido, mas agudo
	neg		;1e93
	add a,03fh		;1e95
	ld c,a			;1e97
	ld a,(08f3dh)		;1e98   ; la palanca del cambio, de 0 (corta) a 4 (larga)
	or a			;1e9b   ; en la larga suena mas grave
	jr nz,ruido_motor_3		;1e9c
	ld a,c			;1e9e
	sub 00bh		;1e9f
	ld c,a			;1ea1
ruido_motor_3:
	ld a,c			;1ea2
	ld e,00bh		;1ea3   ; el periodo de la envolvente, que es el que da el tono
	ld c,0a0h		;1ea5
	out (c),e		;1ea7
	ld c,0a1h		;1ea9
	out (c),a		;1eab
	ret			;1ead

; ----------------------------------------------------------------------
; DATOS motor: El motor, del registro 11 al 5 del PSG: valores del ruido, el
;   mezclador, los volumenes y la envolvente
;   0x1eae..0x1eb8  (10 bytes)
DATA_motor:
	defb 007h,0f7h,008h,01fh,00ch,000h,00dh,008h,006h,005h	; 1eae  ..........

; ======================================================================
; CODIGO 0x1eb8..0x1f0a  (82 bytes)
; ======================================================================


a_vram:		; Prepara el VDP para escribir en HL
	push af			;1eb8
	ld a,r		;1eb9   ; P/V dice si habia interrupciones
	push af			;1ebb
	di			;1ebc
	ld a,l			;1ebd   ; primero el byte bajo
	out (099h),a		;1ebe   ; al VDP
	ld a,h			;1ec0
	or 040h		;1ec1   ; el bit 6: escribir
	out (099h),a		;1ec3   ; al VDP
	pop af			;1ec5
	jp po,a_vram_1		;1ec6   ; no estaban: que sigan sin estar
	ei			;1ec9
a_vram_1:
	pop af			;1eca
	ret			;1ecb
de_vram:		; Prepara el VDP para leer de HL
	di			;1ecc
	push af			;1ecd
	ld a,l			;1ece
	out (099h),a		;1ecf   ; al VDP
	ld a,h			;1ed1
	and 03fh		;1ed2
	out (099h),a		;1ed4   ; al VDP
	pop af			;1ed6
	ret			;1ed7
pon_pantalla:		; SCREEN 2, en blanco
	call apaga		;1ed8   ; pantalla apagada
	call registros_vdp		;1edb   ; los ocho registros y la tabla de nombres
	call borra_pantalla		;1ede   ; puntos y colores
	call enciende		;1ee1   ; pantalla encendida
	ret			;1ee4
registros_vdp:		; Los ocho registros y la tabla de nombres
	push af			;1ee5
	push bc			;1ee6
	push hl			;1ee7
	ld hl,01f0ah		;1ee8   ; los registros del VDP
	ld b,008h		;1eeb   ; ocho, del 7 al 0
registros_vdp_1:
	ld c,(hl)			;1eed   ; su valor
	dec b			;1eee
	call pon_registro		;1eef   ; el registro B del VDP
	inc b			;1ef2
	inc hl			;1ef3
	djnz registros_vdp_1		;1ef4
	ld hl,01800h		;1ef6   ; los nombres
	call a_vram		;1ef9   ; prepara el VDP para escribir en HL
	ld b,003h		;1efc   ; tres tercios
	xor a			;1efe
registros_vdp_2:
	out (098h),a		;1eff   ; las 256 casillas seguidas
	inc a			;1f01
	jr nz,registros_vdp_2		;1f02
	djnz registros_vdp_2		;1f04
	pop hl			;1f06
	pop bc			;1f07
	pop af			;1f08
	ret			;1f09

; ----------------------------------------------------------------------
; DATOS vdp: Los registros del VDP, del 7 al 0
;   0x1f0a..0x1f12  (8 bytes)
DATA_vdp:
	defb 0f1h,007h,038h,003h,0ffh,006h,0e2h,002h	; 1f0a  ..8.....

; ======================================================================
; CODIGO 0x1f12..0x1f72  (96 bytes)
; ======================================================================


enciende:		; Pantalla encendida
	push af			;1f12
	push bc			;1f13
	in a,(099h)		;1f14   ; al VDP
	call espera_cuadro		;1f16   ; hasta que llega la interrupcion del VDP
	ld b,001h		;1f19
	ld c,0e2h		;1f1b   ; registro 1: encendida, interrupciones y sprites de 16 x 16
	call pon_registro		;1f1d   ; el registro B del VDP
	pop bc			;1f20
	pop af			;1f21
	ret			;1f22
apaga:		; Pantalla apagada
	push af			;1f23
	push bc			;1f24
	in a,(099h)		;1f25   ; al VDP
	call espera_cuadro		;1f27   ; hasta que llega la interrupcion del VDP
	ld b,001h		;1f2a
	ld c,0a2h		;1f2c
	call pon_registro		;1f2e   ; el registro B del VDP
	pop bc			;1f31
	pop af			;1f32
	ret			;1f33
pon_borde:		; El color del borde, y el del 0
	push af			;1f34
	push bc			;1f35
	and 00fh		;1f36
	ld c,a			;1f38
	ld b,007h		;1f39
	call pon_registro		;1f3b   ; el registro B del VDP
	pop bc			;1f3e
	pop af			;1f3f
	ret			;1f40
pon_registro:		; El registro B del VDP, con C
	push af			;1f41
	ld a,c			;1f42
	out (099h),a		;1f43   ; al VDP
	ld a,b			;1f45
	or 080h		;1f46
	push af			;1f48
	pop af			;1f49
	out (099h),a		;1f4a   ; al VDP
	pop af			;1f4c
	ret			;1f4d
vuelca_sprites:		; La tabla de sprites, de 0x1F72 a la VRAM
	push af			;1f4e
	push bc			;1f4f
	push hl			;1f50
	ld hl,01c00h		;1f51
	call a_vram		;1f54   ; prepara el VDP para escribir en HL
	ld hl,01f72h		;1f57   ; la tabla de sprites que se vuelca
	ld b,080h		;1f5a
	ld c,098h		;1f5c
vuelca_sprites_1:
	outi		;1f5e   ; 128 bytes, los 32 sprites
	jp nz,vuelca_sprites_1		;1f60
	pop hl			;1f63
	pop bc			;1f64
	pop af			;1f65
	ret			;1f66
quita_sprites:		; Ningun sprite
	push af			;1f67
	ld a,0d0h		;1f68   ; 208 en el primero: no hay mas
	ld (01f72h),a		;1f6a   ; guarda la tabla de sprites que se vuelca
	call vuelca_sprites		;1f6d   ; la tabla de sprites
	pop af			;1f70
	ret			;1f71

; ----------------------------------------------------------------------
; DATOS sprites: La tabla de sprites que se vuelca, 32 fichas. La cinta trae
;   aqui restos de los datos de 0x5F72
;   0x1f72..0x1ff2  (128 bytes)
DATA_sprites:
	defb 008h,024h,008h,008h	; 1f72
	defb 006h,018h,008h,008h	; 1f76
	defb 004h,002h,0cfh,066h	; 1f7a
	defb 002h,0cfh,066h,002h	; 1f7e
	defb 0cfh,066h,002h,0cfh	; 1f82
	defb 066h,002h,097h,066h	; 1f86
	defb 002h,097h,066h,002h	; 1f8a
	defb 097h,066h,002h,097h	; 1f8e
	defb 066h,002h,067h,066h	; 1f92
	defb 002h,067h,066h,002h	; 1f96
	defb 067h,066h,002h,067h	; 1f9a
	defb 066h,002h,017h,066h	; 1f9e
	defb 002h,017h,066h,002h	; 1fa2
	defb 03fh,066h,002h,03fh	; 1fa6
	defb 066h,001h,0e7h,065h	; 1faa
	defb 001h,0e7h,065h,002h	; 1fae
	defb 0f7h,065h,002h,0f7h	; 1fb2
	defb 065h,001h,09fh,065h	; 1fb6
	defb 001h,0abh,065h,002h	; 1fba
	defb 0b7h,065h,002h,0cfh	; 1fbe
	defb 065h,001h,077h,065h	; 1fc2
	defb 001h,07fh,065h,001h	; 1fc6
	defb 087h,065h,002h,08fh	; 1fca
	defb 065h,02ah,065h,0ddh	; 1fce
	defb 064h,090h,064h,043h	; 1fd2
	defb 064h,0f6h,063h,0a9h	; 1fd6
	defb 063h,05ch,063h,00fh	; 1fda
	defb 063h,0c2h,062h,075h	; 1fde
	defb 062h,028h,062h,0f0h	; 1fe2
	defb 0f0h,0b0h,0ffh,0ffh	; 1fe6
	defb 030h,0ffh,0f0h,0ffh	; 1fea
	defb 0f5h,0f5h,0f5h,0f5h	; 1fee

; ======================================================================
; CODIGO 0x1ff2..0x1ffe  (12 bytes)
; ======================================================================


lee_fila:		; La fila C del teclado
	in a,(0aah)		;1ff2   ; la fila del teclado
	and 0b0h		;1ff4
	or 040h		;1ff6   ; el motor de la cinta, parado
	or c			;1ff8
	out (0aah),a		;1ff9   ; la fila del teclado
	in a,(0a9h)		;1ffb   ; las teclas de esa fila
	ret			;1ffd

; ----------------------------------------------------------------------
; DATOS teclas_viejas: 72 bytes que ninguna rutina lee: numeros correlativos
;   de tecla y letras en el orden del teclado
;   0x1ffe..0x2046  (72 bytes)
DATA_teclas_viejas:
	defb 020h,00ch,08dh,07fh,08eh,08fh,090h,091h,089h,08ah,01bh,009h,08bh,008h,08ch,00dh	; 1ffe   ...............
	defb 081h,082h,083h,084h,085h,086h,087h,088h,053h,054h,055h,056h,057h,058h,059h,05ah	; 200e  ........STUVWXYZ
	defb 04bh,04ch,04dh,04eh,04fh,050h,051h,052h,043h,044h,045h,046h,047h,048h,049h,04ah	; 201e  KLMNOPQRCDEFGHIJ
	defb 027h,060h,02ch,02eh,02fh,080h,041h,042h,038h,039h,02dh,03dh,05ch,05dh,05bh,03bh	; 202e  '`,./.AB89-=\][;
	defb 030h,031h,032h,033h,034h,035h,036h,037h	; 203e  01234567

; ======================================================================
; CODIGO 0x2046..0x20ba  (116 bytes)
; ======================================================================


lee_mando:		; El jp lo cambia el menu: palanca o teclado
	jp lee_palanca		;2046   ; el joystick del puerto 1
lee_palanca:		; El joystick del puerto 1
	di			;2049
	push bc			;204a
	ld a,00fh		;204b   ; el registro 15 del PSG
	out (0a0h),a		;204d   ; elige el registro del PSG
	in a,(0a2h)		;204f   ; lo que hay en el registro 14
	and 0afh		;2051   ; el puerto 1
	or 003h		;2053
	out (0a1h),a		;2055   ; su valor
	ld a,00eh		;2057   ; el registro 14
	out (0a0h),a		;2059   ; elige el registro del PSG
	in a,(0a2h)		;205b   ; lo que hay en el registro 14
	cpl			;205d   ; a uno lo pulsado
	add a,a			;205e   ; un bit arriba
	bit 5,a		;205f   ; el primer boton?
	jr z,lee_palanca_1		;2061
	set 0,a		;2063   ; si: el cambio
lee_palanca_1:
	ld c,a			;2065   ; bits: 1 adelante, 2 atras, 3 izquierda, 4 derecha
	and 007h		;2066
	bit 4,c		;2068   ; a la derecha?
	jr z,lee_palanca_2		;206a
	set 3,a		;206c   ; es el bit 3
lee_palanca_2:
	bit 3,c		;206e   ; a la izquierda?
	jr z,lee_palanca_3		;2070
	set 4,a		;2072
lee_palanca_3:
	and 01fh		;2074
	jp arregla_mando		;2076   ; quita lo imposible y hace que el cambio valga una vez
lee_teclas:		; Las cinco teclas elegidas
	push bc			;2079
	push hl			;207a
	ld hl,020bah		;207b   ; fila y bit de cada una
	ld e,008h		;207e   ; cinco bits
lee_teclas_1:
	ld c,(hl)			;2080   ; su fila
	inc hl			;2081
	call lee_fila		;2082   ; la fila C del teclado
	or (hl)			;2085   ; los demas bits, a uno
	inc hl			;2086
	cp 0ffh		;2087   ; pulsada, acarreo
	rl e		;2089   ; entra por abajo
	jr nc,lee_teclas_1		;208b   ; hasta que sale el uno
	pop hl			;208d
	ld a,e			;208e
arregla_mando:		; Quita lo imposible y hace que el cambio valga una vez
	push hl			;208f
	ld b,a			;2090
	and 006h		;2091   ; gas y freno a la vez?
	cp 006h		;2093
	jr nz,arregla_mando_1		;2095
	ld a,b			;2097   ; ninguno de los dos
	and 0f9h		;2098
	ld b,a			;209a
arregla_mando_1:
	ld a,b			;209b   ; izquierda y derecha a la vez?
	and 018h		;209c
	cp 018h		;209e
	jr nz,arregla_mando_2		;20a0
	ld a,b			;20a2
	and 0e7h		;20a3
	ld b,a			;20a5
arregla_mando_2:
	ld a,b			;20a6
	and 001h		;20a7   ; el cambio
	ld hl,08f21h		;20a9   ; el boton de cambio, como estaba antes
	cp (hl)			;20ac   ; como estaba?
	jr nz,arregla_mando_3		;20ad   ; ha cambiado de estado
	res 0,b		;20af   ; sigue igual: no cuenta
	jr arregla_mando_4		;20b1
arregla_mando_3:
	ld (08f21h),a		;20b3   ; guarda el boton de cambio, como estaba antes
arregla_mando_4:
	ld a,b			;20b6
	pop hl			;20b7
	pop bc			;20b8
	ret			;20b9

; ----------------------------------------------------------------------
; DATOS teclas: Las teclas, fila y mascara: I izquierda, P derecha, Z freno, Q
;   gas y espacio cambio
;   0x20ba..0x20c4  (10 bytes)
DATA_teclas:
	defb 003h,0bfh	; 20ba
	defb 004h,0dfh	; 20bc
	defb 005h,07fh	; 20be
	defb 004h,0bfh	; 20c0
	defb 008h,0feh	; 20c2

; ======================================================================
; CODIGO 0x20c4..0x2230  (364 bytes)
; ======================================================================


dibuja_letra_16:		; Una letra de 16 x 16, a la VRAM: DE el sitio, BC las letras
	ld l,a			;20c4
	ld h,000h		;20c5
	add hl,hl			;20c7   ; por 32 bytes
	add hl,hl			;20c8
	add hl,hl			;20c9
	add hl,hl			;20ca
	add hl,hl			;20cb
	add hl,bc			;20cc
	ld b,002h		;20cd   ; dos filas de casillas
	ld c,098h		;20cf
	push de			;20d1
dibuja_letra_16_1:
	push bc			;20d2
	ex de,hl			;20d3
	call a_vram		;20d4   ; el sitio en la VRAM
	ex de,hl			;20d7
	outi		;20d8   ; un byte de la letra
	nop			;20da
	nop			;20db
	outi		;20dc   ; un byte de la letra
	nop			;20de
	nop			;20df
	outi		;20e0   ; un byte de la letra
	nop			;20e2
	nop			;20e3
	outi		;20e4   ; un byte de la letra
	nop			;20e6
	nop			;20e7
	outi		;20e8   ; un byte de la letra
	nop			;20ea
	nop			;20eb
	outi		;20ec   ; un byte de la letra
	nop			;20ee
	nop			;20ef
	outi		;20f0   ; un byte de la letra
	nop			;20f2
	nop			;20f3
	outi		;20f4   ; un byte de la letra
	nop			;20f6
	nop			;20f7
	outi		;20f8   ; un byte de la letra
	nop			;20fa
	nop			;20fb
	outi		;20fc   ; un byte de la letra
	nop			;20fe
	nop			;20ff
	outi		;2100   ; un byte de la letra
	nop			;2102
	nop			;2103
	outi		;2104   ; un byte de la letra
	nop			;2106
	nop			;2107
	outi		;2108   ; un byte de la letra
	nop			;210a
	nop			;210b
	outi		;210c   ; un byte de la letra
	nop			;210e
	nop			;210f
	outi		;2110   ; un byte de la letra
	nop			;2112
	nop			;2113
	outi		;2114   ; un byte de la letra
	nop			;2116   ; la otra mitad, una fila de casillas mas abajo
	nop			;2117
	inc d			;2118
	pop bc			;2119
	djnz dibuja_letra_16_1		;211a
	pop hl			;211c
	ld a,l			;211d   ; el sitio de la letra siguiente
	add a,010h		;211e
	ld l,a			;2120
	ret			;2121

; ----------------------------------------------------------------------
; =====  La carrera  =====
; ----------------------------------------------------------------------
choca:		; Empieza el trompo
	ld a,004h		;2122   ; el efecto 4, el golpe
	call pon_efecto		;2124   ; el efecto A
	ld a,0ffh		;2127   ; el coche da vueltas
	ld (08f25h),a		;2129   ; guarda 0xFF: el coche esta dando vueltas
	ld (08f27h),a		;212c   ; el dibujo siguiente sera el 0
	ld a,001h		;212f
	ld (08f26h),a		;2131   ; guarda cuenta hasta el dibujo siguiente del trompo
	ld hl,00000h		;2134   ; el volante, recto
	ld (08f4ch),hl		;2137   ; guarda el volante, con su fraccion
	ret			;213a
carrera:		; Todo lo de una carrera, hasta el final
	call borra_centro		;213b   ; borra las letras del menu
	call preparate		;213e   ; PREPARE TO START THE RACE
	call borra_pantalla		;2141   ; puntos y colores
	di			;2144   ; las interrupciones, solo para esperar
	call prepara_carrera		;2145   ; las variables, la parrilla y la cuenta atras
bucle:		; Una imagen: leer, mover, dibujar en 0xF000 y volcar
	ei			;2148   ; un hueco para la interrupcion
	call espera_cuadro		;2149   ; a cuadro justo
	di			;214c
	call calcula_alturas		;214d   ; las alturas de la pista en cada distancia
	call calcula_bordes		;2150   ; la curva: los dos bordes
	call vuelca_imagen		;2153   ; vuelca la imagen de la vuelta anterior
	call toca		;2156   ; la musica se toca a mano: no hay interrupciones
	call colores_del_trompo		;2159   ; los colores del trompo
	call pinta_pista		;215c   ; la carretera y la hierba
	call toca		;215f   ; una vez por cuadro
	call mueve_montanias		;2162   ; las montanias se corren con la curva
	call pinta_montanias		;2165   ; y se pintan
	call mueve_rivales		;2168   ; los rivales: que se ven y donde
	call pinta_objetos		;216b   ; carteles, arboles y rivales
	call toca		;216e   ; una vez por cuadro
	call pinta_coche		;2171   ; el coche
	call gira_ruedas		;2174   ; las ruedas
	call mira_puerta		;2177   ; la puerta
	call pinta_mandos		;217a   ; la palanca y el indicador del volante
	call mandos		;217d   ; los mandos
	call mira_choques		;2180   ; los choques
	call corre_vuelta		;2183   ; el tiempo de vuelta
	call suma_puntos		;2186   ; los puntos
	call pinta_velocidad		;2189   ; la velocidad
	call corre_reloj		;218c   ; el reloj
	call mueve_de_lado		;218f   ; el sitio a lo ancho
	call trompo		;2192   ; el trompo
	call ruido_motor		;2195   ; el motor
	call vuelve_al_centro		;2198   ; vuelve al centro tras el choque
	ld a,(08f3bh)		;219b   ; la puerta final?
	or a			;219e
	jr nz,bucle_1		;219f   ; si
	ld hl,(08f31h)		;21a1   ; el tiempo
	ld a,h			;21a4
	or l			;21a5
	jp nz,bucle		;21a6   ; queda: otra imagen
	xor a			;21a9   ; parado
	ld (0e8ebh),a		;21aa   ; guarda la velocidad
	call ruido_motor		;21ad   ; el motor
	ld a,002h		;21b0   ; la musica 2, la del tiempo agotado
	call pon_musica		;21b2   ; la musica A
	call a_boxes		;21b5   ; DRIVER RETIRE TO THE PIT
	call calla		;21b8   ; fuera musica y efectos
bucle_1:
	xor a			;21bb
	ld (0e8ebh),a		;21bc   ; guarda la velocidad
	call ruido_motor		;21bf   ; el motor, callado
	ld a,(08f3bh)		;21c2   ; ha ganado?
	or a			;21c5
	jr z,bucle_2		;21c6
	call ha_ganado		;21c8   ; si: la celebracion
bucle_2:
	call pantalla_del_mapa		;21cb   ; el mapa
	ld a,001h		;21ce   ; la musica 1
	call pon_musica		;21d0   ; la musica A
	call pinta_recorrido		;21d3   ; el recorrido hecho
	call calla		;21d6   ; fuera musica y efectos
	ret			;21d9
mueve_de_lado:		; El volante y la curva mueven el coche
	ld a,(0e8e6h)		;21da   ; el tramo del coche
	ld l,a			;21dd
	ld h,0edh		;21de
	ld a,(hl)			;21e0   ; su curva
	ld c,a			;21e1
	ld a,(0e8ebh)		;21e2   ; la velocidad
	call multiplica_con_signo		;21e5   ; curva por velocidad
	ld e,l			;21e8
	ld d,h			;21e9
	sra h		;21ea   ; la mitad
	rr l		;21ec
	add hl,de			;21ee   ; y el entero: por 1,5
	ld a,h			;21ef
	or a			;21f0
	ld a,000h		;21f1   ; su signo
	jp p,mueve_de_lado_1		;21f3
	cpl			;21f6
mueve_de_lado_1:
	add hl,hl			;21f7   ; por 2: en total, 3
	adc a,a			;21f8
	ld c,a			;21f9
	ld de,(0e8ech)		;21fa   ; el sitio, con su fraccion
	add hl,de			;21fe
	ld a,(0e8eeh)		;21ff   ; el sitio a lo ancho, byte alto
	adc a,c			;2202
	ld c,a			;2203
	ld de,(08f4ch)		;2204   ; el volante
	ld a,d			;2208
	rla			;2209   ; su signo
	sbc a,a			;220a
	ex de,hl			;220b
	add hl,de			;220c
	ld (0e8ech),hl		;220d   ; el sitio nuevo
	adc a,c			;2210
	ld (0e8eeh),a		;2211   ; guarda el sitio a lo ancho, byte alto
	jp p,mueve_de_lado_2		;2214   ; no se ha salido
	ld hl,00000h		;2217   ; por un lado, a cero
	ld (0e8edh),hl		;221a   ; guarda el sitio a lo ancho: 0xF0 es el centro
	ret			;221d
mueve_de_lado_2:
	ld de,(0e8edh)		;221e   ; el sitio a lo ancho: 0xF0 es el centro
	ld hl,001e0h		;2222   ; 480 es el otro tope
	or a			;2225
	sbc hl,de		;2226
	ret nc			;2228   ; no ha llegado
	ld hl,001e0h		;2229
	ld (0e8edh),hl		;222c   ; guarda el sitio a lo ancho: 0xF0 es el centro
	ret			;222f

; ----------------------------------------------------------------------
; DATOS giro_suelto: Codigo que nadie llama: calcularia el volante por la
;   velocidad y lo guardaria dentro de si mismo
;   0x2230..0x2240  (16 bytes)
DATA_giro_suelto:
	defb 03ah,04ch,08fh,04fh,03ah,0ebh,0e8h,0cdh,012h,03ah,022h,03eh,022h,0c9h,000h,000h	; 2230  :L.O:....:">"...

; ======================================================================
; CODIGO 0x2240..0x3368  (4392 bytes)
; ======================================================================


mueve_montanias:		; Las corre de lado con la curva y arriba o abajo con la cuesta
	ld a,(0e8e8h)		;2240   ; 1 si acaba de entrar en otro tramo
	or a			;2243
	ret z			;2244   ; solo al entrar en un tramo
	ld a,(0e8e6h)		;2245   ; en que tramo va el coche
	ld e,a			;2248
	ld d,0edh		;2249
	ld a,(de)			;224b   ; su curva
	ld c,a			;224c
	rla			;224d   ; con signo
	sbc a,a			;224e
	ld b,a			;224f
	ld hl,(08f4eh)		;2250   ; lo que se han corrido las montanias de lado
	add hl,bc			;2253
	ld (08f4eh),hl		;2254   ; guarda lo que se han corrido las montanias de lado
	ld a,e			;2257
	add a,035h		;2258   ; la cuesta de 21 tramos mas alla
	ld e,a			;225a
	ld a,(de)			;225b
	ld c,a			;225c
	rla			;225d
	sbc a,a			;225e
	ld b,a			;225f
	ld hl,(0e8fdh)		;2260   ; lo que han subido o bajado las montanias
	add hl,bc			;2263
	ld (0e8fdh),hl		;2264   ; guarda lo que han subido o bajado las montanias
	ret			;2267
pinta_montanias:		; Hasta 16 lineas por encima del horizonte
	ld hl,(0e8fdh)		;2268   ; lo que han subido
	ld a,h			;226b
	inc a			;226c   ; demasiado lejos de la vista?
	cp 002h		;226d
	ret nc			;226f
	srl h		;2270   ; entre 4
	rr l		;2272
	srl h		;2274
	rr l		;2276
	ld a,l			;2278
	neg		;2279
	add a,008h		;227b   ; la linea de abajo
	ld d,a			;227d
	ld iy,0e855h		;227e   ; el horizonte
	ld a,d			;2282
	sub (iy+038h)		;2283   ; hasta que linea tapan las cuestas
	ld b,a			;2286
	ld a,00fh		;2287
	sub b			;2289   ; cuantas lineas asoman
	ret m			;228a   ; ninguna
	inc a			;228b
	cp 011h		;228c   ; mas de 16?
	jr c,pinta_montanias_1		;228e
	sub 010h		;2290
	add a,d			;2292
	ld d,a			;2293
	ld a,010h		;2294   ; las 16 enteras
pinta_montanias_1:
	ld (022e8h),a		;2296   ; las lineas, dentro de la propia rutina
	ld a,d			;2299
	sub 010h		;229a
	ld c,a			;229c
	ld a,c			;229d
	and 00fh		;229e
	add a,0f0h		;22a0   ; de linea a direccion: los 4 bits bajos, al byte alto
	ld d,a			;22a2
	ld a,c			;22a3
	add a,020h		;22a4   ; los otros tres, al byte bajo
	and 070h		;22a6
	add a,a			;22a8
	ld e,a			;22a9
	push de			;22aa
	ld hl,l2310h		;22ab   ; el salto de fila normal
	ld (022bah),hl		;22ae   ; guarda lo que se suma a HL al acabar la fila
	inc hl			;22b1
	inc hl			;22b2
	ld (022bdh),hl		;22b3   ; guarda el operando de al lado
	ld hl,0a0edh		;22b6
	ld (00000h),hl		;22b9   ; dos nop, o el ldi que toque
	ld (00000h),hl		;22bc   ; guarda restos
	ld h,0e7h		;22bf   ; las montanias, 16 lineas de 16 bytes
	ld a,(08f4eh)		;22c1   ; lo que se han corrido las montanias de lado
	rra			;22c4
	rra			;22c5
	and 00fh		;22c6
	ld l,a			;22c8
	push hl			;22c9
	sub 010h		;22ca
	neg		;22cc   ; desde que columna
	add a,a			;22ce
	add a,0f0h		;22cf
	ld l,a			;22d1
	adc a,022h		;22d2
	sub l			;22d4
	ld h,a			;22d5
	ld (022ach),hl		;22d6   ; guarda el salto de fila de las montanias
	ld (hl),001h		;22d9
	inc hl			;22db   ; las cuatro instrucciones que parten la fila en dos
	ld (hl),0f0h		;22dc
	inc hl			;22de
	ld (hl),0ffh		;22df
	inc hl			;22e1
	ld (hl),009h		;22e2
	pop hl			;22e4
	pop de			;22e5
	exx			;22e6   ; los otros registros
	ld b,000h		;22e7
pinta_montanias_2:
	ld c,002h		;22e9   ; 32 columnas: dos veces 16
	exx			;22eb   ; los otros registros
	push de			;22ec
	exx			;22ed   ; los otros registros
pinta_montanias_3:
	exx			;22ee   ; columna 0, o el salto al principio de la tira
	push hl			;22ef   ; columna 1, o el salto al principio de la tira
	ldi		;22f0   ; columna 2, o el salto al principio de la tira
	ldi		;22f2   ; columna 3, o el salto al principio de la tira
	ldi		;22f4   ; columna 4, o el salto al principio de la tira
	ldi		;22f6   ; columna 5, o el salto al principio de la tira
	ldi		;22f8   ; columna 6, o el salto al principio de la tira
	ldi		;22fa   ; columna 7, o el salto al principio de la tira
	ldi		;22fc   ; columna 8, o el salto al principio de la tira
	ldi		;22fe   ; columna 9, o el salto al principio de la tira
	ldi		;2300   ; columna 10, o el salto al principio de la tira
	ldi		;2302   ; columna 11, o el salto al principio de la tira
	ldi		;2304   ; columna 12, o el salto al principio de la tira
	ldi		;2306   ; columna 13, o el salto al principio de la tira
	ldi		;2308   ; columna 14, o el salto al principio de la tira
	ldi		;230a   ; columna 15, o el salto al principio de la tira
	ldi		;230c   ; columna 16, o el salto al principio de la tira
	ldi		;230e   ; columna 17, o el salto al principio de la tira
L_2310:
	ld bc,0fff0h		;2310   ; vuelve atras los 16 bytes
	add hl,bc			;2313
	pop hl			;2314
	exx			;2315   ; los otros registros
	dec c			;2316
	jp nz,pinta_montanias_3		;2317
	exx			;231a   ; los otros registros
	pop de			;231b
	inc d			;231c   ; la linea de debajo
	jp nz,pinta_montanias_4		;231d
	ld a,e			;2320   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;2321   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;2323
	ld d,0f0h		;2324
pinta_montanias_4:
	ld a,l			;2326   ; la linea siguiente del dibujo
	add a,010h		;2327
	ld l,a			;2329
	exx			;232a   ; los otros registros
	djnz pinta_montanias_2		;232b
	ret			;232d
pinta_coche:		; El coche, en la vista que toque
	ld a,(08f25h)		;232e   ; 0xFF: el coche esta dando vueltas
	or a			;2331
	jp nz,pinta_coche_9		;2332   ; dando vueltas
	xor a			;2335
	ld (08f23h),a		;2336   ; guarda el coche va dibujado al reves
	ld a,(0e8e6h)		;2339   ; la cuesta del tramo del coche
	add a,020h		;233c
	ld l,a			;233e
	ld h,0edh		;233f
	ld a,(hl)			;2341
	ld c,000h		;2342   ; el coche visto en llano
	cp 004h		;2344   ; casi llana
	jr c,pinta_coche_1		;2346
	cp 0fch		;2348
	jr nc,pinta_coche_1		;234a
	ld c,008h		;234c   ; cuesta arriba
	cp 008h		;234e
	jr c,pinta_coche_1		;2350
	ld c,004h		;2352   ; cuesta abajo
pinta_coche_1:
	ld a,(08f4dh)		;2354   ; el volante
	or a			;2357
	jp p,pinta_coche_2		;2358
	neg		;235b
pinta_coche_2:
	sub 004h		;235d   ; girado mas de 4?
	jr c,pinta_coche_3		;235f
	inc c			;2361   ; la vista de lado
pinta_coche_3:
	ld hl,(0e8edh)		;2362   ; en que lado de la pista va
	ld a,h			;2365
	or a			;2366
	jr nz,pinta_coche_4		;2367
	ld a,l			;2369
	cp 08ch		;236a
	jr nc,pinta_coche_5		;236c
	cp 06ah		;236e
	jr c,pinta_coche_4		;2370
	inc c			;2372   ; a un lado: otra vista
	inc c			;2373
	ld a,0ffh		;2374   ; al reves
	ld (08f23h),a		;2376   ; guarda el coche va dibujado al reves
	jr pinta_coche_5		;2379
pinta_coche_4:
	ld a,h			;237b   ; y en el otro, sin darle la vuelta
	dec a			;237c
	jr nz,pinta_coche_5		;237d
	ld a,l			;237f
	cp 046h		;2380
	jr c,pinta_coche_5		;2382
	cp 060h		;2384
	jr nc,pinta_coche_5		;2386
	inc c			;2388
	inc c			;2389
pinta_coche_5:
	ld h,c			;238a   ; por 384, lo que mide cada vista
	ld l,000h		;238b
	ld e,l			;238d
	ld d,h			;238e
	srl h		;238f
	rr l		;2391
	add hl,de			;2393
	ld de,04382h		;2394   ; las vistas del coche
	add hl,de			;2397
	ld a,c			;2398
	cp 004h		;2399
	ld (03f4ah),a		;239b   ; se la guarda para las ruedas
	jr c,pinta_coche_6		;239e   ; las del llano
	inc hl			;23a0   ; las de cuesta llevan dos bytes delante
	inc hl			;23a1
pinta_coche_6:
	ld de,0f8adh		;23a2   ; su sitio: linea 56 de la pista, columna 13
	ld b,020h		;23a5   ; 32 lineas
	ld a,(08f23h)		;23a7   ; el coche va dibujado al reves
	or a			;23aa
	jp m,pinta_coche_8		;23ab
	ld a,c			;23ae
	and 003h		;23af
	jr z,pinta_coche_7		;23b1   ; recto
	ld a,(08f4dh)		;23b3   ; que lado del volante
	or a			;23b6
pinta_coche_7:
	jp m,pinta_6		;23b7   ; al derecho, 6 bytes de ancho
pinta_coche_8:
	jp pinta_6_al_reves		;23ba   ; al reves
pinta_coche_9:
	ld de,(08f2ah)		;23bd   ; el sitio del trompo
	ld hl,(08f28h)		;23c1   ; sus puntos
	ld a,(08f2dh)		;23c4   ; las lineas del trompo
	ld b,a			;23c7
	ld a,(08f2ch)		;23c8   ; la anchura del trompo
	ld (03d1ah),a		;23cb   ; guarda la anchura del coche, para sus colores
	cp 006h		;23ce   ; de frente mide 6
	jr nz,pinta_coche_10		;23d0
	ld a,(08f23h)		;23d2   ; el coche va dibujado al reves
	or a			;23d5
	jp z,pinta_6		;23d6   ; al derecho
	jp pinta_6_al_reves		;23d9   ; al reves
pinta_coche_10:
	ld a,(08f23h)		;23dc   ; de lado mide 10
	or a			;23df
	jp z,pinta_10		;23e0   ; si: de 10
	jp pinta_10_al_reves		;23e3   ; de 10
pinta_objetos:		; De lejos a cerca: carteles a los dos lados y rivales
	ld hl,0e540h		;23e6   ; los rivales, ordenados
	push hl			;23e9
	ld ix,0e8b9h		;23ea   ; el borde de lejos
	ld iy,0e855h		;23ee   ; la linea de lejos
	ld bc,01515h		;23f2   ; 21 distancias
	ld a,(0e8e6h)		;23f5   ; en que tramo va el coche
	add a,056h		;23f8
	ld l,a			;23fa   ; la columna de objetos, 22 tramos mas alla
	ld h,0edh		;23fb
pinta_objetos_1:
	ex (sp),ix		;23fd
pinta_objetos_2:
	ld a,(ix+000h)		;23ff   ; la distancia del rival siguiente
	cp b			;2402   ; es esta?
	jr nz,pinta_objetos_3		;2403   ; no
	call pinta_rival		;2405   ; pinta el rival
	defb 0ddh,07dh	;ld a,ixl		;2408
	add a,004h		;240a   ; los cuatro bytes de su ficha
	defb 0ddh,06fh	;ld ixl,a		;240c
	jr pinta_objetos_2		;240e
pinta_objetos_3:
	ex (sp),ix		;2410
	ld a,(hl)			;2412   ; hay algo a la derecha?
	or a			;2413
	call nz,objeto_derecha		;2414   ; lo pinta
	call poste_derecha		;2417   ; si es un poste, por su cuenta
	ld a,l			;241a
	add a,020h		;241b   ; el otro lado, 32 mas alla
	ld l,a			;241d
	ld a,(hl)			;241e
	or a			;241f
	call nz,objeto_izquierda		;2420   ; lo pinta
	call poste_izquierda		;2423   ; lo mismo al otro lado
	ld a,l			;2426
	sub 021h		;2427   ; un tramo mas cerca
	ld l,a			;2429
	defb 0fdh,02dh	;dec iyl		;242a
	defb 0ddh,02dh	;dec ixl		;242c
	defb 0ddh,02dh	;dec ixl		;242e
	dec c			;2430
	djnz pinta_objetos_1		;2431
	pop ix		;2433
pinta_objetos_4:
	ld a,(ix+000h)		;2435   ; los rivales que estan encima
	cp b			;2438
	ret nz			;2439
	call pinta_rival		;243a   ; un rival de los de la lista
	defb 0ddh,07dh	;ld a,ixl		;243d
	add a,004h		;243f
	defb 0ddh,06fh	;ld ixl,a		;2441
	jr pinta_objetos_4		;2443
objeto_izquierda:		; Un objeto a la izquierda de la carretera
	cp 00fh		;2445   ; es la puerta?
	jp z,puerta		;2447   ; si: los dos postes y la pancarta
	exx			;244a   ; los otros registros
	ld c,a			;244b   ; por 11, lo que mide cada ficha
	add a,a			;244c
	add a,c			;244d
	add a,a			;244e
	add a,a			;244f
	sub c			;2450
	ld l,a			;2451
	ld d,(iy+000h)		;2452   ; su linea
	ld e,(ix+000h)		;2455   ; el borde izquierdo
	ld a,(ix+001h)		;2458   ; el borde izquierdo, byte alto
	cp 002h		;245b   ; fuera de la pantalla?
	jp nc,no_pinta		;245d   ; no: vuelve sin pintar
	ld a,l			;2460
	push af			;2461
	exx			;2462   ; los otros registros
	ld a,c			;2463
	exx			;2464   ; la tabla de tamanios de esta distancia
	and 0feh		;2465
	add a,0cfh		;2467
	ld l,a			;2469
	adc a,05fh		;246a
	sub l			;246c
	ld h,a			;246d
	ld a,(hl)			;246e
	inc hl			;246f
	ld h,(hl)			;2470
	ld l,a			;2471
	pop af			;2472
	add a,l			;2473   ; la ficha
	ld l,a			;2474
	adc a,h			;2475
	sub l			;2476
	ld h,a			;2477
	ld a,d			;2478
	sub (iy+038h)		;2479   ; las lineas que tapa la cuesta
	ld b,a			;247c
	ld a,d			;247d
	sub (hl)			;247e   ; su altura
	ld c,a			;247f
	inc hl			;2480
	inc hl			;2481
	ld a,(ix+001h)		;2482   ; el borde izquierdo, byte alto
	or a			;2485
	jr z,objeto_izquierda_1		;2486
	ld a,e			;2488
	sub (hl)			;2489
	jp nc,no_pinta		;248a   ; no: vuelve sin pintar
	cp 0f8h		;248d
	jp nc,no_pinta		;248f   ; no: vuelve sin pintar
	jp objeto_izquierda_2		;2492
objeto_izquierda_1:
	ld a,e			;2495   ; el borde, menos lo que mide
	sub (hl)			;2496
	jp c,objeto_cortado_1		;2497
objeto_izquierda_2:
	inc hl			;249a
	jp pinta_objeto		;249b   ; A de lado
objeto_derecha:		; Un objeto a la derecha de la carretera
	exx			;249e   ; los otros registros
	ld c,a			;249f
	add a,a			;24a0
	add a,c			;24a1
	add a,a			;24a2
	add a,a			;24a3
	sub c			;24a4
	ld l,a			;24a5
	ld d,(iy+000h)		;24a6   ; la linea del suelo a esta distancia
	ld e,(ix+02ah)		;24a9   ; el borde derecho
	ld a,(ix+02bh)		;24ac   ; el borde derecho, byte alto
	inc a			;24af
	cp 002h		;24b0
	jp nc,no_pinta		;24b2   ; no: vuelve sin pintar
	ld a,l			;24b5   ; fuera de la pantalla?
	push af			;24b6
	exx			;24b7   ; los otros registros
	ld a,c			;24b8
	exx			;24b9   ; los otros registros
	and 0feh		;24ba
	add a,0cfh		;24bc
	ld l,a			;24be
	adc a,05fh		;24bf
	sub l			;24c1
	ld h,a			;24c2
	ld a,(hl)			;24c3
	inc hl			;24c4
	ld h,(hl)			;24c5
	ld l,a			;24c6
	pop af			;24c7
	add a,l			;24c8   ; suma A a HL
	ld l,a			;24c9
	adc a,h			;24ca
	sub l			;24cb
	ld h,a			;24cc
	ld a,d			;24cd
	sub (iy+038h)		;24ce   ; hasta que linea tapan las cuestas
	ld b,a			;24d1
	ld a,d			;24d2
	sub (hl)			;24d3
	ld c,a			;24d4
	inc hl			;24d5
	ld a,(ix+02bh)		;24d6   ; el borde derecho, byte alto
objeto_derecha_1:
	or a			;24d9   ; pegado al borde, mas su margen
	jr z,objeto_derecha_2		;24da
	ld a,e			;24dc
	add a,(hl)			;24dd
	jp nc,objeto_cortado		;24de   ; no: se sale por la izquierda
	jp objeto_derecha_3		;24e1
objeto_derecha_2:
	ld a,e			;24e4
	add a,(hl)			;24e5
	jp c,no_pinta		;24e6   ; si: vuelve sin pintar
	cp 0f8h		;24e9
	jp nc,no_pinta		;24eb   ; no: vuelve sin pintar
objeto_derecha_3:
	inc hl			;24ee
	inc hl			;24ef
pinta_objeto:		; A de lado, C de alto: elige el dibujo y lo recorta
	ld e,a			;24f0
	and 006h		;24f1   ; cuatro dibujos, corridos de dos en dos puntos
	add a,l			;24f3   ; suma A a HL
	ld l,a			;24f4
	adc a,h			;24f5
	sub l			;24f6
	ld h,a			;24f7
	ld a,e			;24f8
	and 0f8h		;24f9   ; la columna
	rrca			;24fb
	rrca			;24fc
	rrca			;24fd
	ld e,a			;24fe
	ld a,(hl)			;24ff
	inc hl			;2500
	ld h,(hl)			;2501
	ld l,a			;2502
	ld a,c			;2503
	and 00fh		;2504   ; a la direccion en 0xF000
	add a,0f0h		;2506
	ld d,a			;2508
	ld a,c			;2509
	add a,020h		;250a
	and 070h		;250c
	add a,a			;250e
	add a,e			;250f
	ld e,a			;2510
	ld a,(hl)			;2511   ; las lineas
	dec a			;2512
	sub b			;2513   ; menos las que tapa la cuesta
	jp c,no_pinta		;2514   ; no asoma nada
	inc a			;2517
	ld b,a			;2518   ; se sale por la derecha?
	ld a,e			;2519
	and 01fh		;251a
	inc hl			;251c
	add a,(hl)			;251d
	sub 020h		;251e
	jp nc,objeto_cortado_2		;2520
	ld a,(hl)			;2523
	inc hl			;2524
	cp 006h		;2525   ; una rutina para cada anchura
	jp z,pinta_6		;2527   ; si: de 6
	cp 005h		;252a
	jp z,pinta_5		;252c   ; si: de 5
	cp 004h		;252f
	jp z,pinta_4		;2531   ; si: de 4
	dec a			;2534
	jp z,pinta_1		;2535   ; si: un dibujo de 1 byte de ancho y B lineas
	dec a			;2538
	jp z,pinta_2		;2539   ; si: de 2 bytes de ancho
	jp pinta_3		;253c   ; de 3
objeto_cortado:		; Se sale por la izquierda: solo se pintan sus ultimas columnas
	inc hl			;253f
objeto_cortado_1:
	inc hl			;2540
	ld e,a			;2541
	and 006h		;2542
	add a,l			;2544   ; suma A a HL
	ld l,a			;2545   ; suma A a HL
	adc a,h			;2546
	sub l			;2547
	ld h,a			;2548
	ld a,(hl)			;2549
	inc hl			;254a
	ld h,(hl)			;254b
	ld l,a			;254c
	ld a,e			;254d
	and 0f8h		;254e
	rrca			;2550
	rrca			;2551
	rrca			;2552
	ld e,a			;2553
	ld (0256eh),a		;2554   ; guarda la columna, para la resta del final
	ld a,c			;2557
	and 00fh		;2558
	add a,0f0h		;255a
	ld d,a			;255c
	ld a,c			;255d
	add a,020h		;255e
	and 070h		;2560
	add a,a			;2562
	inc a			;2563
	ld e,a			;2564
	ld a,(hl)			;2565
	dec a			;2566
	sub b			;2567
	jp c,no_pinta		;2568   ; si: vuelve sin pintar
	inc a			;256b
	ld b,a			;256c
	ld a,000h		;256d
	inc hl			;256f
	add a,(hl)			;2570
	sub 021h		;2571
	jp z,no_pinta		;2573   ; si: vuelve sin pintar
	jp c,no_pinta		;2576   ; si: vuelve sin pintar
	ld (025e8h),a		;2579   ; guarda cuantas columnas quedan fuera
	ld c,a			;257c
	ld a,(hl)			;257d
	sub c			;257e
	add a,a			;257f
	ld (025ebh),a		;2580   ; guarda dos por las columnas que quedan fuera
	inc hl			;2583
	add a,l			;2584   ; suma A a HL
	ld l,a			;2585
	adc a,h			;2586
	sub l			;2587
	ld h,a			;2588
	jp objeto_cortado_3		;2589
objeto_cortado_2:
	inc a			;258c
	ld c,a			;258d
	ld a,(hl)			;258e
	inc hl			;258f
	sub c			;2590
	ld (025e8h),a		;2591   ; guarda cuantas columnas quedan fuera
	ld a,c			;2594
	add a,a			;2595
	ld (025ebh),a		;2596   ; guarda dos por las columnas que quedan fuera
objeto_cortado_3:
	push bc			;2599   ; cuantas instrucciones de la escalera se salta
	push hl			;259a
	ld a,(025e8h)		;259b   ; cuantas columnas quedan fuera
	ld c,a			;259e
	add a,a			;259f
	add a,c			;25a0
	add a,a			;25a1
	neg		;25a2
	ld c,a			;25a4
	rla			;25a5
	sbc a,a			;25a6
	ld b,a			;25a7
	ld hl,l25e6h		;25a8
	add hl,bc			;25ab
	ld (escalera_de_columnas+1),hl		;25ac   ; guarda a donde salta la escalera
	ld (escalera_de_columnas_3+1),hl		;25af   ; guarda a donde salta la escalera en las demas filas
	pop hl			;25b2
	pop bc			;25b3
	ld (025feh),sp		;25b4   ; guarda la pila, que hace de puntero
	ld sp,hl			;25b8   ; la pila lee los puntos: la mascara y el dibujo de un pop
escalera_de_columnas:		; Pinta solo las columnas que caben
	jp escalera_de_columnas		;25b9   ; pinta solo las columnas que caben
escalera_de_columnas_1:
	pop hl			;25bc   ; L la mascara y H el dibujo
	ld a,(de)			;25bd   ; lo que ya hay
	and l			;25be   ; abre el hueco
	or h			;25bf   ; pone el dibujo
	ld (de),a			;25c0
	inc e			;25c1
	pop hl			;25c2   ; L la mascara y H el dibujo
	ld a,(de)			;25c3   ; lo que ya hay
	and l			;25c4   ; abre el hueco
	or h			;25c5   ; pone el dibujo
	ld (de),a			;25c6
	inc e			;25c7
	pop hl			;25c8   ; L la mascara y H el dibujo
	ld a,(de)			;25c9   ; lo que ya hay
	and l			;25ca   ; abre el hueco
	or h			;25cb   ; pone el dibujo
	ld (de),a			;25cc
	inc e			;25cd
	pop hl			;25ce   ; L la mascara y H el dibujo
	ld a,(de)			;25cf   ; lo que ya hay
	and l			;25d0   ; abre el hueco
	or h			;25d1   ; pone el dibujo
	ld (de),a			;25d2
	inc e			;25d3
	pop hl			;25d4   ; L la mascara y H el dibujo
	ld a,(de)			;25d5   ; lo que ya hay
	and l			;25d6   ; abre el hueco
	or h			;25d7   ; pone el dibujo
	ld (de),a			;25d8
	inc e			;25d9
	pop hl			;25da   ; L la mascara y H el dibujo
	ld a,(de)			;25db   ; lo que ya hay
	and l			;25dc   ; abre el hueco
	or h			;25dd   ; pone el dibujo
	ld (de),a			;25de
	inc e			;25df
	pop hl			;25e0   ; L la mascara y H el dibujo
	ld a,(de)			;25e1   ; lo que ya hay
	and l			;25e2   ; abre el hueco
	or h			;25e3   ; pone el dibujo
	ld (de),a			;25e4
	inc e			;25e5
L_25E6:
	ld a,e			;25e6
	sub 000h		;25e7
	ld e,a			;25e9
	ld hl,00000h		;25ea
	add hl,sp			;25ed
	ld sp,hl			;25ee
	inc d			;25ef   ; la linea de debajo
	jp nz,escalera_de_columnas_2		;25f0
	ld a,e			;25f3   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;25f4   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;25f6
	ld d,0f0h		;25f7
escalera_de_columnas_2:
	dec b			;25f9
escalera_de_columnas_3:
	jp nz,escalera_de_columnas_3		;25fa
	ld sp,00000h		;25fd
	exx			;2600   ; los otros registros
	ret			;2601

; ----------------------------------------------------------------------
; =====  De la RAM a la pantalla  =====
; ----------------------------------------------------------------------
vuelca_imagen:		; Las 128 lineas de 0xF000, a la VRAM
	ld hl,0f001h		;2602   ; la imagen, sin la columna 0
	ld de,00810h		;2605   ; la casilla 2 de la VRAM
	ld c,098h		;2608   ; el puerto
	ld b,008h		;260a   ; ocho filas de casillas
vuelca_imagen_1:
	push bc			;260c
	push hl			;260d
	ex de,hl			;260e
	call a_vram		;260f   ; prepara el VDP para escribir en HL
	ex de,hl			;2612
	outi		;2613   ; casilla 0, linea 0
	inc h			;2615
	dec l			;2616
	outi		;2617   ; casilla 0, linea 1
	inc h			;2619
	dec l			;261a
	outi		;261b   ; casilla 0, linea 2
	inc h			;261d
	dec l			;261e
	outi		;261f   ; casilla 0, linea 3
	inc h			;2621
	dec l			;2622
	outi		;2623   ; casilla 0, linea 4
	inc h			;2625
	dec l			;2626
	outi		;2627   ; casilla 0, linea 5
	inc h			;2629
	dec l			;262a
	outi		;262b   ; casilla 0, linea 6
	inc h			;262d
	dec l			;262e
	outi		;262f   ; casilla 0, linea 7
	ld a,h			;2631   ; vuelve a la primera linea
	and 0f8h		;2632
	ld h,a			;2634
	outi		;2635   ; casilla 1, linea 0
	inc h			;2637
	dec l			;2638
	outi		;2639   ; casilla 1, linea 1
	inc h			;263b
	dec l			;263c
	outi		;263d   ; casilla 1, linea 2
	inc h			;263f
	dec l			;2640
	outi		;2641   ; casilla 1, linea 3
	inc h			;2643
	dec l			;2644
	outi		;2645   ; casilla 1, linea 4
	inc h			;2647
	dec l			;2648
	outi		;2649   ; casilla 1, linea 5
	inc h			;264b
	dec l			;264c
	outi		;264d   ; casilla 1, linea 6
	inc h			;264f
	dec l			;2650
	outi		;2651   ; casilla 1, linea 7
	ld a,h			;2653   ; vuelve a la primera linea
	and 0f8h		;2654
	ld h,a			;2656
	outi		;2657   ; casilla 2, linea 0
	inc h			;2659
	dec l			;265a
	outi		;265b   ; casilla 2, linea 1
	inc h			;265d
	dec l			;265e
	outi		;265f   ; casilla 2, linea 2
	inc h			;2661
	dec l			;2662
	outi		;2663   ; casilla 2, linea 3
	inc h			;2665
	dec l			;2666
	outi		;2667   ; casilla 2, linea 4
	inc h			;2669
	dec l			;266a
	outi		;266b   ; casilla 2, linea 5
	inc h			;266d
	dec l			;266e
	outi		;266f   ; casilla 2, linea 6
	inc h			;2671
	dec l			;2672
	outi		;2673   ; casilla 2, linea 7
	ld a,h			;2675   ; vuelve a la primera linea
	and 0f8h		;2676
	ld h,a			;2678
	outi		;2679   ; casilla 3, linea 0
	inc h			;267b
	dec l			;267c
	outi		;267d   ; casilla 3, linea 1
	inc h			;267f
	dec l			;2680
	outi		;2681   ; casilla 3, linea 2
	inc h			;2683
	dec l			;2684
	outi		;2685   ; casilla 3, linea 3
	inc h			;2687
	dec l			;2688
	outi		;2689   ; casilla 3, linea 4
	inc h			;268b
	dec l			;268c
	outi		;268d   ; casilla 3, linea 5
	inc h			;268f
	dec l			;2690
	outi		;2691   ; casilla 3, linea 6
	inc h			;2693
	dec l			;2694
	outi		;2695   ; casilla 3, linea 7
	ld a,h			;2697   ; vuelve a la primera linea
	and 0f8h		;2698
	ld h,a			;269a
	outi		;269b   ; casilla 4, linea 0
	inc h			;269d
	dec l			;269e
	outi		;269f   ; casilla 4, linea 1
	inc h			;26a1
	dec l			;26a2
	outi		;26a3   ; casilla 4, linea 2
	inc h			;26a5
	dec l			;26a6
	outi		;26a7   ; casilla 4, linea 3
	inc h			;26a9
	dec l			;26aa
	outi		;26ab   ; casilla 4, linea 4
	inc h			;26ad
	dec l			;26ae
	outi		;26af   ; casilla 4, linea 5
	inc h			;26b1
	dec l			;26b2
	outi		;26b3   ; casilla 4, linea 6
	inc h			;26b5
	dec l			;26b6
	outi		;26b7   ; casilla 4, linea 7
	ld a,h			;26b9   ; vuelve a la primera linea
	and 0f8h		;26ba
	ld h,a			;26bc
	outi		;26bd   ; casilla 5, linea 0
	inc h			;26bf
	dec l			;26c0
	outi		;26c1   ; casilla 5, linea 1
	inc h			;26c3
	dec l			;26c4
	outi		;26c5   ; casilla 5, linea 2
	inc h			;26c7
	dec l			;26c8
	outi		;26c9   ; casilla 5, linea 3
	inc h			;26cb
	dec l			;26cc
	outi		;26cd   ; casilla 5, linea 4
	inc h			;26cf
	dec l			;26d0
	outi		;26d1   ; casilla 5, linea 5
	inc h			;26d3
	dec l			;26d4
	outi		;26d5   ; casilla 5, linea 6
	inc h			;26d7
	dec l			;26d8
	outi		;26d9   ; casilla 5, linea 7
	ld a,h			;26db   ; vuelve a la primera linea
	and 0f8h		;26dc
	ld h,a			;26de
	outi		;26df   ; casilla 6, linea 0
	inc h			;26e1
	dec l			;26e2
	outi		;26e3   ; casilla 6, linea 1
	inc h			;26e5
	dec l			;26e6
	outi		;26e7   ; casilla 6, linea 2
	inc h			;26e9
	dec l			;26ea
	outi		;26eb   ; casilla 6, linea 3
	inc h			;26ed
	dec l			;26ee
	outi		;26ef   ; casilla 6, linea 4
	inc h			;26f1
	dec l			;26f2
	outi		;26f3   ; casilla 6, linea 5
	inc h			;26f5
	dec l			;26f6
	outi		;26f7   ; casilla 6, linea 6
	inc h			;26f9
	dec l			;26fa
	outi		;26fb   ; casilla 6, linea 7
	ld a,h			;26fd   ; vuelve a la primera linea
	and 0f8h		;26fe
	ld h,a			;2700
	outi		;2701   ; casilla 7, linea 0
	inc h			;2703
	dec l			;2704
	outi		;2705   ; casilla 7, linea 1
	inc h			;2707
	dec l			;2708
	outi		;2709   ; casilla 7, linea 2
	inc h			;270b
	dec l			;270c
	outi		;270d   ; casilla 7, linea 3
	inc h			;270f
	dec l			;2710
	outi		;2711   ; casilla 7, linea 4
	inc h			;2713
	dec l			;2714
	outi		;2715   ; casilla 7, linea 5
	inc h			;2717
	dec l			;2718
	outi		;2719   ; casilla 7, linea 6
	inc h			;271b
	dec l			;271c
	outi		;271d   ; casilla 7, linea 7
	ld a,h			;271f   ; vuelve a la primera linea
	and 0f8h		;2720
	ld h,a			;2722
	outi		;2723   ; casilla 8, linea 0
	inc h			;2725
	dec l			;2726
	outi		;2727   ; casilla 8, linea 1
	inc h			;2729
	dec l			;272a
	outi		;272b   ; casilla 8, linea 2
	inc h			;272d
	dec l			;272e
	outi		;272f   ; casilla 8, linea 3
	inc h			;2731
	dec l			;2732
	outi		;2733   ; casilla 8, linea 4
	inc h			;2735
	dec l			;2736
	outi		;2737   ; casilla 8, linea 5
	inc h			;2739
	dec l			;273a
	outi		;273b   ; casilla 8, linea 6
	inc h			;273d
	dec l			;273e
	outi		;273f   ; casilla 8, linea 7
	ld a,h			;2741   ; vuelve a la primera linea
	and 0f8h		;2742
	ld h,a			;2744
	outi		;2745   ; casilla 9, linea 0
	inc h			;2747
	dec l			;2748
	outi		;2749   ; casilla 9, linea 1
	inc h			;274b
	dec l			;274c
	outi		;274d   ; casilla 9, linea 2
	inc h			;274f
	dec l			;2750
	outi		;2751   ; casilla 9, linea 3
	inc h			;2753
	dec l			;2754
	outi		;2755   ; casilla 9, linea 4
	inc h			;2757
	dec l			;2758
	outi		;2759   ; casilla 9, linea 5
	inc h			;275b
	dec l			;275c
	outi		;275d   ; casilla 9, linea 6
	inc h			;275f
	dec l			;2760
	outi		;2761   ; casilla 9, linea 7
	ld a,h			;2763   ; vuelve a la primera linea
	and 0f8h		;2764
	ld h,a			;2766
	outi		;2767   ; casilla 10, linea 0
	inc h			;2769
	dec l			;276a
	outi		;276b   ; casilla 10, linea 1
	inc h			;276d
	dec l			;276e
	outi		;276f   ; casilla 10, linea 2
	inc h			;2771
	dec l			;2772
	outi		;2773   ; casilla 10, linea 3
	inc h			;2775
	dec l			;2776
	outi		;2777   ; casilla 10, linea 4
	inc h			;2779
	dec l			;277a
	outi		;277b   ; casilla 10, linea 5
	inc h			;277d
	dec l			;277e
	outi		;277f   ; casilla 10, linea 6
	inc h			;2781
	dec l			;2782
	outi		;2783   ; casilla 10, linea 7
	ld a,h			;2785   ; vuelve a la primera linea
	and 0f8h		;2786
	ld h,a			;2788
	outi		;2789   ; casilla 11, linea 0
	inc h			;278b
	dec l			;278c
	outi		;278d   ; casilla 11, linea 1
	inc h			;278f
	dec l			;2790
	outi		;2791   ; casilla 11, linea 2
	inc h			;2793
	dec l			;2794
	outi		;2795   ; casilla 11, linea 3
	inc h			;2797
	dec l			;2798
	outi		;2799   ; casilla 11, linea 4
	inc h			;279b
	dec l			;279c
	outi		;279d   ; casilla 11, linea 5
	inc h			;279f
	dec l			;27a0
	outi		;27a1   ; casilla 11, linea 6
	inc h			;27a3
	dec l			;27a4
	outi		;27a5   ; casilla 11, linea 7
	ld a,h			;27a7   ; vuelve a la primera linea
	and 0f8h		;27a8
	ld h,a			;27aa
	outi		;27ab   ; casilla 12, linea 0
	inc h			;27ad
	dec l			;27ae
	outi		;27af   ; casilla 12, linea 1
	inc h			;27b1
	dec l			;27b2
	outi		;27b3   ; casilla 12, linea 2
	inc h			;27b5
	dec l			;27b6
	outi		;27b7   ; casilla 12, linea 3
	inc h			;27b9
	dec l			;27ba
	outi		;27bb   ; casilla 12, linea 4
	inc h			;27bd
	dec l			;27be
	outi		;27bf   ; casilla 12, linea 5
	inc h			;27c1
	dec l			;27c2
	outi		;27c3   ; casilla 12, linea 6
	inc h			;27c5
	dec l			;27c6
	outi		;27c7   ; casilla 12, linea 7
	ld a,h			;27c9   ; vuelve a la primera linea
	and 0f8h		;27ca
	ld h,a			;27cc
	outi		;27cd   ; casilla 13, linea 0
	inc h			;27cf
	dec l			;27d0
	outi		;27d1   ; casilla 13, linea 1
	inc h			;27d3
	dec l			;27d4
	outi		;27d5   ; casilla 13, linea 2
	inc h			;27d7
	dec l			;27d8
	outi		;27d9   ; casilla 13, linea 3
	inc h			;27db
	dec l			;27dc
	outi		;27dd   ; casilla 13, linea 4
	inc h			;27df
	dec l			;27e0
	outi		;27e1   ; casilla 13, linea 5
	inc h			;27e3
	dec l			;27e4
	outi		;27e5   ; casilla 13, linea 6
	inc h			;27e7
	dec l			;27e8
	outi		;27e9   ; casilla 13, linea 7
	ld a,h			;27eb   ; vuelve a la primera linea
	and 0f8h		;27ec
	ld h,a			;27ee
	outi		;27ef   ; casilla 14, linea 0
	inc h			;27f1
	dec l			;27f2
	outi		;27f3   ; casilla 14, linea 1
	inc h			;27f5
	dec l			;27f6
	outi		;27f7   ; casilla 14, linea 2
	inc h			;27f9
	dec l			;27fa
	outi		;27fb   ; casilla 14, linea 3
	inc h			;27fd
	dec l			;27fe
	outi		;27ff   ; casilla 14, linea 4
	inc h			;2801
	dec l			;2802
	outi		;2803   ; casilla 14, linea 5
	inc h			;2805
	dec l			;2806
	outi		;2807   ; casilla 14, linea 6
	inc h			;2809
	dec l			;280a
	outi		;280b   ; casilla 14, linea 7
	ld a,h			;280d   ; vuelve a la primera linea
	and 0f8h		;280e
	ld h,a			;2810
	outi		;2811   ; casilla 15, linea 0
	inc h			;2813
	dec l			;2814
	outi		;2815   ; casilla 15, linea 1
	inc h			;2817
	dec l			;2818
	outi		;2819   ; casilla 15, linea 2
	inc h			;281b
	dec l			;281c
	outi		;281d   ; casilla 15, linea 3
	inc h			;281f
	dec l			;2820
	outi		;2821   ; casilla 15, linea 4
	inc h			;2823
	dec l			;2824
	outi		;2825   ; casilla 15, linea 5
	inc h			;2827
	dec l			;2828
	outi		;2829   ; casilla 15, linea 6
	inc h			;282b
	dec l			;282c
	outi		;282d   ; casilla 15, linea 7
	ld a,h			;282f   ; vuelve a la primera linea
	and 0f8h		;2830
	ld h,a			;2832
	outi		;2833   ; casilla 16, linea 0
	inc h			;2835
	dec l			;2836
	outi		;2837   ; casilla 16, linea 1
	inc h			;2839
	dec l			;283a
	outi		;283b   ; casilla 16, linea 2
	inc h			;283d
	dec l			;283e
	outi		;283f   ; casilla 16, linea 3
	inc h			;2841
	dec l			;2842
	outi		;2843   ; casilla 16, linea 4
	inc h			;2845
	dec l			;2846
	outi		;2847   ; casilla 16, linea 5
	inc h			;2849
	dec l			;284a
	outi		;284b   ; casilla 16, linea 6
	inc h			;284d
	dec l			;284e
	outi		;284f   ; casilla 16, linea 7
	ld a,h			;2851   ; vuelve a la primera linea
	and 0f8h		;2852
	ld h,a			;2854
	outi		;2855   ; casilla 17, linea 0
	inc h			;2857
	dec l			;2858
	outi		;2859   ; casilla 17, linea 1
	inc h			;285b
	dec l			;285c
	outi		;285d   ; casilla 17, linea 2
	inc h			;285f
	dec l			;2860
	outi		;2861   ; casilla 17, linea 3
	inc h			;2863
	dec l			;2864
	outi		;2865   ; casilla 17, linea 4
	inc h			;2867
	dec l			;2868
	outi		;2869   ; casilla 17, linea 5
	inc h			;286b
	dec l			;286c
	outi		;286d   ; casilla 17, linea 6
	inc h			;286f
	dec l			;2870
	outi		;2871   ; casilla 17, linea 7
	ld a,h			;2873   ; vuelve a la primera linea
	and 0f8h		;2874
	ld h,a			;2876
	outi		;2877   ; casilla 18, linea 0
	inc h			;2879
	dec l			;287a
	outi		;287b   ; casilla 18, linea 1
	inc h			;287d
	dec l			;287e
	outi		;287f   ; casilla 18, linea 2
	inc h			;2881
	dec l			;2882
	outi		;2883   ; casilla 18, linea 3
	inc h			;2885
	dec l			;2886
	outi		;2887   ; casilla 18, linea 4
	inc h			;2889
	dec l			;288a
	outi		;288b   ; casilla 18, linea 5
	inc h			;288d
	dec l			;288e
	outi		;288f   ; casilla 18, linea 6
	inc h			;2891
	dec l			;2892
	outi		;2893   ; casilla 18, linea 7
	ld a,h			;2895   ; vuelve a la primera linea
	and 0f8h		;2896
	ld h,a			;2898
	outi		;2899   ; casilla 19, linea 0
	inc h			;289b
	dec l			;289c
	outi		;289d   ; casilla 19, linea 1
	inc h			;289f
	dec l			;28a0
	outi		;28a1   ; casilla 19, linea 2
	inc h			;28a3
	dec l			;28a4
	outi		;28a5   ; casilla 19, linea 3
	inc h			;28a7
	dec l			;28a8
	outi		;28a9   ; casilla 19, linea 4
	inc h			;28ab
	dec l			;28ac
	outi		;28ad   ; casilla 19, linea 5
	inc h			;28af
	dec l			;28b0
	outi		;28b1   ; casilla 19, linea 6
	inc h			;28b3
	dec l			;28b4
	outi		;28b5   ; casilla 19, linea 7
	ld a,h			;28b7   ; vuelve a la primera linea
	and 0f8h		;28b8
	ld h,a			;28ba
	outi		;28bb   ; casilla 20, linea 0
	inc h			;28bd
	dec l			;28be
	outi		;28bf   ; casilla 20, linea 1
	inc h			;28c1
	dec l			;28c2
	outi		;28c3   ; casilla 20, linea 2
	inc h			;28c5
	dec l			;28c6
	outi		;28c7   ; casilla 20, linea 3
	inc h			;28c9
	dec l			;28ca
	outi		;28cb   ; casilla 20, linea 4
	inc h			;28cd
	dec l			;28ce
	outi		;28cf   ; casilla 20, linea 5
	inc h			;28d1
	dec l			;28d2
	outi		;28d3   ; casilla 20, linea 6
	inc h			;28d5
	dec l			;28d6
	outi		;28d7   ; casilla 20, linea 7
	ld a,h			;28d9   ; vuelve a la primera linea
	and 0f8h		;28da
	ld h,a			;28dc
	outi		;28dd   ; casilla 21, linea 0
	inc h			;28df
	dec l			;28e0
	outi		;28e1   ; casilla 21, linea 1
	inc h			;28e3
	dec l			;28e4
	outi		;28e5   ; casilla 21, linea 2
	inc h			;28e7
	dec l			;28e8
	outi		;28e9   ; casilla 21, linea 3
	inc h			;28eb
	dec l			;28ec
	outi		;28ed   ; casilla 21, linea 4
	inc h			;28ef
	dec l			;28f0
	outi		;28f1   ; casilla 21, linea 5
	inc h			;28f3
	dec l			;28f4
	outi		;28f5   ; casilla 21, linea 6
	inc h			;28f7
	dec l			;28f8
	outi		;28f9   ; casilla 21, linea 7
	ld a,h			;28fb   ; vuelve a la primera linea
	and 0f8h		;28fc
	ld h,a			;28fe
	outi		;28ff   ; casilla 22, linea 0
	inc h			;2901
	dec l			;2902
	outi		;2903   ; casilla 22, linea 1
	inc h			;2905
	dec l			;2906
	outi		;2907   ; casilla 22, linea 2
	inc h			;2909
	dec l			;290a
	outi		;290b   ; casilla 22, linea 3
	inc h			;290d
	dec l			;290e
	outi		;290f   ; casilla 22, linea 4
	inc h			;2911
	dec l			;2912
	outi		;2913   ; casilla 22, linea 5
	inc h			;2915
	dec l			;2916
	outi		;2917   ; casilla 22, linea 6
	inc h			;2919
	dec l			;291a
	outi		;291b   ; casilla 22, linea 7
	ld a,h			;291d   ; vuelve a la primera linea
	and 0f8h		;291e
	ld h,a			;2920
	outi		;2921   ; casilla 23, linea 0
	inc h			;2923
	dec l			;2924
	outi		;2925   ; casilla 23, linea 1
	inc h			;2927
	dec l			;2928
	outi		;2929   ; casilla 23, linea 2
	inc h			;292b
	dec l			;292c
	outi		;292d   ; casilla 23, linea 3
	inc h			;292f
	dec l			;2930
	outi		;2931   ; casilla 23, linea 4
	inc h			;2933
	dec l			;2934
	outi		;2935   ; casilla 23, linea 5
	inc h			;2937
	dec l			;2938
	outi		;2939   ; casilla 23, linea 6
	inc h			;293b
	dec l			;293c
	outi		;293d   ; casilla 23, linea 7
	ld a,h			;293f   ; vuelve a la primera linea
	and 0f8h		;2940
	ld h,a			;2942
	outi		;2943   ; casilla 24, linea 0
	inc h			;2945
	dec l			;2946
	outi		;2947   ; casilla 24, linea 1
	inc h			;2949
	dec l			;294a
	outi		;294b   ; casilla 24, linea 2
	inc h			;294d
	dec l			;294e
	outi		;294f   ; casilla 24, linea 3
	inc h			;2951
	dec l			;2952
	outi		;2953   ; casilla 24, linea 4
	inc h			;2955
	dec l			;2956
	outi		;2957   ; casilla 24, linea 5
	inc h			;2959
	dec l			;295a
	outi		;295b   ; casilla 24, linea 6
	inc h			;295d
	dec l			;295e
	outi		;295f   ; casilla 24, linea 7
	ld a,h			;2961   ; vuelve a la primera linea
	and 0f8h		;2962
	ld h,a			;2964
	outi		;2965   ; casilla 25, linea 0
	inc h			;2967
	dec l			;2968
	outi		;2969   ; casilla 25, linea 1
	inc h			;296b
	dec l			;296c
	outi		;296d   ; casilla 25, linea 2
	inc h			;296f
	dec l			;2970
	outi		;2971   ; casilla 25, linea 3
	inc h			;2973
	dec l			;2974
	outi		;2975   ; casilla 25, linea 4
	inc h			;2977
	dec l			;2978
	outi		;2979   ; casilla 25, linea 5
	inc h			;297b
	dec l			;297c
	outi		;297d   ; casilla 25, linea 6
	inc h			;297f
	dec l			;2980
	outi		;2981   ; casilla 25, linea 7
	ld a,h			;2983   ; vuelve a la primera linea
	and 0f8h		;2984
	ld h,a			;2986
	outi		;2987   ; casilla 26, linea 0
	inc h			;2989
	dec l			;298a
	outi		;298b   ; casilla 26, linea 1
	inc h			;298d
	dec l			;298e
	outi		;298f   ; casilla 26, linea 2
	inc h			;2991
	dec l			;2992
	outi		;2993   ; casilla 26, linea 3
	inc h			;2995
	dec l			;2996
	outi		;2997   ; casilla 26, linea 4
	inc h			;2999
	dec l			;299a
	outi		;299b   ; casilla 26, linea 5
	inc h			;299d
	dec l			;299e
	outi		;299f   ; casilla 26, linea 6
	inc h			;29a1
	dec l			;29a2
	outi		;29a3   ; casilla 26, linea 7
	ld a,h			;29a5   ; vuelve a la primera linea
	and 0f8h		;29a6
	ld h,a			;29a8
	outi		;29a9   ; casilla 27, linea 0
	inc h			;29ab
	dec l			;29ac
	outi		;29ad   ; casilla 27, linea 1
	inc h			;29af
	dec l			;29b0
	outi		;29b1   ; casilla 27, linea 2
	inc h			;29b3
	dec l			;29b4
	outi		;29b5   ; casilla 27, linea 3
	inc h			;29b7
	dec l			;29b8
	outi		;29b9   ; casilla 27, linea 4
	inc h			;29bb
	dec l			;29bc
	outi		;29bd   ; casilla 27, linea 5
	inc h			;29bf
	dec l			;29c0
	outi		;29c1   ; casilla 27, linea 6
	inc h			;29c3
	dec l			;29c4
	outi		;29c5   ; casilla 27, linea 7
	ld a,h			;29c7   ; vuelve a la primera linea
	and 0f8h		;29c8
	ld h,a			;29ca
	outi		;29cb   ; casilla 28, linea 0
	inc h			;29cd
	dec l			;29ce
	outi		;29cf   ; casilla 28, linea 1
	inc h			;29d1
	dec l			;29d2
	outi		;29d3   ; casilla 28, linea 2
	inc h			;29d5
	dec l			;29d6
	outi		;29d7   ; casilla 28, linea 3
	inc h			;29d9
	dec l			;29da
	outi		;29db   ; casilla 28, linea 4
	inc h			;29dd
	dec l			;29de
	outi		;29df   ; casilla 28, linea 5
	inc h			;29e1
	dec l			;29e2
	outi		;29e3   ; casilla 28, linea 6
	inc h			;29e5
	dec l			;29e6
	outi		;29e7   ; casilla 28, linea 7
	ld a,h			;29e9   ; vuelve a la primera linea
	and 0f8h		;29ea
	ld h,a			;29ec
	outi		;29ed   ; casilla 29, linea 0
	inc h			;29ef
	dec l			;29f0
	outi		;29f1   ; casilla 29, linea 1
	inc h			;29f3
	dec l			;29f4
	outi		;29f5   ; casilla 29, linea 2
	inc h			;29f7
	dec l			;29f8
	outi		;29f9   ; casilla 29, linea 3
	inc h			;29fb
	dec l			;29fc
	outi		;29fd   ; casilla 29, linea 4
	inc h			;29ff
	dec l			;2a00
	outi		;2a01   ; casilla 29, linea 5
	inc h			;2a03
	dec l			;2a04
	outi		;2a05   ; casilla 29, linea 6
	inc h			;2a07
	dec l			;2a08
	outi		;2a09   ; casilla 29, linea 7
	ld a,h			;2a0b   ; vuelve a la primera linea
	and 0f8h		;2a0c
	ld h,a			;2a0e
	ld a,h			;2a0f
	add a,008h		;2a10
	ld h,a			;2a12
	ld a,l			;2a13
	and 0e0h		;2a14
	or 001h		;2a16
	ld l,a			;2a18
	ex de,hl			;2a19
	inc h			;2a1a
	call a_vram		;2a1b   ; prepara el VDP para escribir en HL
	ex de,hl			;2a1e
	outi		;2a1f   ; casilla 30, linea 0
	inc h			;2a21
	dec l			;2a22
	outi		;2a23   ; casilla 30, linea 1
	inc h			;2a25
	dec l			;2a26
	outi		;2a27   ; casilla 30, linea 2
	inc h			;2a29
	dec l			;2a2a
	outi		;2a2b   ; casilla 30, linea 3
	inc h			;2a2d
	dec l			;2a2e
	outi		;2a2f   ; casilla 30, linea 4
	inc h			;2a31
	dec l			;2a32
	outi		;2a33   ; casilla 30, linea 5
	inc h			;2a35
	dec l			;2a36
	outi		;2a37   ; casilla 30, linea 6
	inc h			;2a39
	dec l			;2a3a
	outi		;2a3b   ; casilla 30, linea 7
	ld a,h			;2a3d   ; vuelve a la primera linea
	and 0f8h		;2a3e
	ld h,a			;2a40
	outi		;2a41   ; casilla 0, linea 0
	inc h			;2a43
	dec l			;2a44
	outi		;2a45   ; casilla 0, linea 1
	inc h			;2a47
	dec l			;2a48
	outi		;2a49   ; casilla 0, linea 2
	inc h			;2a4b
	dec l			;2a4c
	outi		;2a4d   ; casilla 0, linea 3
	inc h			;2a4f
	dec l			;2a50
	outi		;2a51   ; casilla 0, linea 4
	inc h			;2a53
	dec l			;2a54
	outi		;2a55   ; casilla 0, linea 5
	inc h			;2a57
	dec l			;2a58
	outi		;2a59   ; casilla 0, linea 6
	inc h			;2a5b
	dec l			;2a5c
	outi		;2a5d   ; casilla 0, linea 7
	ld a,h			;2a5f   ; vuelve a la primera linea
	and 0f8h		;2a60
	ld h,a			;2a62
	outi		;2a63   ; casilla 1, linea 0
	inc h			;2a65
	dec l			;2a66
	outi		;2a67   ; casilla 1, linea 1
	inc h			;2a69
	dec l			;2a6a
	outi		;2a6b   ; casilla 1, linea 2
	inc h			;2a6d
	dec l			;2a6e
	outi		;2a6f   ; casilla 1, linea 3
	inc h			;2a71
	dec l			;2a72
	outi		;2a73   ; casilla 1, linea 4
	inc h			;2a75
	dec l			;2a76
	outi		;2a77   ; casilla 1, linea 5
	inc h			;2a79
	dec l			;2a7a
	outi		;2a7b   ; casilla 1, linea 6
	inc h			;2a7d
	dec l			;2a7e
	outi		;2a7f   ; casilla 1, linea 7
	ld a,h			;2a81   ; vuelve a la primera linea
	and 0f8h		;2a82
	ld h,a			;2a84
	outi		;2a85   ; casilla 2, linea 0
	inc h			;2a87
	dec l			;2a88
	outi		;2a89   ; casilla 2, linea 1
	inc h			;2a8b
	dec l			;2a8c
	outi		;2a8d   ; casilla 2, linea 2
	inc h			;2a8f
	dec l			;2a90
	outi		;2a91   ; casilla 2, linea 3
	inc h			;2a93
	dec l			;2a94
	outi		;2a95   ; casilla 2, linea 4
	inc h			;2a97
	dec l			;2a98
	outi		;2a99   ; casilla 2, linea 5
	inc h			;2a9b
	dec l			;2a9c
	outi		;2a9d   ; casilla 2, linea 6
	inc h			;2a9f
	dec l			;2aa0
	outi		;2aa1   ; casilla 2, linea 7
	ld a,h			;2aa3   ; vuelve a la primera linea
	and 0f8h		;2aa4
	ld h,a			;2aa6
	outi		;2aa7   ; casilla 3, linea 0
	inc h			;2aa9
	dec l			;2aaa
	outi		;2aab   ; casilla 3, linea 1
	inc h			;2aad
	dec l			;2aae
	outi		;2aaf   ; casilla 3, linea 2
	inc h			;2ab1
	dec l			;2ab2
	outi		;2ab3   ; casilla 3, linea 3
	inc h			;2ab5
	dec l			;2ab6
	outi		;2ab7   ; casilla 3, linea 4
	inc h			;2ab9
	dec l			;2aba
	outi		;2abb   ; casilla 3, linea 5
	inc h			;2abd
	dec l			;2abe
	outi		;2abf   ; casilla 3, linea 6
	inc h			;2ac1
	dec l			;2ac2
	outi		;2ac3   ; casilla 3, linea 7
	ld a,h			;2ac5   ; vuelve a la primera linea
	and 0f8h		;2ac6
	ld h,a			;2ac8
	outi		;2ac9   ; casilla 4, linea 0
	inc h			;2acb
	dec l			;2acc
	outi		;2acd   ; casilla 4, linea 1
	inc h			;2acf
	dec l			;2ad0
	outi		;2ad1   ; casilla 4, linea 2
	inc h			;2ad3
	dec l			;2ad4
	outi		;2ad5   ; casilla 4, linea 3
	inc h			;2ad7
	dec l			;2ad8
	outi		;2ad9   ; casilla 4, linea 4
	inc h			;2adb
	dec l			;2adc
	outi		;2add   ; casilla 4, linea 5
	inc h			;2adf
	dec l			;2ae0
	outi		;2ae1   ; casilla 4, linea 6
	inc h			;2ae3
	dec l			;2ae4
	outi		;2ae5   ; casilla 4, linea 7
	ld a,h			;2ae7   ; vuelve a la primera linea
	and 0f8h		;2ae8
	ld h,a			;2aea
	outi		;2aeb   ; casilla 5, linea 0
	inc h			;2aed
	dec l			;2aee
	outi		;2aef   ; casilla 5, linea 1
	inc h			;2af1
	dec l			;2af2
	outi		;2af3   ; casilla 5, linea 2
	inc h			;2af5
	dec l			;2af6
	outi		;2af7   ; casilla 5, linea 3
	inc h			;2af9
	dec l			;2afa
	outi		;2afb   ; casilla 5, linea 4
	inc h			;2afd
	dec l			;2afe
	outi		;2aff   ; casilla 5, linea 5
	inc h			;2b01
	dec l			;2b02
	outi		;2b03   ; casilla 5, linea 6
	inc h			;2b05
	dec l			;2b06
	outi		;2b07   ; casilla 5, linea 7
	ld a,h			;2b09   ; vuelve a la primera linea
	and 0f8h		;2b0a
	ld h,a			;2b0c
	outi		;2b0d   ; casilla 6, linea 0
	inc h			;2b0f
	dec l			;2b10
	outi		;2b11   ; casilla 6, linea 1
	inc h			;2b13
	dec l			;2b14
	outi		;2b15   ; casilla 6, linea 2
	inc h			;2b17
	dec l			;2b18
	outi		;2b19   ; casilla 6, linea 3
	inc h			;2b1b
	dec l			;2b1c
	outi		;2b1d   ; casilla 6, linea 4
	inc h			;2b1f
	dec l			;2b20
	outi		;2b21   ; casilla 6, linea 5
	inc h			;2b23
	dec l			;2b24
	outi		;2b25   ; casilla 6, linea 6
	inc h			;2b27
	dec l			;2b28
	outi		;2b29   ; casilla 6, linea 7
	ld a,h			;2b2b   ; vuelve a la primera linea
	and 0f8h		;2b2c
	ld h,a			;2b2e
	outi		;2b2f   ; casilla 7, linea 0
	inc h			;2b31
	dec l			;2b32
	outi		;2b33   ; casilla 7, linea 1
	inc h			;2b35
	dec l			;2b36
	outi		;2b37   ; casilla 7, linea 2
	inc h			;2b39
	dec l			;2b3a
	outi		;2b3b   ; casilla 7, linea 3
	inc h			;2b3d
	dec l			;2b3e
	outi		;2b3f   ; casilla 7, linea 4
	inc h			;2b41
	dec l			;2b42
	outi		;2b43   ; casilla 7, linea 5
	inc h			;2b45
	dec l			;2b46
	outi		;2b47   ; casilla 7, linea 6
	inc h			;2b49
	dec l			;2b4a
	outi		;2b4b   ; casilla 7, linea 7
	ld a,h			;2b4d   ; vuelve a la primera linea
	and 0f8h		;2b4e
	ld h,a			;2b50
	outi		;2b51   ; casilla 8, linea 0
	inc h			;2b53
	dec l			;2b54
	outi		;2b55   ; casilla 8, linea 1
	inc h			;2b57
	dec l			;2b58
	outi		;2b59   ; casilla 8, linea 2
	inc h			;2b5b
	dec l			;2b5c
	outi		;2b5d   ; casilla 8, linea 3
	inc h			;2b5f
	dec l			;2b60
	outi		;2b61   ; casilla 8, linea 4
	inc h			;2b63
	dec l			;2b64
	outi		;2b65   ; casilla 8, linea 5
	inc h			;2b67
	dec l			;2b68
	outi		;2b69   ; casilla 8, linea 6
	inc h			;2b6b
	dec l			;2b6c
	outi		;2b6d   ; casilla 8, linea 7
	ld a,h			;2b6f   ; vuelve a la primera linea
	and 0f8h		;2b70
	ld h,a			;2b72
	outi		;2b73   ; casilla 9, linea 0
	inc h			;2b75
	dec l			;2b76
	outi		;2b77   ; casilla 9, linea 1
	inc h			;2b79
	dec l			;2b7a
	outi		;2b7b   ; casilla 9, linea 2
	inc h			;2b7d
	dec l			;2b7e
	outi		;2b7f   ; casilla 9, linea 3
	inc h			;2b81
	dec l			;2b82
	outi		;2b83   ; casilla 9, linea 4
	inc h			;2b85
	dec l			;2b86
	outi		;2b87   ; casilla 9, linea 5
	inc h			;2b89
	dec l			;2b8a
	outi		;2b8b   ; casilla 9, linea 6
	inc h			;2b8d
	dec l			;2b8e
	outi		;2b8f   ; casilla 9, linea 7
	ld a,h			;2b91   ; vuelve a la primera linea
	and 0f8h		;2b92
	ld h,a			;2b94
	outi		;2b95   ; casilla 10, linea 0
	inc h			;2b97
	dec l			;2b98
	outi		;2b99   ; casilla 10, linea 1
	inc h			;2b9b
	dec l			;2b9c
	outi		;2b9d   ; casilla 10, linea 2
	inc h			;2b9f
	dec l			;2ba0
	outi		;2ba1   ; casilla 10, linea 3
	inc h			;2ba3
	dec l			;2ba4
	outi		;2ba5   ; casilla 10, linea 4
	inc h			;2ba7
	dec l			;2ba8
	outi		;2ba9   ; casilla 10, linea 5
	inc h			;2bab
	dec l			;2bac
	outi		;2bad   ; casilla 10, linea 6
	inc h			;2baf
	dec l			;2bb0
	outi		;2bb1   ; casilla 10, linea 7
	ld a,h			;2bb3   ; vuelve a la primera linea
	and 0f8h		;2bb4
	ld h,a			;2bb6
	outi		;2bb7   ; casilla 11, linea 0
	inc h			;2bb9
	dec l			;2bba
	outi		;2bbb   ; casilla 11, linea 1
	inc h			;2bbd
	dec l			;2bbe
	outi		;2bbf   ; casilla 11, linea 2
	inc h			;2bc1
	dec l			;2bc2
	outi		;2bc3   ; casilla 11, linea 3
	inc h			;2bc5
	dec l			;2bc6
	outi		;2bc7   ; casilla 11, linea 4
	inc h			;2bc9
	dec l			;2bca
	outi		;2bcb   ; casilla 11, linea 5
	inc h			;2bcd
	dec l			;2bce
	outi		;2bcf   ; casilla 11, linea 6
	inc h			;2bd1
	dec l			;2bd2
	outi		;2bd3   ; casilla 11, linea 7
	ld a,h			;2bd5   ; vuelve a la primera linea
	and 0f8h		;2bd6
	ld h,a			;2bd8
	outi		;2bd9   ; casilla 12, linea 0
	inc h			;2bdb
	dec l			;2bdc
	outi		;2bdd   ; casilla 12, linea 1
	inc h			;2bdf
	dec l			;2be0
	outi		;2be1   ; casilla 12, linea 2
	inc h			;2be3
	dec l			;2be4
	outi		;2be5   ; casilla 12, linea 3
	inc h			;2be7
	dec l			;2be8
	outi		;2be9   ; casilla 12, linea 4
	inc h			;2beb
	dec l			;2bec
	outi		;2bed   ; casilla 12, linea 5
	inc h			;2bef
	dec l			;2bf0
	outi		;2bf1   ; casilla 12, linea 6
	inc h			;2bf3
	dec l			;2bf4
	outi		;2bf5   ; casilla 12, linea 7
	ld a,h			;2bf7   ; vuelve a la primera linea
	and 0f8h		;2bf8
	ld h,a			;2bfa
	outi		;2bfb   ; casilla 13, linea 0
	inc h			;2bfd
	dec l			;2bfe
	outi		;2bff   ; casilla 13, linea 1
	inc h			;2c01
	dec l			;2c02
	outi		;2c03   ; casilla 13, linea 2
	inc h			;2c05
	dec l			;2c06
	outi		;2c07   ; casilla 13, linea 3
	inc h			;2c09
	dec l			;2c0a
	outi		;2c0b   ; casilla 13, linea 4
	inc h			;2c0d
	dec l			;2c0e
	outi		;2c0f   ; casilla 13, linea 5
	inc h			;2c11
	dec l			;2c12
	outi		;2c13   ; casilla 13, linea 6
	inc h			;2c15
	dec l			;2c16
	outi		;2c17   ; casilla 13, linea 7
	ld a,h			;2c19   ; vuelve a la primera linea
	and 0f8h		;2c1a
	ld h,a			;2c1c
	outi		;2c1d   ; casilla 14, linea 0
	inc h			;2c1f
	dec l			;2c20
	outi		;2c21   ; casilla 14, linea 1
	inc h			;2c23
	dec l			;2c24
	outi		;2c25   ; casilla 14, linea 2
	inc h			;2c27
	dec l			;2c28
	outi		;2c29   ; casilla 14, linea 3
	inc h			;2c2b
	dec l			;2c2c
	outi		;2c2d   ; casilla 14, linea 4
	inc h			;2c2f
	dec l			;2c30
	outi		;2c31   ; casilla 14, linea 5
	inc h			;2c33
	dec l			;2c34
	outi		;2c35   ; casilla 14, linea 6
	inc h			;2c37
	dec l			;2c38
	outi		;2c39   ; casilla 14, linea 7
	ld a,h			;2c3b   ; vuelve a la primera linea
	and 0f8h		;2c3c
	ld h,a			;2c3e
	outi		;2c3f   ; casilla 15, linea 0
	inc h			;2c41
	dec l			;2c42
	outi		;2c43   ; casilla 15, linea 1
	inc h			;2c45
	dec l			;2c46
	outi		;2c47   ; casilla 15, linea 2
	inc h			;2c49
	dec l			;2c4a
	outi		;2c4b   ; casilla 15, linea 3
	inc h			;2c4d
	dec l			;2c4e
	outi		;2c4f   ; casilla 15, linea 4
	inc h			;2c51
	dec l			;2c52
	outi		;2c53   ; casilla 15, linea 5
	inc h			;2c55
	dec l			;2c56
	outi		;2c57   ; casilla 15, linea 6
	inc h			;2c59
	dec l			;2c5a
	outi		;2c5b   ; casilla 15, linea 7
	ld a,h			;2c5d   ; vuelve a la primera linea
	and 0f8h		;2c5e
	ld h,a			;2c60
	outi		;2c61   ; casilla 16, linea 0
	inc h			;2c63
	dec l			;2c64
	outi		;2c65   ; casilla 16, linea 1
	inc h			;2c67
	dec l			;2c68
	outi		;2c69   ; casilla 16, linea 2
	inc h			;2c6b
	dec l			;2c6c
	outi		;2c6d   ; casilla 16, linea 3
	inc h			;2c6f
	dec l			;2c70
	outi		;2c71   ; casilla 16, linea 4
	inc h			;2c73
	dec l			;2c74
	outi		;2c75   ; casilla 16, linea 5
	inc h			;2c77
	dec l			;2c78
	outi		;2c79   ; casilla 16, linea 6
	inc h			;2c7b
	dec l			;2c7c
	outi		;2c7d   ; casilla 16, linea 7
	ld a,h			;2c7f   ; vuelve a la primera linea
	and 0f8h		;2c80
	ld h,a			;2c82
	outi		;2c83   ; casilla 17, linea 0
	inc h			;2c85
	dec l			;2c86
	outi		;2c87   ; casilla 17, linea 1
	inc h			;2c89
	dec l			;2c8a
	outi		;2c8b   ; casilla 17, linea 2
	inc h			;2c8d
	dec l			;2c8e
	outi		;2c8f   ; casilla 17, linea 3
	inc h			;2c91
	dec l			;2c92
	outi		;2c93   ; casilla 17, linea 4
	inc h			;2c95
	dec l			;2c96
	outi		;2c97   ; casilla 17, linea 5
	inc h			;2c99
	dec l			;2c9a
	outi		;2c9b   ; casilla 17, linea 6
	inc h			;2c9d
	dec l			;2c9e
	outi		;2c9f   ; casilla 17, linea 7
	ld a,h			;2ca1   ; vuelve a la primera linea
	and 0f8h		;2ca2
	ld h,a			;2ca4
	outi		;2ca5   ; casilla 18, linea 0
	inc h			;2ca7
	dec l			;2ca8
	outi		;2ca9   ; casilla 18, linea 1
	inc h			;2cab
	dec l			;2cac
	outi		;2cad   ; casilla 18, linea 2
	inc h			;2caf
	dec l			;2cb0
	outi		;2cb1   ; casilla 18, linea 3
	inc h			;2cb3
	dec l			;2cb4
	outi		;2cb5   ; casilla 18, linea 4
	inc h			;2cb7
	dec l			;2cb8
	outi		;2cb9   ; casilla 18, linea 5
	inc h			;2cbb
	dec l			;2cbc
	outi		;2cbd   ; casilla 18, linea 6
	inc h			;2cbf
	dec l			;2cc0
	outi		;2cc1   ; casilla 18, linea 7
	ld a,h			;2cc3   ; vuelve a la primera linea
	and 0f8h		;2cc4
	ld h,a			;2cc6
	outi		;2cc7   ; casilla 19, linea 0
	inc h			;2cc9
	dec l			;2cca
	outi		;2ccb   ; casilla 19, linea 1
	inc h			;2ccd
	dec l			;2cce
	outi		;2ccf   ; casilla 19, linea 2
	inc h			;2cd1
	dec l			;2cd2
	outi		;2cd3   ; casilla 19, linea 3
	inc h			;2cd5
	dec l			;2cd6
	outi		;2cd7   ; casilla 19, linea 4
	inc h			;2cd9
	dec l			;2cda
	outi		;2cdb   ; casilla 19, linea 5
	inc h			;2cdd
	dec l			;2cde
	outi		;2cdf   ; casilla 19, linea 6
	inc h			;2ce1
	dec l			;2ce2
	outi		;2ce3   ; casilla 19, linea 7
	ld a,h			;2ce5   ; vuelve a la primera linea
	and 0f8h		;2ce6
	ld h,a			;2ce8
	outi		;2ce9   ; casilla 20, linea 0
	inc h			;2ceb
	dec l			;2cec
	outi		;2ced   ; casilla 20, linea 1
	inc h			;2cef
	dec l			;2cf0
	outi		;2cf1   ; casilla 20, linea 2
	inc h			;2cf3
	dec l			;2cf4
	outi		;2cf5   ; casilla 20, linea 3
	inc h			;2cf7
	dec l			;2cf8
	outi		;2cf9   ; casilla 20, linea 4
	inc h			;2cfb
	dec l			;2cfc
	outi		;2cfd   ; casilla 20, linea 5
	inc h			;2cff
	dec l			;2d00
	outi		;2d01   ; casilla 20, linea 6
	inc h			;2d03
	dec l			;2d04
	outi		;2d05   ; casilla 20, linea 7
	ld a,h			;2d07   ; vuelve a la primera linea
	and 0f8h		;2d08
	ld h,a			;2d0a
	outi		;2d0b   ; casilla 21, linea 0
	inc h			;2d0d
	dec l			;2d0e
	outi		;2d0f   ; casilla 21, linea 1
	inc h			;2d11
	dec l			;2d12
	outi		;2d13   ; casilla 21, linea 2
	inc h			;2d15
	dec l			;2d16
	outi		;2d17   ; casilla 21, linea 3
	inc h			;2d19
	dec l			;2d1a
	outi		;2d1b   ; casilla 21, linea 4
	inc h			;2d1d
	dec l			;2d1e
	outi		;2d1f   ; casilla 21, linea 5
	inc h			;2d21
	dec l			;2d22
	outi		;2d23   ; casilla 21, linea 6
	inc h			;2d25
	dec l			;2d26
	outi		;2d27   ; casilla 21, linea 7
	ld a,h			;2d29   ; vuelve a la primera linea
	and 0f8h		;2d2a
	ld h,a			;2d2c
	outi		;2d2d   ; casilla 22, linea 0
	inc h			;2d2f
	dec l			;2d30
	outi		;2d31   ; casilla 22, linea 1
	inc h			;2d33
	dec l			;2d34
	outi		;2d35   ; casilla 22, linea 2
	inc h			;2d37
	dec l			;2d38
	outi		;2d39   ; casilla 22, linea 3
	inc h			;2d3b
	dec l			;2d3c
	outi		;2d3d   ; casilla 22, linea 4
	inc h			;2d3f
	dec l			;2d40
	outi		;2d41   ; casilla 22, linea 5
	inc h			;2d43
	dec l			;2d44
	outi		;2d45   ; casilla 22, linea 6
	inc h			;2d47
	dec l			;2d48
	outi		;2d49   ; casilla 22, linea 7
	ld a,h			;2d4b   ; vuelve a la primera linea
	and 0f8h		;2d4c
	ld h,a			;2d4e
	outi		;2d4f   ; casilla 23, linea 0
	inc h			;2d51
	dec l			;2d52
	outi		;2d53   ; casilla 23, linea 1
	inc h			;2d55
	dec l			;2d56
	outi		;2d57   ; casilla 23, linea 2
	inc h			;2d59
	dec l			;2d5a
	outi		;2d5b   ; casilla 23, linea 3
	inc h			;2d5d
	dec l			;2d5e
	outi		;2d5f   ; casilla 23, linea 4
	inc h			;2d61
	dec l			;2d62
	outi		;2d63   ; casilla 23, linea 5
	inc h			;2d65
	dec l			;2d66
	outi		;2d67   ; casilla 23, linea 6
	inc h			;2d69
	dec l			;2d6a
	outi		;2d6b   ; casilla 23, linea 7
	ld a,h			;2d6d   ; vuelve a la primera linea
	and 0f8h		;2d6e
	ld h,a			;2d70
	outi		;2d71   ; casilla 24, linea 0
	inc h			;2d73
	dec l			;2d74
	outi		;2d75   ; casilla 24, linea 1
	inc h			;2d77
	dec l			;2d78
	outi		;2d79   ; casilla 24, linea 2
	inc h			;2d7b
	dec l			;2d7c
	outi		;2d7d   ; casilla 24, linea 3
	inc h			;2d7f
	dec l			;2d80
	outi		;2d81   ; casilla 24, linea 4
	inc h			;2d83
	dec l			;2d84
	outi		;2d85   ; casilla 24, linea 5
	inc h			;2d87
	dec l			;2d88
	outi		;2d89   ; casilla 24, linea 6
	inc h			;2d8b
	dec l			;2d8c
	outi		;2d8d   ; casilla 24, linea 7
	ld a,h			;2d8f   ; vuelve a la primera linea
	and 0f8h		;2d90
	ld h,a			;2d92
	outi		;2d93   ; casilla 25, linea 0
	inc h			;2d95
	dec l			;2d96
	outi		;2d97   ; casilla 25, linea 1
	inc h			;2d99
	dec l			;2d9a
	outi		;2d9b   ; casilla 25, linea 2
	inc h			;2d9d
	dec l			;2d9e
	outi		;2d9f   ; casilla 25, linea 3
	inc h			;2da1
	dec l			;2da2
	outi		;2da3   ; casilla 25, linea 4
	inc h			;2da5
	dec l			;2da6
	outi		;2da7   ; casilla 25, linea 5
	inc h			;2da9
	dec l			;2daa
	outi		;2dab   ; casilla 25, linea 6
	inc h			;2dad
	dec l			;2dae
	outi		;2daf   ; casilla 25, linea 7
	ld a,h			;2db1   ; vuelve a la primera linea
	and 0f8h		;2db2
	ld h,a			;2db4
	outi		;2db5   ; casilla 26, linea 0
	inc h			;2db7
	dec l			;2db8
	outi		;2db9   ; casilla 26, linea 1
	inc h			;2dbb
	dec l			;2dbc
	outi		;2dbd   ; casilla 26, linea 2
	inc h			;2dbf
	dec l			;2dc0
	outi		;2dc1   ; casilla 26, linea 3
	inc h			;2dc3
	dec l			;2dc4
	outi		;2dc5   ; casilla 26, linea 4
	inc h			;2dc7
	dec l			;2dc8
	outi		;2dc9   ; casilla 26, linea 5
	inc h			;2dcb
	dec l			;2dcc
	outi		;2dcd   ; casilla 26, linea 6
	inc h			;2dcf
	dec l			;2dd0
	outi		;2dd1   ; casilla 26, linea 7
	ld a,h			;2dd3   ; vuelve a la primera linea
	and 0f8h		;2dd4
	ld h,a			;2dd6
	outi		;2dd7   ; casilla 27, linea 0
	inc h			;2dd9
	dec l			;2dda
	outi		;2ddb   ; casilla 27, linea 1
	inc h			;2ddd
	dec l			;2dde
	outi		;2ddf   ; casilla 27, linea 2
	inc h			;2de1
	dec l			;2de2
	outi		;2de3   ; casilla 27, linea 3
	inc h			;2de5
	dec l			;2de6
	outi		;2de7   ; casilla 27, linea 4
	inc h			;2de9
	dec l			;2dea
	outi		;2deb   ; casilla 27, linea 5
	inc h			;2ded
	dec l			;2dee
	outi		;2def   ; casilla 27, linea 6
	inc h			;2df1
	dec l			;2df2
	outi		;2df3   ; casilla 27, linea 7
	ld a,h			;2df5   ; vuelve a la primera linea
	and 0f8h		;2df6
	ld h,a			;2df8
	outi		;2df9   ; casilla 28, linea 0
	inc h			;2dfb
	dec l			;2dfc
	outi		;2dfd   ; casilla 28, linea 1
	inc h			;2dff
	dec l			;2e00
	outi		;2e01   ; casilla 28, linea 2
	inc h			;2e03
	dec l			;2e04
	outi		;2e05   ; casilla 28, linea 3
	inc h			;2e07
	dec l			;2e08
	outi		;2e09   ; casilla 28, linea 4
	inc h			;2e0b
	dec l			;2e0c
	outi		;2e0d   ; casilla 28, linea 5
	inc h			;2e0f
	dec l			;2e10
	outi		;2e11   ; casilla 28, linea 6
	inc h			;2e13
	dec l			;2e14
	outi		;2e15   ; casilla 28, linea 7
	ld a,h			;2e17   ; vuelve a la primera linea
	and 0f8h		;2e18
	ld h,a			;2e1a
	pop hl			;2e1b
	ld a,l			;2e1c   ; la fila de debajo, en la imagen
	add a,020h		;2e1d
	ld l,a			;2e1f
	inc d			;2e20   ; y en la VRAM
	pop bc			;2e21
	dec b			;2e22
	jp nz,vuelca_imagen_1		;2e23
	ld hl,0e88fh		;2e26   ; lo que ha subido o bajado el horizonte
	ld a,(hl)			;2e29
	inc l			;2e2a
	ld e,(hl)			;2e2b   ; lo que se movio en la imagen recien volcada
	ld (hl),a			;2e2c   ; y guarda lo de la siguiente
	ld a,e			;2e2d
	or a			;2e2e
	jr z,vuelca_imagen_4		;2e2f   ; nada
	ld hl,(0e8efh)		;2e31   ; donde esta en la VRAM la linea de color del horizonte
	ld e,017h		;2e34   ; hacia abajo, cian
	or a			;2e36
	ld b,a			;2e37
	jp p,vuelca_imagen_3		;2e38
	neg		;2e3b   ; hacia arriba, amarillo
	ld e,01ah		;2e3d
	ld b,a			;2e3f
vuelca_imagen_2:
	call linea_de_arriba		;2e40   ; HL
	call linea_de_color		;2e43   ; una linea de puntos
	djnz vuelca_imagen_2		;2e46
	ld (0e8efh),hl		;2e48   ; guarda donde esta en la VRAM la linea de color del horizonte
	ret			;2e4b
vuelca_imagen_3:
	call linea_de_color		;2e4c   ; una linea de puntos
	call linea_de_abajo		;2e4f   ; HL
	djnz vuelca_imagen_3		;2e52
	ld (0e8efh),hl		;2e54   ; guarda donde esta en la VRAM la linea de color del horizonte
vuelca_imagen_4:
	ret			;2e57
linea_de_color:		; Una linea de puntos, 31 casillas, del color E
	push hl			;2e58
	ld c,098h		;2e59
	ld a,l			;2e5b   ; el sitio
	out (099h),a		;2e5c   ; al VDP
	ld a,h			;2e5e
	or 040h		;2e5f
	out (099h),a		;2e61   ; al VDP
	ld a,l			;2e63
	add a,008h		;2e64
	ld l,a			;2e66
	out (c),e		;2e67   ; la casilla 0
	inc hl			;2e69
	dec hl			;2e6a
	ld a,l			;2e6b   ; el sitio de la siguiente
	out (099h),a		;2e6c   ; al VDP
	ld a,h			;2e6e
	or 040h		;2e6f
	out (099h),a		;2e71   ; al VDP
	ld a,l			;2e73
	add a,008h		;2e74
	ld l,a			;2e76
	out (c),e		;2e77   ; la casilla 1
	inc hl			;2e79
	dec hl			;2e7a
	ld a,l			;2e7b   ; el sitio de la siguiente
	out (099h),a		;2e7c   ; al VDP
	ld a,h			;2e7e
	or 040h		;2e7f
	out (099h),a		;2e81   ; al VDP
	ld a,l			;2e83
	add a,008h		;2e84
	ld l,a			;2e86
	out (c),e		;2e87   ; la casilla 2
	inc hl			;2e89
	dec hl			;2e8a
	ld a,l			;2e8b   ; el sitio de la siguiente
	out (099h),a		;2e8c   ; al VDP
	ld a,h			;2e8e
	or 040h		;2e8f
	out (099h),a		;2e91   ; al VDP
	ld a,l			;2e93
	add a,008h		;2e94
	ld l,a			;2e96
	out (c),e		;2e97   ; la casilla 3
	inc hl			;2e99
	dec hl			;2e9a
	ld a,l			;2e9b   ; el sitio de la siguiente
	out (099h),a		;2e9c   ; al VDP
	ld a,h			;2e9e
	or 040h		;2e9f
	out (099h),a		;2ea1   ; al VDP
	ld a,l			;2ea3
	add a,008h		;2ea4
	ld l,a			;2ea6
	out (c),e		;2ea7   ; la casilla 4
	inc hl			;2ea9
	dec hl			;2eaa
	ld a,l			;2eab   ; el sitio de la siguiente
	out (099h),a		;2eac   ; al VDP
	ld a,h			;2eae
	or 040h		;2eaf
	out (099h),a		;2eb1   ; al VDP
	ld a,l			;2eb3
	add a,008h		;2eb4
	ld l,a			;2eb6
	out (c),e		;2eb7   ; la casilla 5
	inc hl			;2eb9
	dec hl			;2eba
	ld a,l			;2ebb   ; el sitio de la siguiente
	out (099h),a		;2ebc   ; al VDP
	ld a,h			;2ebe
	or 040h		;2ebf
	out (099h),a		;2ec1   ; al VDP
	ld a,l			;2ec3
	add a,008h		;2ec4
	ld l,a			;2ec6
	out (c),e		;2ec7   ; la casilla 6
	inc hl			;2ec9
	dec hl			;2eca
	ld a,l			;2ecb   ; el sitio de la siguiente
	out (099h),a		;2ecc   ; al VDP
	ld a,h			;2ece
	or 040h		;2ecf
	out (099h),a		;2ed1   ; al VDP
	ld a,l			;2ed3
	add a,008h		;2ed4
	ld l,a			;2ed6
	out (c),e		;2ed7   ; la casilla 7
	inc hl			;2ed9
	dec hl			;2eda
	ld a,l			;2edb   ; el sitio de la siguiente
	out (099h),a		;2edc   ; al VDP
	ld a,h			;2ede
	or 040h		;2edf
	out (099h),a		;2ee1   ; al VDP
	ld a,l			;2ee3
	add a,008h		;2ee4
	ld l,a			;2ee6
	out (c),e		;2ee7   ; la casilla 8
	inc hl			;2ee9
	dec hl			;2eea
	ld a,l			;2eeb   ; el sitio de la siguiente
	out (099h),a		;2eec   ; al VDP
	ld a,h			;2eee
	or 040h		;2eef
	out (099h),a		;2ef1   ; al VDP
	ld a,l			;2ef3
	add a,008h		;2ef4
	ld l,a			;2ef6
	out (c),e		;2ef7   ; la casilla 9
	inc hl			;2ef9
	dec hl			;2efa
	ld a,l			;2efb   ; el sitio de la siguiente
	out (099h),a		;2efc   ; al VDP
	ld a,h			;2efe
	or 040h		;2eff
	out (099h),a		;2f01   ; al VDP
	ld a,l			;2f03
	add a,008h		;2f04
	ld l,a			;2f06
	out (c),e		;2f07   ; la casilla 10
	inc hl			;2f09
	dec hl			;2f0a
	ld a,l			;2f0b   ; el sitio de la siguiente
	out (099h),a		;2f0c   ; al VDP
	ld a,h			;2f0e
	or 040h		;2f0f
	out (099h),a		;2f11   ; al VDP
	ld a,l			;2f13
	add a,008h		;2f14
	ld l,a			;2f16
	out (c),e		;2f17   ; la casilla 11
	inc hl			;2f19
	dec hl			;2f1a
	ld a,l			;2f1b   ; el sitio de la siguiente
	out (099h),a		;2f1c   ; al VDP
	ld a,h			;2f1e
	or 040h		;2f1f
	out (099h),a		;2f21   ; al VDP
	ld a,l			;2f23
	add a,008h		;2f24
	ld l,a			;2f26
	out (c),e		;2f27   ; la casilla 12
	inc hl			;2f29
	dec hl			;2f2a
	ld a,l			;2f2b   ; el sitio de la siguiente
	out (099h),a		;2f2c   ; al VDP
	ld a,h			;2f2e
	or 040h		;2f2f
	out (099h),a		;2f31   ; al VDP
	ld a,l			;2f33
	add a,008h		;2f34
	ld l,a			;2f36
	out (c),e		;2f37   ; la casilla 13
	inc hl			;2f39
	dec hl			;2f3a
	ld a,l			;2f3b   ; el sitio de la siguiente
	out (099h),a		;2f3c   ; al VDP
	ld a,h			;2f3e
	or 040h		;2f3f
	out (099h),a		;2f41   ; al VDP
	ld a,l			;2f43
	add a,008h		;2f44
	ld l,a			;2f46
	out (c),e		;2f47   ; la casilla 14
	inc hl			;2f49
	dec hl			;2f4a
	ld a,l			;2f4b   ; el sitio de la siguiente
	out (099h),a		;2f4c   ; al VDP
	ld a,h			;2f4e
	or 040h		;2f4f
	out (099h),a		;2f51   ; al VDP
	ld a,l			;2f53
	add a,008h		;2f54
	ld l,a			;2f56
	out (c),e		;2f57   ; la casilla 15
	inc hl			;2f59
	dec hl			;2f5a
	ld a,l			;2f5b   ; el sitio de la siguiente
	out (099h),a		;2f5c   ; al VDP
	ld a,h			;2f5e
	or 040h		;2f5f
	out (099h),a		;2f61   ; al VDP
	ld a,l			;2f63
	add a,008h		;2f64
	ld l,a			;2f66
	out (c),e		;2f67   ; la casilla 16
	inc hl			;2f69
	dec hl			;2f6a
	ld a,l			;2f6b   ; el sitio de la siguiente
	out (099h),a		;2f6c   ; al VDP
	ld a,h			;2f6e
	or 040h		;2f6f
	out (099h),a		;2f71   ; al VDP
	ld a,l			;2f73
	add a,008h		;2f74
	ld l,a			;2f76
	out (c),e		;2f77   ; la casilla 17
	inc hl			;2f79
	dec hl			;2f7a
	ld a,l			;2f7b   ; el sitio de la siguiente
	out (099h),a		;2f7c   ; al VDP
	ld a,h			;2f7e
	or 040h		;2f7f
	out (099h),a		;2f81   ; al VDP
	ld a,l			;2f83
	add a,008h		;2f84
	ld l,a			;2f86
	out (c),e		;2f87   ; la casilla 18
	inc hl			;2f89
	dec hl			;2f8a
	ld a,l			;2f8b   ; el sitio de la siguiente
	out (099h),a		;2f8c   ; al VDP
	ld a,h			;2f8e
	or 040h		;2f8f
	out (099h),a		;2f91   ; al VDP
	ld a,l			;2f93
	add a,008h		;2f94
	ld l,a			;2f96
	out (c),e		;2f97   ; la casilla 19
	inc hl			;2f99
	dec hl			;2f9a
	ld a,l			;2f9b   ; el sitio de la siguiente
	out (099h),a		;2f9c   ; al VDP
	ld a,h			;2f9e
	or 040h		;2f9f
	out (099h),a		;2fa1   ; al VDP
	ld a,l			;2fa3
	add a,008h		;2fa4
	ld l,a			;2fa6
	out (c),e		;2fa7   ; la casilla 20
	inc hl			;2fa9
	dec hl			;2faa
	ld a,l			;2fab   ; el sitio de la siguiente
	out (099h),a		;2fac   ; al VDP
	ld a,h			;2fae
	or 040h		;2faf
	out (099h),a		;2fb1   ; al VDP
	ld a,l			;2fb3
	add a,008h		;2fb4
	ld l,a			;2fb6
	out (c),e		;2fb7   ; la casilla 21
	inc hl			;2fb9
	dec hl			;2fba
	ld a,l			;2fbb   ; el sitio de la siguiente
	out (099h),a		;2fbc   ; al VDP
	ld a,h			;2fbe
	or 040h		;2fbf
	out (099h),a		;2fc1   ; al VDP
	ld a,l			;2fc3
	add a,008h		;2fc4
	ld l,a			;2fc6
	out (c),e		;2fc7   ; la casilla 22
	inc hl			;2fc9
	dec hl			;2fca
	ld a,l			;2fcb   ; el sitio de la siguiente
	out (099h),a		;2fcc   ; al VDP
	ld a,h			;2fce
	or 040h		;2fcf
	out (099h),a		;2fd1   ; al VDP
	ld a,l			;2fd3
	add a,008h		;2fd4
	ld l,a			;2fd6
	out (c),e		;2fd7   ; la casilla 23
	inc hl			;2fd9
	dec hl			;2fda
	ld a,l			;2fdb   ; el sitio de la siguiente
	out (099h),a		;2fdc   ; al VDP
	ld a,h			;2fde
	or 040h		;2fdf
	out (099h),a		;2fe1   ; al VDP
	ld a,l			;2fe3
	add a,008h		;2fe4
	ld l,a			;2fe6
	out (c),e		;2fe7   ; la casilla 24
	inc hl			;2fe9
	dec hl			;2fea
	ld a,l			;2feb   ; el sitio de la siguiente
	out (099h),a		;2fec   ; al VDP
	ld a,h			;2fee
	or 040h		;2fef
	out (099h),a		;2ff1   ; al VDP
	ld a,l			;2ff3
	add a,008h		;2ff4
	ld l,a			;2ff6
	out (c),e		;2ff7   ; la casilla 25
	inc hl			;2ff9
	dec hl			;2ffa
	ld a,l			;2ffb   ; el sitio de la siguiente
	out (099h),a		;2ffc   ; al VDP
	ld a,h			;2ffe
	or 040h		;2fff
	out (099h),a		;3001   ; al VDP
	ld a,l			;3003
	add a,008h		;3004
	ld l,a			;3006
	out (c),e		;3007   ; la casilla 26
	inc hl			;3009
	dec hl			;300a
	ld a,l			;300b   ; el sitio de la siguiente
	out (099h),a		;300c   ; al VDP
	ld a,h			;300e
	or 040h		;300f
	out (099h),a		;3011   ; al VDP
	ld a,l			;3013
	add a,008h		;3014
	ld l,a			;3016
	out (c),e		;3017   ; la casilla 27
	inc hl			;3019
	dec hl			;301a
	ld a,l			;301b   ; el sitio de la siguiente
	out (099h),a		;301c   ; al VDP
	ld a,h			;301e
	or 040h		;301f
	out (099h),a		;3021   ; al VDP
	ld a,l			;3023
	add a,008h		;3024
	ld l,a			;3026
	out (c),e		;3027   ; la casilla 28
	inc hl			;3029
	dec hl			;302a
	ld a,l			;302b   ; el sitio de la siguiente
	out (099h),a		;302c   ; al VDP
	ld a,h			;302e
	or 040h		;302f
	out (099h),a		;3031   ; al VDP
	ld a,l			;3033
	add a,008h		;3034
	ld l,a			;3036
	out (c),e		;3037   ; la casilla 29
	inc hl			;3039
	dec hl			;303a
	pop hl			;303b
	ret			;303c
mandos:		; El volante, el gas, el freno y el cambio
	call topes_de_velocidad		;303d   ; las velocidades maximas de esta cuesta
	xor a			;3040
	ld (08f24h),a		;3041   ; guarda se esta girando el volante
	call lee_mando		;3044   ; los mandos
	ld c,a			;3047
	rr c		;3048   ; bit 0: el cambio
	call c,mueve_palanca		;304a   ; si toca: la palanca del cambio va al otro lado
	ld a,(08f25h)		;304d   ; dando vueltas no se conduce
	or a			;3050
	jr nz,mandos_3		;3051
	ld a,(08f2eh)		;3053   ; volviendo a la pista, tampoco
	or a			;3056
	ret nz			;3057
	rr c		;3058   ; bit 1: el gas
	call c,acelera		;305a   ; si toca: mas velocidad
	rr c		;305d   ; bit 2: el freno
	call c,frena		;305f   ; si toca: de 8 en 8
	rr c		;3062   ; bit 3: a la derecha
	call c,volante_derecha		;3064   ; si toca: cada vez cuesta menos
	rr c		;3067   ; bit 4: a la izquierda
	call c,volante_izquierda		;3069   ; si toca: lo mismo al otro lado
	call roce		;306c   ; el roce
	ld a,(08f24h)		;306f   ; se esta girando?
	or a			;3072
	jr nz,mandos_3		;3073   ; si
	ld l,000h		;3075
	ld a,(08f4dh)		;3077   ; el volante vuelve solo
	or a			;307a
	jp p,mandos_1		;307b
	inc a			;307e
	jr mandos_2		;307f
mandos_1:
	dec a			;3081
	jp p,mandos_2		;3082
	xor a			;3085
mandos_2:
	ld h,a			;3086
	ld (08f4ch),hl		;3087   ; guarda el volante, con su fraccion
mandos_3:
	call avanza		;308a   ; suma la velocidad
	ret			;308d
volante_derecha:		; Cada vez cuesta menos: 4 desde la izquierda, 2 en la derecha
	ld a,0ffh		;308e
	ld (08f24h),a		;3090   ; guarda se esta girando el volante
	ld hl,(08f4ch)		;3093   ; el volante, con su fraccion
	ld a,h			;3096
	add a,00bh		;3097
	cp 018h		;3099
	jr c,volante_derecha_1		;309b
	ld hl,0f400h		;309d
	ld (08f4ch),hl		;30a0   ; guarda el volante, con su fraccion
	ret			;30a3
volante_derecha_1:
	ld a,h			;30a4   ; hacia que lado esta
	or a			;30a5
	ld de,0fe00h		;30a6
	jp m,volante_derecha_2		;30a9
	ld de,0fc00h		;30ac
volante_derecha_2:
	add hl,de			;30af
	ld (08f4ch),hl		;30b0   ; guarda el volante, con su fraccion
	ret			;30b3
volante_izquierda:		; Lo mismo al otro lado
	ld a,0ffh		;30b4
	ld (08f24h),a		;30b6   ; guarda se esta girando el volante
	ld hl,(08f4ch)		;30b9   ; el volante, con su fraccion
	ld a,h			;30bc
	add a,00ch		;30bd
	cp 018h		;30bf
	jr c,volante_izquierda_1		;30c1
	ld hl,00c00h		;30c3
	ld (08f4ch),hl		;30c6   ; guarda el volante, con su fraccion
	ret			;30c9
volante_izquierda_1:
	ld a,h			;30ca
	or a			;30cb
	ld de,00200h		;30cc
	jp p,volante_izquierda_2		;30cf
	ld de,00400h		;30d2
volante_izquierda_2:
	add hl,de			;30d5
	ld (08f4ch),hl		;30d6   ; guarda el volante, con su fraccion
	ret			;30d9
acelera:		; Mas velocidad, si la marcha da para mas
	ld a,(08f4bh)		;30da   ; en la hierba...
	or a			;30dd
	jr z,acelera_1		;30de
	ld a,(0e8ebh)		;30e0   ; la velocidad
	cp 044h		;30e3   ; ...no pasa de 68
	ret nc			;30e5
acelera_1:
	ld a,(08f3dh)		;30e6   ; en la larga?
	or a			;30e9
	jr nz,acelera_2		;30ea
	ld a,(0e8ebh)		;30ec   ; la velocidad
	ld hl,08f46h		;30ef   ; hasta el tope de la corta
	cp (hl)			;30f2
	jr c,acelera_3		;30f3
	ret			;30f5
acelera_2:
	ld a,(0e8ebh)		;30f6   ; la velocidad
	ld hl,08f47h		;30f9   ; hasta el tope de la larga
	cp (hl)			;30fc
	ret nc			;30fd
	ld a,(0e8ebh)		;30fe   ; la velocidad
	cp 044h		;3101   ; por debajo de 68 la larga tira poco
	jr nc,acelera_3		;3103
	ld a,(0e8ebh)		;3105   ; la velocidad
	add a,002h		;3108   ; de 2 en 2
	ld (0e8ebh),a		;310a   ; guarda la velocidad
	ret			;310d
acelera_3:
	ld a,(0e8ebh)		;310e   ; de 6 en 6
	add a,006h		;3111
	jr nc,acelera_4		;3113
	ld a,(08f47h)		;3115   ; la velocidad maxima en marcha larga
	jr acelera_5		;3118
acelera_4:
	ld hl,08f47h		;311a   ; la velocidad maxima en marcha larga
	cp (hl)			;311d
	jr c,acelera_5		;311e
	ld a,(hl)			;3120
acelera_5:
	ld (0e8ebh),a		;3121   ; guarda la velocidad
	ret			;3124
frena:		; De 8 en 8
	ld a,(0e8ebh)		;3125   ; la velocidad
	sub 008h		;3128
	jr nc,frena_1		;312a
	xor a			;312c
frena_1:
	ld (0e8ebh),a		;312d   ; guarda la velocidad
	ret			;3130
avanza:		; Suma la velocidad, y si cambia de tramo prepara el que asoma
	ld a,(0e8ebh)		;3131   ; la velocidad
	ld hl,0e8e5h		;3134   ; la fraccion
	add a,(hl)			;3137
	ld (hl),a			;3138
	ld a,000h		;3139
	adc a,a			;313b   ; 256 son un tramo
	ld (0e8e8h),a		;313c   ; guarda 1 si acaba de entrar en otro tramo
	ret z			;313f
mete_tramo:		; Un tramo nuevo, 31 por delante del coche
	ld hl,0e8e6h		;3140   ; en que tramo va el coche
	ld a,(hl)			;3143
	inc a			;3144   ; un tramo mas
	ld (hl),a			;3145
	add a,01fh		;3146   ; la pista, 256 tramos que se reutilizan
	ld l,a			;3148
	ld h,0edh		;3149
	ld a,(0e8e9h)		;314b   ; lo que queda de esta curva
	sub 010h		;314e   ; queda curva?
	jr nc,lee_curva_3		;3150
	ld de,(0e8f9h)		;3152   ; por donde van las curvas
lee_curva:		; El byte siguiente de las curvas
	inc de			;3156
	ld a,(de)			;3157
	or a			;3158   ; 0: se ha acabado la vuelta
	jr nz,lee_curva_1		;3159
	push hl			;315b
	ld hl,08f3fh		;315c   ; una vuelta mas
	inc (hl)			;315f
	xor a			;3160
	ld (08f4ah),a		;3161   ; las casillas, a cero
	call cierra_vuelta		;3164   ; suma el tiempo de la vuelta al total
	pop hl			;3167
	ld de,05fe5h		;3168   ; desde el principio
	ld a,(de)			;316b
lee_curva_1:
	cp 0ffh		;316c   ; 0xFF: una casilla mas del mapa
	jr nz,lee_curva_2		;316e
	push hl			;3170
	ld hl,08f4ah		;3171   ; casillas del mapa en esta vuelta
	inc (hl)			;3174
	pop hl			;3175
	jr lee_curva		;3176   ; el byte siguiente de las curvas
lee_curva_2:
	ld (0e8f9h),de		;3178   ; guarda por donde van las curvas
lee_curva_3:
	ld (0e8e9h),a		;317c   ; lo que queda
	and 00fh		;317f   ; los 4 bits bajos
	rra			;3181   ; bit 0: hacia que lado
	jr c,lee_curva_4		;3182
	neg		;3184
lee_curva_4:
	add a,a			;3186   ; el doble
	ld (hl),a			;3187
	ld a,l			;3188   ; las cuestas, 32 bytes mas alla
	add a,020h		;3189
	ld l,a			;318b
	ld a,(0e8eah)		;318c   ; lo que queda de esta cuesta
	sub 010h		;318f
	jr nc,lee_curva_6		;3191
	ld de,(0e8fbh)		;3193   ; por donde van las cuestas
	inc de			;3197
	ld a,(de)			;3198
	or a			;3199   ; 0: desde el principio
	jr nz,lee_curva_5		;319a
	ld de,060beh		;319c   ; las cuestas
	ld a,(de)			;319f
lee_curva_5:
	ld (0e8fbh),de		;31a0   ; guarda por donde van las cuestas
lee_curva_6:
	ld (0e8eah),a		;31a4   ; guarda lo que queda de esta cuesta
	and 00fh		;31a7
	sub 008h		;31a9   ; 8 es llano: con menos la pista sube, con mas baja
	ld (hl),a			;31ab
	ld a,l			;31ac   ; los objetos, 32 mas alla
	add a,020h		;31ad
	ld l,a			;31af
	and 001h		;31b0   ; uno de cada dos tramos
	jr z,lee_curva_7		;31b2
	ld (hl),000h		;31b4
	ld a,l			;31b6
	add a,020h		;31b7
	ld l,a			;31b9
	ld (hl),000h		;31ba
	ret			;31bc
lee_curva_7:
	ld a,(08f3ah)		;31bd   ; los de la derecha
	sub 010h		;31c0
	jr nc,lee_curva_9		;31c2
	ld de,(08f37h)		;31c4   ; por donde van los objetos de la derecha
	inc de			;31c8
	ld a,(de)			;31c9
	or a			;31ca
	jr nz,lee_curva_8		;31cb
	ld de,061b7h		;31cd   ; lo que hay a la derecha
	ld a,(de)			;31d0
lee_curva_8:
	ld (08f37h),de		;31d1   ; guarda por donde van los objetos de la derecha
lee_curva_9:
	ld (08f3ah),a		;31d5   ; guarda lo que queda del objeto de la derecha
	and 00fh		;31d8
	ld (hl),a			;31da   ; y los de la izquierda
	ld a,l			;31db
	add a,020h		;31dc
	ld l,a			;31de
	ld a,(08f39h)		;31df   ; lo que queda del objeto de la izquierda
	sub 010h		;31e2
	jr nc,lee_curva_11		;31e4
	ld de,(08f35h)		;31e6   ; por donde van los objetos de la izquierda
	inc de			;31ea
	ld a,(de)			;31eb
	or a			;31ec
	jr nz,lee_curva_10		;31ed
	ld de,06144h		;31ef   ; lo que hay a la izquierda
	ld a,(de)			;31f2
lee_curva_10:
	ld (08f35h),de		;31f3   ; guarda por donde van los objetos de la izquierda
lee_curva_11:
	ld (08f39h),a		;31f7   ; guarda lo que queda del objeto de la izquierda
	and 00fh		;31fa
	ld (hl),a			;31fc
	ret			;31fd
pinta_pista:		; Linea a linea, de abajo arriba: hierba, arcen y asfalto
	ld ix,0e841h		;31fe   ; la linea de cada tramo
	ld hl,0eeffh		;3202   ; el borde izquierdo de la ultima linea
	ld e,020h		;3205   ; el arcen va a franjas: 0 o 32
	exx			;3207   ; los otros registros
	ld de,0ffe0h		;3208   ; la ultima linea de la imagen
	ld h,0e8h		;320b   ; los arcenes, sus mascaras
	ld c,055h		;320d   ; una trama de puntos
	ld a,(0e8e6h)		;320f   ; en que tramo va el coche
	rra			;3212   ; los tramos pares e impares se distinguen
	jr nc,pinta_pista_1		;3213
	ld c,000h		;3215   ; liso
	exx			;3217   ; los otros registros
	ld e,000h		;3218
	exx			;321a   ; los otros registros
pinta_pista_1:
	ld a,060h		;321b   ; cuantas lineas tiene el tramo
	sub (ix+000h)		;321d   ; la linea del suelo en esta distancia
	ld b,a			;3220
pinta_pista_2:
	exx			;3221   ; los otros registros
	ld a,(hl)			;3222   ; el byte alto del borde
	dec l			;3223
	ld c,(hl)			;3224
	or a			;3225   ; a la izquierda de la pantalla?
	jr z,pinta_pista_7		;3226
	jp p,pinta_pista_6		;3228
	inc h			;322b   ; el borde derecho
	ld b,(hl)			;322c
	inc l			;322d
	ld a,(hl)			;322e
	or a			;322f
	jr z,pinta_pista_4		;3230
	jp m,pinta_pista_5		;3232
pinta_pista_3:
	dec l			;3235
	dec l			;3236
	dec h			;3237
	ld a,c			;3238
	and 007h		;3239
	add a,a			;323b
	add a,a			;323c
	add a,e			;323d
	exx			;323e   ; los otros registros
	ld l,a			;323f
	exx			;3240   ; los otros registros
	ld a,c			;3241
	and 0f8h		;3242
	rrca			;3244
	rrca			;3245
	ld c,a			;3246
	ld (linea_de_pista_5+1),a		;3247   ; guarda el salto de la escalera de la derecha
	ld a,03eh		;324a
	sub c			;324c
	ld (linea_de_pista_1+1),a		;324d   ; guarda el salto de la escalera de la izquierda
	ld a,04ch		;3250
	ld (linea_de_pista_3+1),a		;3252   ; guarda el salto de la escalera de en medio
	jp linea_de_pista		;3255   ; una linea
pinta_pista_4:
	dec l			;3258
	dec l			;3259
	dec h			;325a
	ld a,b			;325b
	and 007h		;325c
	add a,a			;325e
	add a,a			;325f
	add a,e			;3260
	inc a			;3261
	ld (03359h),a		;3262   ; guarda el byte bajo de la mascara de la derecha
	ld a,b			;3265
	and 0f8h		;3266
	rrca			;3268
	rrca			;3269
	ld b,a			;326a
	ld a,03dh		;326b
	sub b			;326d
	ld (linea_de_pista_3+1),a		;326e   ; guarda el salto de la escalera de en medio
	ld a,045h		;3271
	ld (linea_de_pista_1+1),a		;3273   ; guarda el salto de la escalera de la izquierda
	jr pinta_pista_8		;3276
pinta_pista_5:
	dec h			;3278
	dec l			;3279
pinta_pista_6:
	dec l			;327a
	ld a,046h		;327b
	ld (linea_de_pista_1+1),a		;327d   ; guarda el salto de la escalera de la izquierda
	ld a,04ch		;3280
	ld (linea_de_pista_3+1),a		;3282   ; guarda el salto de la escalera de en medio
	xor a			;3285
	ld (linea_de_pista_5+1),a		;3286   ; guarda el salto de la escalera de la derecha
	jr linea_de_pista		;3289   ; una linea
pinta_pista_7:
	inc h			;328b
	ld b,(hl)			;328c
	inc l			;328d
	bit 0,(hl)		;328e
	jr nz,pinta_pista_3		;3290
	ld a,b			;3292
	cp 0f8h		;3293
	jr nc,pinta_pista_3		;3295
	dec l			;3297
	dec l			;3298
	dec h			;3299
	and 007h		;329a
	add a,a			;329c
	add a,a			;329d
	add a,e			;329e
	inc a			;329f
	ld (03359h),a		;32a0   ; guarda el byte bajo de la mascara de la derecha
	ld a,c			;32a3
	and 007h		;32a4
	add a,a			;32a6
	add a,a			;32a7
	add a,e			;32a8
	exx			;32a9   ; los otros registros
	ld l,a			;32aa
	exx			;32ab   ; los otros registros
	ld a,b			;32ac
	and 0f8h		;32ad
	rrca			;32af
	rrca			;32b0
	ld b,a			;32b1
	ld a,c			;32b2
	and 0f8h		;32b3
	rrca			;32b5
	rrca			;32b6
	ld c,a			;32b7
	ld a,03eh		;32b8
	sub c			;32ba
	ld (linea_de_pista_1+1),a		;32bb   ; guarda el salto de la escalera de la izquierda
	ld a,040h		;32be
	sub b			;32c0
	add a,c			;32c1
	ld (linea_de_pista_3+1),a		;32c2   ; guarda el salto de la escalera de en medio
pinta_pista_8:
	ld a,b			;32c5
	add a,002h		;32c6
	ld (linea_de_pista_5+1),a		;32c8   ; guarda el salto de la escalera de la derecha
linea_de_pista:		; Una linea: hierba, arcen, asfalto, arcen y hierba
	exx			;32cb   ; los otros registros
	push de			;32cc
	rrc c		;32cd   ; la trama cambia de linea a linea
	ld a,c			;32cf
linea_de_pista_1:
	jr linea_de_pista_1		;32d0   ; tantos bytes de hierba como toquen
linea_de_pista_2:
	inc e			;32d2
	ld (de),a			;32d3   ; hierba, byte 1
	inc e			;32d4
	ld (de),a			;32d5   ; hierba, byte 2
	inc e			;32d6
	ld (de),a			;32d7   ; hierba, byte 3
	inc e			;32d8
	ld (de),a			;32d9   ; hierba, byte 4
	inc e			;32da
	ld (de),a			;32db   ; hierba, byte 5
	inc e			;32dc
	ld (de),a			;32dd   ; hierba, byte 6
	inc e			;32de
	ld (de),a			;32df   ; hierba, byte 7
	inc e			;32e0
	ld (de),a			;32e1   ; hierba, byte 8
	inc e			;32e2
	ld (de),a			;32e3   ; hierba, byte 9
	inc e			;32e4
	ld (de),a			;32e5   ; hierba, byte 10
	inc e			;32e6
	ld (de),a			;32e7   ; hierba, byte 11
	inc e			;32e8
	ld (de),a			;32e9   ; hierba, byte 12
	inc e			;32ea
	ld (de),a			;32eb   ; hierba, byte 13
	inc e			;32ec
	ld (de),a			;32ed   ; hierba, byte 14
	inc e			;32ee
	ld (de),a			;32ef   ; hierba, byte 15
	inc e			;32f0
	ld (de),a			;32f1   ; hierba, byte 16
	inc e			;32f2
	ld (de),a			;32f3   ; hierba, byte 17
	inc e			;32f4
	ld (de),a			;32f5   ; hierba, byte 18
	inc e			;32f6
	ld (de),a			;32f7   ; hierba, byte 19
	inc e			;32f8
	ld (de),a			;32f9   ; hierba, byte 20
	inc e			;32fa
	ld (de),a			;32fb   ; hierba, byte 21
	inc e			;32fc
	ld (de),a			;32fd   ; hierba, byte 22
	inc e			;32fe
	ld (de),a			;32ff   ; hierba, byte 23
	inc e			;3300
	ld (de),a			;3301   ; hierba, byte 24
	inc e			;3302
	ld (de),a			;3303   ; hierba, byte 25
	inc e			;3304
	ld (de),a			;3305   ; hierba, byte 26
	inc e			;3306
	ld (de),a			;3307   ; hierba, byte 27
	inc e			;3308
	ld (de),a			;3309   ; hierba, byte 28
	inc e			;330a
	ld (de),a			;330b   ; hierba, byte 29
	inc e			;330c
	ld (de),a			;330d   ; hierba, byte 30
	inc e			;330e
	and (hl)			;330f   ; el arcen
	inc l			;3310
	or (hl)			;3311
	inc l			;3312
	ld (de),a			;3313
	inc e			;3314
	ld a,(hl)			;3315
	ld (de),a			;3316
	xor a			;3317
linea_de_pista_3:
	jr linea_de_pista_3		;3318   ; el asfalto, vacio
linea_de_pista_4:
	inc e			;331a
	ld (de),a			;331b   ; asfalto, byte 1
	inc e			;331c
	ld (de),a			;331d   ; asfalto, byte 2
	inc e			;331e
	ld (de),a			;331f   ; asfalto, byte 3
	inc e			;3320
	ld (de),a			;3321   ; asfalto, byte 4
	inc e			;3322
	ld (de),a			;3323   ; asfalto, byte 5
	inc e			;3324
	ld (de),a			;3325   ; asfalto, byte 6
	inc e			;3326
	ld (de),a			;3327   ; asfalto, byte 7
	inc e			;3328
	ld (de),a			;3329   ; asfalto, byte 8
	inc e			;332a
	ld (de),a			;332b   ; asfalto, byte 9
	inc e			;332c
	ld (de),a			;332d   ; asfalto, byte 10
	inc e			;332e
	ld (de),a			;332f   ; asfalto, byte 11
	inc e			;3330
	ld (de),a			;3331   ; asfalto, byte 12
	inc e			;3332
	ld (de),a			;3333   ; asfalto, byte 13
	inc e			;3334
	ld (de),a			;3335   ; asfalto, byte 14
	inc e			;3336
	ld (de),a			;3337   ; asfalto, byte 15
	inc e			;3338
	ld (de),a			;3339   ; asfalto, byte 16
	inc e			;333a
	ld (de),a			;333b   ; asfalto, byte 17
	inc e			;333c
	ld (de),a			;333d   ; asfalto, byte 18
	inc e			;333e
	ld (de),a			;333f   ; asfalto, byte 19
	inc e			;3340
	ld (de),a			;3341   ; asfalto, byte 20
	inc e			;3342
	ld (de),a			;3343   ; asfalto, byte 21
	inc e			;3344
	ld (de),a			;3345   ; asfalto, byte 22
	inc e			;3346
	ld (de),a			;3347   ; asfalto, byte 23
	inc e			;3348
	ld (de),a			;3349   ; asfalto, byte 24
	inc e			;334a
	ld (de),a			;334b   ; asfalto, byte 25
	inc e			;334c
	ld (de),a			;334d   ; asfalto, byte 26
	inc e			;334e
	ld (de),a			;334f   ; asfalto, byte 27
	inc e			;3350
	ld (de),a			;3351   ; asfalto, byte 28
	inc e			;3352
	ld (de),a			;3353   ; asfalto, byte 29
	inc e			;3354
	ld (de),a			;3355   ; asfalto, byte 30
	inc e			;3356
	ld (de),a			;3357
	ld l,000h		;3358   ; el otro arcen
	ld a,(de)			;335a
	or (hl)			;335b
	ld (de),a			;335c
	inc e			;335d
	inc l			;335e
	inc l			;335f
	ld a,c			;3360
	and (hl)			;3361
	dec l			;3362
	or (hl)			;3363
	ld (de),a			;3364
	ld a,c			;3365
linea_de_pista_5:
	jr linea_de_pista_5		;3366   ; y la hierba de la derecha

; ----------------------------------------------------------------------
; DATOS inc_saltado: Un inc e que el salto de delante se salta siempre
;   0x3368..0x3369  (1 bytes)
DATA_inc_saltado:
	defb 01ch	; 3368

; ======================================================================
; CODIGO 0x3369..0x3862  (1273 bytes)
; ======================================================================


linea_de_pista_6:
	ld (de),a			;3369   ; hierba, byte 1
	inc e			;336a
	ld (de),a			;336b   ; hierba, byte 2
	inc e			;336c
	ld (de),a			;336d   ; hierba, byte 3
	inc e			;336e
	ld (de),a			;336f   ; hierba, byte 4
	inc e			;3370
	ld (de),a			;3371   ; hierba, byte 5
	inc e			;3372
	ld (de),a			;3373   ; hierba, byte 6
	inc e			;3374
	ld (de),a			;3375   ; hierba, byte 7
	inc e			;3376
	ld (de),a			;3377   ; hierba, byte 8
	inc e			;3378
	ld (de),a			;3379   ; hierba, byte 9
	inc e			;337a
	ld (de),a			;337b   ; hierba, byte 10
	inc e			;337c
	ld (de),a			;337d   ; hierba, byte 11
	inc e			;337e
	ld (de),a			;337f   ; hierba, byte 12
	inc e			;3380
	ld (de),a			;3381   ; hierba, byte 13
	inc e			;3382
	ld (de),a			;3383   ; hierba, byte 14
	inc e			;3384
	ld (de),a			;3385   ; hierba, byte 15
	inc e			;3386
	ld (de),a			;3387   ; hierba, byte 16
	inc e			;3388
	ld (de),a			;3389   ; hierba, byte 17
	inc e			;338a
	ld (de),a			;338b   ; hierba, byte 18
	inc e			;338c
	ld (de),a			;338d   ; hierba, byte 19
	inc e			;338e
	ld (de),a			;338f   ; hierba, byte 20
	inc e			;3390
	ld (de),a			;3391   ; hierba, byte 21
	inc e			;3392
	ld (de),a			;3393   ; hierba, byte 22
	inc e			;3394
	ld (de),a			;3395   ; hierba, byte 23
	inc e			;3396
	ld (de),a			;3397   ; hierba, byte 24
	inc e			;3398
	ld (de),a			;3399   ; hierba, byte 25
	inc e			;339a
	ld (de),a			;339b   ; hierba, byte 26
	inc e			;339c
	ld (de),a			;339d   ; hierba, byte 27
	inc e			;339e
	ld (de),a			;339f   ; hierba, byte 28
	inc e			;33a0
	ld (de),a			;33a1   ; hierba, byte 29
	inc e			;33a2
	ld (de),a			;33a3   ; hierba, byte 30
	nop			;33a4
	nop			;33a5
	nop			;33a6
	nop			;33a7
	djnz linea_de_encima		;33a8   ; el tramo siguiente
	exx			;33aa   ; los otros registros
	ld a,e			;33ab
	xor 020h		;33ac   ; el arcen va a franjas
	ld e,a			;33ae
	exx			;33af   ; los otros registros
	ld a,c			;33b0
	rrca			;33b1
	jr nc,linea_de_pista_7		;33b2
	rrca			;33b4
linea_de_pista_7:
	xor 055h		;33b5
	ld c,a			;33b7
linea_de_pista_8:
	ld a,(ix+000h)		;33b8   ; los tramos tapados por la cuesta no se pintan
	inc ix		;33bb
	sub (ix+000h)		;33bd   ; la linea del suelo en esta distancia
	jr z,linea_de_pista_8		;33c0
	jp p,linea_de_pista_10		;33c2
linea_de_pista_9:
	ld d,a			;33c5
	ld a,(ix+000h)		;33c6   ; la linea del suelo en esta distancia
	inc ix		;33c9
	sub (ix+000h)		;33cb   ; la linea del suelo en esta distancia
	cp 050h		;33ce
	jr nc,borra_cielo		;33d0   ; no: lo que queda por encima del horizonte
	add a,d			;33d2
	jr z,linea_de_pista_9		;33d3
	jp m,linea_de_pista_9		;33d5
	ld b,a			;33d8
	ld a,d			;33d9
	add a,a			;33da
	exx			;33db   ; los otros registros
	add a,l			;33dc
	ld l,a			;33dd
	exx			;33de   ; los otros registros
	jr linea_de_encima		;33df   ; DE
linea_de_pista_10:
	ld b,a			;33e1
	cp 050h		;33e2
	jr c,linea_de_encima		;33e4   ; si: DE
borra_cielo:		; Lo que queda por encima del horizonte, a cero con la pila
	pop hl			;33e6
	ld a,l			;33e7
	add a,01fh		;33e8
	ld l,a			;33ea
	ld (03400h),sp		;33eb   ; guarda la pila, que hace de puntero
	ld de,00000h		;33ef
	ld c,00fh		;33f2
borra_cielo_1:
	ld a,h			;33f4   ; la linea de encima
	dec h			;33f5
	and c			;33f6   ; era la primera de su grupo de 16?
	jr nz,borra_cielo_3		;33f7   ; no
	ld a,l			;33f9   ; el grupo de encima
	sub 020h		;33fa
	ld l,a			;33fc
	jr nc,borra_cielo_2		;33fd   ; queda
	ld sp,00000h		;33ff   ; no quedan: devuelve la pila
	ret			;3402
borra_cielo_2:
	ld a,h			;3403
	add a,010h		;3404
	ld h,a			;3406
borra_cielo_3:
	ld sp,hl			;3407   ; la pila, al final de la linea
	push de			;3408   ; dos ceros de cada vez
	push de			;3409
	push de			;340a
	push de			;340b
	push de			;340c
	push de			;340d
	push de			;340e
	push de			;340f
	push de			;3410
	push de			;3411
	push de			;3412
	push de			;3413
	push de			;3414
	push de			;3415
	push de			;3416   ; 30 bytes; los dos primeros de la fila no se tocan
	jp borra_cielo_1		;3417
linea_de_encima:		; DE, una linea mas arriba en 0xF000
	pop de			;341a   ; el sitio de esta linea
	ld a,d			;341b
	dec d			;341c   ; la de encima
	and 00fh		;341d   ; era la primera de su grupo de 16?
	jp nz,pinta_pista_2		;341f
	ld a,e			;3422
	sub 020h		;3423   ; el grupo de encima
	ld e,a			;3425
	jp c,pinta_pista_2		;3426
	ld a,d			;3429
	add a,010h		;342a   ; y a su ultima linea
	ld d,a			;342c
	jp pinta_pista_2		;342d
calcula_bordes:		; La curva vista en perspectiva
	ld hl,(0e8e6h)		;3430   ; el tramo del coche
	ld c,(hl)			;3433   ; su curva
	ld a,(0e8e5h)		;3434   ; la fraccion
	and 0e0h		;3437
	defb 0fdh,06fh	;ld iyl,a		;3439   ; el factor de perspectiva, segun la fraccion
	defb 0fdh,026h,0ebh	;ld iyh,0ebh		;343b
	call curva_a_medias		;343e   ; la parte de curva que ya se ha pasado
	neg		;3441
	add a,080h		;3443
	and 0feh		;3445
	defb 0ddh,06fh	;ld ixl,a		;3447   ; el rumbo de salida, en la tabla
	defb 0ddh,026h,0e9h	;ld ixh,0e9h		;3449
	ld de,0e860h		;344c   ; el centro de la carretera en cada distancia
	ld b,016h		;344f   ; 22 distancias
	exx			;3451   ; los otros registros
	ld de,(0e8edh)		;3452   ; el sitio a lo ancho
	push de			;3456
	exx			;3457   ; los otros registros
un_borde:		; Lo que se va a un lado cada tramo
	ld a,(hl)			;3458   ; la curva del tramo
	inc l			;3459
	exx			;345a   ; los otros registros
	defb 0ddh,085h	;add a,ixl		;345b   ; se suma al rumbo
	defb 0ddh,06fh	;ld ixl,a		;345d
	ld hl,00000h		;345f
	ld a,(ix+000h)		;3462   ; el rumbo
	sub e			;3465   ; menos el sitio del coche
	ld c,a			;3466
	ld a,(ix+001h)		;3467   ; el rumbo, byte alto
	sbc a,d			;346a
	ld b,a			;346b
	ld a,(iy+000h)		;346c   ; por el factor de esta distancia
	defb 0fdh,02ch	;inc iyl		;346f
	add a,a			;3471   ; multiplica bit a bit
	jr nc,un_borde_1		;3472
	ld h,b			;3474
	ld l,c			;3475
	add hl,hl			;3476
un_borde_1:
	add a,a			;3477
	jr nc,un_borde_2		;3478
	add hl,bc			;347a
un_borde_2:
	add hl,hl			;347b
	add a,a			;347c
	jr nc,un_borde_3		;347d
	add hl,bc			;347f
un_borde_3:
	add hl,hl			;3480
	add a,a			;3481
	jr nc,un_borde_4		;3482
	add hl,bc			;3484
un_borde_4:
	add hl,hl			;3485
	add a,a			;3486
	jr nc,un_borde_5		;3487
	add hl,bc			;3489
un_borde_5:
	add hl,hl			;348a
	add a,a			;348b
	jr nc,un_borde_6		;348c
	add hl,bc			;348e
un_borde_6:
	ld a,h			;348f   ; la parte alta del producto
	rl l		;3490   ; redondea
	ld h,000h		;3492
	adc a,a			;3494
	jr nc,un_borde_7		;3495   ; hay que mirar el signo
	dec h			;3497   ; negativo
un_borde_7:
	rra			;3498   ; y con su signo
	ld l,a			;3499
	add hl,de			;349a
	ex de,hl			;349b
	exx			;349c   ; los otros registros
	ld (de),a			;349d
	inc e			;349e
	djnz un_borde		;349f
	pop de			;34a1
	ld b,000h		;34a2
	exx			;34a4   ; los otros registros
	ld hl,0f000h		;34a5   ; el borde derecho, linea a linea
	ld ix,0e8bbh		;34a8   ; el borde derecho en cada distancia
	call traza_borde		;34ac   ; el borde en cada linea
	ld a,(0e8e5h)		;34af   ; lo que se cierra la carretera hacia el fondo
	and 0e0h		;34b2
	ld l,a			;34b4
	ld h,0eah		;34b5
	ld de,0e860h		;34b7   ; el centro de la carretera en cada distancia
	ld b,016h		;34ba
un_borde_8:
	ld a,(de)			;34bc   ; se suma tramo a tramo
	add a,(hl)			;34bd
	ld (de),a			;34be
	inc l			;34bf
	inc e			;34c0
	djnz un_borde_8		;34c1
	ld a,(0e8edh)		;34c3   ; y con el coche visto desde el otro borde
	sub 0e8h		;34c6
	ld e,a			;34c8
	ld a,(0e8eeh)		;34c9   ; el sitio a lo ancho, byte alto
	sbc a,000h		;34cc
	ld d,a			;34ce
	ld b,000h		;34cf
	exx			;34d1   ; los otros registros
	ld hl,0ef00h		;34d2
	ld ix,0e891h		;34d5   ; el borde izquierdo en cada distancia
traza_borde:		; El borde en cada linea, metido en la pila
	ld iy,0e840h		;34d9   ; las lineas de cada tramo
	ld b,015h		;34dd   ; 21 tramos
	ld (traza_borde_6+1),sp		;34df   ; guarda la pila, que hace de puntero
	ld sp,hl			;34e3   ; la pila escribe la tabla de abajo arriba
	dec h			;34e4
	ex de,hl			;34e5
traza_borde_1:
	ld hl,0fffeh		;34e6   ; donde va esto, para saber de que tramo es cada linea
	add hl,sp			;34e9
	ld a,l			;34ea
	ld (de),a			;34eb
	inc e			;34ec
	exx			;34ed   ; los otros registros
	ld a,b			;34ee
	sub 002h		;34ef
	add a,(iy+000h)		;34f1   ; la linea del suelo en esta distancia
	defb 0fdh,02ch	;inc iyl		;34f4
	sub (iy+000h)		;34f6   ; la linea del suelo en esta distancia
	jp m,traza_borde_10		;34f9
	add a,002h		;34fc
	sub b			;34fe
	ld c,a			;34ff
	ld b,a			;3500
	ld l,(iy+01fh)		;3501   ; lo que se va a un lado
	bit 7,l		;3504
	jr z,traza_borde_2		;3506
	ld a,l			;3508
	neg		;3509
	ld l,a			;350b
	ld a,b			;350c
	cp l			;350d
	ld a,01bh		;350e
	jr c,traza_borde_7		;3510
	jr traza_borde_3		;3512
traza_borde_2:
	cp l			;3514
	ld a,013h		;3515
	jr c,traza_borde_7		;3517
traza_borde_3:
	ld (l3523h),a		;3519   ; hacia un lado, o hacia el otro
	ld a,b			;351c
	rra			;351d
traza_borde_4:
	add a,l			;351e   ; el reparto de una recta: Bresenham
	cp c			;351f
	jr c,traza_borde_5		;3520
	sub c			;3522
L_3523:
	inc de			;3523
traza_borde_5:
	push de			;3524
	djnz traza_borde_4		;3525
	ld (ix+000h),e		;3527   ; guarda el borde a esta distancia
	ld (ix+001h),d		;352a   ; guarda el borde, byte alto
	defb 0ddh,02ch	;inc ixl		;352d
	defb 0ddh,02ch	;inc ixl		;352f
	exx			;3531   ; los otros registros
	djnz traza_borde_1		;3532
traza_borde_6:
	ld sp,00000h		;3534
	ret			;3537
traza_borde_7:
	ld (traza_borde_8),a		;3538   ; mas de un punto por linea
	xor a			;353b
traza_borde_8:
	inc de			;353c
	add a,c			;353d
	jr c,traza_borde_9		;353e
	cp l			;3540
	jr c,traza_borde_8		;3541
traza_borde_9:
	sub l			;3543
	push de			;3544
	djnz traza_borde_8		;3545
	ld (ix+000h),e		;3547   ; guarda el borde a esta distancia
	ld (ix+001h),d		;354a   ; guarda el borde, byte alto
	defb 0ddh,02ch	;inc ixl		;354d
	defb 0ddh,02ch	;inc ixl		;354f
	exx			;3551   ; los otros registros
	djnz traza_borde_1		;3552
	jr traza_borde_6		;3554
traza_borde_10:
	inc a			;3556   ; un tramo de una o dos lineas
	jr z,traza_borde_11		;3557
	inc a			;3559
	ld b,a			;355a
	ld a,(iy+01fh)		;355b   ; lo que se va a un lado
	ld l,a			;355e
	add a,a			;355f
	sbc a,a			;3560
	ld h,a			;3561
	add hl,de			;3562
	ex de,hl			;3563
	push de			;3564
	ld (ix+000h),e		;3565   ; guarda el borde a esta distancia
	ld (ix+001h),d		;3568   ; guarda el borde, byte alto
	defb 0ddh,02ch	;inc ixl		;356b
	defb 0ddh,02ch	;inc ixl		;356d
	exx			;356f   ; los otros registros
	dec b			;3570
	jp nz,traza_borde_1		;3571
	jr traza_borde_6		;3574
traza_borde_11:
	ld b,a			;3576
	ld a,(iy+01fh)		;3577   ; lo que se va a un lado
	ld l,a			;357a
	add a,a			;357b
	sbc a,a			;357c
	ld h,a			;357d
	add hl,de			;357e
	ex de,hl			;357f
	push de			;3580
	ld (ix+000h),e		;3581   ; guarda el borde a esta distancia
	ld (ix+001h),d		;3584   ; guarda el borde, byte alto
	defb 0ddh,02ch	;inc ixl		;3587
	defb 0ddh,02ch	;inc ixl		;3589
	exx			;358b   ; los otros registros
	dec b			;358c
	jp nz,traza_borde_1		;358d
	jr traza_borde_6		;3590
calcula_alturas:		; La linea del suelo en cada distancia, con las cuestas
	defb 0fdh,026h,0edh	;ld iyh,0edh		;3592   ; la pista
	ld a,(0e8e6h)		;3595   ; en que tramo va el coche
	add a,020h		;3598   ; 32 mas alla: las cuestas
	defb 0fdh,06fh	;ld iyl,a		;359a
	ld c,(iy+000h)		;359c   ; la cuesta del tramo
	ld a,(0e8e5h)		;359f   ; en llano, segun la fraccion
	and 0e0h		;35a2
	ld l,a			;35a4
	inc l			;35a5
	ld h,0ech		;35a6
	call curva_a_medias		;35a8   ; la parte de cuesta que ya se ha pasado
	neg		;35ab
	ld c,a			;35ad
	exx			;35ae   ; los otros registros
	ld b,015h		;35af   ; 21 distancias
	ld de,0e841h		;35b1   ; la linea del suelo en el tramo de delante
calcula_alturas_1:
	exx			;35b4   ; lo que sube, por lo cerca que esta
	ld e,(hl)			;35b5
	sla e		;35b6
	push hl			;35b8
	ld d,000h		;35b9
	ld l,d			;35bb
	ld h,l			;35bc
	ld a,c			;35bd
	add a,(iy+000h)		;35be   ; la cuesta de este tramo
	ld c,a			;35c1
	jr z,calcula_alturas_10		;35c2
	jp p,calcula_alturas_2		;35c4
	ld a,e			;35c7
	dec d			;35c8
	neg		;35c9
	ld e,a			;35cb
	ld a,c			;35cc
	neg		;35cd
calcula_alturas_2:
	add a,a			;35cf   ; los dos bits altos no hacen falta
	add a,a			;35d0
	jr nc,calcula_alturas_3		;35d1   ; multiplica bit a bit
	ld l,e			;35d3
	ld h,d			;35d4
	add hl,hl			;35d5
calcula_alturas_3:
	add a,a			;35d6
	jr nc,calcula_alturas_4		;35d7
	add hl,de			;35d9
calcula_alturas_4:
	add hl,hl			;35da
	add a,a			;35db
	jr nc,calcula_alturas_5		;35dc
	add hl,de			;35de
calcula_alturas_5:
	add hl,hl			;35df
	add a,a			;35e0
	jr nc,calcula_alturas_6		;35e1
	add hl,de			;35e3
calcula_alturas_6:
	add hl,hl			;35e4
	add a,a			;35e5
	jr nc,calcula_alturas_7		;35e6
	add hl,de			;35e8
calcula_alturas_7:
	add hl,hl			;35e9
	add a,a			;35ea
	jr nc,calcula_alturas_8		;35eb
	add hl,de			;35ed
calcula_alturas_8:
	add hl,hl			;35ee
	add a,a			;35ef
	jr nc,calcula_alturas_9		;35f0
	add hl,de			;35f2
calcula_alturas_9:
	add hl,hl			;35f3
	ld a,h			;35f4
calcula_alturas_10:
	pop hl			;35f5   ; mas la linea que tendria en llano
	add a,(hl)			;35f6
	inc l			;35f7
	exx			;35f8   ; los otros registros
	ld (de),a			;35f9
	inc e			;35fa
	defb 0fdh,02ch	;inc iyl		;35fb
	djnz calcula_alturas_1		;35fd
	ld a,0a0h		;35ff
	ld (de),a			;3601
	ld hl,0e879h		;3602   ; hasta donde tapan las cuestas de delante
	ld de,0e841h		;3605   ; la linea del suelo en el tramo de delante
	ld b,015h		;3608
	ld c,060h		;360a
calcula_alturas_11:
	ld a,(de)			;360c
	cp c			;360d
	jp p,calcula_alturas_12		;360e
	ld c,a			;3611
calcula_alturas_12:
	ld (hl),c			;3612   ; la mas alta de las que tapan
	inc l			;3613
	inc e			;3614
	djnz calcula_alturas_11		;3615   ; 21 distancias
	ld a,c			;3617   ; el horizonte
	sub (hl)			;3618   ; menos el de la imagen anterior
	ld (hl),c			;3619   ; se guarda
	inc l			;361a
	ld (hl),a			;361b   ; y la diferencia, para mover la linea de color
	ret			;361c

; ----------------------------------------------------------------------
; =====  Pintar con la pila: mascara y dibujo  =====
; ----------------------------------------------------------------------
pinta_1:		; Un dibujo de 1 byte de ancho y B lineas
	ld (03634h),sp		;361d   ; guarda la pila, que hace de puntero
	ld sp,hl			;3621
pinta_1_1:
	pop hl			;3622   ; L la mascara y H el dibujo
	ld a,(de)			;3623   ; lo que ya hay
	and l			;3624   ; abre el hueco
	or h			;3625   ; pone el dibujo
	ld (de),a			;3626
	inc d			;3627   ; la linea de debajo
	jp nz,pinta_1_2		;3628
	ld a,e			;362b   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;362c   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;362e
	ld d,0f0h		;362f
pinta_1_2:
	djnz pinta_1_1		;3631
	ld sp,00000h		;3633
no_pinta:		; Vuelve sin pintar
	exx			;3636   ; los otros registros
	ret			;3637
pinta_2:		; De 2 bytes de ancho
	ld (03656h),sp		;3638   ; guarda la pila, que hace de puntero
	ld sp,hl			;363c
pinta_2_1:
	pop hl			;363d   ; L la mascara y H el dibujo
	ld a,(de)			;363e   ; lo que ya hay
	and l			;363f   ; abre el hueco
	or h			;3640   ; pone el dibujo
	ld (de),a			;3641
	inc e			;3642
	pop hl			;3643   ; L la mascara y H el dibujo
	ld a,(de)			;3644   ; lo que ya hay
	and l			;3645   ; abre el hueco
	or h			;3646   ; pone el dibujo
	ld (de),a			;3647
	dec e			;3648
	inc d			;3649   ; la linea de debajo
	jp nz,pinta_2_2		;364a
	ld a,e			;364d   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;364e   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;3650
	ld d,0f0h		;3651
pinta_2_2:
	djnz pinta_2_1		;3653
	ld sp,00000h		;3655
	exx			;3658   ; los otros registros
	ret			;3659
pinta_3:		; De 3
	ld (0367fh),sp		;365a   ; guarda la pila, que hace de puntero
	ld sp,hl			;365e
pinta_3_1:
	pop hl			;365f   ; L la mascara y H el dibujo
	ld a,(de)			;3660   ; lo que ya hay
	and l			;3661   ; abre el hueco
	or h			;3662   ; pone el dibujo
	ld (de),a			;3663
	inc e			;3664
	pop hl			;3665   ; L la mascara y H el dibujo
	ld a,(de)			;3666   ; lo que ya hay
	and l			;3667   ; abre el hueco
	or h			;3668   ; pone el dibujo
	ld (de),a			;3669
	inc e			;366a
	pop hl			;366b   ; L la mascara y H el dibujo
	ld a,(de)			;366c   ; lo que ya hay
	and l			;366d   ; abre el hueco
	or h			;366e   ; pone el dibujo
	ld (de),a			;366f
	dec e			;3670
	dec e			;3671
	inc d			;3672   ; la linea de debajo
	jp nz,pinta_3_2		;3673
	ld a,e			;3676   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;3677   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;3679
	ld d,0f0h		;367a
pinta_3_2:
	djnz pinta_3_1		;367c
	ld sp,00000h		;367e
	exx			;3681   ; los otros registros
	ret			;3682
pinta_4:		; De 4
	ld (036afh),sp		;3683   ; guarda la pila, que hace de puntero
	ld sp,hl			;3687
pinta_4_1:
	pop hl			;3688   ; L la mascara y H el dibujo
	ld a,(de)			;3689   ; lo que ya hay
	and l			;368a   ; abre el hueco
	or h			;368b   ; pone el dibujo
	ld (de),a			;368c
	inc e			;368d
	pop hl			;368e   ; L la mascara y H el dibujo
	ld a,(de)			;368f   ; lo que ya hay
	and l			;3690   ; abre el hueco
	or h			;3691   ; pone el dibujo
	ld (de),a			;3692
	inc e			;3693
	pop hl			;3694   ; L la mascara y H el dibujo
	ld a,(de)			;3695   ; lo que ya hay
	and l			;3696   ; abre el hueco
	or h			;3697   ; pone el dibujo
	ld (de),a			;3698
	inc e			;3699
	pop hl			;369a   ; L la mascara y H el dibujo
	ld a,(de)			;369b   ; lo que ya hay
	and l			;369c   ; abre el hueco
	or h			;369d   ; pone el dibujo
	ld (de),a			;369e
	dec e			;369f
	dec e			;36a0
	dec e			;36a1
	inc d			;36a2   ; la linea de debajo
	jp nz,pinta_4_2		;36a3
	ld a,e			;36a6   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;36a7   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;36a9
	ld d,0f0h		;36aa
pinta_4_2:
	djnz pinta_4_1		;36ac
	ld sp,00000h		;36ae
	exx			;36b1   ; los otros registros
	ret			;36b2
pinta_5:		; De 5
	ld (036e6h),sp		;36b3   ; guarda la pila, que hace de puntero
	ld sp,hl			;36b7
pinta_5_1:
	pop hl			;36b8   ; L la mascara y H el dibujo
	ld a,(de)			;36b9   ; lo que ya hay
	and l			;36ba   ; abre el hueco
	or h			;36bb   ; pone el dibujo
	ld (de),a			;36bc
	inc e			;36bd
	pop hl			;36be   ; L la mascara y H el dibujo
	ld a,(de)			;36bf   ; lo que ya hay
	and l			;36c0   ; abre el hueco
	or h			;36c1   ; pone el dibujo
	ld (de),a			;36c2
	inc e			;36c3
	pop hl			;36c4   ; L la mascara y H el dibujo
	ld a,(de)			;36c5   ; lo que ya hay
	and l			;36c6   ; abre el hueco
	or h			;36c7   ; pone el dibujo
	ld (de),a			;36c8
	inc e			;36c9
	pop hl			;36ca   ; L la mascara y H el dibujo
	ld a,(de)			;36cb   ; lo que ya hay
	and l			;36cc   ; abre el hueco
	or h			;36cd   ; pone el dibujo
	ld (de),a			;36ce
	inc e			;36cf
	pop hl			;36d0   ; L la mascara y H el dibujo
	ld a,(de)			;36d1   ; lo que ya hay
	and l			;36d2   ; abre el hueco
	or h			;36d3   ; pone el dibujo
	ld (de),a			;36d4
	ld a,e			;36d5
	sub 004h		;36d6
	ld e,a			;36d8
	inc d			;36d9   ; la linea de debajo
	jp nz,pinta_5_2		;36da
	ld a,e			;36dd   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;36de   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;36e0
	ld d,0f0h		;36e1
pinta_5_2:
	djnz pinta_5_1		;36e3
	ld sp,00000h		;36e5
	exx			;36e8   ; los otros registros
	ret			;36e9
pinta_6:		; De 6
	ld (03722h),sp		;36ea   ; guarda la pila, que hace de puntero
	ld sp,hl			;36ee
pinta_6_1:
	pop hl			;36ef   ; L la mascara y H el dibujo
	ld a,(de)			;36f0   ; lo que ya hay
	and l			;36f1   ; abre el hueco
	or h			;36f2   ; pone el dibujo
	ld (de),a			;36f3
	inc e			;36f4
	pop hl			;36f5   ; L la mascara y H el dibujo
	ld a,(de)			;36f6   ; lo que ya hay
	and l			;36f7   ; abre el hueco
	or h			;36f8   ; pone el dibujo
	ld (de),a			;36f9
	inc e			;36fa
	pop hl			;36fb   ; L la mascara y H el dibujo
	ld a,(de)			;36fc   ; lo que ya hay
	and l			;36fd   ; abre el hueco
	or h			;36fe   ; pone el dibujo
	ld (de),a			;36ff
	inc e			;3700
	pop hl			;3701   ; L la mascara y H el dibujo
	ld a,(de)			;3702   ; lo que ya hay
	and l			;3703   ; abre el hueco
	or h			;3704   ; pone el dibujo
	ld (de),a			;3705
	inc e			;3706
	pop hl			;3707   ; L la mascara y H el dibujo
	ld a,(de)			;3708   ; lo que ya hay
	and l			;3709   ; abre el hueco
	or h			;370a   ; pone el dibujo
	ld (de),a			;370b
	inc e			;370c
	pop hl			;370d   ; L la mascara y H el dibujo
	ld a,(de)			;370e   ; lo que ya hay
	and l			;370f   ; abre el hueco
	or h			;3710   ; pone el dibujo
	ld (de),a			;3711
	ld a,e			;3712
	sub 005h		;3713
	ld e,a			;3715
	inc d			;3716   ; la linea de debajo
	jp nz,pinta_6_2		;3717
	add a,020h		;371a   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;371c
	ld d,0f0h		;371d
pinta_6_2:
	djnz pinta_6_1		;371f
	ld sp,00000h		;3721
	exx			;3724   ; los otros registros
	ret			;3725
pinta_6_al_reves:		; De 6, mirando al otro lado
	defb 0ddh,068h	;ld ixl,b		;3726   ; las lineas
	ld (03777h),sp		;3728   ; guarda la pila, que hace de puntero
	ld bc,00005h		;372c
	ex de,hl			;372f
	add hl,bc			;3730
	ex de,hl			;3731
	ld sp,hl			;3732
	ld h,0e6h		;3733   ; la tabla que da la vuelta a los bits
pinta_6_al_reves_1:
	pop bc			;3735   ; C la mascara y B el dibujo
	ld a,(de)			;3736   ; lo que ya hay
	ld l,c			;3737   ; la mascara...
	and (hl)			;3738   ; ...al reves
	ld l,b			;3739   ; el dibujo...
	or (hl)			;373a   ; ...al reves
	ld (de),a			;373b
	dec e			;373c
	pop bc			;373d   ; C la mascara y B el dibujo
	ld a,(de)			;373e   ; lo que ya hay
	ld l,c			;373f   ; la mascara...
	and (hl)			;3740   ; ...al reves
	ld l,b			;3741   ; el dibujo...
	or (hl)			;3742   ; ...al reves
	ld (de),a			;3743
	dec e			;3744
	pop bc			;3745   ; C la mascara y B el dibujo
	ld a,(de)			;3746   ; lo que ya hay
	ld l,c			;3747   ; la mascara...
	and (hl)			;3748   ; ...al reves
	ld l,b			;3749   ; el dibujo...
	or (hl)			;374a   ; ...al reves
	ld (de),a			;374b
	dec e			;374c
	pop bc			;374d   ; C la mascara y B el dibujo
	ld a,(de)			;374e   ; lo que ya hay
	ld l,c			;374f   ; la mascara...
	and (hl)			;3750   ; ...al reves
	ld l,b			;3751   ; el dibujo...
	or (hl)			;3752   ; ...al reves
	ld (de),a			;3753
	dec e			;3754
	pop bc			;3755   ; C la mascara y B el dibujo
	ld a,(de)			;3756   ; lo que ya hay
	ld l,c			;3757   ; la mascara...
	and (hl)			;3758   ; ...al reves
	ld l,b			;3759   ; el dibujo...
	or (hl)			;375a   ; ...al reves
	ld (de),a			;375b
	dec e			;375c
	pop bc			;375d   ; C la mascara y B el dibujo
	ld a,(de)			;375e   ; lo que ya hay
	ld l,c			;375f   ; la mascara...
	and (hl)			;3760   ; ...al reves
	ld l,b			;3761   ; el dibujo...
	or (hl)			;3762   ; ...al reves
	ld (de),a			;3763
	ld a,e			;3764
	add a,005h		;3765
	ld e,a			;3767
	inc d			;3768   ; la linea de debajo
	jp nz,pinta_6_al_reves_2		;3769
	add a,020h		;376c   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;376e
	ld d,0f0h		;376f
pinta_6_al_reves_2:
	defb 0ddh,02dh	;dec ixl		;3771
	jp nz,pinta_6_al_reves_1		;3773
	ld sp,00000h		;3776
	exx			;3779   ; los otros registros
	ret			;377a
pinta_10:		; De 10
	ld (0379dh),sp		;377b   ; guarda la pila, que hace de puntero
	ld sp,hl			;377f
	ld c,b			;3780
pinta_10_1:
	ld b,00ah		;3781
pinta_10_2:
	pop hl			;3783   ; L la mascara y H el dibujo
	ld a,(de)			;3784   ; lo que ya hay
	and l			;3785   ; abre el hueco
	or h			;3786   ; pone el dibujo
	ld (de),a			;3787
	inc e			;3788
	djnz pinta_10_2		;3789
	ld a,e			;378b
	sub 00ah		;378c
	ld e,a			;378e
	inc d			;378f   ; la linea de debajo
	jp nz,pinta_10_3		;3790
	add a,020h		;3793   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;3795
	ld d,0f0h		;3796
pinta_10_3:
	dec c			;3798
	jp nz,pinta_10_1		;3799
	ld sp,00000h		;379c
	exx			;379f   ; los otros registros
	ret			;37a0
pinta_10_al_reves:		; De 10, mirando al otro lado
	defb 0ddh,068h	;ld ixl,b		;37a1
	ld (03812h),sp		;37a3   ; guarda la pila, que hace de puntero
	ld bc,00009h		;37a7
	ex de,hl			;37aa
	add hl,bc			;37ab
	ex de,hl			;37ac
	ld sp,hl			;37ad
	ld h,0e6h		;37ae
pinta_10_al_reves_1:
	pop bc			;37b0   ; C la mascara y B el dibujo
	ld a,(de)			;37b1   ; lo que ya hay
	ld l,c			;37b2   ; la mascara...
	and (hl)			;37b3   ; ...al reves
	ld l,b			;37b4   ; el dibujo...
	or (hl)			;37b5   ; ...al reves
	ld (de),a			;37b6
	dec e			;37b7
	pop bc			;37b8   ; C la mascara y B el dibujo
	ld a,(de)			;37b9   ; lo que ya hay
	ld l,c			;37ba   ; la mascara...
	and (hl)			;37bb   ; ...al reves
	ld l,b			;37bc   ; el dibujo...
	or (hl)			;37bd   ; ...al reves
	ld (de),a			;37be
	dec e			;37bf
	pop bc			;37c0   ; C la mascara y B el dibujo
	ld a,(de)			;37c1   ; lo que ya hay
	ld l,c			;37c2   ; la mascara...
	and (hl)			;37c3   ; ...al reves
	ld l,b			;37c4   ; el dibujo...
	or (hl)			;37c5   ; ...al reves
	ld (de),a			;37c6
	dec e			;37c7
	pop bc			;37c8   ; C la mascara y B el dibujo
	ld a,(de)			;37c9   ; lo que ya hay
	ld l,c			;37ca   ; la mascara...
	and (hl)			;37cb   ; ...al reves
	ld l,b			;37cc   ; el dibujo...
	or (hl)			;37cd   ; ...al reves
	ld (de),a			;37ce
	dec e			;37cf
	pop bc			;37d0   ; C la mascara y B el dibujo
	ld a,(de)			;37d1   ; lo que ya hay
	ld l,c			;37d2   ; la mascara...
	and (hl)			;37d3   ; ...al reves
	ld l,b			;37d4   ; el dibujo...
	or (hl)			;37d5   ; ...al reves
	ld (de),a			;37d6
	dec e			;37d7
	pop bc			;37d8   ; C la mascara y B el dibujo
	ld a,(de)			;37d9   ; lo que ya hay
	ld l,c			;37da   ; la mascara...
	and (hl)			;37db   ; ...al reves
	ld l,b			;37dc   ; el dibujo...
	or (hl)			;37dd   ; ...al reves
	ld (de),a			;37de
	dec e			;37df
	pop bc			;37e0   ; C la mascara y B el dibujo
	ld a,(de)			;37e1   ; lo que ya hay
	ld l,c			;37e2   ; la mascara...
	and (hl)			;37e3   ; ...al reves
	ld l,b			;37e4   ; el dibujo...
	or (hl)			;37e5   ; ...al reves
	ld (de),a			;37e6
	dec e			;37e7
	pop bc			;37e8   ; C la mascara y B el dibujo
	ld a,(de)			;37e9   ; lo que ya hay
	ld l,c			;37ea   ; la mascara...
	and (hl)			;37eb   ; ...al reves
	ld l,b			;37ec   ; el dibujo...
	or (hl)			;37ed   ; ...al reves
	ld (de),a			;37ee
	dec e			;37ef
	pop bc			;37f0   ; C la mascara y B el dibujo
	ld a,(de)			;37f1   ; lo que ya hay
	ld l,c			;37f2   ; la mascara...
	and (hl)			;37f3   ; ...al reves
	ld l,b			;37f4   ; el dibujo...
	or (hl)			;37f5   ; ...al reves
	ld (de),a			;37f6
	dec e			;37f7
	pop bc			;37f8   ; C la mascara y B el dibujo
	ld a,(de)			;37f9   ; lo que ya hay
	ld l,c			;37fa   ; la mascara...
	and (hl)			;37fb   ; ...al reves
	ld l,b			;37fc   ; el dibujo...
	or (hl)			;37fd   ; ...al reves
	ld (de),a			;37fe
	ld a,e			;37ff
	add a,009h		;3800
	ld e,a			;3802
	inc d			;3803   ; la linea de debajo
	jp nz,pinta_10_al_reves_2		;3804
	add a,020h		;3807   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;3809
	ld d,0f0h		;380a
pinta_10_al_reves_2:
	defb 0ddh,02dh	;dec ixl		;380c
	jp nz,pinta_10_al_reves_1		;380e
	ld sp,00000h		;3811
	exx			;3814   ; los otros registros
	ret			;3815

; ----------------------------------------------------------------------
; =====  Los rivales  =====
; ----------------------------------------------------------------------
prepara_rivales:		; Vacia las 24 fichas y pone los 12 de la parrilla
	ld ix,0ea16h		;3816   ; los rivales, 24 fichas de 32 bytes
	push ix		;381a
	ld b,018h		;381c
	ld hl,03fd0h		;381e   ; lo que falta para que cada rival cambie de carril
prepara_rivales_1:
	ld (ix+008h),000h		;3821   ; no esta en la carrera
	ld (ix+000h),000h		;3825   ; su velocidad: 0
	call azar		;3829   ; azar
	and 03fh		;382c   ; entre 192 y 255
	add a,0c0h		;382e
	ld (hl),a			;3830
	inc hl			;3831   ; cuanto tardara en cambiar de carril
	ld de,00020h		;3832
	add ix,de		;3835
	djnz prepara_rivales_1		;3837
	pop ix		;3839
	ld b,00ch		;383b   ; 12 en la parrilla
	ld hl,03863h		;383d   ; su carril y su tramo
prepara_rivales_2:
	ld (ix+008h),001h		;3840   ; en la carrera
	ld a,(hl)			;3844
	ld (ix+009h),a		;3845   ; guarda su carril
	inc hl			;3848
	ld a,(hl)			;3849
	ld (ix+002h),a		;384a   ; guarda su tramo
	ld (ix+001h),000h		;384d   ; por donde va dentro del tramo: 0
	ld (00000h),a		;3851   ; guarda restos
	inc hl			;3854
	ld de,00020h		;3855
	add ix,de		;3858
	djnz prepara_rivales_2		;385a
	ld a,00ch		;385c   ; han salido 12
	ld (03862h),a		;385e   ; guarda cuantos rivales han salido
	ret			;3861

; ----------------------------------------------------------------------
; DATOS parrilla: Cuantos han salido, y el carril y el tramo de los doce
;   primeros
;   0x3862..0x387b  (25 bytes)
DATA_parrilla:
	defb 000h,000h,002h,0c0h,002h,000h,003h,0c0h,003h,040h,020h,080h,040h,0c0h,060h,000h	; 3862  .........@ .@.`.
	defb 080h,000h,0a0h,040h,0c0h,0c0h,0e0h,080h,0c8h	; 3872  ...@.....

; ======================================================================
; CODIGO 0x387b..0x3aab  (560 bytes)
; ======================================================================


mueve_rivales:		; Uno a uno: acelerar, avanzar, y ver si estan a la vista
	ld ix,0ea16h		;387b   ; los rivales, 24 fichas de 32 bytes
	xor a			;387f
	ld (08f34h),a		;3880   ; ninguno a la vista
	dec a			;3883
	ld (0e540h),a		;3884   ; guarda la lista de rivales a la vista, el mas lejano primero
	ld b,018h		;3887   ; 24
mueve_rivales_1:
	bit 0,(ix+008h)		;3889   ; en la carrera?
	jr z,mueve_rivales_4		;388d   ; no
	ld a,(08f3eh)		;388f   ; recien chocado?
	or a			;3892
	jr z,mueve_rivales_2		;3893   ; no
	bit 2,(ix+008h)		;3895   ; entonces, solo los que se ven
	jr z,mueve_rivales_3		;3899
mueve_rivales_2:
	call rival_arranca		;389b   ; arranca
	call rival_velocidad		;389e   ; cambia de velocidad
	call rival_avanza		;38a1   ; avanza
	call rival_carril		;38a4   ; cambia de carril
mueve_rivales_3:
	res 2,(ix+008h)		;38a7   ; ya no: a la vista
	call rival_a_la_vista		;38ab   ; se ve?
mueve_rivales_4:
	ld de,00020h		;38ae
	add ix,de		;38b1
	djnz mueve_rivales_1		;38b3
	ld hl,08f3eh		;38b5   ; los rivales se apartan mientras no sea cero
	ld a,(hl)			;38b8   ; un poco menos apartados
	or a			;38b9
	ret z			;38ba
	dec (hl)			;38bb
	ret			;38bc
rival_arranca:		; De 16 en 16 hasta 180
	bit 1,(ix+008h)		;38bd   ; ya ha arrancado del todo?
	ret nz			;38c1
	ld a,(ix+000h)		;38c2   ; su velocidad
	add a,010h		;38c5
	ld (ix+000h),a		;38c7   ; guarda su velocidad
	cp 0b4h		;38ca
	ret c			;38cc
	set 1,(ix+008h)		;38cd   ; desde ahora, ya ha arrancado del todo
	ret			;38d1
rival_a_la_vista:		; Si esta a menos de 20 tramos, calcula su sitio
	ld a,(0e8e6h)		;38d2   ; el tramo del coche
	sub (ix+002h)		;38d5   ; menos el suyo
	neg		;38d8
	cp 014h		;38da
	ret nc			;38dc   ; demasiado lejos
	ld (ix+006h),a		;38dd   ; guarda a cuantos tramos esta
	or a			;38e0
	jr z,rival_a_la_vista_2		;38e1   ; en el mismo tramo
	add a,040h		;38e3   ; la linea de su tramo
	ld l,a			;38e5
	ld h,0e8h		;38e6
	ld a,(hl)			;38e8
	inc l			;38e9
	sub (hl)			;38ea   ; la diferencia con el siguiente
	dec l			;38eb
	ld c,a			;38ec
	ld a,(ix+001h)		;38ed   ; por donde va dentro del tramo
	push bc			;38f0
	push hl			;38f1
	call multiplica_con_signo		;38f2   ; por su fraccion
	pop hl			;38f5
	pop bc			;38f6
	neg		;38f7
	ld c,a			;38f9
	add a,(hl)			;38fa
	ld (ix+003h),a		;38fb   ; su linea
	ld a,c			;38fe
	or a			;38ff
	jp p,rival_a_la_vista_1		;3900
	neg		;3903
rival_a_la_vista_1:
	ld (ix+007h),a		;3905   ; guarda la parte de tramo
	set 2,(ix+008h)		;3908   ; desde ahora, a la vista
	call sitio_del_rival		;390c   ; su X
	jp mete_en_lista		;390f   ; lo pone en 0xE540
rival_a_la_vista_2:
	ld a,(0e841h)		;3912   ; a menos de un tramo: se afina con las dos fracciones
	sub 060h		;3915
	neg		;3917
	ld c,a			;3919
	ld a,(0e8e5h)		;391a   ; por donde va el coche dentro del tramo
	sub (ix+001h)		;391d   ; por donde va dentro del tramo
	ret nc			;3920
	neg		;3921
	and 0e0h		;3923
	call multiplica_3_bits		;3925   ; A por C
	ld e,a			;3928
	ld a,(0e8e5h)		;3929   ; por donde va el coche dentro del tramo
	neg		;392c
	call divide		;392e   ; reparte E entre los tres bits altos de A
	ld (ix+007h),a		;3931   ; guarda la parte de tramo
	neg		;3934
	add a,060h		;3936
	ld (ix+003h),a		;3938   ; guarda la linea de la pantalla donde va
	set 2,(ix+008h)		;393b   ; desde ahora, a la vista
	call sitio_del_rival		;393f   ; su X
mete_en_lista:		; Lo pone en 0xE540, ordenado por distancia
	push bc			;3942
	ld l,(ix+001h)		;3943   ; por donde va dentro del tramo
	ld h,(ix+002h)		;3946   ; su tramo
	ld de,(0e8e5h)		;3949   ; por donde va el coche dentro del tramo
	or a			;394d
	sbc hl,de		;394e
	ld a,h			;3950
	cp 00ch		;3951
	jr c,mete_en_lista_1		;3953
	ld a,00bh		;3955
mete_en_lista_1:
	defb 0fdh,06fh	;ld iyl,a		;3957
	ld hl,08f34h		;3959   ; cuantos rivales hay a la vista
	inc (hl)			;395c
	ld c,(hl)			;395d
	ld hl,0e540h		;395e   ; la lista de rivales a la vista, el mas lejano primero
mete_en_lista_2:
	bit 7,(hl)		;3961   ; ya no hay mas?
	jr z,mete_en_lista_3		;3963
	ld a,(ix+006h)		;3965   ; a cuantos tramos esta
	ld (hl),a			;3968
	inc hl			;3969
	ld a,(ix+007h)		;396a   ; la parte de tramo
	ld (hl),a			;396d
	inc hl			;396e
	ld a,018h		;396f
	pop bc			;3971
	sub b			;3972
	ld (hl),a			;3973
	inc hl			;3974
	defb 0fdh,07dh	;ld a,iyl		;3975
	ld (hl),a			;3977
	inc hl			;3978
	ld (hl),0ffh		;3979
	ret			;397b
mete_en_lista_3:
	ld a,(ix+006h)		;397c   ; el mas lejano va primero
	cp (hl)			;397f
	jr c,mete_en_lista_5		;3980
	jr nz,mete_en_lista_4		;3982
	inc hl			;3984
	ld a,(hl)			;3985
	dec hl			;3986
	cp (ix+007h)		;3987   ; la parte de tramo
	jr nc,mete_en_lista_5		;398a
mete_en_lista_4:
	ld a,c			;398c   ; los que faltan por mirar
	add a,a			;398d   ; por cuatro
	add a,a			;398e
	ld c,a			;398f
	ld b,000h		;3990
	ld e,l			;3992
	ld d,h			;3993
	add hl,bc			;3994   ; el final de la lista
	dec hl			;3995
	inc de			;3996   ; cuatro bytes mas alla
	inc de			;3997
	inc de			;3998
	ex de,hl			;3999
	add hl,bc			;399a
	ex de,hl			;399b
	lddr		;399c   ; se corren todos un puesto
	inc hl			;399e
	jr mete_en_lista_6		;399f   ; y se pone el nuevo
mete_en_lista_5:
	inc hl			;39a1   ; cuatro bytes por rival
	inc hl			;39a2
	inc hl			;39a3
	inc hl			;39a4
	dec c			;39a5
	jr mete_en_lista_2		;39a6
mete_en_lista_6:
	ld a,(ix+006h)		;39a8   ; a cuantos tramos esta
	ld (hl),a			;39ab
	inc hl			;39ac
	ld a,(ix+007h)		;39ad   ; la parte de tramo
	ld (hl),a			;39b0
	inc hl			;39b1
	ld a,018h		;39b2
	pop bc			;39b4
	sub b			;39b5
	ld (hl),a			;39b6
	inc hl			;39b7
	defb 0fdh,07dh	;ld a,iyl		;39b8
	ld (hl),a			;39ba
	ret			;39bb
sitio_del_rival:		; Su X, entre los dos bordes de su linea
	push bc			;39bc
	ld l,(ix+006h)		;39bd   ; la linea
	ld h,0eeh		;39c0
	ld a,(hl)			;39c2
	sub (ix+007h)		;39c3   ; la parte de tramo
	sub (ix+007h)		;39c6   ; la parte de tramo
	ld l,a			;39c9
	push hl			;39ca   ; el borde izquierdo
	ld e,(hl)			;39cb
	inc l			;39cc
	ld d,(hl)			;39cd
	inc h			;39ce   ; el borde derecho
	ld a,(hl)			;39cf
	dec l			;39d0
	ld l,(hl)			;39d1
	ld h,a			;39d2
	or a			;39d3
	sbc hl,de		;39d4   ; la anchura
	ld a,l			;39d6
	sub 008h		;39d7
	ld c,a			;39d9
	ld a,(ix+009h)		;39da   ; por el carril, entre 256
	call multiplica		;39dd   ; HL = A por C
	pop hl			;39e0
	add a,(hl)			;39e1
	ld (ix+004h),a		;39e2   ; guarda su X
	inc l			;39e5
	ld a,(hl)			;39e6
	adc a,000h		;39e7
	ld (ix+005h),a		;39e9   ; guarda su X, byte alto
	ld a,(ix+004h)		;39ec   ; su X
	add a,008h		;39ef
	ld (ix+004h),a		;39f1   ; guarda su X
	ld a,(ix+005h)		;39f4   ; su X, byte alto
	adc a,000h		;39f7
	ld (ix+005h),a		;39f9   ; guarda su X, byte alto
	pop bc			;39fc
	ret			;39fd
multiplica_3_bits:		; A por C, tres bits
	ld e,a			;39fe   ; lo que se multiplica
	xor a			;39ff
	add a,a			;3a00   ; el bit alto
	rl e		;3a01
	jr nc,multiplica_3_bits_1		;3a03   ; a cero: no suma
	add a,c			;3a05   ; a uno: suma
multiplica_3_bits_1:
	add a,a			;3a06
	rl e		;3a07
	jr nc,multiplica_3_bits_2		;3a09
	add a,c			;3a0b
multiplica_3_bits_2:
	add a,a			;3a0c
	rl e		;3a0d
	ret nc			;3a0f
	add a,c			;3a10
	ret			;3a11
multiplica_con_signo:		; HL = A por C, que lleva signo
	ld h,a			;3a12   ; lo guarda
	xor a			;3a13   ; el signo, positivo de momento
	ld (03a2ah),a		;3a14   ; guarda el signo, o la fila de la tabla de records
	ld l,a			;3a17
	ld a,c			;3a18
	or a			;3a19   ; negativo?
	jp p,multiplica_con_signo_1		;3a1a   ; si: C, en positivo
	neg		;3a1d
	ld c,a			;3a1f   ; y se apunta
	ld a,0ffh		;3a20
	ld (03a2ah),a		;3a22   ; guarda el signo, o la fila de la tabla de records
multiplica_con_signo_1:
	ld a,h			;3a25
	call multiplica		;3a26   ; multiplica sin signo
	ld a,000h		;3a29   ; el signo apuntado
	or a			;3a2b
	jp p,multiplica_con_signo_2		;3a2c   ; positivo: ya esta
	ld a,l			;3a2f   ; le cambia el signo a HL
	cpl			;3a30
	ld l,a			;3a31
	ld a,h			;3a32
	cpl			;3a33
	ld h,a			;3a34
	inc hl			;3a35   ; mas uno
multiplica_con_signo_2:
	ld a,h			;3a36
	ret			;3a37
multiplica:		; HL = A por C
	ld h,a			;3a38   ; el byte que se va corriendo
	ld l,000h		;3a39
	ld b,l			;3a3b
	add hl,hl			;3a3c   ; un bit por paso
	jr nc,multiplica_1		;3a3d   ; a cero: no suma
	add hl,bc			;3a3f
multiplica_1:
	add hl,hl			;3a40
	jr nc,multiplica_2		;3a41
	add hl,bc			;3a43
multiplica_2:
	add hl,hl			;3a44
	jr nc,multiplica_3		;3a45
	add hl,bc			;3a47
multiplica_3:
	add hl,hl			;3a48
	jr nc,multiplica_4		;3a49
	add hl,bc			;3a4b
multiplica_4:
	add hl,hl			;3a4c
	jr nc,multiplica_5		;3a4d
	add hl,bc			;3a4f
multiplica_5:
	add hl,hl			;3a50
	jr nc,multiplica_6		;3a51
	add hl,bc			;3a53
multiplica_6:
	add hl,hl			;3a54
	jr nc,multiplica_7		;3a55
	add hl,bc			;3a57
multiplica_7:
	add hl,hl			;3a58
	jr nc,multiplica_8		;3a59
	add hl,bc			;3a5b
multiplica_8:
	ld a,h			;3a5c
	ret			;3a5d
divide:		; Reparte E entre los tres bits altos de A
	push bc			;3a5e
	rlca			;3a5f   ; los tres bits altos, abajo
	rlca			;3a60
	rlca			;3a61
	and 007h		;3a62   ; octavos de tramo
	jr nz,divide_1		;3a64
	ld a,008h		;3a66   ; un cero son ocho
divide_1:
	ld c,a			;3a68
	ld b,008h		;3a69
	xor a			;3a6b
divide_2:
	rl e		;3a6c   ; los bits de E, de uno en uno
	rla			;3a6e
	sub c			;3a6f   ; cabe?
	jr nc,divide_3		;3a70
	add a,c			;3a72   ; no: devuelve lo restado
divide_3:
	djnz divide_2		;3a73   ; ocho bits
	ld b,a			;3a75
	ld a,e			;3a76   ; el cociente sale del reves
	rla			;3a77
	cpl			;3a78
	pop bc			;3a79
	ret			;3a7a
rival_velocidad:		; Una entre dieciseis sube, y otra baja, entre 140 y 200
	call azar		;3a7b   ; un numero al azar en A
	cp 0f0h		;3a7e
	jr c,rival_velocidad_1		;3a80
	ld a,(ix+000h)		;3a82   ; su velocidad
	cp 0c8h		;3a85   ; 200 como mucho
	ret nc			;3a87
	inc (ix+000h)		;3a88   ; su velocidad, uno mas
	ret			;3a8b
rival_velocidad_1:
	cp 010h		;3a8c
	ret nc			;3a8e
	ld a,(ix+000h)		;3a8f   ; su velocidad
	cp 08ch		;3a92   ; 140 como poco
	ret z			;3a94
	dec (ix+000h)		;3a95   ; su velocidad, uno menos
	ret			;3a98
rival_avanza:		; Suma su velocidad, como el coche
	ld a,(ix+000h)		;3a99   ; su velocidad
	add a,(ix+001h)		;3a9c   ; por donde va dentro del tramo
	ld (ix+001h),a		;3a9f   ; guarda por donde va dentro del tramo
	ld a,000h		;3aa2
	adc a,(ix+002h)		;3aa4   ; su tramo
	ld (ix+002h),a		;3aa7   ; guarda su tramo
	ret			;3aaa

; ----------------------------------------------------------------------
; DATOS cifra_suelta: Cuatro rrca delante de 0x3AAF a los que nadie llega
;   0x3aab..0x3aaf  (4 bytes)
DATA_cifra_suelta:
	defb 00fh,00fh,00fh,00fh	; 3aab

; ======================================================================
; CODIGO 0x3aaf..0x3c69  (442 bytes)
; ======================================================================


cifra_en_ram:		; Una cifra de 16 x 16, a la pantalla que se prepara
	and 00fh		;3aaf
	ex de,hl			;3ab1
	ld bc,092d0h		;3ab2
letra_en_ram:		; Una letra de 16 x 16, a la pantalla que se prepara
	ld l,a			;3ab5
	ld h,000h		;3ab6
	add hl,hl			;3ab8
	add hl,hl			;3ab9
	add hl,hl			;3aba
	add hl,hl			;3abb
	add hl,hl			;3abc
	add hl,bc			;3abd
	ld b,002h		;3abe
	jp pinta_16_en_ram		;3ac0   ; 32 bytes a la imagen
dos_cifras_sprite:		; Dos cifras de 16 x 32, con sprites
	push af			;3ac3
	rrca			;3ac4
	rrca			;3ac5
	rrca			;3ac6
	rrca			;3ac7
	call cifra_sprite		;3ac8   ; una cifra de 16 x 32
	pop af			;3acb
cifra_sprite:		; Una cifra de 16 x 32: dos sprites
	and 00fh		;3acc
	add a,a			;3ace   ; por 8: su dibujo
	add a,a			;3acf
	add a,a			;3ad0
	ld (ix+002h),a		;3ad1   ; guarda dibujo
	add a,004h		;3ad4   ; el de abajo
	ld (ix+006h),a		;3ad6   ; guarda dibujo del segundo
	ld (ix+000h),h		;3ad9   ; guarda Y
	ld (ix+001h),l		;3adc   ; guarda X
	ld a,h			;3adf
	add a,010h		;3ae0
	ld (ix+004h),a		;3ae2   ; guarda Y del segundo
	ld (ix+005h),l		;3ae5   ; guarda X del segundo
	ld (ix+003h),c		;3ae8   ; guarda color
	ld (ix+007h),c		;3aeb   ; guarda color del segundo
	ld a,l			;3aee   ; la siguiente, 16 puntos a la derecha
	add a,010h		;3aef
	ld l,a			;3af1
	ld de,00008h		;3af2
	add ix,de		;3af5
	ld (ix+000h),0d0h		;3af7   ; y no hay mas sprites
	ret			;3afb
cifra_baja_sprite:		; La mitad baja de A, con un sprite de 16 x 16
	rrca			;3afc
	rrca			;3afd
	rrca			;3afe
	rrca			;3aff
cifra_alta_sprite:		; La mitad alta de A, con un sprite de 16 x 16
	and 0f0h		;3b00
	rrca			;3b02
	rrca			;3b03
	add a,050h		;3b04   ; detras de las grandes
	ld (ix+002h),a		;3b06   ; guarda dibujo
	ld (ix+000h),h		;3b09   ; guarda Y
	ld (ix+001h),l		;3b0c   ; guarda X
	ld (ix+003h),c		;3b0f   ; guarda color
	ld a,l			;3b12
	add a,010h		;3b13
	ld l,a			;3b15
	ld de,00004h		;3b16
	add ix,de		;3b19
	ld (ix+000h),0d0h		;3b1b   ; Y: 208
	ret			;3b1f
pinta_16_en_ram:		; 32 bytes a la imagen, con la pila
	di			;3b20
	push de			;3b21
	ld (03b61h),sp		;3b22   ; guarda la pila, que hace de puntero
	ld sp,hl			;3b26
	ex de,hl			;3b27
pinta_16_en_ram_1:
	pop de			;3b28   ; dos lineas de la letra
	ld (hl),e			;3b29
	inc h			;3b2a
	ld (hl),d			;3b2b
	inc h			;3b2c
	pop de			;3b2d   ; dos lineas de la letra
	ld (hl),e			;3b2e
	inc h			;3b2f
	ld (hl),d			;3b30
	inc h			;3b31
	pop de			;3b32   ; dos lineas de la letra
	ld (hl),e			;3b33
	inc h			;3b34
	ld (hl),d			;3b35
	inc h			;3b36
	pop de			;3b37   ; dos lineas de la letra
	ld (hl),e			;3b38
	inc h			;3b39
	ld (hl),d			;3b3a
	ld a,h			;3b3b
	and 0f8h		;3b3c
	ld h,a			;3b3e
	inc l			;3b3f
	pop de			;3b40   ; dos lineas de la letra
	ld (hl),e			;3b41
	inc h			;3b42
	ld (hl),d			;3b43
	inc h			;3b44
	pop de			;3b45   ; dos lineas de la letra
	ld (hl),e			;3b46
	inc h			;3b47
	ld (hl),d			;3b48
	inc h			;3b49
	pop de			;3b4a   ; dos lineas de la letra
	ld (hl),e			;3b4b
	inc h			;3b4c
	ld (hl),d			;3b4d
	inc h			;3b4e
	pop de			;3b4f   ; dos lineas de la letra
	ld (hl),e			;3b50
	inc h			;3b51
	ld (hl),d			;3b52
	ld a,h			;3b53
	and 0f8h		;3b54
	ld h,a			;3b56
	inc l			;3b57
	ld a,h			;3b58
	add a,008h		;3b59
	ld h,a			;3b5b
	dec l			;3b5c
	dec l			;3b5d
	djnz pinta_16_en_ram_1		;3b5e
	ld sp,00000h		;3b60
	pop hl			;3b63
	inc l			;3b64
	inc l			;3b65
	ret			;3b66
letra:		; Una letra de 8 x 8 con su color
	exx			;3b67   ; los otros registros
	sub 020h		;3b68   ; la letra 32 es la primera
	ld l,a			;3b6a
	ld h,000h		;3b6b
	add hl,hl			;3b6d   ; por 8 bytes
	add hl,hl			;3b6e
	add hl,hl			;3b6f
	ld de,0e100h		;3b70   ; sus dibujos
	add hl,de			;3b73
	ld de,00000h		;3b74   ; y a este sitio
	ex de,hl			;3b77
	call a_vram		;3b78   ; prepara el VDP para escribir en HL
	ex de,hl			;3b7b
	ld c,098h		;3b7c
	outi		;3b7e   ; un byte de la letra
	nop			;3b80
	nop			;3b81
	outi		;3b82   ; un byte de la letra
	nop			;3b84
	nop			;3b85
	outi		;3b86   ; un byte de la letra
	nop			;3b88
	nop			;3b89
	outi		;3b8a   ; un byte de la letra
	nop			;3b8c
	nop			;3b8d
	outi		;3b8e   ; un byte de la letra
	nop			;3b90
	nop			;3b91
	outi		;3b92   ; los puntos
	nop			;3b94
	nop			;3b95
	outi		;3b96   ; un byte de la letra
	nop			;3b98
	nop			;3b99
	outi		;3b9a   ; un byte de la letra
	nop			;3b9c   ; el mismo sitio, en los colores
	nop			;3b9d
	ld a,d			;3b9e
	set 5,d		;3b9f
	ex de,hl			;3ba1
	call a_vram		;3ba2   ; prepara el VDP para escribir en HL
	ld a,000h		;3ba5
	out (098h),a		;3ba7   ; a la VRAM
	bit 7,a		;3ba9
	dec bc			;3bab
	out (098h),a		;3bac   ; a la VRAM
	bit 7,a		;3bae
	dec bc			;3bb0
	out (098h),a		;3bb1   ; a la VRAM
	bit 7,a		;3bb3
	dec bc			;3bb5
	out (098h),a		;3bb6   ; a la VRAM
	bit 7,a		;3bb8
	dec bc			;3bba
	out (098h),a		;3bbb   ; a la VRAM
	bit 7,a		;3bbd
	dec bc			;3bbf
	out (098h),a		;3bc0   ; a la VRAM
	bit 7,a		;3bc2
	dec bc			;3bc4
	out (098h),a		;3bc5   ; a la VRAM
	bit 7,a		;3bc7
	dec bc			;3bc9
	out (098h),a		;3bca   ; a la VRAM
	bit 7,a		;3bcc
	dec bc			;3bce
	ld hl,03b75h		;3bcf   ; la siguiente, 8 puntos a la derecha
	ld a,(hl)			;3bd2
	add a,008h		;3bd3
	ld (hl),a			;3bd5
	exx			;3bd6   ; los otros registros
	ret			;3bd7
mete_letra:		; La letra que entra por la derecha en el texto que corre
	exx			;3bd8   ; los otros registros
	sub 020h		;3bd9
	ld h,0e1h		;3bdb
	add a,a			;3bdd
	add a,a			;3bde
	add a,a			;3bdf
	jr nc,mete_letra_1		;3be0
	inc h			;3be2
mete_letra_1:
	ld l,a			;3be3
	ld de,0e0f8h		;3be4
	ld bc,00008h		;3be7
	ldir		;3bea   ; lo copia
	exx			;3bec   ; los otros registros
	ret			;3bed

; ----------------------------------------------------------------------
; =====  Los choques  =====
; ----------------------------------------------------------------------
trompo:		; El dibujo siguiente mientras el coche da vueltas
	ld a,(08f25h)		;3bee   ; 0xFF: el coche esta dando vueltas
	or a			;3bf1
	ret z			;3bf2
	ld a,(0b639h)		;3bf3   ; ya suena algo?
	or a			;3bf6
	jr nz,trompo_1		;3bf7
	ld a,001h		;3bf9   ; el efecto 1, el derrape
	call pon_efecto		;3bfb   ; el efecto A
trompo_1:
	ld hl,08f26h		;3bfe   ; cada dos imagenes
	dec (hl)			;3c01
	jr nz,trompo_3		;3c02
	ld (hl),002h		;3c04
	ld a,(08f27h)		;3c06   ; el dibujo siguiente
	inc a			;3c09
	cp 007h		;3c0a   ; siete
	jr c,trompo_2		;3c0c
	xor a			;3c0e
trompo_2:
	ld (08f27h),a		;3c0f   ; por 5
	ld c,a			;3c12
	add a,a			;3c13
	add a,c			;3c14
	add a,a			;3c15
	sub c			;3c16
	add a,069h		;3c17   ; su ficha, en 0x3C69
	ld l,a			;3c19
	adc a,03ch		;3c1a
	sub l			;3c1c
	ld h,a			;3c1d
	ld e,(hl)			;3c1e   ; sus puntos
	inc hl			;3c1f
	ld d,(hl)			;3c20
	inc hl			;3c21
	ld (08f28h),de		;3c22   ; guarda los puntos del dibujo del trompo
	ld a,(hl)			;3c26   ; sus lineas
	ld (08f2dh),a		;3c27   ; guarda las lineas del trompo
	ld a,058h		;3c2a   ; linea del suelo menos su altura
	sub (hl)			;3c2c
	ld c,a			;3c2d   ; a la direccion en 0xF000
	and 00fh		;3c2e
	or 0f0h		;3c30
	ld d,a			;3c32
	ld a,c			;3c33
	add a,020h		;3c34
	and 070h		;3c36
	add a,a			;3c38
	inc hl			;3c39
	add a,(hl)			;3c3a   ; su columna
	ld e,a			;3c3b
	ld a,010h		;3c3c   ; su anchura
	sub (hl)			;3c3e
	add a,a			;3c3f
	ld (08f2ch),a		;3c40   ; guarda la anchura del trompo
	ld (08f2ah),de		;3c43   ; guarda donde se pinta el trompo
	inc hl			;3c47
	ld a,(hl)			;3c48   ; al derecho o al reves
	ld (08f23h),a		;3c49   ; guarda el coche va dibujado al reves
	ld a,(0e8ebh)		;3c4c   ; sigue mientras corra o no acabe la vuelta
	ld hl,08f27h		;3c4f   ; que dibujo del trompo toca
	or (hl)			;3c52
	jr nz,trompo_3		;3c53
	xor a			;3c55   ; se acabo
	ld (08f25h),a		;3c56   ; guarda 0xFF: el coche esta dando vueltas
	dec a			;3c59   ; vuelve solo al centro
	ld (08f2eh),a		;3c5a   ; guarda 0xFF: vuelve solo al centro tras un choque
trompo_3:
	ld a,(0e8ebh)		;3c5d   ; pierde 10 de velocidad en cada imagen
	sub 00ah		;3c60
	jr nc,trompo_4		;3c62
	xor a			;3c64
trompo_4:
	ld (0e8ebh),a		;3c65   ; guarda la velocidad
	ret			;3c68

; ----------------------------------------------------------------------
; DATOS trompo_dibujos: Los siete dibujos del trompo: puntos, lineas, columna
;   y si va al reves
;   0x3c69..0x3c8c  (35 bytes)
DATA_trompo_dibujos:
	defb 002h,048h,020h,00dh,000h	; 3c69
	defb 0c2h,011h,01dh,00bh,000h	; 3c6e
	defb 006h,014h,023h,00bh,000h	; 3c73
	defb 0c2h,016h,020h,00dh,000h	; 3c78
	defb 006h,014h,023h,00bh,0ffh	; 3c7d
	defb 0c2h,011h,01dh,00bh,0ffh	; 3c82
	defb 002h,048h,020h,00dh,0ffh	; 3c87

; ======================================================================
; CODIGO 0x3c8c..0x3f3e  (690 bytes)
; ======================================================================


vuelve_al_centro:		; De 8 en 8 hasta el centro de la carretera
	ld a,(08f2eh)		;3c8c   ; 0xFF: vuelve solo al centro tras un choque
	or a			;3c8f
	ret z			;3c90
	ld hl,00000h		;3c91   ; el volante, recto
	ld (08f4ch),hl		;3c94   ; guarda el volante, con su fraccion
	ld hl,(0e8edh)		;3c97   ; el sitio a lo ancho: 0xF0 es el centro
	ld de,000f0h		;3c9a   ; el centro
	or a			;3c9d
	sbc hl,de		;3c9e
	jr nz,vuelve_al_centro_1		;3ca0   ; aun no
	xor a			;3ca2   ; se acabo
	ld (08f2eh),a		;3ca3   ; guarda 0xFF: vuelve solo al centro tras un choque
	ld a,028h		;3ca6   ; y 40 pasos con los rivales apartados
	ld (08f3eh),a		;3ca8   ; guarda los rivales se apartan mientras no sea cero
	ret			;3cab
vuelve_al_centro_1:
	jp p,vuelve_al_centro_2		;3cac   ; a que lado esta
	add hl,de			;3caf
	ld bc,00008h		;3cb0   ; 8 mas
	add hl,bc			;3cb3
	or a			;3cb4
	sbc hl,de		;3cb5   ; se ha pasado?
	jp m,vuelve_al_centro_3		;3cb7
	ld hl,00000h		;3cba   ; si: justo el centro
	jr vuelve_al_centro_3		;3cbd
vuelve_al_centro_2:
	add hl,de			;3cbf
	ld bc,0fff8h		;3cc0   ; 8 menos
	add hl,bc			;3cc3
	or a			;3cc4
	sbc hl,de		;3cc5   ; se ha pasado?
	jp p,vuelve_al_centro_3		;3cc7
	ld hl,00000h		;3cca   ; si: justo el centro
vuelve_al_centro_3:
	add hl,de			;3ccd
	ld (0e8edh),hl		;3cce   ; guarda el sitio a lo ancho: 0xF0 es el centro
	ret			;3cd1
pinta_rival:		; Un rival de los de la lista
	exx			;3cd2   ; los otros registros
	ld a,(ix+002h)		;3cd3   ; su numero
	ld l,a			;3cd6
	ld h,000h		;3cd7
	add hl,hl			;3cd9   ; por 32
	add hl,hl			;3cda
	add hl,hl			;3cdb
	add hl,hl			;3cdc
	add hl,hl			;3cdd
	ld de,0ea19h		;3cde   ; donde esta su X
	add hl,de			;3ce1
	ld d,(hl)			;3ce2
	inc hl			;3ce3
	ld e,(hl)			;3ce4
	inc hl			;3ce5
	ld a,(hl)			;3ce6
	ld (03d10h),a		;3ce7   ; guarda a que lado de la pantalla cae
	inc a			;3cea   ; fuera de la pantalla?
	cp 002h		;3ceb
	jp nc,no_pinta		;3ced   ; no: vuelve sin pintar
	ld a,(ix+003h)		;3cf0   ; su distancia
	and 0feh		;3cf3
	add a,a			;3cf5   ; salta de dos en dos en la tabla de tamanios
	add a,0cfh		;3cf6
	ld l,a			;3cf8
	adc a,05fh		;3cf9
	sub l			;3cfb
	ld h,a			;3cfc
	ld a,(hl)			;3cfd
	inc hl			;3cfe
	ld h,(hl)			;3cff
	ld l,a			;3d00
	ld a,d			;3d01
	sub (iy+038h)		;3d02   ; lo que tapa la cuesta
	ld b,a			;3d05
	jp p,pinta_rival_1		;3d06
	ld b,000h		;3d09
pinta_rival_1:
	ld a,d			;3d0b   ; la linea del suelo
	sub (hl)			;3d0c   ; menos su altura
	ld c,a			;3d0d
	inc hl			;3d0e
	ld a,000h		;3d0f   ; el byte alto de su X
	jp objeto_derecha_1		;3d11   ; desde aqui, como un cartel de la derecha
colores_del_trompo:		; El recuadro azul se ensancha con el coche
	ld a,(08f25h)		;3d14   ; solo dando vueltas
	or a			;3d17
	ret z			;3d18
colores_del_coche:		; Azul oscuro sobre amarillo en el sitio del coche
	ld a,000h		;3d19
	ld hl,03360h		;3d1b   ; su sitio en los colores
	ld de,01a1ah		;3d1e   ; negro sobre amarillo: el suelo
	ld c,04ah		;3d21   ; azul: el coche
	cp 006h		;3d23
	jr z,colores_del_coche_1		;3d25
	ld e,c			;3d27
	cp 008h		;3d28
	jr z,colores_del_coche_1		;3d2a
	ld d,c			;3d2c
colores_del_coche_1:
	ld b,004h		;3d2d   ; cuatro filas de casillas
colores_del_coche_2:
	call a_vram		;3d2f   ; prepara el VDP para escribir en HL
	ld a,d			;3d32
	call ocho_iguales		;3d33   ; ocho veces A a la VRAM
	ld a,e			;3d36
	call ocho_iguales		;3d37   ; ocho veces A a la VRAM
	ld a,c			;3d3a
	call ocho_iguales		;3d3b   ; ocho veces A a la VRAM
	call ocho_iguales		;3d3e   ; ocho veces A a la VRAM
	call ocho_iguales		;3d41   ; ocho veces A a la VRAM
	call ocho_iguales		;3d44   ; ocho veces A a la VRAM
	call ocho_iguales		;3d47   ; ocho veces A a la VRAM
	call ocho_iguales		;3d4a   ; ocho veces A a la VRAM
	ld a,e			;3d4d
	call ocho_iguales		;3d4e   ; ocho veces A a la VRAM
	ld a,d			;3d51
	call ocho_iguales		;3d52   ; ocho veces A a la VRAM
	inc h			;3d55
	djnz colores_del_coche_2		;3d56
	ret			;3d58
prepara_carrera:		; Variables a cero, la pista, la parrilla y 3, 2, 1
	ld hl,0e840h		;3d59   ; la pagina 0xE8
	xor a			;3d5c
prepara_carrera_1:
	ld (hl),a			;3d5d
	inc l			;3d5e
	jr nz,prepara_carrera_1		;3d5f
	ld hl,08f1dh		;3d61   ; las variables de la carrera
	ld de,08f1eh		;3d64
	ld bc,00032h		;3d67
	ld (hl),a			;3d6a
	ldir		;3d6b   ; lo copia
	ld hl,05fe4h		;3d6d   ; el principio de las curvas
	ld (0e8f9h),hl		;3d70   ; guarda por donde van las curvas
	ld hl,060bdh		;3d73   ; de las cuestas
	ld (0e8fbh),hl		;3d76   ; guarda por donde van las cuestas
	ld hl,06143h		;3d79   ; de lo de la izquierda
	ld (08f35h),hl		;3d7c   ; guarda por donde van los objetos de la izquierda
	ld hl,061b6h		;3d7f   ; de lo de la derecha
	ld (08f37h),hl		;3d82   ; guarda por donde van los objetos de la derecha
	ld hl,02d14h		;3d85   ; la linea de color del horizonte
	ld (0e8efh),hl		;3d88   ; guarda donde esta en la VRAM la linea de color del horizonte
	ld a,060h		;3d8b
	ld (0e878h),a		;3d8d   ; guarda el tope de las lineas
	ld (0e840h),a		;3d90   ; guarda la linea del suelo en cada distancia
	ld a,00ch		;3d93   ; el horizonte, 12 lineas
	ld (0e88eh),a		;3d95   ; guarda la altura del horizonte
	ld hl,01066h		;3d98   ; 66 segundos y una decima
	ld (08f31h),hl		;3d9b   ; guarda el tiempo que queda: segundos
	ld hl,000f0h		;3d9e   ; el centro
	ld (0e8edh),hl		;3da1   ; guarda el sitio a lo ancho: 0xF0 es el centro
	ld hl,0ece0h		;3da4
	ld (0e8e6h),hl		;3da7   ; guarda en que tramo va el coche
	ld b,022h		;3daa   ; 34 tramos de pista
prepara_carrera_2:
	push bc			;3dac
	call mete_tramo		;3dad   ; un tramo nuevo
	pop bc			;3db0
	djnz prepara_carrera_2		;3db1
	ld hl,0ed02h		;3db3   ; el coche, en el tramo 2
	ld (0e8e6h),hl		;3db6   ; guarda en que tramo va el coche
	call prepara_rivales		;3db9   ; vacia las 24 fichas y pone los 12 de la parrilla
	call calcula_alturas		;3dbc   ; la linea del suelo en cada distancia
	call calcula_bordes		;3dbf   ; la curva vista en perspectiva
	call pinta_pista		;3dc2   ; linea a linea
	call mueve_montanias		;3dc5   ; las corre de lado con la curva y arriba o abajo con la cuesta
	call pinta_montanias		;3dc8   ; hasta 16 lineas por encima del horizonte
	call mueve_rivales		;3dcb   ; uno a uno
	call pinta_objetos		;3dce   ; de lejos a cerca
	call pinta_coche		;3dd1   ; el coche
	call prepara_pantalla		;3dd4   ; la pantalla de la carrera
	call pinta_marcador		;3dd7   ; todas las cifras de arriba
	call pinta_mandos		;3dda   ; el indicador de abajo a la derecha y la palanca
	call vuelca_imagen		;3ddd   ; 3, 2, 1
	call cuenta_atras		;3de0   ; 3
	ret			;3de3
roce:		; Lo que se pierde solo, y la hierba
	ld a,(08f3dh)		;3de4   ; marcha larga?
	or a			;3de7
	jr nz,roce_2		;3de8
	ld a,(0e8ebh)		;3dea   ; la velocidad
	cp 0abh		;3ded   ; en la corta por encima de 171...
	jr nc,roce_1		;3def
	ld hl,08f46h		;3df1   ; hasta el tope de esta cuesta no pierde
	cp (hl)			;3df4
	jr c,roce_4		;3df5
	jr roce_3		;3df7
roce_1:
	sub 004h		;3df9   ; ...pierde 4
	ld (0e8ebh),a		;3dfb   ; guarda la velocidad
	jr nc,roce_4		;3dfe
	xor a			;3e00
	ld (0e8ebh),a		;3e01   ; guarda la velocidad
	jr roce_4		;3e04
roce_2:
	ld a,(0e8ebh)		;3e06   ; en la larga por debajo de 45 no frena sola
	cp 02dh		;3e09
	ret c			;3e0b
	ld hl,08f47h		;3e0c   ; la velocidad maxima en marcha larga
	cp (hl)			;3e0f
	jr z,roce_4		;3e10
	jr c,roce_4		;3e12
roce_3:
	dec a			;3e14   ; una menos
	ld (0e8ebh),a		;3e15   ; guarda la velocidad
roce_4:
	xor a			;3e18
	ld (08f4bh),a		;3e19   ; guarda el coche pisa la hierba
	ld de,(0e8edh)		;3e1c   ; el sitio a lo ancho: 0xF0 es el centro
	ld hl,00068h		;3e20   ; a la derecha del asfalto?
	or a			;3e23
	sbc hl,de		;3e24
	jr nc,roce_5		;3e26
	ld hl,00178h		;3e28   ; a la izquierda?
	sbc hl,de		;3e2b
	ret nc			;3e2d   ; sigue en la pista
roce_5:
	ld a,0ffh		;3e2e   ; en la hierba
	ld (08f4bh),a		;3e30   ; guarda el coche pisa la hierba
	ld a,(0e8ebh)		;3e33   ; la velocidad
	cp 044h		;3e36   ; de 68 no baja
	ret c			;3e38
	sub 008h		;3e39   ; 8 menos en cada imagen
	ld (0e8ebh),a		;3e3b   ; guarda la velocidad
	ret			;3e3e
cuenta_atras:		; 3, 2 y 1, a un segundo cada uno
	ld b,003h		;3e3f   ; tres
cuenta_atras_1:
	push bc			;3e41
	ld hl,04078h		;3e42
	ld (03b75h),hl		;3e45   ; guarda donde se escribe: X, o el byte bajo
	ld a,b			;3e48   ; la cifra
	ld ix,01f86h		;3e49
	ld c,00fh		;3e4d
	call cifra_sprite		;3e4f   ; una cifra de 16 x 32
	call vuelca_sprites		;3e52   ; a la VRAM
	call cincuenta_cuadros		;3e55   ; un segundo a 50 Hz
	xor a			;3e58   ; un pitido
	call pon_efecto		;3e59   ; el efecto A
	pop bc			;3e5c
	djnz cuenta_atras_1		;3e5d
	ret			;3e5f
cincuenta_cuadros:		; Un segundo a 50 Hz
	ld b,032h		;3e60
cincuenta_cuadros_1:
	call espera_cuadro		;3e62   ; hasta que llega la interrupcion del VDP
	djnz cincuenta_cuadros_1		;3e65
	ret			;3e67
mira_choques:		; Con lo que hay junto a la pista y con los rivales
	ld a,(08f25h)		;3e68   ; 0xFF: el coche esta dando vueltas
	or a			;3e6b
	ret nz			;3e6c   ; ya da vueltas
	ld a,(08f2eh)		;3e6d   ; 0xFF: vuelve solo al centro tras un choque
	or a			;3e70
	ret nz			;3e71   ; aun vuelve al centro
	ld de,(0e8edh)		;3e72   ; donde va
	ld hl,00042h		;3e76   ; a la derecha, demasiado lejos para tocar
	or a			;3e79
	sbc hl,de		;3e7a
	jr nc,mira_choques_3		;3e7c
	ld hl,0007ch		;3e7e   ; en la franja de los carteles
	or a			;3e81
	sbc hl,de		;3e82
	jp nc,mira_choques_1		;3e84
	ld hl,001c0h		;3e87   ; a la izquierda, lo mismo
	or a			;3e8a
	sbc hl,de		;3e8b
	jr c,mira_choques_3		;3e8d
	ld hl,00160h		;3e8f
	or a			;3e92
	sbc hl,de		;3e93
	jr nc,mira_choques_3		;3e95
	ld a,(0e8e6h)		;3e97   ; lo de la izquierda en este tramo
	add a,060h		;3e9a
	jr mira_choques_2		;3e9c
mira_choques_1:
	ld a,(0e8e6h)		;3e9e   ; lo de la derecha en este tramo
	add a,040h		;3ea1
mira_choques_2:
	ld h,0edh		;3ea3   ; hay algo: choca
	ld l,a			;3ea5
	ld a,(hl)			;3ea6
	or a			;3ea7
	jp nz,choca		;3ea8   ; no: empieza el trompo
	ret			;3eab
mira_choques_3:
	ld b,018h		;3eac   ; los rivales
	ld ix,0ea16h		;3eae   ; los rivales, 24 fichas de 32 bytes
mira_choques_4:
	push bc			;3eb2
	bit 0,(ix+008h)		;3eb3   ; en la carrera?
	jr z,mira_choques_5		;3eb7
	ld de,(0e8e5h)		;3eb9   ; donde va el coche
	ld l,(ix+001h)		;3ebd   ; donde va el rival
	ld h,(ix+002h)		;3ec0   ; su tramo
	or a			;3ec3
	sbc hl,de		;3ec4
	ld a,h			;3ec6
	or a			;3ec7
	jr nz,mira_choques_5		;3ec8   ; a mas de un tramo
	ld a,l			;3eca
	cp 040h		;3ecb   ; y a mas de un cuarto
	jr nc,mira_choques_5		;3ecd
	ld e,(ix+004h)		;3ecf   ; su X
	ld d,(ix+005h)		;3ed2   ; su X, byte alto
	ld hl,00068h		;3ed5   ; a menos de 40 puntos a cada lado?
	or a			;3ed8
	sbc hl,de		;3ed9
	ld de,00028h		;3edb
	add hl,de			;3ede
	ld a,h			;3edf
	or a			;3ee0
	jr nz,mira_choques_5		;3ee1
	ld a,l			;3ee3
	cp 050h		;3ee4
	jr nc,mira_choques_5		;3ee6
	pop bc			;3ee8
	jp choca		;3ee9   ; empieza el trompo
mira_choques_5:
	ld bc,00020h		;3eec
	add ix,bc		;3eef
	pop bc			;3ef1
	djnz mira_choques_4		;3ef2
	ret			;3ef4
gira_ruedas:		; Las rayas de las ruedas, mas deprisa cuanto mas corre
	ld a,(08f25h)		;3ef5   ; 0xFF: el coche esta dando vueltas
	or a			;3ef8
	ret nz			;3ef9
	ld a,(0e8ebh)		;3efa   ; la velocidad
	ld hl,03f4bh		;3efd   ; la fraccion de vuelta de las ruedas
	add a,(hl)			;3f00   ; se va sumando
	ld (hl),a			;3f01
	ret nc			;3f02   ; aun no toca
	ld a,(03f4ch)		;3f03   ; que mitad del dibujo de las ruedas toca
	xor 0ffh		;3f06
	ld (03f4ch),a		;3f08   ; guarda que mitad del dibujo de las ruedas toca
	ret z			;3f0b   ; la mitad de las veces no pinta nada
	ld hl,0f2eeh		;3f0c   ; la rueda izquierda
	ld de,0f2f1h		;3f0f   ; la derecha
	ld ix,03f3eh		;3f12   ; los puntos de las ruedas
	ld a,(03f4ah)		;3f16   ; la vista del coche que toca
	cp 004h		;3f19
	jr c,gira_ruedas_1		;3f1b
	ld hl,0f1eeh		;3f1d   ; en las cuestas arriba van una linea mas alta
	ld de,0f1f1h		;3f20
	cp 008h		;3f23
	jr nc,gira_ruedas_1		;3f25
	ld ix,03f44h		;3f27
gira_ruedas_1:
	ld b,003h		;3f2b
gira_ruedas_2:
	ld a,(hl)			;3f2d   ; anade los puntos
	or (ix+000h)		;3f2e   ; los puntos de la rueda izquierda
	ld (hl),a			;3f31
	inc h			;3f32
	ld a,(de)			;3f33
	or (ix+003h)		;3f34   ; los de la derecha
	ld (de),a			;3f37
	inc d			;3f38
	inc ix		;3f39
	djnz gira_ruedas_2		;3f3b
	ret			;3f3d

; ----------------------------------------------------------------------
; DATOS ruedas: Los puntos de las ruedas, y tres variables
;   0x3f3e..0x3f4d  (15 bytes)
DATA_ruedas:
	defb 0a8h,050h,000h,015h,00ah,000h,054h,000h,050h,02ah,000h,00ah,000h,000h,000h	; 3f3e  .P....T.P*.....

; ======================================================================
; CODIGO 0x3f4d..0x3fd0  (131 bytes)
; ======================================================================


rival_carril:		; Se aparta tras un choque, o cambia de carril
	ld a,(08f3eh)		;3f4d   ; los rivales se apartan mientras no sea cero
	or a			;3f50
	jr z,rival_carril_2		;3f51
	dec a			;3f53
	ld (08f3eh),a		;3f54   ; guarda los rivales se apartan mientras no sea cero
	bit 2,(ix+008h)		;3f57   ; a la vista no se mueve de golpe
	jr nz,rival_carril_2		;3f5b
	call azar		;3f5d   ; un numero al azar en A
	and 040h		;3f60   ; al carril de un lado o al del otro
	jr z,rival_carril_1		;3f62
	ld a,0c0h		;3f64
rival_carril_1:
	ld (ix+009h),a		;3f66   ; guarda su carril
rival_carril_2:
	bit 1,(ix+008h)		;3f69   ; ha arrancado del todo?
	ret z			;3f6d
	bit 3,(ix+008h)		;3f6e   ; esta cambiando?
	jr nz,rival_carril_4		;3f72
	ld a,018h		;3f74   ; su cuenta
	sub b			;3f76
	add a,0d0h		;3f77
	ld l,a			;3f79
	adc a,03fh		;3f7a
	sub l			;3f7c
	ld h,a			;3f7d
	dec (hl)			;3f7e   ; una menos
	ret nz			;3f7f   ; no toca
rival_carril_3:
	call azar		;3f80   ; un carril al azar, distinto del suyo
	and 0c0h		;3f83
	cp (ix+009h)		;3f85   ; su carril
	jr z,rival_carril_3		;3f88
	ld c,a			;3f8a
	ld a,(ix+008h)		;3f8b   ; sus marcas
	and 03fh		;3f8e
	or c			;3f90
	ld (ix+008h),a		;3f91   ; guarda sus marcas
	set 3,(ix+008h)		;3f94   ; desde ahora, cambiando de carril
	ret			;3f98
rival_carril_4:
	ld a,(ix+008h)		;3f99   ; el carril al que va
	and 0c0h		;3f9c
	ld c,a			;3f9e
	ld a,(ix+009h)		;3f9f   ; su carril
	sub c			;3fa2
	jr z,rival_carril_6		;3fa3
	jr nc,rival_carril_5		;3fa5
	ld a,(ix+009h)		;3fa7   ; su carril
	add a,004h		;3faa   ; de 4 en 4
	ld (ix+009h),a		;3fac   ; guarda su carril
	ret			;3faf
rival_carril_5:
	ld a,(ix+009h)		;3fb0   ; su carril
	sub 004h		;3fb3
	ld (ix+009h),a		;3fb5   ; guarda su carril
	ret			;3fb8
rival_carril_6:
	res 3,(ix+008h)		;3fb9   ; ha llegado
	ld a,018h		;3fbd
	sub b			;3fbf
	add a,0d0h		;3fc0
	ld l,a			;3fc2
	adc a,03fh		;3fc3
	sub l			;3fc5
	ld h,a			;3fc6
	call azar		;3fc7   ; un numero al azar en A
	and 01fh		;3fca   ; entre 32 y 63 imagenes hasta el cambio siguiente
	add a,020h		;3fcc
	ld (hl),a			;3fce
	ret			;3fcf

; ----------------------------------------------------------------------
; DATOS cuentas_carril: Lo que falta para que cada rival cambie de carril
;   0x3fd0..0x3fe8  (24 bytes)
DATA_cuentas_carril:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3fd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 3fe0  ........

; ----------------------------------------------------------------------
; DATOS tabla_records: Los diez records: tres bytes de puntos, dos de
;   distancia y tres iniciales
;   0x3fe8..0x4038  (80 bytes)
DATA_tabla_records:
	defb 000h,000h,020h,046h,002h,04ah,04fh,04eh	; 3fe8  .. F.JON
	defb 000h,000h,018h,028h,002h,04dh,02eh,04ch	; 3ff0  ...(.M.L
	defb 000h,000h,017h,012h,002h,041h,02eh,04dh	; 3ff8  .....A.M
	defb 000h,000h,016h,002h,002h,057h,02eh,048h	; 4000  .....W.H
	defb 000h,000h,015h,092h,001h,041h,047h,046h	; 4008  .....AGF
	defb 000h,000h,014h,074h,001h,045h,053h,047h	; 4010  ...t.ESG
	defb 000h,000h,013h,058h,001h,043h,02eh,048h	; 4018  ...X.C.H
	defb 000h,000h,012h,046h,001h,04ah,02eh,044h	; 4020  ...F.J.D
	defb 000h,000h,011h,036h,001h,048h,04ch,046h	; 4028  ...6.HLF
	defb 000h,000h,010h,022h,001h,041h,057h,050h	; 4030  ...".AWP

; ----------------------------------------------------------------------
; DATOS records_sueltos: El record de puntos (200.000) y el mejor tiempo de
;   carrera (640,0)
;   0x4038..0x403e  (6 bytes)
DATA_records_sueltos:
	defb 000h,000h,020h,000h,040h,006h	; 4038

; ======================================================================
; CODIGO 0x403e..0x4042  (4 bytes)
; ======================================================================


ha_ganado:		; La celebracion
	call celebra		;403e   ; la gente rodea el coche
	ret			;4041

; ----------------------------------------------------------------------
; DATOS opcion: Con que se juega: 0 palanca, 1 teclado
;   0x4042..0x4043  (1 bytes)
DATA_opcion:
	defb 000h	; 4042

; ======================================================================
; CODIGO 0x4043..0x413b  (248 bytes)
; ======================================================================


poste_derecha:		; Las patas del cartel de las 24 horas, el tipo 6
	ld a,(hl)			;4043
	cp 006h		;4044   ; es un 6?
	ret nz			;4046
	exx			;4047   ; los otros registros
	ld d,(iy+000h)		;4048   ; la linea del suelo a esta distancia
	ld e,(ix+02ah)		;404b   ; el borde derecho
	ld a,(ix+02bh)		;404e   ; el borde derecho, byte alto
	inc a			;4051   ; fuera de la pantalla?
	cp 002h		;4052
	jp nc,no_pinta		;4054   ; no: vuelve sin pintar
	exx			;4057   ; los otros registros
	ld a,c			;4058
	exx			;4059   ; los otros registros
	srl a		;405a   ; por 10, lo que mide su ficha
	ld l,a			;405c
	add a,a			;405d
	add a,a			;405e
	add a,l			;405f
	add a,a			;4060
	add a,03bh		;4061
	ld l,a			;4063
	adc a,041h		;4064
	sub l			;4066
	ld h,a			;4067
	ld a,d			;4068
	sub (iy+038h)		;4069   ; hasta que linea tapan las cuestas
	ld b,a			;406c
	ld a,d			;406d
	sub (hl)			;406e
	ld c,a			;406f
	ld a,(hl)			;4070
	ld (040b0h),a		;4071   ; guarda cuantas lineas tiene el objeto
	inc hl			;4074
	ld a,(ix+02bh)		;4075   ; el borde derecho, byte alto
	or a			;4078
	jr z,poste_derecha_1		;4079
	ld a,e			;407b
	add a,(hl)			;407c
	jp nc,no_pinta		;407d   ; no: vuelve sin pintar
	jp poste_derecha_2		;4080
poste_derecha_1:
	ld a,e			;4083
	add a,(hl)			;4084
	jp c,no_pinta		;4085   ; si: vuelve sin pintar
	cp 0f8h		;4088
	jp nc,no_pinta		;408a   ; no: vuelve sin pintar
poste_derecha_2:
	inc hl			;408d
pinta_poste:		; Dos bytes de ancho, sin mirar los lados
	ld e,a			;408e
	and 006h		;408f   ; cuatro dibujos, corridos de dos en dos puntos
	add a,l			;4091   ; suma A a HL
	ld l,a			;4092
	adc a,h			;4093
	sub l			;4094
	ld h,a			;4095
	ld a,e			;4096
	and 0f8h		;4097   ; la columna
	rrca			;4099
	rrca			;409a
	rrca			;409b
	ld e,a			;409c
	ld a,(hl)			;409d
	inc hl			;409e
	ld h,(hl)			;409f
	ld l,a			;40a0
	ld a,c			;40a1
	and 00fh		;40a2
	add a,0f0h		;40a4   ; a la direccion en 0xF000
	ld d,a			;40a6
	ld a,c			;40a7
	add a,020h		;40a8
	and 070h		;40aa
	add a,a			;40ac
	add a,e			;40ad
	ld e,a			;40ae
	ld a,000h		;40af   ; sus lineas, puestas por 0x4071
	dec a			;40b1
	sub b			;40b2   ; menos las que tapa la cuesta
	jp c,no_pinta		;40b3   ; no asoma nada
	inc a			;40b6
	ld b,a			;40b7
	ld a,e			;40b8
	and 01fh		;40b9   ; la columna
	add a,002h		;40bb
	sub 020h		;40bd   ; cabe entera?
	jp nc,no_pinta		;40bf   ; no: vuelve sin pintar
	push ix		;40c2
	push de			;40c4
	defb 0ddh,068h	;ld ixl,b		;40c5   ; lo que tapa y lo que pinta, para dos bytes
	ld e,(hl)			;40c7
	inc hl			;40c8
	ld d,(hl)			;40c9
	inc hl			;40ca
	ld c,(hl)			;40cb
	inc hl			;40cc   ; cuatro bytes por linea, sin la pila
	ld b,(hl)			;40cd
	inc hl			;40ce
	ex de,hl			;40cf
	pop de			;40d0
pinta_poste_1:
	ld a,(de)			;40d1
	and h			;40d2
	or l			;40d3
	ld (de),a			;40d4
	inc e			;40d5
	ld a,(de)			;40d6
	and b			;40d7
	or c			;40d8
	ld (de),a			;40d9
	dec e			;40da
	inc d			;40db   ; la linea de debajo
	jp nz,pinta_poste_2		;40dc
	ld a,e			;40df   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;40e0   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;40e2
	ld d,0f0h		;40e3
pinta_poste_2:
	defb 0ddh,02dh	;dec ixl		;40e5
	jp nz,pinta_poste_1		;40e7
	pop ix		;40ea
	exx			;40ec   ; los otros registros
	ret			;40ed
poste_izquierda:		; Lo mismo al otro lado
	ld a,(hl)			;40ee
	cp 006h		;40ef
	ret nz			;40f1
	exx			;40f2   ; los otros registros
	ld d,(iy+000h)		;40f3   ; la linea del suelo a esta distancia
	ld e,(ix+000h)		;40f6   ; el borde izquierdo
	ld a,(ix+001h)		;40f9   ; el borde izquierdo, byte alto
	cp 002h		;40fc
	jp nc,no_pinta		;40fe   ; no: vuelve sin pintar
	exx			;4101   ; los otros registros
	ld a,c			;4102
	exx			;4103   ; los otros registros
	srl a		;4104
	ld l,a			;4106
	add a,a			;4107
	add a,a			;4108
	add a,l			;4109
	add a,a			;410a
	add a,015h		;410b
	ld l,a			;410d
	adc a,042h		;410e
	sub l			;4110
	ld h,a			;4111
	ld a,d			;4112
	sub (iy+038h)		;4113   ; hasta que linea tapan las cuestas
	ld b,a			;4116
	ld a,d			;4117
	sub (hl)			;4118
	ld c,a			;4119
	ld a,(hl)			;411a
	ld (040b0h),a		;411b   ; guarda cuantas lineas tiene el objeto
	inc hl			;411e
	ld a,(ix+001h)		;411f   ; el borde izquierdo, byte alto
	or a			;4122
	jr z,poste_izquierda_1		;4123
	ld a,e			;4125
	sub (hl)			;4126
	jp nc,no_pinta		;4127   ; no: vuelve sin pintar
	cp 0f8h		;412a
	jp nc,no_pinta		;412c   ; no: vuelve sin pintar
	jp poste_izquierda_2		;412f
poste_izquierda_1:
	ld a,e			;4132
	sub (hl)			;4133
	jp c,no_pinta		;4134   ; si: vuelve sin pintar
poste_izquierda_2:
	inc hl			;4137
	jp pinta_poste		;4138   ; dos bytes de ancho

; ----------------------------------------------------------------------
; DATOS tamanios_poste: Las patas del cartel de las 24 horas en cada
;   distancia: altura, margen y cuatro dibujos
;   0x413b..0x41a9  (110 bytes)
DATA_tamanios_poste:
	defb 020h,018h	; 413b
	defw 04211h,04211h,04211h,04211h	; 413d
	defb 01ch,010h	; 4145
	defw 0420dh,0420dh,0420dh,0420dh	; 4147
	defb 016h,008h	; 414f
	defw 04209h,04209h,04209h,04209h	; 4151
	defb 010h,008h	; 4159
	defw 04201h,04201h,04205h,04205h	; 415b
	defb 00ah,008h	; 4163
	defw 041f9h,041f9h,041fdh,041fdh	; 4165
	defb 007h,006h	; 416d
	defw 041e9h,041edh,041f1h,041f5h	; 416f
	defb 005h,006h	; 4177
	defw 041d9h,041ddh,041e1h,041e5h	; 4179
	defb 004h,006h	; 4181
	defw 041c9h,041cdh,041d1h,041d5h	; 4183
	defb 003h,006h	; 418b
	defw 041b9h,041bdh,041c1h,041c5h	; 418d
	defb 003h,006h	; 4195
	defw 041a9h,041adh,041b1h,041b5h	; 4197  -> DATA_postes 0x41ad 0x41b1 0x41b5
	defb 002h,006h	; 419f
	defw 041a9h,041adh,041b1h,041b5h	; 41a1  -> DATA_postes 0x41ad 0x41b1 0x41b5

; ----------------------------------------------------------------------
; DATOS postes: Los dibujos de las patas, de 2 bytes de ancho
;   0x41a9..0x42d7  (302 bytes)
DATA_postes:
	defb 010h,0d7h,000h,0ffh,004h,0f5h,000h,0ffh,001h,0fdh,000h,07fh,000h,0ffh,040h,05fh	; 41a9  ..............@_
	defb 008h,0ebh,000h,0ffh,002h,0fah,000h,0ffh,000h,0feh,080h,0bfh,000h,0ffh,020h,0afh	; 41b9  .............. .
	defb 00ch,0edh,000h,0ffh,003h,0fbh,000h,07fh,000h,0feh,0c0h,01fh,000h,0ffh,030h,0b7h	; 41c9  ..............0.
	defb 00ah,0eah,000h,0ffh,002h,0fah,080h,0bfh,000h,0feh,0a0h,0afh,000h,0ffh,028h,0abh	; 41d9  ..............(.
	defb 058h,0dfh,000h,0ffh,016h,0f7h,000h,0ffh,005h,0fdh,080h,0ffh,001h,0ffh,060h,07fh	; 41e9  X.............`.
	defb 04ch,0cfh,000h,0ffh,004h,0fch,0c0h,0ffh,008h,0f8h,0c0h,0ffh,000h,0ffh,08ch,08fh	; 41f9  L...............
	defb 000h,0ffh,094h,097h,001h,0ffh,02ch,02fh,008h,0f8h,0b0h,0bfh,020h,00ah,0d3h,042h	; 4209  ......,/.... ..B
	defb 0d3h,042h,0d3h,042h,0d3h,042h,01ch,009h,0cfh,042h,0cfh,042h,0cfh,042h,0cfh,042h	; 4219  .B.B.B...B.B.B.B
	defb 016h,008h,0cbh,042h,0cbh,042h,0cbh,042h,0cbh,042h,010h,008h,0c3h,042h,0c3h,042h	; 4229  ...B.B.B.B...B.B
	defb 0c7h,042h,0c7h,042h,00ah,008h,0f9h,041h,0f9h,041h,0fdh,041h,0fdh,041h,007h,007h	; 4239  .B.B...A.A.A.A..
	defb 0e9h,041h,0edh,041h,0f1h,041h,0f5h,041h,005h,006h,0b3h,042h,0b7h,042h,0bbh,042h	; 4249  .A.A.A.A...B.B.B
	defb 0bfh,042h,004h,005h,0a3h,042h,0a7h,042h,0abh,042h,0afh,042h,003h,003h,093h,042h	; 4259  .B...B.B.B.B...B
	defb 097h,042h,09bh,042h,09fh,042h,003h,002h,093h,042h,097h,042h,09bh,042h,09fh,042h	; 4269  .B.B.B...B.B.B.B
	defb 002h,001h,083h,042h,087h,042h,08bh,042h,08fh,042h,080h,0ffh,000h,0ffh,020h,0ffh	; 4279  ...B.B.B.B.... .
	defb 000h,0ffh,008h,0ffh,000h,0ffh,002h,0ffh,000h,0ffh,040h,0ffh,000h,0ffh,010h,0ffh	; 4289  ..........@.....
	defb 000h,0ffh,004h,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,060h,0ffh,000h,0ffh,018h,0ffh	; 4299  ..........`.....
	defb 000h,0ffh,006h,0ffh,000h,0ffh,001h,0ffh,080h,0ffh,050h,0dfh,000h,0ffh,014h,0f7h	; 42a9  ..........P.....
	defb 000h,0ffh,005h,0fdh,000h,0ffh,001h,0ffh,040h,07fh,023h,0e3h,000h,0ffh,002h,0feh	; 42b9  ........@.#.....
	defb 030h,03fh,025h,0e5h,000h,0ffh,025h,0e5h,080h,0ffh,022h,0e2h,0c0h,0ffh	; 42c9  0?%...%..."...

; ======================================================================
; CODIGO 0x42d7..0x4382  (171 bytes)
; ======================================================================


pinta_mandos:		; El indicador de abajo a la derecha y la palanca
	ld hl,0f0fah		;42d7   ; el indicador del volante, abajo a la derecha
	call borra_marca		;42da   ; vacia el indicador
	ld a,0ffh		;42dd
	ld bc,004f7h		;42df
	ld de,000fch		;42e2
pinta_mandos_1:
	add hl,de			;42e5   ; cuatro lineas
	res 1,(hl)		;42e6
	set 0,(hl)		;42e8
	inc l			;42ea
	ld (hl),0ffh		;42eb
	inc l			;42ed
	ld (hl),c			;42ee
	inc l			;42ef
	ld (hl),0ffh		;42f0
	inc l			;42f2
	ld a,(hl)			;42f3
	and 01fh		;42f4
	or 0c0h		;42f6
	ld (hl),a			;42f8
	djnz pinta_mandos_1		;42f9
	add hl,de			;42fb
	call borra_marca		;42fc   ; donde va la marca
	ld a,(08f4dh)		;42ff   ; el volante: de -12 a 12
	neg		;4302
	add a,00ch		;4304
	ld c,a			;4306
	rra			;4307
	rra			;4308
	rra			;4309
	and 007h		;430a
	add a,0fbh		;430c
	ld l,a			;430e
	ld h,0f1h		;430f
	ld a,c			;4311   ; la mascara del punto, en la instruccion res
	and 007h		;4312
	xor 007h		;4314
	add a,a			;4316
	add a,a			;4317
	add a,a			;4318
	or 086h		;4319
	ld (pinta_mandos_2+1),a		;431b   ; guarda la mascara del bit que se apaga
	ld b,004h		;431e
pinta_mandos_2:
	res 0,(hl)		;4320
	inc h			;4322
	djnz pinta_mandos_2		;4323
	ld a,(08f3ch)		;4325   ; la palanca se mueve sola
	ld hl,08f3dh		;4328   ; la palanca del cambio, de 0 (corta) a 4 (larga)
	add a,(hl)			;432b
	cp 005h		;432c   ; ha llegado a un tope?
	jr nc,pinta_mandos_3		;432e
	ld (hl),a			;4330
	jr pinta_mandos_4		;4331
pinta_mandos_3:
	xor a			;4333   ; llego: quieta
	ld (08f3ch),a		;4334   ; guarda hacia donde se mueve la palanca del cambio
pinta_mandos_4:
	ld a,(hl)			;4337   ; por 48, lo que mide cada dibujo
	add a,a			;4338
	add a,a			;4339
	add a,a			;433a
	add a,a			;433b
	ld l,a			;433c
	add a,a			;433d
	add a,l			;433e
	add a,010h		;433f
	ld l,a			;4341
	adc a,094h		;4342
	sub l			;4344
	ld h,a			;4345
	ld (0436eh),sp		;4346   ; guarda la pila, que hace de puntero
	ld sp,hl			;434a
	ld hl,0f0c2h		;434b   ; la caja de la palanca
	ld b,008h		;434e
pinta_mandos_5:
	pop de			;4350   ; la caja de la palanca, dos bytes por linea
	ld (hl),e			;4351
	inc l			;4352
	ld (hl),d			;4353
	inc h			;4354
	pop de			;4355   ; una linea de ida y otra de vuelta
	ld (hl),d			;4356
	dec l			;4357
	ld (hl),e			;4358
	inc h			;4359
	djnz pinta_mandos_5		;435a   ; 16 lineas
	ld hl,0f0e2h		;435c
	ld b,004h		;435f
pinta_mandos_6:
	pop de			;4361   ; y las otras ocho
	ld (hl),e			;4362
	inc l			;4363
	ld (hl),d			;4364
	inc h			;4365
	pop de			;4366
	ld (hl),d			;4367
	dec l			;4368
	ld (hl),e			;4369
	inc h			;436a
	djnz pinta_mandos_6		;436b   ; ocho lineas mas
	ld sp,00000h		;436d   ; devuelve la pila
	ret			;4370
borra_marca:		; Vacia el indicador
	ld a,(hl)			;4371
	and 0fch		;4372   ; los dos ultimos bits, fuera
	ld (hl),a			;4374
	xor a			;4375
	inc l			;4376   ; tres bytes a cero
	ld (hl),a			;4377
	inc l			;4378
	ld (hl),a			;4379
	inc l			;437a
	ld (hl),a			;437b
	inc l			;437c
	ld a,(hl)			;437d
	and 01fh		;437e   ; y los tres primeros del ultimo
	ld (hl),a			;4380
	ret			;4381

; ----------------------------------------------------------------------
; DATOS coche_llano: El coche en llano: cuatro vistas de 32 lineas por 6
;   bytes, en parejas de mascara y dibujo
;   0x4382..0x4982  (1536 bytes)

; ----------------------------------------------------------------------
; =====  Graficos de la carrera  =====
; ----------------------------------------------------------------------
DATA_coche_llano:
	defb 0ffh,000h,0ffh,000h,0f0h,000h,00fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4382  ................
	defb 0cfh,00fh,0f3h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0bch,03ch,03dh,03ch	; 4392  .............<=<
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,061h,061h,086h,086h,0ffh,000h,0ffh,000h	; 43a2  ........aa......
	defb 0ffh,000h,0feh,000h,0c1h,0c1h,083h,083h,07fh,000h,0ffh,000h,0ffh,000h,080h,000h	; 43b2  ................
	defb 083h,083h,0c1h,0c1h,001h,000h,0ffh,000h,0eeh,000h,07fh,07fh,085h,085h,061h,061h	; 43c2  ..............aa
	defb 0feh,0feh,077h,000h,0d5h,011h,083h,083h,04ah,04ah,0b2h,0b2h,0c1h,0c1h,0abh,088h	; 43d2  ..w.....JJ......
	defb 0d2h,012h,001h,001h,0b5h,0b5h,05dh,05dh,080h,080h,04bh,048h,0ddh,01dh,055h,055h	; 43e2  ......]]..KH..UU
	defb 0eah,0eah,0afh,0afh,0aah,0aah,0bbh,0b8h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 43f2  ................
	defb 0ffh,0ffh,0fbh,0f8h,0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,00bh,008h	; 4402  ................
	defb 0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d7h,017h,077h,077h	; 4412  ..............ww
	defb 070h,070h,00eh,00eh,0eeh,0eeh,0ebh,0e8h,0dah,01ah,0abh,0abh,080h,080h,001h,001h	; 4422  pp..............
	defb 0d5h,0d5h,05bh,058h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h	; 4432  ..[X............
	defb 0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,00bh,008h,0dfh,01fh,0ffh,0ffh	; 4442  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d0h,010h,037h,037h,07eh,07eh,07eh,07eh	; 4452  ..........77~~~~
	defb 0ech,0ech,00bh,008h,0d0h,010h,031h,031h,040h,040h,002h,002h,08ch,08ch,00bh,008h	; 4462  ......11@@......
	defb 0dfh,01fh,0ffh,0ffh,0bfh,0bfh,0fdh,0fdh,0ffh,0ffh,0fbh,0f8h,0dfh,01fh,0ffh,0ffh	; 4472  ................
	defb 0d2h,0d2h,04bh,04bh,0ffh,0ffh,0fbh,0f8h,0ddh,01dh,0dfh,0dfh,0edh,0edh,0b7h,0b7h	; 4482  ..KK............
	defb 0fbh,0fbh,0bbh,0b8h,0dah,01ah,0abh,0abh,0fbh,0fbh,0dfh,0dfh,0d5h,0d5h,05bh,058h	; 4492  ..............[X
	defb 0efh,00fh,0ffh,0ffh,0f5h,0f5h,0afh,0afh,0ffh,0ffh,0f7h,0f0h,0f7h,007h,0fch,0fch	; 44a2  ................
	defb 020h,020h,004h,004h,03fh,03fh,0efh,0e0h,0f7h,007h,057h,057h,0ffh,0ffh,0ffh,0ffh	; 44b2    ..??....WW....
	defb 0eah,0eah,0efh,0e0h,0f7h,007h,0adh,0adh,0ffh,0ffh,0ffh,0ffh,0b5h,0b5h,0efh,0e0h	; 44c2  ................
	defb 0f7h,007h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0efh,0e0h,0ebh,00bh,0fbh,0fbh	; 44d2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,0d3h,0d0h,0ddh,01dh,007h,007h,0ffh,0ffh,0ffh,0ffh	; 44e2  ................
	defb 0e0h,0e0h,0bdh,0bch,0aah,02ah,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,056h,056h	; 44f2  .....*........VV
	defb 0ffh,000h,0ffh,000h,0f8h,000h,00fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4502  ................
	defb 0e7h,007h,0f3h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dch,01ch,03dh,03ch	; 4512  ..............=<
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b1h,031h,08eh,08eh,0ffh,000h,0ffh,000h	; 4522  .........1......
	defb 0ffh,000h,0ffh,000h,043h,043h,083h,083h,07fh,000h,0ffh,000h,0ffh,000h,080h,000h	; 4532  ....CC..........
	defb 085h,085h,0c5h,0c5h,000h,000h,01fh,000h,0feh,000h,07fh,07fh,05ah,05ah,0e3h,0e3h	; 4542  ............ZZ..
	defb 0ffh,0ffh,0efh,0e0h,0edh,001h,081h,081h,0b5h,0b5h,075h,075h,0c0h,0c0h,05fh,040h	; 4552  ..........uu.._@
	defb 0d2h,012h,001h,001h,06ah,06ah,0bbh,0bbh,080h,080h,0efh,0e0h,0dah,01ah,0abh,0abh	; 4562  ....jj..........
	defb 0f5h,0f5h,07fh,07fh,054h,054h,0efh,0e0h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4572  ....TT..........
	defb 0ffh,0ffh,0efh,0e0h,0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,06fh,060h	; 4582  ..............o`
	defb 0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d7h,017h,076h,076h	; 4592  ..............vv
	defb 0e0h,0e0h,03bh,03bh,077h,077h,06fh,060h,0dah,01ah,0abh,0abh,000h,000h,006h,006h	; 45a2  ..;;wwo`........
	defb 0aah,0aah,0efh,0e0h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h	; 45b2  ................
	defb 0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,06fh,060h,0dfh,01fh,0ffh,0ffh	; 45c2  ..........o`....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d0h,010h,02eh,02eh,0f9h,0f9h,0fbh,0fbh	; 45d2  ................
	defb 040h,040h,05fh,040h,0d0h,010h,022h,022h,080h,080h,00ah,00ah,040h,040h,05fh,040h	; 45e2  @@_@..""....@@_@
	defb 0dfh,01fh,0ffh,0ffh,07fh,07fh,0f7h,0f7h,0ffh,0ffh,0dfh,0c0h,0efh,00fh,0ffh,0ffh	; 45f2  ................
	defb 0bch,0bch,0efh,0efh,0ffh,0ffh,0dfh,0c0h,0eeh,00eh,0efh,0efh,0d6h,0d6h,06fh,06fh	; 4602  ..............oo
	defb 0eeh,0eeh,0dfh,0c0h,0f5h,005h,055h,055h,0efh,0efh,01fh,01fh,055h,055h,05fh,040h	; 4612  ......UU....UU_@
	defb 0f7h,007h,0ffh,0ffh,0e6h,0e6h,05fh,05fh,0ffh,0ffh,0dfh,0c0h,0fbh,003h,0feh,0feh	; 4622  ......__........
	defb 040h,040h,008h,008h,07fh,07fh,0dfh,0c0h,0fbh,003h,057h,057h,0ffh,0ffh,0ffh,0ffh	; 4632  @@........WW....
	defb 0d5h,0d5h,05fh,040h,0fbh,003h,0aeh,0aeh,0ffh,0ffh,0ffh,0ffh,06ah,06ah,0dfh,0c0h	; 4642  .._@........jj..
	defb 0fbh,003h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,0dfh,0c0h,0fbh,003h,0fdh,0fdh	; 4652  ................
	defb 0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0bfh,080h,0f5h,005h,003h,003h,0ffh,0ffh,0ffh,0ffh	; 4662  ................
	defb 0c0h,0c0h,0dfh,0c0h,0ffh,00ah,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0eeh,0eeh,0bfh,080h	; 4672  ................
	defb 0ffh,000h,0ffh,000h,0feh,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4682  ................
	defb 0f9h,001h,0fbh,0f8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e6h,006h,01eh,01eh	; 4692  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d9h,019h,087h,087h,07fh,000h,0ffh,000h	; 46a2  ................
	defb 0ffh,000h,0ffh,000h,0a3h,023h,083h,083h,0bfh,080h,0ffh,000h,0ffh,000h,0e0h,000h	; 46b2  .....#..........
	defb 04eh,04eh,0c3h,0c3h,080h,080h,007h,000h,0ffh,000h,09fh,01fh,0b5h,0b5h,061h,061h	; 46c2  NN............aa
	defb 0ffh,0ffh,0fbh,0f8h,0f7h,000h,060h,060h,0eah,0eah,0bah,0bah,0e0h,0e0h,017h,010h	; 46d2  ......``........
	defb 0eah,008h,080h,080h,0d5h,0d5h,05dh,05dh,0c0h,0c0h,03bh,038h,0ech,00ch,0d5h,0d5h	; 46e2  ......]]..;8....
	defb 0eah,0eah,0bfh,0bfh,0aah,0aah,0bbh,0b8h,0efh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 46f2  ................
	defb 0ffh,0ffh,0fbh,0f8h,0e8h,008h,000h,000h,001h,001h,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h	; 4702  ................
	defb 0efh,00fh,0ffh,0ffh,0feh,0feh,000h,000h,000h,000h,03bh,038h,0ebh,00bh,0bbh,0bbh	; 4712  ..........;8....
	defb 079h,079h,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0edh,00dh,055h,055h,080h,080h,07fh,07fh	; 4722  yy........UU....
	defb 077h,077h,07bh,078h,0efh,00fh,0ffh,0ffh,0ffh,0ffh,002h,002h,0aah,0aah,0fbh,0f8h	; 4732  ww{x............
	defb 0e8h,008h,000h,000h,001h,001h,0feh,0feh,0ffh,0ffh,0fbh,0f8h,0efh,00fh,0ffh,0ffh	; 4742  ................
	defb 0feh,0feh,000h,000h,000h,000h,037h,030h,0e8h,008h,017h,017h,07dh,07dh,0ffh,0ffh	; 4752  ......70....}}..
	defb 0ffh,0ffh,0f7h,0f0h,0e8h,008h,011h,011h,040h,040h,07dh,07dh,0a0h,0a0h,037h,030h	; 4762  ........@@}}..70
	defb 0efh,00fh,0ffh,0ffh,0bfh,0bfh,005h,005h,020h,020h,037h,030h,0f7h,007h,0ffh,0ffh	; 4772  ........  70....
	defb 0deh,0deh,07bh,07bh,0ffh,0ffh,0f7h,0f0h,0fbh,003h,0ffh,0ffh,0ebh,0ebh,037h,037h	; 4782  ..{{..........77
	defb 0ffh,0ffh,077h,070h,0fah,002h,0afh,0afh,0f7h,0f7h,08fh,08fh,0d6h,0d6h,0afh,0a0h	; 4792  ..wp............
	defb 0fdh,001h,0d5h,0d5h,063h,063h,02fh,02fh,0aah,0aah,0afh,0a0h,0fdh,001h,0ffh,0ffh	; 47a2  ....cc//........
	defb 07ch,07ch,004h,004h,07fh,07fh,0b7h,0b0h,0fdh,001h,0ffh,0ffh,07fh,07fh,0ffh,0ffh	; 47b2  ||..............
	defb 0efh,0efh,0afh,0a0h,0fdh,001h,0d5h,0d5h,07fh,07fh,0ffh,0ffh,055h,055h,0f7h,0f0h	; 47c2  ............UU..
	defb 0feh,000h,0fah,0fah,0ffh,0ffh,0ffh,0ffh,07eh,07eh,0efh,0e0h,0fch,000h,001h,001h	; 47d2  ........~~......
	defb 0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0d7h,0d0h,0fah,002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 47e2  ................
	defb 0c0h,0c0h,06fh,060h,0f5h,005h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,057h,050h	; 47f2  ..o`..........WP
	defb 0ffh,000h,0ffh,000h,0feh,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4802  ................
	defb 0f9h,001h,0f9h,0f8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0e6h,006h,01eh,01eh	; 4812  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dbh,01bh,007h,007h,07fh,000h,0ffh,000h	; 4822  ................
	defb 0ffh,000h,0ffh,000h,0a7h,027h,003h,003h,0bfh,080h,0ffh,000h,0ffh,000h,0f0h,000h	; 4832  .....'..........
	defb 05fh,05fh,083h,083h,080h,080h,003h,000h,0ffh,000h,0cfh,00fh,0b5h,0b5h,0e1h,0e1h	; 4842  __..............
	defb 0ffh,0ffh,0fdh,0fch,0f7h,000h,0b0h,030h,0eah,0eah,0fah,0fah,0e0h,0e0h,00bh,008h	; 4852  .......0........
	defb 0ebh,008h,040h,040h,0d5h,0d5h,07dh,07dh,0c0h,0c0h,01dh,01ch,0ech,00ch,055h,055h	; 4862  ..@@..}}......UU
	defb 0eah,0eah,0ffh,0ffh,0eah,0eah,0beh,0beh,0efh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4872  ................
	defb 0ffh,0ffh,0feh,0feh,0e8h,008h,000h,000h,001h,001h,0ffh,0ffh,0ffh,0ffh,0fah,0fah	; 4882  ................
	defb 0efh,00fh,0ffh,0ffh,0feh,0feh,000h,000h,000h,000h,07ah,07ah,0ebh,00bh,0bbh,0bbh	; 4892  ..........zz....
	defb 079h,079h,0ffh,0ffh,0ffh,0ffh,0fah,0fah,0edh,00dh,055h,055h,080h,080h,07fh,07fh	; 48a2  yy........UU....
	defb 077h,077h,07ah,07ah,0efh,00fh,0ffh,0ffh,0ffh,0ffh,002h,002h,0aah,0aah,0fdh,0fch	; 48b2  wwzz............
	defb 0e8h,008h,000h,000h,001h,001h,0feh,0feh,0ffh,0ffh,0fdh,0fch,0efh,00fh,0ffh,0ffh	; 48c2  ................
	defb 0feh,0feh,000h,000h,000h,000h,07dh,07ch,0e8h,008h,036h,036h,0fdh,0fdh,0ffh,0ffh	; 48d2  ......}|..66....
	defb 0ffh,0ffh,0fbh,0f8h,0e8h,008h,032h,032h,0c0h,0c0h,07dh,07dh,040h,040h,07bh,078h	; 48e2  ......22..}}@@{x
	defb 0efh,00fh,0ffh,0ffh,07fh,07fh,004h,004h,040h,040h,07bh,078h,0f7h,007h,0ffh,0ffh	; 48f2  ........@@{x....
	defb 098h,098h,07bh,07bh,0ffh,0ffh,0f7h,0f0h,0fbh,003h,0ffh,0ffh,0e6h,0e6h,037h,037h	; 4902  ..{{..........77
	defb 0ffh,0ffh,0b7h,0b0h,0fah,002h,0afh,0afh,0efh,0efh,04fh,04fh,0d7h,0d7h,037h,030h	; 4912  ..........OO..70
	defb 0fdh,001h,0f5h,0f5h,0e6h,0e6h,0efh,0efh,0abh,0abh,02fh,020h,0fdh,001h,0ffh,0ffh	; 4922  ........../ ....
	defb 0b8h,0b8h,004h,004h,07fh,07fh,037h,030h,0fdh,001h,0afh,0afh,0ffh,0ffh,0ffh,0ffh	; 4932  ......70........
	defb 0efh,0efh,0afh,0a0h,0fdh,001h,0d5h,0d5h,0bfh,0bfh,0ffh,0ffh,055h,055h,0f7h,0f0h	; 4942  ............UU..
	defb 0feh,000h,0feh,0feh,07fh,07fh,0ffh,0ffh,07eh,07eh,0efh,0e0h,0fdh,000h,001h,001h	; 4952  ........~~......
	defb 0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0d7h,0d0h,0fah,002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4962  ................
	defb 0c0h,0c0h,06fh,060h,0f5h,005h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,057h,050h	; 4972  ..o`..........WP

; ----------------------------------------------------------------------
; DATOS coche_cuestas: El coche cuesta abajo y cuesta arriba, ocho vistas; la
;   primera es tambien el rival mas cercano
;   0x4982..0x5584  (3074 bytes)
DATA_coche_cuestas:
	defb 020h,006h,0ffh,000h,0ffh,000h,0fch,000h,03fh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4982   .......?.......
	defb 0ffh,000h,0e3h,003h,0c7h,0c0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0dfh,01fh	; 4992  ................
	defb 0fbh,0f8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b8h,038h,01dh,01ch,0ffh,000h	; 49a2  ...........8....
	defb 0ffh,000h,0ffh,000h,0ffh,000h,060h,060h,006h,006h,0ffh,000h,0ffh,000h,0ffh,000h	; 49b2  ......``........
	defb 080h,000h,041h,041h,082h,082h,001h,000h,0ffh,000h,0feh,000h,07fh,07fh,081h,081h	; 49c2  ..AA............
	defb 081h,081h,0feh,0feh,07fh,000h,0fdh,001h,083h,083h,083h,083h,0c1h,0c1h,0c1h,0c1h	; 49d2  ................
	defb 0bfh,080h,0eah,002h,001h,001h,0c7h,0c7h,063h,063h,080h,080h,057h,040h,0d4h,014h	; 49e2  ........cc..W@..
	defb 001h,001h,0aeh,0aeh,0b5h,0b5h,080h,080h,02bh,028h,0d6h,016h,0aah,0aah,0fdh,0fdh	; 49f2  ........+(......
	defb 05fh,05fh,055h,055h,06bh,068h,0dfh,01fh,0ffh,0ffh,0fah,0fah,0bfh,0bfh,0ffh,0ffh	; 4a02  __UUkh..........
	defb 0fbh,0f8h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d0h,010h	; 4a12  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00bh,008h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh	; 4a22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d7h,017h,077h,077h,070h,070h,00eh,00eh,0eeh,0eeh	; 4a32  ........wwpp....
	defb 0ebh,0e8h,0dah,01ah,0abh,0abh,080h,080h,001h,001h,0d5h,0d5h,05bh,058h,0dfh,01fh	; 4a42  ............[X..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d0h,010h,000h,000h,000h,000h	; 4a52  ................
	defb 000h,000h,000h,000h,00bh,008h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4a62  ................
	defb 0fbh,0f8h,0d0h,010h,037h,037h,07eh,07eh,07eh,07eh,0ech,0ech,00bh,008h,0d0h,010h	; 4a72  ....77~~~~......
	defb 031h,031h,040h,040h,002h,002h,08ch,08ch,00bh,008h,0dfh,01fh,0ffh,0ffh,0bfh,0bfh	; 4a82  11@@............
	defb 0fdh,0fdh,0ffh,0ffh,0fbh,0f8h,0dfh,01fh,0ffh,0ffh,0d2h,0d2h,04bh,04bh,0ffh,0ffh	; 4a92  ............KK..
	defb 0fbh,0f8h,0ddh,01dh,0dfh,0dfh,0edh,0edh,0b7h,0b7h,0fbh,0fbh,0bbh,0b8h,0dah,01ah	; 4aa2  ................
	defb 0abh,0abh,0fbh,0fbh,0dfh,0dfh,0d5h,0d5h,05bh,058h,0efh,00fh,0ffh,0ffh,0f5h,0f5h	; 4ab2  ........[X......
	defb 0afh,0afh,0ffh,0ffh,0f7h,0f0h,0f7h,007h,0adh,0adh,0ffh,0ffh,0ffh,0ffh,0b5h,0b5h	; 4ac2  ................
	defb 0efh,0e0h,0f7h,007h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0efh,0e0h,0ebh,00bh	; 4ad2  ................
	defb 0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,0d7h,0d0h,0ddh,01dh,007h,007h,0ffh,0ffh	; 4ae2  ................
	defb 0ffh,0ffh,0e0h,0e0h,0bbh,0b8h,0aah,02ah,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4af2  .......*........
	defb 055h,054h,0ffh,000h,0ffh,000h,0f8h,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4b02  UT..............
	defb 0ffh,000h,0e7h,007h,0f9h,0f8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d8h,018h	; 4b12  ................
	defb 01eh,01eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0a0h,020h,007h,007h,07fh,000h	; 4b22  ........... ....
	defb 0ffh,000h,0ffh,000h,0ffh,000h,043h,043h,003h,003h,07fh,000h,0ffh,000h,0ffh,000h	; 4b32  ......CC........
	defb 080h,000h,087h,087h,001h,001h,080h,080h,01fh,000h,0feh,000h,07fh,07fh,04bh,04bh	; 4b42  ..............KK
	defb 083h,083h,0ffh,0ffh,0efh,0e0h,0fdh,001h,081h,081h,0b5h,0b5h,095h,095h,0c0h,0c0h	; 4b52  ................
	defb 05fh,040h,0eah,002h,001h,001h,06ah,06ah,0ebh,0ebh,080h,080h,0efh,0e0h,0d2h,012h	; 4b62  _@....jj........
	defb 001h,001h,0d5h,0d5h,077h,077h,000h,000h,0efh,0e0h,0d6h,016h,0abh,0abh,0eah,0eah	; 4b72  ....ww..........
	defb 0ffh,0ffh,055h,055h,0efh,0e0h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4b82  ..UU............
	defb 0efh,0e0h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d0h,010h	; 4b92  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,06fh,060h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh	; 4ba2  ........o`......
	defb 0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d7h,017h,076h,076h,0e0h,0e0h,03bh,03bh,077h,077h	; 4bb2  ........vv..;;ww
	defb 06fh,060h,0dah,01ah,0abh,0abh,000h,000h,006h,006h,0aah,0aah,0efh,0e0h,0dfh,01fh	; 4bc2  o`..............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d0h,010h,000h,000h,000h,000h	; 4bd2  ................
	defb 000h,000h,000h,000h,05fh,040h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4be2  ...._@..........
	defb 0dfh,0c0h,0d0h,010h,02eh,02eh,0f9h,0f9h,0fbh,0fbh,040h,040h,05fh,040h,0d0h,010h	; 4bf2  ..........@@_@..
	defb 022h,022h,080h,080h,00ah,00ah,040h,040h,05fh,040h,0dfh,01fh,0ffh,0ffh,07fh,07fh	; 4c02  ""....@@_@......
	defb 0f7h,0f7h,0ffh,0ffh,0dfh,0c0h,0efh,00fh,0ffh,0ffh,0bch,0bch,0efh,0efh,0ffh,0ffh	; 4c12  ................
	defb 05fh,040h,0eeh,00eh,0efh,0efh,0d6h,0d6h,06fh,06fh,0eeh,0eeh,0dfh,0c0h,0f5h,005h	; 4c22  _@......oo......
	defb 055h,055h,0efh,0efh,01fh,01fh,055h,055h,05fh,040h,0f7h,007h,0ffh,0ffh,0e6h,0e6h	; 4c32  UU....UU_@......
	defb 05fh,05fh,0ffh,0ffh,0dfh,0c0h,0fbh,003h,0feh,0feh,040h,040h,008h,008h,07fh,07fh	; 4c42  __........@@....
	defb 0dfh,0c0h,0fbh,003h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,0dfh,0c0h,0fbh,003h	; 4c52  ................
	defb 0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0bfh,080h,0f5h,005h,003h,003h,0ffh,0ffh	; 4c62  ................
	defb 0ffh,0ffh,0c0h,0c0h,0dfh,0c0h,0eah,00ah,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0eeh,0eeh	; 4c72  ................
	defb 03fh,000h,0ffh,000h,0ffh,000h,0fch,000h,003h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4c82  ?...............
	defb 0ffh,000h,0f3h,003h,0fch,0fch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ech,00ch	; 4c92  ................
	defb 00fh,00fh,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d0h,010h,003h,003h,0bfh,080h	; 4ca2  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0a1h,021h,081h,081h,0dfh,0c0h,0ffh,000h,0ffh,000h	; 4cb2  .......!........
	defb 0e0h,000h,047h,047h,080h,080h,0c0h,0c0h,003h,000h,0ffh,000h,09fh,01fh,0adh,0adh	; 4cc2  ..GG............
	defb 0c1h,0c1h,0ffh,0ffh,0fdh,0fch,0ffh,000h,060h,060h,0dah,0dah,0e2h,0e2h,0f0h,0f0h	; 4cd2  ........``......
	defb 005h,004h,0feh,000h,080h,080h,0f5h,0f5h,071h,071h,0e0h,0e0h,01bh,018h,0f6h,000h	; 4ce2  ........qq......
	defb 080h,080h,0eah,0eah,0abh,0abh,0c0h,0c0h,01bh,018h,0e9h,009h,055h,055h,0f5h,0f5h	; 4cf2  ............UU..
	defb 05fh,05fh,0eah,0eah,0bdh,0bch,0edh,00dh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4d02  __..............
	defb 0f5h,0f4h,0efh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f5h,0f4h,0e8h,008h	; 4d12  ................
	defb 000h,000h,001h,001h,0ffh,0ffh,0ffh,0ffh,0f5h,0f4h,0efh,00fh,0ffh,0ffh,0feh,0feh	; 4d22  ................
	defb 000h,000h,000h,000h,035h,034h,0ebh,00bh,0bbh,0bbh,079h,079h,0ffh,0ffh,0ffh,0ffh	; 4d32  ....54....yy....
	defb 0f5h,0f4h,0edh,00dh,055h,055h,080h,080h,07fh,07fh,077h,077h,07dh,07ch,0efh,00fh	; 4d42  ....UU....ww}|..
	defb 0ffh,0ffh,0ffh,0ffh,002h,002h,0aah,0aah,0fbh,0f8h,0e8h,008h,000h,000h,001h,001h	; 4d52  ................
	defb 0feh,0feh,0ffh,0ffh,0fbh,0f8h,0efh,00fh,0ffh,0ffh,0feh,0feh,000h,000h,000h,000h	; 4d62  ................
	defb 03bh,038h,0e8h,008h,017h,017h,07dh,07dh,0ffh,0ffh,0ffh,0ffh,0f7h,0f0h,0e8h,008h	; 4d72  ;8....}}........
	defb 011h,011h,040h,040h,07dh,07dh,0a0h,0a0h,037h,030h,0efh,00fh,0ffh,0ffh,0bfh,0bfh	; 4d82  ..@@}}..70......
	defb 005h,005h,020h,020h,037h,030h,0f7h,007h,0ffh,0ffh,0deh,0deh,07bh,07bh,0ffh,0ffh	; 4d92  ..  70......{{..
	defb 0efh,0e0h,0fbh,003h,0ffh,0ffh,0ebh,0ebh,037h,037h,0ffh,0ffh,06fh,060h,0fah,002h	; 4da2  ........77..o`..
	defb 0afh,0afh,0f7h,0f7h,08fh,08fh,0d7h,0d7h,0b7h,0b0h,0fdh,001h,0d5h,0d5h,063h,063h	; 4db2  ..............cc
	defb 02fh,02fh,0abh,0abh,0afh,0a0h,0fdh,001h,0fdh,0fdh,07fh,07fh,0ffh,0ffh,07fh,07fh	; 4dc2  //..............
	defb 0f7h,0f0h,0feh,000h,0feh,0feh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,0efh,0e0h,0fdh,000h	; 4dd2  ................
	defb 001h,001h,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0d7h,0d0h,0fah,002h,0ffh,0ffh,0ffh,0ffh	; 4de2  ................
	defb 0ffh,0ffh,0c0h,0c0h,06fh,060h,0ffh,005h,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h	; 4df2  ....o`..........
	defb 057h,050h,0ffh,000h,0ffh,000h,0fch,000h,007h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4e02  WP..............
	defb 0ffh,000h,0f3h,003h,0f9h,0f8h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0eeh,00eh	; 4e12  ................
	defb 00eh,00eh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d8h,018h,003h,003h,07fh,000h	; 4e22  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0a3h,023h,001h,001h,0bfh,080h,0ffh,000h,0ffh,000h	; 4e32  .......#........
	defb 0f0h,000h,047h,047h,000h,000h,080h,080h,003h,000h,0ffh,000h,0cfh,00fh,0adh,0adh	; 4e42  ..GG............
	defb 080h,080h,0ffh,0ffh,0fdh,0fch,0ffh,000h,0b0h,030h,0dah,0dah,0c5h,0c5h,0e0h,0e0h	; 4e52  .........0......
	defb 00bh,008h,0ffh,000h,040h,040h,0f5h,0f5h,072h,072h,0c0h,0c0h,01dh,01ch,0f7h,000h	; 4e62  ....@@..rr......
	defb 040h,040h,0eah,0eah,0b9h,0b9h,0c0h,0c0h,03eh,03eh,0eah,008h,0d5h,0d5h,0f5h,0f5h	; 4e72  @@......>>......
	defb 05fh,05fh,0eah,0eah,0beh,0beh,0edh,00dh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4e82  __..............
	defb 0fah,0fah,0efh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fah,0fah,0e8h,008h	; 4e92  ................
	defb 000h,000h,001h,001h,0ffh,0ffh,0ffh,0ffh,0fah,0fah,0efh,00fh,0ffh,0ffh,0feh,0feh	; 4ea2  ................
	defb 000h,000h,000h,000h,07ah,07ah,0ebh,00bh,0bbh,0bbh,079h,079h,0ffh,0ffh,0ffh,0ffh	; 4eb2  ....zz....yy....
	defb 0fdh,0fch,0edh,00dh,055h,055h,080h,080h,07fh,07fh,077h,077h,07dh,07ch,0efh,00fh	; 4ec2  ....UU....ww}|..
	defb 0ffh,0ffh,0ffh,0ffh,002h,002h,0aah,0aah,0fdh,0fch,0e8h,008h,000h,000h,001h,001h	; 4ed2  ................
	defb 0feh,0feh,0ffh,0ffh,0fbh,0f8h,0efh,00fh,0ffh,0ffh,0feh,0feh,000h,000h,000h,000h	; 4ee2  ................
	defb 07bh,078h,0e8h,008h,036h,036h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0e8h,008h	; 4ef2  {x..66..........
	defb 032h,032h,0c0h,0c0h,07dh,07dh,040h,040h,077h,070h,0efh,00fh,0ffh,0ffh,07fh,07fh	; 4f02  22..}}@@wp......
	defb 004h,004h,040h,040h,077h,070h,0f7h,007h,0ffh,0ffh,098h,098h,07bh,07bh,0ffh,0ffh	; 4f12  ..@@wp......{{..
	defb 0f7h,0f0h,0fbh,003h,0ffh,0ffh,0e6h,0e6h,037h,037h,0ffh,0ffh,02fh,020h,0fah,002h	; 4f22  ........77../ ..
	defb 0afh,0afh,0efh,0efh,04fh,04fh,0d7h,0d7h,037h,030h,0fdh,001h,0ffh,0ffh,0e6h,0e6h	; 4f32  ....OO..70......
	defb 0efh,0efh,0ffh,0ffh,0afh,0a0h,0fdh,001h,0d5h,0d5h,0bfh,0bfh,0ffh,0ffh,055h,055h	; 4f42  ..............UU
	defb 0f7h,0f0h,0feh,000h,0feh,0feh,07fh,07fh,0ffh,0ffh,07eh,07eh,0efh,0e0h,0fdh,000h	; 4f52  ..........~~....
	defb 001h,001h,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0d7h,0d0h,0fah,002h,0ffh,0ffh,0ffh,0ffh	; 4f62  ................
	defb 0ffh,0ffh,0ffh,0c0h,0efh,060h,0f5h,005h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h	; 4f72  .....`..........
	defb 0ffh,050h,0ffh,000h,0ffh,000h,0f8h,000h,01fh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 4f82  .P..............
	defb 0ffh,000h,0e7h,007h,0e7h,0e0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0d9h,019h	; 4f92  ................
	defb 09bh,098h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0a3h,023h,0c5h,0c4h,0ffh,000h	; 4fa2  ...........#....
	defb 0f7h,000h,0d7h,010h,080h,000h,046h,046h,0a2h,0a2h,001h,000h,0ebh,008h,0d7h,010h	; 4fb2  ......FF........
	defb 07fh,07fh,0edh,0edh,057h,057h,0feh,0feh,06bh,008h,0d8h,018h,083h,083h,0fah,0fah	; 4fc2  ....WW..k.......
	defb 0afh,0afh,0c1h,0c1h,09bh,098h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 4fd2  ................
	defb 0fbh,0f8h,0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,00bh,008h,0dfh,01fh	; 4fe2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d7h,017h,077h,077h,070h,070h	; 4ff2  ............wwpp
	defb 00eh,00eh,0eeh,0eeh,0ebh,0e8h,0dah,01ah,0abh,0abh,080h,080h,001h,001h,0d5h,0d5h	; 5002  ................
	defb 05bh,058h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d0h,010h	; 5012  [X..............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00bh,008h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh	; 5022  ................
	defb 0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0d0h,010h,037h,037h,07eh,07eh,07eh,07eh,0ech,0ech	; 5032  ........77~~~~..
	defb 00bh,008h,0d0h,010h,031h,031h,040h,040h,002h,002h,08ch,08ch,00bh,008h,0dfh,01fh	; 5042  ....11@@........
	defb 0ffh,0ffh,0bfh,0bfh,0fdh,0fdh,0ffh,0ffh,0fbh,0f8h,0dfh,01fh,0ffh,0ffh,0d2h,0d2h	; 5052  ................
	defb 04bh,04bh,0ffh,0ffh,0fbh,0f8h,0ddh,01dh,0dfh,0dfh,0edh,0edh,0b7h,0b7h,0fbh,0fbh	; 5062  KK..............
	defb 0bbh,0b8h,0dah,01ah,0abh,0abh,0fbh,0fbh,0dfh,0dfh,0d5h,0d5h,05bh,058h,0efh,00fh	; 5072  ............[X..
	defb 0ffh,0ffh,0f5h,0f5h,0afh,0afh,0ffh,0ffh,0f7h,0f0h,0f7h,007h,0fch,0fch,020h,020h	; 5082  ..............  
	defb 004h,004h,03fh,03fh,0efh,0e0h,0efh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5092  ..??............
	defb 0f7h,0f0h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0f7h,007h	; 50a2  ................
	defb 057h,057h,0ffh,0ffh,0ffh,0ffh,0eah,0eah,0efh,0e0h,0f7h,007h,0adh,0adh,0ffh,0ffh	; 50b2  WW..............
	defb 0ffh,0ffh,0b5h,0b5h,0efh,0e0h,0f7h,007h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh	; 50c2  ................
	defb 0efh,0e0h,0ebh,00bh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,0d7h,0d0h,0ddh,01dh	; 50d2  ................
	defb 007h,007h,0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,0bbh,0b8h,0aah,02ah,0ffh,0ffh,0ffh,0ffh	; 50e2  ...........*....
	defb 0ffh,0ffh,0ffh,0ffh,055h,054h,077h,077h,05fh,05fh,0ffh,0ffh,0ffh,0ffh,0fah,0fah	; 50f2  ....UTww__......
	defb 0eeh,0eeh,0ffh,000h,0ffh,000h,0f8h,000h,00fh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 5102  ................
	defb 0ffh,000h,0e7h,007h,0f3h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ddh,01dh	; 5112  ................
	defb 0bdh,0bch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0b3h,033h,08eh,08eh,0ffh,000h	; 5122  ...........3....
	defb 0ffh,000h,0efh,000h,081h,000h,047h,047h,0c3h,0c3h,000h,000h,01fh,000h,0d6h,010h	; 5132  ......GG........
	defb 07eh,07eh,08dh,08dh,0e5h,0e5h,07fh,07fh,0efh,0e0h,0d9h,019h,081h,081h,05ah,05ah	; 5142  ~~............ZZ
	defb 0f3h,0f3h,0c0h,0c0h,05fh,040h,0dbh,01bh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh	; 5152  ...._@..........
	defb 0dfh,0c0h,0d0h,010h,000h,000h,000h,000h,000h,000h,000h,000h,05fh,040h,0dfh,01fh	; 5162  ............_@..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d7h,017h,076h,076h,0e0h,0e0h	; 5172  ............vv..
	defb 03bh,03bh,077h,077h,06fh,060h,0dah,01ah,0abh,0abh,000h,000h,006h,006h,0aah,0aah	; 5182  ;;wwo`..........
	defb 0efh,0e0h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d0h,010h	; 5192  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,06fh,060h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh	; 51a2  ........o`......
	defb 0ffh,0ffh,0ffh,0ffh,0efh,0e0h,0d0h,010h,02eh,02eh,0f9h,0f9h,0fbh,0fbh,040h,040h	; 51b2  ..............@@
	defb 06fh,060h,0d0h,010h,022h,022h,080h,080h,00ah,00ah,040h,040h,06fh,060h,0dfh,01fh	; 51c2  o`..""....@@o`..
	defb 0ffh,0ffh,07fh,07fh,0f7h,0f7h,0ffh,0ffh,0efh,0e0h,0efh,00fh,0ffh,0ffh,0bch,0bch	; 51d2  ................
	defb 0efh,0efh,0ffh,0ffh,0efh,0e0h,0eeh,00eh,0efh,0efh,0d6h,0d6h,06fh,06fh,0eeh,0eeh	; 51e2  ............oo..
	defb 0dfh,0c0h,0f5h,005h,055h,055h,0efh,0efh,01fh,01fh,055h,055h,05fh,040h,0f7h,007h	; 51f2  ....UU....UU_@..
	defb 0ffh,0ffh,0e6h,0e6h,05fh,05fh,0ffh,0ffh,0dfh,0c0h,0fbh,003h,0feh,0feh,040h,040h	; 5202  ....__........@@
	defb 008h,008h,07fh,07fh,0dfh,0c0h,0fbh,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5212  ................
	defb 0dfh,0c0h,0fbh,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0c0h,0fbh,003h	; 5222  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0d5h,0d5h,05fh,040h,0fah,002h,0aeh,0aeh,0ffh,0ffh	; 5232  ........_@......
	defb 0ffh,0ffh,06ah,06ah,0dfh,0c0h,0fbh,003h,055h,055h,0ffh,0ffh,0ffh,0ffh,07fh,07fh	; 5242  ..jj....UU......
	defb 0dfh,0c0h,0f9h,001h,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0bfh,0bfh,0bfh,080h,0f5h,005h	; 5252  ................
	defb 003h,003h,0ffh,0ffh,0ffh,0ffh,0c0h,0c0h,0dfh,0c0h,0eah,00ah,0ffh,0ffh,0ffh,0ffh	; 5262  ................
	defb 0ffh,0ffh,0eeh,0eeh,0bfh,080h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,055h,055h	; 5272  ..............UU
	defb 05fh,040h,0ffh,000h,0ffh,000h,0ffh,000h,003h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 5282  _@..............
	defb 0ffh,000h,0fch,000h,0fch,0fch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f3h,003h	; 5292  ................
	defb 06fh,06fh,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0edh,00dh,0c3h,0c3h,0bfh,080h	; 52a2  oo..............
	defb 0ffh,000h,0fbh,000h,0f0h,000h,013h,013h,0e1h,0e1h,0dfh,0c0h,0ffh,000h,0f5h,004h	; 52b2  ................
	defb 0cfh,00fh,0e7h,0e7h,061h,061h,040h,040h,003h,000h,0f6h,006h,030h,030h,05ah,05ah	; 52c2  ....aa@@....00ZZ
	defb 0b8h,0b8h,0ffh,0ffh,0fdh,0fch,0f7h,007h,0ffh,0ffh,0ffh,0ffh,05dh,05dh,070h,070h	; 52d2  ............]]pp
	defb 01bh,018h,0f4h,004h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0f7h,007h	; 52e2  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,01dh,01ch,0f5h,005h,0ddh,0ddh,0bch,0bch	; 52f2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0fdh,0fch,0f6h,006h,0aah,0aah,0c0h,0c0h,03fh,03fh,0bbh,0bbh	; 5302  ............??..
	defb 0bdh,0bch,0f7h,007h,0ffh,0ffh,0ffh,0ffh,081h,081h,055h,055h,07dh,07ch,0f4h,004h	; 5312  ..........UU}|..
	defb 000h,000h,000h,000h,0ffh,0ffh,07fh,07fh,0fdh,0fch,0f7h,007h,0ffh,0ffh,0ffh,0ffh	; 5322  ................
	defb 000h,000h,000h,000h,01dh,01ch,0f4h,004h,00bh,00bh,0beh,0beh,0ffh,0ffh,0ffh,0ffh	; 5332  ................
	defb 0fdh,0fch,0f4h,004h,008h,008h,0a0h,0a0h,03eh,03eh,0d0h,0d0h,01dh,01ch,0f7h,007h	; 5342  ........>>......
	defb 0ffh,0ffh,0dfh,0dfh,082h,082h,090h,090h,01dh,01ch,0fbh,003h,0ffh,0ffh,0efh,0efh	; 5352  ................
	defb 03dh,03dh,0ffh,0ffh,0fbh,0f8h,0fdh,001h,0ffh,0ffh,0f5h,0f5h,09bh,09bh,0ffh,0ffh	; 5362  ==..............
	defb 0fbh,0f8h,0fdh,001h,057h,057h,0fbh,0fbh,0c7h,0c7h,0ebh,0ebh,0fbh,0f8h,0feh,000h	; 5372  ....WW..........
	defb 0abh,0abh,0f1h,0f1h,097h,097h,0d5h,0d5h,0fbh,0f8h,0feh,000h,0ffh,0ffh,000h,000h	; 5382  ................
	defb 03fh,03fh,0ffh,0ffh,0f7h,0f0h,0feh,000h,0ffh,0ffh,0bfh,0bfh,0c0h,0c0h,07fh,07fh	; 5392  ??..............
	defb 0d7h,0d0h,0feh,000h,0ffh,0ffh,0bfh,0bfh,0ffh,0ffh,0ffh,0ffh,0dbh,0d8h,0feh,000h	; 53a2  ................
	defb 0ffh,0ffh,0bfh,0bfh,0ffh,0ffh,0f7h,0f7h,0d7h,0d0h,0feh,000h,0eah,0eah,0bfh,0bfh	; 53b2  ................
	defb 0ffh,0ffh,0aah,0aah,0fbh,0f8h,0ffh,000h,07dh,07dh,07fh,07fh,0ffh,0ffh,0bfh,0bfh	; 53c2  ........}}......
	defb 077h,070h,0feh,000h,080h,000h,0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,0ebh,0e8h,0fdh,001h	; 53d2  wp..............
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,037h,030h,0fah,002h,0bfh,0bfh,0ffh,0ffh	; 53e2  ........70......
	defb 0ffh,0ffh,0fbh,0fbh,0abh,0a8h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0d5h,0d5h	; 53f2  ................
	defb 057h,050h,0ffh,000h,0ffh,000h,0ffh,000h,003h,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 5402  WP..............
	defb 0ffh,000h,0fch,000h,0fch,0fch,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0f3h,003h	; 5412  ................
	defb 0efh,0efh,07fh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,00fh,0c3h,0c3h,0bfh,080h	; 5422  ................
	defb 0ffh,000h,0fbh,000h,0f8h,000h,057h,017h,0c1h,0c1h,0dfh,0c0h,0ffh,000h,0f5h,004h	; 5432  ......W.........
	defb 0e7h,007h,0adh,0adh,060h,060h,0c0h,0c0h,001h,000h,0f6h,006h,018h,018h,05ah,05ah	; 5442  ....``........ZZ
	defb 0b8h,0b8h,0ffh,0ffh,0feh,0feh,0f7h,007h,0ffh,0ffh,0ffh,0ffh,05fh,05fh,060h,060h	; 5452  ............__``
	defb 00dh,00ch,0f4h,004h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0fdh,0fch,0f7h,007h	; 5462  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,03eh,03eh,0f5h,005h,0ddh,0ddh,0bch,0bch	; 5472  ........>>......
	defb 0ffh,0ffh,0ffh,0ffh,0fah,0fah,0f6h,006h,0aah,0aah,0c0h,0c0h,03fh,03fh,0bbh,0bbh	; 5482  ............??..
	defb 0bah,0bah,0f7h,007h,0ffh,0ffh,0ffh,0ffh,081h,081h,055h,055h,07ah,07ah,0f4h,004h	; 5492  ..........UUzz..
	defb 000h,000h,000h,000h,0ffh,0ffh,07fh,07fh,0fah,0fah,0f7h,007h,0ffh,0ffh,0ffh,0ffh	; 54a2  ................
	defb 000h,000h,000h,000h,03ah,03ah,0f4h,004h,01bh,01bh,07eh,07eh,0ffh,0ffh,0ffh,0ffh	; 54b2  ....::....~~....
	defb 0feh,0feh,0f4h,004h,019h,019h,060h,060h,03eh,03eh,0a0h,0a0h,03eh,03eh,0f7h,007h	; 54c2  ......``>>..>>..
	defb 0ffh,0ffh,0bfh,0bfh,082h,082h,020h,020h,03dh,03ch,0fbh,003h,0ffh,0ffh,0cch,0cch	; 54d2  ......  =<......
	defb 03dh,03dh,0ffh,0ffh,0fdh,0fch,0fdh,001h,0ffh,0ffh,0f3h,0f3h,01bh,01bh,0ffh,0ffh	; 54e2  ==..............
	defb 0fdh,0fch,0fdh,001h,057h,057h,0f7h,0f7h,0a7h,0a7h,0ebh,0ebh,0fbh,0f8h,0fdh,001h	; 54f2  ....WW..........
	defb 0fbh,0fbh,0f3h,0f3h,077h,077h,0d5h,0d5h,0dbh,0d8h,0fdh,001h,0ffh,0ffh,0c1h,0c1h	; 5502  ....ww..........
	defb 0fbh,0fbh,0ffh,0ffh,09bh,098h,0feh,000h,0ffh,0ffh,0feh,0feh,000h,000h,03fh,03fh	; 5512  ..............??
	defb 097h,090h,0feh,000h,0ffh,0ffh,0dfh,0dfh,0ffh,0ffh,0ffh,0ffh,09bh,098h,0feh,000h	; 5522  ................
	defb 0d7h,0d7h,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0d7h,0d0h,0feh,000h,0eah,0eah,0dfh,0dfh	; 5532  ................
	defb 0ffh,0ffh,0aah,0aah,0fbh,0f8h,0ffh,000h,07fh,07fh,03fh,03fh,0ffh,0ffh,0bfh,0bfh	; 5542  ..........??....
	defb 077h,070h,0feh,000h,080h,000h,0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,0ebh,0e8h,0fdh,001h	; 5552  wp..............
	defb 07fh,07fh,0ffh,0ffh,0ffh,0ffh,0e0h,0e0h,037h,030h,0fah,002h,0bfh,0bfh,0ffh,0ffh	; 5562  ........70......
	defb 0ffh,0ffh,0fbh,0fbh,0abh,0a8h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0d5h,0d5h	; 5572  ................
	defb 057h,050h	; 5582

; ----------------------------------------------------------------------
; DATOS rivales: Los rivales, del mas lejano al segundo mas cercano: cuantas
;   lineas, cuantos bytes, y las parejas. 0x3CF1 salta los tamanios impares:
;   el 1, el 5, el 7 y parte del 3 no se pintan nunca
;   0x5584..0x5ca2  (1822 bytes)
DATA_rivales:
	defb 004h,001h,093h,010h,07dh,07ch,07dh,07ch,07dh,07ch,004h,002h,0e4h,004h,0ffh,000h	; 5584  ....}|}|}|......
	defb 0dfh,01fh,07fh,000h,0dfh,01fh,07fh,000h,0dfh,01fh,07fh,000h,004h,002h,0f9h,001h	; 5594  ................
	defb 03fh,000h,0f7h,007h,0dfh,0c0h,0f7h,007h,0dfh,0c0h,0f7h,007h,0dfh,0c0h,004h,002h	; 55a4  ?...............
	defb 0feh,000h,04fh,040h,0fdh,001h,0f7h,0f0h,0fdh,001h,0f7h,0f0h,0fdh,001h,0f7h,0f0h	; 55b4  ..O@............
	defb 006h,002h,08ch,00ch,07fh,000h,07fh,07fh,0bfh,080h,07fh,07fh,0bfh,080h,06ah,06ah	; 55c4  ..............jj
	defb 0bfh,080h,0bfh,03fh,07fh,000h,07fh,07fh,0bfh,080h,006h,002h,0e3h,003h,01fh,000h	; 55d4  ...?............
	defb 0dfh,01fh,0efh,0e0h,0dfh,01fh,0efh,0e0h,0dah,01ah,0afh,0a0h,0efh,00fh,0dfh,0c0h	; 55e4  ................
	defb 0dfh,01fh,0efh,0e0h,006h,002h,0f8h,000h,0c7h,0c0h,0f7h,007h,0fbh,0f8h,0f7h,007h	; 55f4  ................
	defb 0fbh,0f8h,0f6h,006h,0abh,0a8h,0fbh,003h,0f7h,0f0h,0f7h,007h,0fbh,0f8h,006h,002h	; 5604  ................
	defb 0feh,000h,031h,030h,0fdh,001h,0feh,0feh,0fdh,001h,0feh,0feh,0fdh,001h,0aah,0aah	; 5614  ..10............
	defb 0feh,000h,0fch,0fch,0fdh,001h,0feh,0feh,008h,002h,0f6h,006h,0ffh,000h,08fh,00fh	; 5624  ................
	defb 01fh,000h,07fh,07fh,0efh,0e0h,07fh,07fh,0efh,0e0h,06ah,06ah,0afh,0a0h,07fh,07fh	; 5634  ..........jj....
	defb 0efh,0e0h,0bfh,03fh,0dfh,0c0h,07fh,07fh,0efh,0e0h,008h,002h,0fdh,001h,0bfh,080h	; 5644  ...?............
	defb 0e3h,003h,0c7h,0c0h,0dfh,01fh,0fbh,0f8h,0dfh,01fh,0fbh,0f8h,0dah,01ah,0abh,0a8h	; 5654  ................
	defb 0dfh,01fh,0fbh,0f8h,0efh,00fh,0f7h,0f0h,0dfh,01fh,0fbh,0f8h,008h,002h,0ffh,000h	; 5664  ................
	defb 06fh,060h,0f8h,000h,0f1h,0f0h,0f7h,007h,0feh,0feh,0f7h,007h,0feh,0feh,0f6h,006h	; 5674  o`..............
	defb 0aah,0aah,0f7h,007h,0feh,0feh,0fbh,003h,0fdh,0fch,0f7h,007h,0feh,0feh,008h,003h	; 5684  ................
	defb 0ffh,000h,0dbh,018h,0ffh,000h,0feh,000h,03ch,03ch,07fh,000h,0fdh,001h,0ffh,0ffh	; 5694  ........<<......
	defb 0bfh,080h,0fdh,001h,0ffh,0ffh,0bfh,080h,0fdh,001h,0aah,0aah,0bfh,080h,0fdh,001h	; 56a4  ................
	defb 0ffh,0ffh,0bfh,080h,0feh,000h,0ffh,0ffh,07fh,000h,0fdh,001h,0ffh,0ffh,0bfh,080h	; 56b4  ................
	defb 00bh,003h,0fdh,001h,0dfh,0c0h,0ffh,000h,0a2h,002h,0a2h,0a0h,0ffh,000h,05fh,05fh	; 56c4  ..............__
	defb 0fdh,0fdh,07fh,000h,06eh,06eh,0ebh,0ebh,07fh,000h,07dh,07dh,05fh,05fh,07fh,000h	; 56d4  ....nn....}}__..
	defb 04fh,04fh,0f9h,0f9h,07fh,000h,07ah,07ah,0afh,0afh,07fh,000h,07fh,07fh,0ffh,0ffh	; 56e4  OO....zz........
	defb 07fh,000h,0bah,03ah,0aeh,0aeh,0ffh,000h,0bfh,03fh,0feh,0feh,0ffh,000h,07fh,07fh	; 56f4  ...:.....?......
	defb 0ffh,0ffh,07fh,000h,00bh,003h,0ffh,000h,077h,070h,0ffh,000h,0e8h,000h,0a8h,0a8h	; 5704  ........wp......
	defb 0bfh,000h,0d7h,017h,0ffh,0ffh,05fh,040h,0dbh,01bh,0bah,0bah,0dfh,0c0h,0dfh,01fh	; 5714  ......_@........
	defb 057h,057h,0dfh,0c0h,0d3h,013h,0feh,0feh,05fh,040h,0deh,01eh,0abh,0abh,0dfh,0c0h	; 5724  WW......_@......
	defb 0dfh,01fh,0ffh,0ffh,0dfh,0c0h,0eeh,00eh,0abh,0abh,0bfh,080h,0efh,00fh,0ffh,0ffh	; 5734  ................
	defb 0bfh,080h,0dfh,01fh,0ffh,0ffh,0dfh,0c0h,00bh,003h,0ffh,000h,0ddh,01ch,0ffh,000h	; 5744  ................
	defb 0fah,000h,02ah,02ah,02fh,000h,0f5h,005h,0ffh,0ffh,0d7h,0d0h,0f6h,006h,0eeh,0eeh	; 5754  ..**/...........
	defb 0b7h,0b0h,0f7h,007h,0d5h,0d5h,0f7h,0f0h,0f4h,004h,0ffh,0ffh,097h,090h,0f7h,007h	; 5764  ................
	defb 0aah,0aah,0f7h,0f0h,0f7h,007h,0ffh,0ffh,0f7h,0f0h,0fbh,003h,0aah,0aah,0efh,0e0h	; 5774  ................
	defb 0fbh,003h,0ffh,0ffh,0efh,0e0h,0f7h,007h,0ffh,0ffh,0f7h,0f0h,00bh,003h,0ffh,000h	; 5784  ................
	defb 0f7h,007h,07fh,000h,0feh,000h,08ah,00ah,08bh,080h,0fdh,001h,07fh,07fh,0f5h,0f4h	; 5794  ................
	defb 0fdh,001h,0bbh,0bbh,0adh,0ach,0fdh,001h,0f5h,0f5h,07dh,07ch,0fdh,001h,03fh,03fh	; 57a4  ..........}|..??
	defb 0e5h,0e4h,0fdh,001h,0eah,0eah,0bdh,0bch,0fdh,001h,0ffh,0ffh,0fdh,0fch,0feh,000h	; 57b4  ................
	defb 0eah,0eah,0bbh,0b8h,0feh,000h,0ffh,0ffh,0fbh,0f8h,0fdh,001h,0ffh,0ffh,0fdh,0fch	; 57c4  ................
	defb 00eh,003h,0feh,000h,0fbh,0f8h,0ffh,000h,0a1h,001h,074h,074h,02fh,000h,05eh,05eh	; 57d4  ..........tt/.^^
	defb 0fbh,0fbh,0d7h,0d0h,06bh,06bh,0feh,0feh,0b7h,0b0h,055h,055h,055h,055h,057h,050h	; 57e4  ....kk....UUUUWP
	defb 07fh,07fh,0ffh,0ffh,0f7h,0f0h,07eh,07eh,0abh,0abh,0f7h,0f0h,047h,047h,077h,077h	; 57f4  ......~~....GGww
	defb 017h,010h,07dh,07dh,0fdh,0fdh,0f7h,0f0h,07fh,07fh,0dfh,0dfh,0f7h,0f0h,07eh,07eh	; 5804  ..}}..........~~
	defb 0abh,0abh,0f7h,0f0h,0bfh,03fh,0ffh,0ffh,0efh,0e0h,0bfh,03fh,0ffh,0ffh,0efh,0e0h	; 5814  .....?.....?....
	defb 07fh,07fh,0ffh,0ffh,0f7h,0f0h,00eh,003h,0ffh,000h,0beh,03eh,0ffh,000h,0e8h,000h	; 5824  ...........>....
	defb 05dh,05dh,00bh,000h,0d7h,017h,0beh,0beh,0f5h,0f4h,0dah,01ah,0ffh,0ffh,0adh,0ach	; 5834  ]]..............
	defb 0d5h,015h,055h,055h,055h,054h,0dfh,01fh,0ffh,0ffh,0fdh,0fch,0dfh,01fh,0aah,0aah	; 5844  ..UUUT..........
	defb 0fdh,0fch,0d1h,011h,0ddh,0ddh,0c5h,0c4h,0dfh,01fh,07fh,07fh,07dh,07ch,0dfh,01fh	; 5854  ............}|..
	defb 0f7h,0f7h,0fdh,0fch,0dfh,01fh,0aah,0aah,0fdh,0fch,0efh,00fh,0ffh,0ffh,0fbh,0f8h	; 5864  ................
	defb 0efh,00fh,0ffh,0ffh,0fbh,0f8h,0dfh,01fh,0ffh,0ffh,0fdh,0fch,00eh,004h,0ffh,000h	; 5874  ................
	defb 0efh,00fh,0bfh,080h,0ffh,000h,0fah,000h,017h,017h,042h,040h,0ffh,000h,0f5h,005h	; 5884  ..........B@....
	defb 0efh,0efh,0bdh,0bdh,07fh,000h,0f6h,006h,0bfh,0bfh,0ebh,0ebh,07fh,000h,0f5h,005h	; 5894  ................
	defb 055h,055h,055h,055h,07fh,000h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,07fh,000h,0f7h,007h	; 58a4  UUUU............
	defb 0eah,0eah,0bfh,0bfh,07fh,000h,0f4h,004h,077h,077h,071h,071h,07fh,000h,0f7h,007h	; 58b4  ........wwqq....
	defb 0dfh,0dfh,0dfh,0dfh,07fh,000h,0f7h,007h,0fdh,0fdh,0ffh,0ffh,07fh,000h,0f7h,007h	; 58c4  ................
	defb 0eah,0eah,0bfh,0bfh,07fh,000h,0fbh,003h,0ffh,0ffh,0feh,0feh,0ffh,000h,0fbh,003h	; 58d4  ................
	defb 0ffh,0ffh,0feh,0feh,0ffh,000h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,07fh,000h,00eh,004h	; 58e4  ................
	defb 0ffh,000h,0fbh,003h,0efh,0e0h,0ffh,000h,0fch,000h,085h,005h,0d0h,0d0h,0bfh,000h	; 58f4  ................
	defb 0fdh,001h,07bh,07bh,0efh,0efh,05fh,040h,0fdh,001h,0afh,0afh,0fah,0fah,0dfh,0c0h	; 5904  ..{{.._@........
	defb 0fdh,001h,055h,055h,055h,055h,05fh,040h,0fdh,001h,0ffh,0ffh,0ffh,0ffh,0dfh,0c0h	; 5914  ..UUUU_@........
	defb 0fdh,001h,0fah,0fah,0afh,0afh,0dfh,0c0h,0fdh,001h,01dh,01dh,0dch,0dch,05fh,040h	; 5924  .............._@
	defb 0fdh,001h,0f7h,0f7h,0f7h,0f7h,0dfh,0c0h,0fdh,001h,0ffh,0ffh,07fh,07fh,0dfh,0c0h	; 5934  ................
	defb 0fdh,001h,0fah,0fah,0afh,0afh,0dfh,0c0h,0feh,000h,0ffh,0ffh,0ffh,0ffh,0bfh,080h	; 5944  ................
	defb 0feh,000h,0ffh,0ffh,0ffh,0ffh,0bfh,080h,0fdh,001h,0ffh,0ffh,0ffh,0ffh,0dfh,0c0h	; 5954  ................
	defb 013h,004h,0ffh,000h,0cfh,00fh,03fh,000h,0ffh,000h,0ffh,000h,0bfh,03fh,0dfh,0c0h	; 5964  ......?......?..
	defb 0ffh,000h,0b0h,000h,06fh,06fh,060h,060h,06fh,000h,04fh,04fh,056h,056h,0afh,0afh	; 5974  ....oo``o.OOVV..
	defb 097h,090h,05ah,05ah,0ffh,0ffh,0fah,0fah,0d7h,0d0h,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 5984  ..ZZ............
	defb 0f7h,0f0h,040h,040h,000h,000h,000h,000h,017h,010h,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 5994  ..@@............
	defb 0f7h,0f0h,076h,076h,0c0h,0c0h,037h,037h,077h,070h,07fh,07fh,0ffh,0ffh,0ffh,0ffh	; 59a4  ..vv..77wp......
	defb 0f7h,0f0h,043h,043h,015h,015h,046h,046h,017h,010h,057h,057h,0efh,0efh,0bfh,0bfh	; 59b4  ..CC..FF..WW....
	defb 057h,050h,07fh,07fh,0f7h,0f7h,07fh,07fh,0f7h,0f0h,07fh,07fh,0fah,0fah,0ffh,0ffh	; 59c4  WP..............
	defb 0f7h,0f0h,07fh,07fh,055h,055h,057h,057h,0f7h,0f0h,0bfh,03fh,0ffh,0ffh,0ffh,0ffh	; 59d4  ....UUWW...?....
	defb 0efh,0e0h,0bah,03ah,0ffh,0ffh,0fah,0fah,0efh,0e0h,0bfh,03fh,0ffh,0ffh,0ffh,0ffh	; 59e4  ...:.......?....
	defb 0efh,0e0h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0f7h,0f0h,013h,005h,0ffh,000h,0fch,000h	; 59f4  ................
	defb 0f3h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0fbh,003h,0fdh,0fch,0ffh,000h,0ffh,000h	; 5a04  ................
	defb 0fbh,000h,006h,006h,0f6h,0f6h,006h,000h,0ffh,000h,0f4h,004h,0f5h,0f5h,06ah,06ah	; 5a14  ..............jj
	defb 0f9h,0f9h,07fh,000h,0f5h,005h,0afh,0afh,0ffh,0ffh,0adh,0adh,07fh,000h,0f7h,007h	; 5a24  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,000h,0f4h,004h,000h,000h,000h,000h,001h,001h	; 5a34  ................
	defb 07fh,000h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,000h,0f7h,007h,06ch,06ch	; 5a44  ..............ll
	defb 003h,003h,077h,077h,07fh,000h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,000h	; 5a54  ..ww............
	defb 0f4h,004h,031h,031h,054h,054h,061h,061h,07fh,000h,0f5h,005h,07eh,07eh,0fbh,0fbh	; 5a64  ..11TTaa....~~..
	defb 0f5h,0f5h,07fh,000h,0f7h,007h,0ffh,0ffh,077h,077h,0ffh,0ffh,07fh,000h,0f7h,007h	; 5a74  ........ww......
	defb 0ffh,0ffh,0afh,0afh,0ffh,0ffh,07fh,000h,0f7h,007h,0f5h,0f5h,055h,055h,07fh,07fh	; 5a84  ............UU..
	defb 07fh,000h,0fbh,003h,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0ffh,000h,0fbh,003h,0afh,0afh	; 5a94  ................
	defb 0ffh,0ffh,0aeh,0aeh,0ffh,000h,0fbh,003h,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0ffh,000h	; 5aa4  ................
	defb 0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,000h,018h,005h,0ffh,000h,0f3h,003h	; 5ab4  ................
	defb 0f3h,0f0h,0ffh,000h,0ffh,000h,0ffh,000h,0ech,00ch,00dh,00ch,0ffh,000h,0ffh,000h	; 5ac4  ................
	defb 0fch,000h,018h,018h,0c6h,0c6h,00fh,000h,0ffh,000h,0b3h,003h,0fah,0fah,0d7h,0d7h	; 5ad4  ................
	defb 0f3h,0f0h,07fh,000h,04ch,04ch,035h,035h,0ebh,0ebh,00ch,00ch,0bfh,080h,072h,072h	; 5ae4  ....LL55......rr
	defb 0bfh,0bfh,0ffh,0ffh,053h,053h,0bfh,080h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5af4  ....SS..........
	defb 0bfh,080h,040h,040h,000h,000h,000h,000h,000h,000h,0bfh,080h,07fh,07fh,0ffh,0ffh	; 5b04  ..@@............
	defb 0ffh,0ffh,0ffh,0ffh,0bfh,080h,05bh,05bh,06dh,06dh,055h,055h,0b6h,0b6h,0bfh,080h	; 5b14  ......[[mmUU....
	defb 076h,076h,0f0h,0f0h,003h,003h,0dbh,0dbh,0bfh,080h,040h,040h,000h,000h,000h,000h	; 5b24  vv........@@....
	defb 000h,000h,0bfh,080h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,080h,041h,041h	; 5b34  ..............AA
	defb 07bh,07bh,0bbh,0bbh,0a0h,0a0h,0bfh,080h,055h,055h,031h,031h,011h,011h,02ah,02ah	; 5b44  {{......UU11..**
	defb 0bfh,080h,07fh,07fh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0bfh,080h,07fh,07fh,0fdh,0fdh	; 5b54  ................
	defb 0b7h,0b7h,0ffh,0ffh,0bfh,080h,07fh,07fh,0ffh,0ffh,05fh,05fh,0ffh,0ffh,0bfh,080h	; 5b64  ..........__....
	defb 0b5h,035h,0feh,0feh,0efh,0efh,0ebh,0ebh,07fh,000h,0dfh,01fh,0adh,0adh,056h,056h	; 5b74  .5............VV
	defb 0beh,0beh,0ffh,000h,0dfh,01fh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0ffh,000h,0dfh,01fh	; 5b84  ................
	defb 0bfh,0bfh,0feh,0feh,0feh,0feh,0ffh,000h,0bah,03ah,0ffh,0ffh,0ffh,0ffh,0afh,0afh	; 5b94  .........:......
	defb 07fh,000h,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0bfh,080h,018h,005h,0ffh,000h	; 5ba4  ................
	defb 0ffh,000h,03fh,03fh,03fh,000h,0ffh,000h,0ffh,000h,0feh,000h,0c0h,0c0h,0dfh,0c0h	; 5bb4  ..???...........
	defb 0ffh,000h,0ffh,000h,0c1h,001h,08ch,08ch,060h,060h,0ffh,000h,0fbh,000h,03fh,03fh	; 5bc4  ........``....??
	defb 0adh,0adh,07fh,07fh,037h,000h,0f4h,004h,0c3h,0c3h,05eh,05eh,0b0h,0b0h,0cbh,0c8h	; 5bd4  ....7.....^^....
	defb 0f7h,007h,02bh,02bh,0ffh,0ffh,0f5h,0f5h,03bh,038h,0f7h,007h,0ffh,0ffh,0ffh,0ffh	; 5be4  ..++....;8......
	defb 0ffh,0ffh,0fbh,0f8h,0f4h,004h,000h,000h,000h,000h,000h,000h,00bh,008h,0f7h,007h	; 5bf4  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h,0f5h,005h,0b6h,0b6h,0d5h,0d5h,05bh,05bh	; 5c04  ..............[[
	defb 06bh,068h,0f7h,007h,06fh,06fh,000h,000h,03dh,03dh,0bbh,0b8h,0f4h,004h,000h,000h	; 5c14  kh..oo..==......
	defb 000h,000h,000h,000h,00bh,008h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h	; 5c24  ................
	defb 0f4h,004h,017h,017h,0bbh,0bbh,0bah,0bah,00bh,008h,0f5h,005h,053h,053h,011h,011h	; 5c34  ............SS..
	defb 012h,012h,0abh,0a8h,0f7h,007h,0ffh,0ffh,0bfh,0bfh,0bfh,0bfh,0fbh,0f8h,0f7h,007h	; 5c44  ................
	defb 0ffh,0ffh,0dbh,0dbh,07fh,07fh,0fbh,0f8h,0f7h,007h,0ffh,0ffh,0f5h,0f5h,0ffh,0ffh	; 5c54  ................
	defb 0fbh,0f8h,0fbh,003h,05fh,05fh,0eeh,0eeh,0feh,0feh,0b7h,0b0h,0fdh,001h,0fah,0fah	; 5c64  ....__..........
	defb 0d5h,0d5h,06bh,06bh,0efh,0e0h,0fdh,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0e0h	; 5c74  ..kk............
	defb 0fdh,001h,0fbh,0fbh,0ffh,0ffh,0efh,0efh,0efh,0e0h,0fbh,003h,0afh,0afh,0ffh,0ffh	; 5c84  ................
	defb 0fah,0fah,0f7h,0f0h,0f7h,007h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0f8h	; 5c94  ..............

; ======================================================================
; CODIGO 0x5ca2..0x5f57  (693 bytes)
; ======================================================================


pancarta:		; El letrero de la puerta, de poste a poste
	push bc			;5ca2
	push hl			;5ca3
	push hl			;5ca4
	push bc			;5ca5
	ld a,(ix+02bh)		;5ca6   ; se sale por la derecha?
	or a			;5ca9
	ld a,0ffh		;5caa
	inc hl			;5cac
	jr nz,pancarta_1		;5cad
	ld a,(ix+02ah)		;5caf   ; el borde derecho
	add a,(hl)			;5cb2
	jr nc,pancarta_1		;5cb3
	ld a,0ffh		;5cb5
pancarta_1:
	ld e,a			;5cb7
	ld d,000h		;5cb8
	ld a,(ix+001h)		;5cba   ; y por la izquierda?
	or a			;5cbd
	ld a,000h		;5cbe
	jr nz,pancarta_2		;5cc0
	ld a,(ix+000h)		;5cc2   ; el borde izquierdo
	sub (hl)			;5cc5
	jr nc,pancarta_2		;5cc6
	ld a,000h		;5cc8
pancarta_2:
	ld l,a			;5cca   ; el punto donde empieza
	ld h,000h		;5ccb
	ex de,hl			;5ccd   ; y en DE, donde acaba
	or a			;5cce
	sbc hl,de		;5ccf   ; lo que mide
	push hl			;5cd1
	ld a,e			;5cd2   ; los puntos sueltos del principio
	and 007h		;5cd3
	ld d,a			;5cd5
	add a,057h		;5cd6   ; mascaras de 0x5F57
	ld l,a			;5cd8
	adc a,05fh		;5cd9
	sub l			;5cdb
	ld h,a			;5cdc
	ld b,(hl)			;5cdd   ; la del borde izquierdo
	ld a,e			;5cde
	and 007h		;5cdf
	sub 008h		;5ce1
	neg		;5ce3   ; lo que falta hasta el byte siguiente
	ld c,a			;5ce5
	pop hl			;5ce6
	push hl			;5ce7
	ld a,l			;5ce8
	sub c			;5ce9
	and 007h		;5cea
	ld (05d00h),a		;5cec   ; los puntos sueltos del final
	add a,057h		;5cef
	ld l,a			;5cf1
	adc a,05fh		;5cf2
	sub l			;5cf4
	ld h,a			;5cf5
	ld c,(hl)			;5cf6   ; la del borde derecho
	pop hl			;5cf7
	ld a,d			;5cf8
	sub 008h		;5cf9
	neg		;5cfb
	ld d,a			;5cfd
	ld a,l			;5cfe   ; lo que mide
	sub 000h		;5cff
	sub d			;5d01   ; sin los bordes
	and 0f8h		;5d02
	rrca			;5d04   ; en bytes enteros
	rrca			;5d05
	rrca			;5d06
	ld (05d65h),a		;5d07   ; guarda cuantos bytes enteros tiene la pancarta
	ld (05d46h),a		;5d0a   ; guarda cuantos bytes enteros tiene la pancarta
	ld h,b			;5d0d
	ld a,e			;5d0e
	ld l,c			;5d0f
	pop bc			;5d10
	and 0f8h		;5d11
	rrca			;5d13   ; la columna
	rrca			;5d14
	rrca			;5d15
	ld e,a			;5d16
	ld a,c			;5d17
	and 00fh		;5d18
	add a,0f0h		;5d1a   ; a la direccion en 0xF000
	ld d,a			;5d1c
	ld a,c			;5d1d
	add a,020h		;5d1e
	and 070h		;5d20
	add a,a			;5d22
	add a,e			;5d23
	ld e,a			;5d24
	ex (sp),hl			;5d25
	inc hl			;5d26
	inc hl			;5d27
	inc hl			;5d28
	ld a,(hl)			;5d29   ; sus lineas
	sub 002h		;5d2a   ; menos la de arriba y la de abajo
	ld b,a			;5d2c
	pop hl			;5d2d
	call linea_llena		;5d2e   ; una linea negra de la pancarta
pancarta_3:
	call linea_vacia		;5d31   ; lineas de dentro, vacias
	djnz pancarta_3		;5d34
	call linea_llena		;5d36   ; la de abajo, llena
	pop hl			;5d39
	pop bc			;5d3a
	ret			;5d3b
linea_llena:		; Una linea negra de la pancarta
	push bc			;5d3c
	push de			;5d3d
	ld a,h			;5d3e   ; los puntos de dentro del primer byte
	cpl			;5d3f
	ld c,a			;5d40
	ld a,(de)			;5d41
	or c			;5d42   ; a uno
	ld (de),a			;5d43
	inc e			;5d44
	ld b,000h		;5d45   ; los bytes enteros los pone 0x5D01
	ld a,0ffh		;5d47   ; llenos
linea_llena_1:
	ld (de),a			;5d49   ; lleno
	inc e			;5d4a
	djnz linea_llena_1		;5d4b
	ld a,h			;5d4d   ; y los del ultimo byte
	ld a,(de)			;5d4e
	or l			;5d4f
	ld (de),a			;5d50
	pop de			;5d51
	inc d			;5d52   ; la linea de debajo
	jp nz,linea_llena_2		;5d53
	ld a,e			;5d56   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;5d57   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;5d59
	ld d,0f0h		;5d5a
linea_llena_2:
	pop bc			;5d5c
	ret			;5d5d
linea_vacia:		; Una linea de dentro
	push bc			;5d5e
	push de			;5d5f
	ld a,(de)			;5d60
	and h			;5d61   ; deja lo que hay fuera
	ld (de),a			;5d62
	inc e			;5d63
	ld b,000h		;5d64   ; los bytes enteros
	xor a			;5d66   ; vacios
linea_vacia_1:
	ld (de),a			;5d67   ; vacio
	inc e			;5d68
	djnz linea_vacia_1		;5d69
	ld a,l			;5d6b
	cpl			;5d6c   ; y los del ultimo byte
	ld c,a			;5d6d
	ld a,(de)			;5d6e
	and c			;5d6f
	ld (de),a			;5d70
	pop de			;5d71
	inc d			;5d72   ; la linea de debajo
	jp nz,linea_vacia_2		;5d73
	ld a,e			;5d76   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	add a,020h		;5d77   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;5d79
	ld d,0f0h		;5d7a
linea_vacia_2:
	pop bc			;5d7c
	ret			;5d7d
entra_rival:		; Otro coche a la carrera, 32 tramos por delante
	ld hl,03862h		;5d7e   ; cuantos han salido
	ld a,(hl)			;5d81
	ex de,hl			;5d82
	ld l,a			;5d83
	ld h,000h		;5d84
	add hl,hl			;5d86   ; por 32
	add hl,hl			;5d87
	add hl,hl			;5d88
	add hl,hl			;5d89
	add hl,hl			;5d8a
	ex de,hl			;5d8b
	inc (hl)			;5d8c   ; uno mas
	ld ix,0ea16h		;5d8d   ; su ficha
	add ix,de		;5d91
	call azar		;5d93   ; un numero al azar en A
	and 003h		;5d96   ; su carril, al azar entre cuatro
	rrca			;5d98
	rrca			;5d99
	ld (ix+009h),a		;5d9a   ; guarda su carril
	ld (ix+000h),0a0h		;5d9d   ; sale a 160
	ld (ix+008h),003h		;5da1   ; en carrera
	ld a,(0e8e5h)		;5da5   ; por donde va el coche dentro del tramo
	add a,020h		;5da8   ; 32 tramos mas alla
	ld (ix+002h),a		;5daa   ; guarda su tramo
	ld (ix+001h),000h		;5dad   ; por donde va dentro del tramo: 0
	ret			;5db1
topes_de_velocidad:		; Los de cada marcha: en llano, 248 en la larga y 165 en la corta
	push bc			;5db2
	ld a,(0e8e6h)		;5db3   ; en que tramo va el coche
	add a,020h		;5db6   ; la cuesta del tramo
	ld l,a			;5db8
	ld h,0edh		;5db9
	ld a,(hl)			;5dbb
	sra a		;5dbc   ; la mitad
	neg		;5dbe
	add a,006h		;5dc0   ; y seis menos
	neg		;5dc2
	ld c,a			;5dc4
	add a,0feh		;5dc5   ; la larga: 248 en llano, mas cuesta abajo y menos cuesta arriba
	ld (08f47h),a		;5dc7   ; guarda la velocidad maxima en marcha larga
	ld a,0abh		;5dca   ; la corta: 165 en llano
	add a,c			;5dcc
	ld (08f46h),a		;5dcd   ; guarda la velocidad maxima en marcha corta
	pop bc			;5dd0
	ret			;5dd1
curva_a_medias:		; La curva por la fraccion de tramo, entre ocho
	ld b,003h		;5dd2
	ld e,a			;5dd4
	xor a			;5dd5
curva_a_medias_1:
	rl e		;5dd6
	jr nc,curva_a_medias_2		;5dd8
	add a,c			;5dda
curva_a_medias_2:
	add a,a			;5ddb   ; tres bits de fraccion
	djnz curva_a_medias_1		;5ddc
	rra			;5dde   ; entre dos
	sra a		;5ddf   ; y entre ocho, con su signo
	sra a		;5de1
	sra a		;5de3
	adc a,000h		;5de5   ; redondea
	ret			;5de7
cierra_vuelta:		; Suma el tiempo de la vuelta al total de la carrera y lo pone a cero
	ld hl,08f40h		;5de8   ; el tiempo total de la carrera
	ld de,0e8f6h		;5deb   ; el tiempo de esta vuelta: decimas
	ld b,003h		;5dee
	or a			;5df0
cierra_vuelta_1:
	ld a,(de)			;5df1
	adc a,(hl)			;5df2
	daa			;5df3   ; en BCD
	ld (hl),a			;5df4
	inc hl			;5df5
	inc de			;5df6
	djnz cierra_vuelta_1		;5df7
	xor a			;5df9
	ld l,a			;5dfa
	ld h,a			;5dfb
	ld (0e8f6h),a		;5dfc   ; guarda el tiempo de esta vuelta: decimas
	ld (0e8f7h),hl		;5dff   ; guarda el tiempo de esta vuelta: segundos
	ret			;5e02
hl_mas_a:		; HL + A
	add a,l			;5e03
	ld l,a			;5e04
	ret nc			;5e05
	inc h			;5e06
	ret			;5e07
hay_tecla:		; Sin acarreo si no hay ninguna tecla
	push bc			;5e08
	ld c,008h		;5e09
hay_tecla_1:
	call lee_fila		;5e0b   ; la fila C del teclado
	inc a			;5e0e
	scf			;5e0f
	ccf			;5e10
	jr nz,hay_tecla_2		;5e11
	dec c			;5e13
	jp p,hay_tecla_1		;5e14
	scf			;5e17
hay_tecla_2:
	pop bc			;5e18
	ret			;5e19
dibuja_sprite:		; 32 bytes de un sprite de 16 x 16, reordenados
	push bc			;5e1a
	ld b,008h		;5e1b
dibuja_sprite_1:
	ld a,(hl)			;5e1d
	inc hl			;5e1e
	out (098h),a		;5e1f   ; a la VRAM
	djnz dibuja_sprite_1		;5e21
	ld bc,00008h		;5e23
	add hl,bc			;5e26
	ld b,008h		;5e27
dibuja_sprite_2:
	ld a,(hl)			;5e29
	inc hl			;5e2a
	out (098h),a		;5e2b   ; a la VRAM
	djnz dibuja_sprite_2		;5e2d
	ld bc,0fff0h		;5e2f
	add hl,bc			;5e32
	ld b,008h		;5e33
dibuja_sprite_3:
	ld a,(hl)			;5e35
	inc hl			;5e36
	out (098h),a		;5e37   ; a la VRAM
	djnz dibuja_sprite_3		;5e39
	ld bc,00008h		;5e3b
	add hl,bc			;5e3e
	ld b,008h		;5e3f
dibuja_sprite_4:
	ld a,(hl)			;5e41
	inc hl			;5e42
	out (098h),a		;5e43   ; a la VRAM
	djnz dibuja_sprite_4		;5e45
	pop bc			;5e47
	ret			;5e48
puerta:		; Los dos postes y la pancarta
	ld a,c			;5e49   ; las distancias van de la mas lejana a la mas cercana
	inc a			;5e4a
	cp 00eh		;5e4b   ; de mas lejos no se ve
	ret nc			;5e4d
	exx			;5e4e   ; los otros registros
	and 0feh		;5e4f   ; el tamanio, de siete
	add a,a			;5e51
	add a,05fh		;5e52   ; por 4, lo que mide su ficha
	ld l,a			;5e54
	adc a,05fh		;5e55
	sub l			;5e57
	ld h,a			;5e58
	ld a,(iy+000h)		;5e59   ; la linea del suelo a esta distancia
	sub (hl)			;5e5c
	ld c,a			;5e5d
	call pancarta		;5e5e   ; el letrero de la puerta
	ld a,(ix+001h)		;5e61   ; el borde izquierdo, byte alto
	or a			;5e64
	jp nz,puerta_3		;5e65
	ld e,(ix+000h)		;5e68   ; el poste izquierdo
	inc hl			;5e6b
	ld a,e			;5e6c
	sub (hl)			;5e6d   ; menos su margen
	jp c,puerta_3		;5e6e   ; se sale: no se pinta
	and 0f8h		;5e71
	rrca			;5e73
	rrca			;5e74
	rrca			;5e75
	ld e,a			;5e76
	ld a,c			;5e77
	and 00fh		;5e78
	add a,0f0h		;5e7a
	ld d,a			;5e7c
	ld a,c			;5e7d
	add a,020h		;5e7e
	and 070h		;5e80
	add a,a			;5e82
	add a,e			;5e83
	ld e,a			;5e84
	ld a,(hl)			;5e85
	inc hl			;5e86
	inc hl			;5e87
	ld b,(hl)			;5e88
	push bc			;5e89
	push de			;5e8a
	ld d,a			;5e8b
	exx			;5e8c   ; los otros registros
	ld a,c			;5e8d
	exx			;5e8e   ; los otros registros
	inc a			;5e8f
	srl a		;5e90
	ld c,a			;5e92
	add a,a			;5e93
	add a,c			;5e94
	add a,a			;5e95
	add a,a			;5e96
	add a,07bh		;5e97
	ld l,a			;5e99
	adc a,05fh		;5e9a
	sub l			;5e9c
	ld h,a			;5e9d
	ld a,(ix+000h)		;5e9e   ; el borde izquierdo
	sub d			;5ea1
	and 006h		;5ea2
	rra			;5ea4
	ld c,a			;5ea5
	add a,a			;5ea6
	add a,c			;5ea7
	add a,l			;5ea8   ; suma A a HL
	ld l,a			;5ea9   ; suma A a HL
	adc a,h			;5eaa
	sub l			;5eab
	ld h,a			;5eac
	ld a,(hl)			;5ead
	ld de,0361dh		;5eae   ; un dibujo de 1 byte de ancho y B lineas
	dec a			;5eb1
	jr z,puerta_1		;5eb2
	ld de,03638h		;5eb4   ; de 2 bytes de ancho
puerta_1:
	ld (05ec7h),de		;5eb7   ; guarda que rutina pinta este poste
	inc hl			;5ebb
	ld a,(hl)			;5ebc
	inc hl			;5ebd
	ld h,(hl)			;5ebe
	ld l,a			;5ebf
	pop de			;5ec0
	pop bc			;5ec1
	ld c,006h		;5ec2   ; seis trozos iguales, uno encima de otro
puerta_2:
	push bc			;5ec4
	push hl			;5ec5
	call pinta_1		;5ec6   ; un dibujo de 1 byte de ancho y B lineas
	exx			;5ec9   ; los otros registros
	pop hl			;5eca
	pop bc			;5ecb
	dec c			;5ecc
	jr nz,puerta_2		;5ecd
puerta_3:
	exx			;5ecf   ; el poste derecho
	ld a,c			;5ed0
	exx			;5ed1   ; los otros registros
	inc a			;5ed2
	and 0feh		;5ed3
	add a,a			;5ed5
	add a,05fh		;5ed6
	ld l,a			;5ed8
	adc a,05fh		;5ed9
	sub l			;5edb
	ld h,a			;5edc
	ld a,(iy+000h)		;5edd   ; la linea del suelo a esta distancia
	sub (hl)			;5ee0
	ld c,a			;5ee1
	ld a,(ix+02bh)		;5ee2   ; el borde derecho, byte alto
	or a			;5ee5
	jp nz,no_pinta		;5ee6   ; no: vuelve sin pintar
	ld e,(ix+02ah)		;5ee9   ; el borde derecho
	inc hl			;5eec
	inc hl			;5eed
	ld a,e			;5eee
	add a,(hl)			;5eef
	jp c,no_pinta		;5ef0   ; si: vuelve sin pintar
	cp 0f8h		;5ef3
	jp nc,no_pinta		;5ef5   ; no: vuelve sin pintar
	and 0f8h		;5ef8
	rrca			;5efa
	rrca			;5efb
	rrca			;5efc
	ld e,a			;5efd
	ld a,c			;5efe
	and 00fh		;5eff
	add a,0f0h		;5f01
	ld d,a			;5f03
	ld a,c			;5f04
	add a,020h		;5f05
	and 070h		;5f07
	add a,a			;5f09
	add a,e			;5f0a
	ld e,a			;5f0b
	ld a,(hl)			;5f0c
	inc hl			;5f0d
	ld b,(hl)			;5f0e
	push bc			;5f0f
	push de			;5f10
	ld d,a			;5f11
	exx			;5f12   ; los otros registros
	ld a,c			;5f13
	exx			;5f14   ; los otros registros
	inc a			;5f15
	srl a		;5f16
	ld c,a			;5f18
	add a,a			;5f19
	add a,c			;5f1a
	add a,a			;5f1b
	add a,a			;5f1c
	add a,07bh		;5f1d
	ld l,a			;5f1f
	adc a,05fh		;5f20
	sub l			;5f22
	ld h,a			;5f23
	ld a,(ix+02ah)		;5f24   ; el borde derecho
	sub d			;5f27
	and 006h		;5f28
	rra			;5f2a
	ld c,a			;5f2b
	add a,a			;5f2c
	add a,c			;5f2d
	add a,l			;5f2e   ; suma A a HL
	ld l,a			;5f2f   ; suma A a HL
	adc a,h			;5f30
	sub l			;5f31
	ld h,a			;5f32
	ld a,(hl)			;5f33
	ld de,0361dh		;5f34   ; un dibujo de 1 byte de ancho y B lineas
	dec a			;5f37
	jr z,puerta_4		;5f38
	ld de,03638h		;5f3a   ; de 2 bytes de ancho
puerta_4:
	ld (05f4dh),de		;5f3d   ; guarda que rutina pinta este poste
	inc hl			;5f41
	ld a,(hl)			;5f42
	inc hl			;5f43
	ld h,(hl)			;5f44
	ld l,a			;5f45
	pop de			;5f46
	pop bc			;5f47
	ld c,006h		;5f48
puerta_5:
	push bc			;5f4a
	push hl			;5f4b
	call pinta_1		;5f4c   ; un dibujo de 1 byte de ancho y B lineas
	exx			;5f4f   ; los otros registros
	pop hl			;5f50
	pop bc			;5f51
	dec c			;5f52
	jr nz,puerta_5		;5f53
	exx			;5f55   ; los otros registros
	ret			;5f56

; ----------------------------------------------------------------------
; DATOS mascaras: Los puntos de la izquierda de un byte, de 0 a 7
;   0x5f57..0x5f5f  (8 bytes)
DATA_mascaras:
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 5f57  ........

; ----------------------------------------------------------------------
; DATOS tamanios_puerta: La puerta en siete distancias: altura, los dos
;   margenes y las lineas de cada trozo
;   0x5f5f..0x5f7b  (28 bytes)
DATA_tamanios_puerta:
	defb 060h,010h,010h,010h	; 5f5f
	defb 054h,010h,010h,00eh	; 5f63
	defb 048h,010h,010h,00ch	; 5f67
	defb 03ch,010h,010h,00ah	; 5f6b
	defb 030h,008h,008h,008h	; 5f6f
	defb 024h,008h,008h,006h	; 5f73
	defb 018h,008h,008h,004h	; 5f77

; ----------------------------------------------------------------------
; DATOS postes_puerta: El poste en cada distancia: anchura y dibujo, corrido
;   de dos en dos puntos
;   0x5f7b..0x5fcf  (84 bytes)
DATA_postes_puerta:
	defb 002h,0cfh,066h,002h,0cfh,066h,002h,0cfh,066h,002h,0cfh,066h	; 5f7b  ..f..f..f..f
	defb 002h,097h,066h,002h,097h,066h,002h,097h,066h,002h,097h,066h	; 5f87  ..f..f..f..f
	defb 002h,067h,066h,002h,067h,066h,002h,067h,066h,002h,067h,066h	; 5f93  .gf.gf.gf.gf
	defb 002h,017h,066h,002h,017h,066h,002h,03fh,066h,002h,03fh,066h	; 5f9f  ..f..f.?f.?f
	defb 001h,0e7h,065h,001h,0e7h,065h,002h,0f7h,065h,002h,0f7h,065h	; 5fab  ..e..e..e..e
	defb 001h,09fh,065h,001h,0abh,065h,002h,0b7h,065h,002h,0cfh,065h	; 5fb7  ..e..e..e..e
	defb 001h,077h,065h,001h,07fh,065h,001h,087h,065h,002h,08fh,065h	; 5fc3  .we..e..e..e

; ----------------------------------------------------------------------
; DATOS niveles: La tabla de tamanios de cada una de las 11 distancias
;   0x5fcf..0x5fe5  (22 bytes)
DATA_niveles:
	defw 0652ah	; 5fcf
	defw 064ddh	; 5fd1
	defw 06490h	; 5fd3
	defw 06443h	; 5fd5
	defw 063f6h	; 5fd7
	defw 063a9h	; 5fd9
	defw 0635ch	; 5fdb
	defw 0630fh	; 5fdd
	defw 062c2h	; 5fdf
	defw 06275h	; 5fe1
	defw 06228h	; 5fe3  -> DATA_tamanios

; ----------------------------------------------------------------------
; DATOS curvas: Las curvas: 4 bits de cuantos tramos, menos uno, y 4 de cuanta
;   curva; con el bit 0 a uno, a la derecha. 0xFF, otra casilla del mapa; 0,
;   fin de la vuelta
;   0x5fe5..0x60be  (217 bytes)

; ----------------------------------------------------------------------
; =====  El circuito  =====
; ----------------------------------------------------------------------
DATA_curvas:
	defb 0f0h,0f0h,0b0h,0ffh,0ffh,030h,0ffh,0f0h,0ffh,0f5h,0f5h,0f5h,0f5h,075h,0ffh,0f0h	; 5fe5  .....0.......u..
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0f4h,074h,0ffh,0f5h,075h,0ffh,070h,0ffh,070h,0ffh	; 5ff5  .......t..u.p.p.
	defb 070h,0ffh,0f7h,0f7h,037h,0ffh,0f0h,030h,0ffh,0f0h,030h,0ffh,0f0h,030h,0ffh,0f5h	; 6005  p...7..0..0..0..
	defb 0f5h,0f5h,0ffh,0b0h,0ffh,0b0h,0ffh,0b0h,0ffh,0b0h,0ffh,0b0h,0ffh,0b0h,0ffh,0f0h	; 6015  ................
	defb 0f0h,030h,0ffh,0ffh,095h,0ffh,0f5h,035h,0ffh,0f0h,0d0h,0ffh,0f0h,0d0h,0ffh,0f0h	; 6025  .0.....5........
	defb 0f0h,070h,0ffh,0f5h,0f5h,035h,0ffh,0f0h,0d0h,0ffh,0f0h,0d0h,0ffh,0f0h,0f0h,0b0h	; 6035  .p...5..........
	defb 0ffh,0f5h,0f5h,0f5h,0f5h,055h,0ffh,0f0h,0d0h,0ffh,0f5h,015h,0ffh,0f5h,015h,0ffh	; 6045  .....U..........
	defb 0f5h,015h,0ffh,0f7h,0b7h,0ffh,0f4h,0ffh,0f4h,0ffh,0f4h,0ffh,0f5h,075h,0ffh,0f0h	; 6055  .............u..
	defb 0d0h,0ffh,0f0h,0d0h,0ffh,0f0h,0d0h,0ffh,0f4h,054h,0f6h,0f6h,0b6h,0ffh,0f0h,030h	; 6065  .........T.....0
	defb 0ffh,0f0h,030h,0f4h,034h,0ffh,0e4h,0ffh,0f4h,0f4h,024h,0ffh,0f4h,0f4h,024h,0ffh	; 6075  ..0.4.....$...$.
	defb 0f4h,0f4h,024h,0ffh,0f0h,090h,0ffh,0f5h,0f5h,0ffh,0f5h,0f5h,0ffh,0f4h,0f4h,034h	; 6085  ..$............4
	defb 0ffh,0f3h,0f3h,013h,0ffh,0f0h,060h,0ffh,0f0h,060h,0ffh,0f6h,0f6h,016h,0ffh,0f0h	; 6095  ......`..`......
	defb 0f0h,0f0h,0f0h,010h,0ffh,0f0h,030h,0ffh,0f2h,032h,0ffh,0f2h,032h,0ffh,0f5h,035h	; 60a5  ......0..2..2..5
	defb 0ffh,0f5h,035h,0ffh,0f0h,0f0h,070h,0ffh,000h	; 60b5  ..5...p..

; ----------------------------------------------------------------------
; DATOS cuestas: Las cuestas: cuantos tramos, menos uno, y la pendiente; 8 es
;   llano
;   0x60be..0x6144  (134 bytes)
DATA_cuestas:
	defb 0f8h,0f8h,0f8h,0f8h,0b4h,0f2h,072h,0b4h,0f8h,078h,0fch,0fch,0fch,0f9h,0f9h,0f9h	; 60be  ......r..x......
	defb 0f8h,0f8h,0f8h,0f2h,0d2h,0feh,0deh,0f2h,0f2h,0f2h,0fdh,0fdh,03dh,0f4h,074h,0fch	; 60ce  ............=.t.
	defb 08ch,0f8h,0f8h,0e8h,0fch,09ch,0f4h,0f4h,074h,0fch,0fch,07ch,0f8h,0f9h,0f9h,0f9h	; 60de  ........t..|....
	defb 0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f2h,072h,0f8h,0f8h,0f8h,078h,0fah,0dah,0f8h,0d8h	; 60ee  .......r...x....
	defb 0f6h,0d6h,058h,0f9h,019h,0f4h,0b8h,0f6h,0b6h,0feh,03eh,0f4h,074h,0dch,0f9h,059h	; 60fe  ..X.......>.t..Y
	defb 0f8h,0f8h,058h,0f2h,0feh,058h,0f6h,0f6h,076h,038h,0fch,03ch,0f8h,0f8h,0f8h,0f8h	; 610e  ..X..X..v8.<....
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,078h,0f8h,0f8h,0f8h,0f8h	; 611e  ...........x....
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,098h,0f6h,036h,0f8h,0f8h,078h,0fah	; 612e  ...........6..x.
	defb 03ah,0f8h,0f8h,0f8h,0b8h,000h	; 613e

; ----------------------------------------------------------------------
; DATOS objetos_izquierda: Lo que hay a la izquierda: cuantos, menos uno, y
;   que. 15 es una puerta de control
;   0x6144..0x61b7  (115 bytes)
DATA_objetos_izquierda:
	defb 010h,00fh,0a3h,056h,070h,071h,070h,084h,075h,030h,026h,0f0h,030h,095h,0f0h,010h	; 6144  ...Vpqp.u0&.0...
	defb 035h,070h,071h,0f0h,030h,071h,0d5h,040h,093h,090h,071h,085h,085h,070h,0f5h,035h	; 6154  5pq.0q.@..q..p.5
	defb 010h,00fh,030h,055h,071h,0e0h,0f6h,036h,090h,093h,040h,091h,0c0h,043h,040h,0f4h	; 6164  ..0Uq..6..@..C@.
	defb 034h,040h,095h,030h,071h,040h,0f5h,035h,090h,045h,010h,071h,0f5h,035h,040h,065h	; 6174  4@.0q@.5.E.q.5@e
	defb 070h,095h,040h,071h,040h,033h,095h,090h,094h,093h,040h,095h,040h,0f6h,016h,080h	; 6184  p.@q@3....@.@...
	defb 00fh,0f0h,0f0h,070h,093h,0f0h,0d0h,044h,040h,071h,010h,093h,040h,066h,0e0h,071h	; 6194  ...p...D@q..@f.q
	defb 0e0h,076h,010h,075h,0f0h,050h,073h,070h,074h,090h,075h,0e0h,071h,030h,096h,0f4h	; 61a4  .v.u.Pspt.u.q0..
	defb 034h,030h,000h	; 61b4

; ----------------------------------------------------------------------
; DATOS objetos_derecha: Lo que hay a la derecha
;   0x61b7..0x6228  (113 bytes)
DATA_objetos_derecha:
	defb 020h,0a3h,050h,074h,070h,075h,080h,075h,0f0h,030h,0f5h,035h,070h,076h,072h,090h	; 61b7   .Ptpu.u.0.5pvr.
	defb 0f5h,045h,0f0h,030h,0f6h,036h,094h,0f0h,0f0h,0f5h,025h,020h,030h,075h,0f0h,0f0h	; 61c7  .E.0.6....% 0u..
	defb 070h,096h,0f0h,040h,093h,074h,090h,0f5h,035h,010h,093h,030h,055h,0f0h,030h,0f5h	; 61d7  p..@.t..5..0U.0.
	defb 035h,040h,045h,0f0h,030h,093h,040h,072h,095h,070h,072h,040h,094h,090h,0f5h,035h	; 61e7  5@E.0.@r.pr@...5
	defb 040h,043h,040h,072h,040h,0f6h,036h,020h,070h,072h,030h,095h,030h,093h,030h,072h	; 61f7  @C@r@.6 pr0.0.0r
	defb 030h,094h,030h,096h,050h,093h,090h,095h,030h,072h,010h,073h,0f0h,010h,044h,020h	; 6207  0.0.P...0r.s..D 
	defb 096h,072h,0f3h,033h,090h,095h,0b0h,072h,030h,093h,090h,0f5h,035h,040h,046h,020h	; 6217  .r.3...r0...5@F 
	defb 000h	; 6227

; ----------------------------------------------------------------------
; DATOS tamanios: Siete fichas de 11 bytes en cada distancia: altura, los dos
;   margenes y cuatro dibujos, corridos de dos en dos puntos
;   0x6228..0x6577  (847 bytes)
DATA_tamanios:
	defb 004h,000h,000h	; 6228
	defw 05584h,0558eh,055a0h,055b2h	; 622b  -> DATA_rivales 0x558e 0x55a0 0x55b2
	defw 00804h,00f08h,01967h,02367h	; 6233
	defw 02d67h,00467h,00408h,0670fh	; 623b  -> 0x2d67 0x0467 0x0408 DATA_carteles_1
	defw 06719h,06723h,0672dh,00804h	; 6243
	defw 00f08h,01967h,02367h,02d67h	; 624b
	defw 00467h,00808h,0670fh,06719h	; 6253  -> 0x0467 0x0808 DATA_carteles_1 0x6719
	defw 06723h,0672dh,00809h,0f708h	; 625b
	defw 00b78h,01f79h,04579h,00379h	; 6263
	defw 00106h,08be1h,08be5h,08be9h	; 626b  -> 0x0106 DATA_bajos 0x8be5 0x8be9
	defw 08bedh,00004h,08400h,08e55h	; 6273
	defw 0a055h,0b255h,00555h,00509h	; 627b
	defw 0673fh,0674bh,06757h,0676dh	; 6283
	defw 00905h,03f0ah,04b67h,05767h	; 628b
	defw 06d67h,00567h,00a09h,0673fh	; 6293
	defw 0674bh,06757h,0676dh,00905h	; 629b
	defw 03f0ah,04b67h,05767h,06d67h	; 62a3
	defw 00d67h,00a09h,0796bh,07987h	; 62ab
	defw 079a3h,079d9h,00605h,0f302h	; 62b3
	defw 0f98bh,0ff8bh,0098bh,0048ch	; 62bb
	defw 00000h,05584h,0558eh,055a0h	; 62c3  -> DATA_relleno_0 DATA_rivales 0x558e 0x55a0
	defw 055b2h,00a06h,08307h,09167h	; 62cb
	defw 09f67h,0b967h,00667h,00d0ah	; 62d3
	defw 06783h,06791h,0679fh,067b9h	; 62db
	defw 00a06h,0830dh,09167h,09f67h	; 62e3
	defw 0b967h,00667h,00d0ah,06783h	; 62eb
	defw 06791h,0679fh,067b9h,00a11h	; 62f3
	defw 00f0dh,0337ah,0797ah,0bf7ah	; 62fb
	defw 0067ah,00306h,08c13h,08c1bh	; 6303
	defw 08c23h,08c31h,00006h,0c400h	; 630b
	defw 0de55h,0f855h,01255h,00756h	; 6313
	defw 0080bh,067d3h,067e3h,06801h	; 631b
	defw 0681fh,00b07h,0290fh,03987h	; 6323
	defw 05787h,07587h,00887h,00f0bh	; 632b
	defw 06c8bh,06c9dh,06cbfh,06ce1h	; 6333  -> DATA_carteles_3 0x6c9d 0x6cbf 0x6ce1
	defw 00b08h,08b0fh,09d6ch,0bf6ch	; 633b
	defw 0e16ch,0156ch,00f0bh,07b05h	; 6343
	defw 07b5bh,07bb1h,07c07h,00608h	; 634b
	defw 03f05h,0498ch,05b8ch,05b8ch	; 6353
	defw 0088ch,00000h,0562ch,0564eh	; 635b  -> 0x088c DATA_relleno_0 0x562c 0x564e
	defw 05670h,05692h,00c09h,03d0ah	; 6363
	defw 05168h,07768h,09d68h,00968h	; 636b
	defw 0110ch,08793h,087a7h,087cdh	; 6373
	defw 087f3h,00c0ah,00311h,02d6dh	; 637b
	defw 0576dh,0816dh,00a6dh,0110ch	; 6383
	defw 072fdh,07327h,07351h,0737bh	; 638b  -> DATA_carteles_4 0x7327 0x7351 0x737b
	defw 00c19h,05d11h,0c37ch,0297ch	; 6393
	defw 08f7dh,00a7dh,00606h,08c7fh	; 639b
	defw 08c8bh,08ca1h,08cb7h,0000bh	; 63a3
	defw 0c400h,00856h,04c57h,09057h	; 63ab
	defw 00b57h,00c0dh,068c3h,068f1h	; 63b3
	defw 0691fh,0694dh,00d0bh,01914h	; 63bb
	defw 04788h,07588h,0a388h,00c88h	; 63c3
	defw 0140dh,06dabh,06dddh,06e0fh	; 63cb
	defw 06e41h,00d0ch,0a514h,0d773h	; 63d3
	defw 00973h,03b74h,01e74h,0140dh	; 63db
	defw 07df5h,07e6fh,07ee9h,07f63h	; 63e3
	defw 0000dh,0cd07h,0e78ch,0018ch	; 63eb
	defw 01b8dh,0098dh,00000h,057d4h	; 63f3  -> 0x1b8d 0x098d DATA_relleno_0 0x57d4
	defw 057d4h,05880h,05880h,00e0ch	; 63fb
	defw 07b0eh,07b69h,0ad69h,0ad69h	; 6403
	defw 00c69h,0160eh,088d1h,088d1h	; 640b
	defw 08903h,08903h,00e0fh,08b16h	; 6413
	defw 08b6eh,0c96eh,0c96eh,00f6eh	; 641b
	defw 0160eh,07485h,07485h,074c3h	; 6423
	defw 074c3h,00e23h,01916h,01980h	; 642b
	defw 0a780h,0a780h,01180h,00800h	; 6433
	defw 08d41h,08d41h,08d5fh,08d5fh	; 643b
	defw 0000eh,0d400h,02a57h,08058h	; 6443
	defw 0f258h,00e58h,0100fh,069dfh	; 644b
	defw 069dfh,06a19h,06a19h,00f0eh	; 6453
	defw 03519h,03589h,06f89h,06f89h	; 645b  -> traza_borde_3 0x3589 0x6f89 0x6f89
	defw 01289h,0190fh,06f25h,06f25h	; 6463
	defw 06f93h,06f93h,00f12h,01f19h	; 646b
	defw 01f75h,08d75h,08d75h,02a75h	; 6473
	defw 0190fh,0817bh,0817bh,0817bh	; 647b
	defw 0817bh,00018h,08b08h,08b8dh	; 6483
	defw 0bd8dh,0bd8dh,0138dh,00000h	; 648b  -> 0xbd8d 0xbd8d 0x138d DATA_relleno_0
	defw 05964h,05964h,059feh,059feh	; 6493
	defw 01013h,06f15h,06f6ah,06f6ah	; 649b
	defw 06f6ah,0136ah,01e10h,089c5h	; 64a3
	defw 089c5h,089c5h,089c5h,01017h	; 64ab
	defw 0011eh,00170h,00170h,00170h	; 64b3
	defw 01770h,01e10h,075fbh,075fbh	; 64bb
	defw 075fbh,075fbh,01030h,0251eh	; 64c3
	defw 02582h,02582h,02582h,02082h	; 64cb
	defw 00800h,08defh,08defh,08defh	; 64d3
	defw 08defh,00018h,0be00h,0be5ah	; 64db
	defw 0b05ah,0b05bh,01a5bh,01c11h	; 64e3
	defw 06ae3h,06ae3h,06ae3h,06ae3h	; 64eb
	defw 0111ah,03926h,0398ah,0398ah	; 64f3
	defw 0398ah,01e8ah,02611h,0708dh	; 64fb
	defw 0708dh,0708dh,0708dh,0111eh	; 6503
	defw 08726h,08776h,08776h,08776h	; 650b
	defw 03d76h,02611h,08347h,08347h	; 6513
	defw 08347h,08347h,00028h,02d09h	; 651b
	defw 02d8eh,02d8eh,02d8eh,0208eh	; 6523
	defw 00000h,04982h,04982h,04982h	; 652b  -> DATA_relleno_0 DATA_coche_cuestas DATA_coche_cuestas DATA_coche_cuestas
	defw 04982h,01221h,08122h,0816bh	; 6533  -> DATA_coche_cuestas 0x1221 0x8122 0x816b
	defw 0816bh,0816bh,0216bh,02c12h	; 653b
	defw 08ad7h,08ad7h,08ad7h,08ad7h	; 6543
	defw 01226h,07f2ch,07f71h,07f71h	; 654b
	defw 07f71h,02671h,02c12h,07779h	; 6553
	defw 07779h,07779h,07779h,0124eh	; 655b
	defw 0b72ch,0b784h,0b784h,0b784h	; 6563
	defw 02e84h,00a00h,08e8fh,08e8fh	; 656b
	defw 08e8fh,08e8fh	; 6573

; ----------------------------------------------------------------------
; DATOS poste_puntos: Los dibujos del poste de la puerta
;   0x6577..0x670f  (408 bytes)
DATA_poste_puntos:
	defb 0ffh,0f0h,09fh,090h,09fh,090h,0ffh,0f0h,0ffh,03ch,0e7h,024h,0e7h,024h,0ffh,03ch	; 6577  .........<.$.$.<
	defb 0ffh,00fh,0f9h,009h,0f9h,009h,0ffh,00fh,0ffh,003h,0ffh,0c0h,0feh,002h,07fh,040h	; 6587  ...............@
	defb 0feh,002h,07fh,040h,0ffh,003h,0ffh,0c0h,0ffh,0fch,087h,084h,0b7h,0b4h,0b7h,0b4h	; 6597  ...@............
	defb 087h,084h,0ffh,0fch,0ffh,03fh,0e1h,021h,0edh,02dh,0edh,02dh,0e1h,021h,0ffh,03fh	; 65a7  .....?.!.-.-.!.?
	defb 0ffh,00fh,0ffh,0c0h,0f8h,008h,07fh,040h,0fbh,00bh,07fh,040h,0fbh,00bh,07fh,040h	; 65b7  .......@...@...@
	defb 0f8h,008h,07fh,040h,0ffh,00fh,0ffh,0c0h,0ffh,003h,0ffh,0f0h,0feh,002h,01fh,010h	; 65c7  ...@............
	defb 0feh,002h,0dfh,0d0h,0feh,002h,0dfh,0d0h,0feh,002h,01fh,010h,0ffh,003h,0ffh,0f0h	; 65d7  ................
	defb 0ffh,0ffh,081h,081h,0bdh,0bdh,0b5h,0b5h,0adh,0adh,0bdh,0bdh,081h,081h,0ffh,0ffh	; 65e7  ................
	defb 0ffh,00fh,0ffh,0f0h,0f8h,008h,01fh,010h,0fbh,00bh,0dfh,0d0h,0fbh,00bh,05fh,050h	; 65f7  .............._P
	defb 0fah,00ah,0dfh,0d0h,0fbh,00bh,0dfh,0d0h,0f8h,008h,01fh,010h,0ffh,00fh,0ffh,0f0h	; 6607  ................
	defb 0ffh,0ffh,0ffh,0c0h,080h,080h,07fh,040h,0bfh,0bfh,07fh,040h,0b3h,0b3h,07fh,040h	; 6617  .......@...@...@
	defb 0adh,0adh,07fh,040h,0adh,0adh,07fh,040h,0b3h,0b3h,07fh,040h,0bfh,0bfh,07fh,040h	; 6627  ...@...@...@...@
	defb 080h,080h,07fh,040h,0ffh,0ffh,0ffh,0c0h,0ffh,00fh,0ffh,0fch,0f8h,008h,007h,004h	; 6637  ...@............
	defb 0fbh,00bh,0f7h,0f4h,0fbh,00bh,037h,034h,0fah,00ah,0d7h,0d4h,0fah,00ah,0d7h,0d4h	; 6647  ......74........
	defb 0fbh,00bh,037h,034h,0fbh,00bh,0f7h,0f4h,0f8h,008h,007h,004h,0ffh,00fh,0ffh,0fch	; 6657  ..74............
	defb 0ffh,0ffh,0ffh,0f0h,080h,080h,01fh,010h,0bfh,0bfh,0dfh,0d0h,0b0h,0b0h,0dfh,0d0h	; 6667  ................
	defb 0a9h,0a9h,05fh,050h,0a6h,0a6h,05fh,050h,0a6h,0a6h,05fh,050h,0a9h,0a9h,05fh,050h	; 6677  .._P.._P.._P.._P
	defb 0b0h,0b0h,0dfh,0d0h,0bfh,0bfh,0dfh,0d0h,080h,080h,01fh,010h,0ffh,0ffh,0ffh,0f0h	; 6687  ................
	defb 0ffh,0ffh,0ffh,0fch,080h,080h,007h,004h,0bfh,0bfh,0e7h,0e4h,0b0h,0b0h,077h,074h	; 6697  ..............wt
	defb 0b8h,0b8h,0b7h,0b4h,0bdh,0bdh,057h,054h,0aeh,0aeh,097h,094h,0a5h,0a5h,017h,014h	; 66a7  ......WT........
	defb 0abh,0abh,097h,094h,0b5h,0b5h,0d7h,0d4h,0a8h,0a8h,0f7h,0f4h,0bfh,0bfh,0f7h,0f4h	; 66b7  ................
	defb 080h,080h,007h,004h,0ffh,0ffh,0ffh,0fch,0ffh,0ffh,0ffh,0ffh,080h,080h,001h,001h	; 66c7  ................
	defb 0bfh,0bfh,0f9h,0f9h,0b0h,0b0h,01dh,01dh,0b8h,0b8h,02dh,02dh,0bch,0bch,055h,055h	; 66d7  ..........--..UU
	defb 0aeh,0aeh,0a5h,0a5h,0a7h,0a7h,045h,045h,0a2h,0a2h,085h,085h,0a5h,0a5h,0c5h,0c5h	; 66e7  ......EE........
	defb 0aah,0aah,0e5h,0e5h,0b4h,0b4h,075h,075h,0a8h,0a8h,03dh,03dh,0bfh,0bfh,0fdh,0fdh	; 66f7  ......uu..==....
	defb 080h,080h,001h,001h,0ffh,0ffh,0ffh,0ffh	; 6707  ........

; ----------------------------------------------------------------------
; DATOS carteles_1: La flecha a la derecha, tipo 1, y los carteles de lejos,
;   que valen para todos
;   0x670f..0x6c8b  (1404 bytes)
DATA_carteles_1:
	defb 004h,001h,0ffh,0f0h,0bfh,0b0h,0dfh,0d0h,0ffh,0f0h,004h,001h,0ffh,03ch,0efh,02ch	; 670f  .............<.,
	defb 0f7h,034h,0ffh,03ch,004h,001h,0ffh,00fh,0fbh,00bh,0fdh,00dh,0ffh,00fh,004h,002h	; 671f  .4.<............
	defb 0ffh,003h,0ffh,0c0h,0feh,002h,0ffh,0c0h,0ffh,003h,07fh,040h,0ffh,003h,0ffh,0c0h	; 672f  ...........@....
	defb 005h,001h,0ffh,0f8h,0efh,0e8h,0bfh,0b8h,0efh,0e8h,0ffh,0f8h,005h,001h,0ffh,03eh	; 673f  ...............>
	defb 0fbh,03ah,0efh,02eh,0fbh,03ah,0ffh,03eh,005h,002h,0ffh,00fh,0ffh,080h,0feh,00eh	; 674f  .:...:.>........
	defb 0ffh,080h,0fbh,00bh,0ffh,080h,0feh,00eh,0ffh,080h,0ffh,00fh,0ffh,080h,005h,002h	; 675f  ................
	defb 0ffh,003h,0ffh,0e0h,0ffh,003h,0bfh,0a0h,0feh,002h,0ffh,0e0h,0ffh,003h,0bfh,0a0h	; 676f  ................
	defb 0ffh,003h,0ffh,0e0h,006h,001h,0ffh,0fch,0f7h,0f4h,0bfh,0bch,0bfh,0bch,0f7h,0f4h	; 677f  ................
	defb 0ffh,0fch,006h,001h,0ffh,03fh,0fdh,03dh,0efh,02fh,0efh,02fh,0fdh,03dh,0ffh,03fh	; 678f  .....?.=././.=.?
	defb 006h,002h,0ffh,00fh,0ffh,0c0h,0ffh,00fh,07fh,040h,0fbh,00bh,0ffh,0c0h,0fbh,00bh	; 679f  .........@......
	defb 0ffh,0c0h,0ffh,00fh,07fh,040h,0ffh,00fh,0ffh,0c0h,006h,002h,0ffh,003h,0ffh,0f0h	; 67af  .....@..........
	defb 0ffh,003h,0dfh,0d0h,0feh,002h,0ffh,0f0h,0feh,002h,0ffh,0f0h,0ffh,003h,0dfh,0d0h	; 67bf  ................
	defb 0ffh,003h,0ffh,0f0h,007h,001h,0ffh,0feh,0f3h,0f2h,0bbh,0bah,09fh,09eh,0bbh,0bah	; 67cf  ................
	defb 0f3h,0f2h,0ffh,0feh,007h,002h,0ffh,03fh,0ffh,080h,0fch,03ch,0ffh,080h,0eeh,02eh	; 67df  .......?...<....
	defb 0ffh,080h,0e7h,027h,0ffh,080h,0eeh,02eh,0ffh,080h,0fch,03ch,0ffh,080h,0ffh,03fh	; 67ef  ...'.......<...?
	defb 0ffh,080h,007h,002h,0ffh,00fh,0ffh,0e0h,0ffh,00fh,03fh,020h,0fbh,00bh,0bfh,0a0h	; 67ff  ..........? ....
	defb 0f9h,009h,0ffh,0e0h,0fbh,00bh,0bfh,0a0h,0ffh,00fh,03fh,020h,0ffh,00fh,0ffh,0e0h	; 680f  ..........? ....
	defb 007h,002h,0ffh,003h,0ffh,0f8h,0ffh,003h,0cfh,0c8h,0feh,002h,0efh,0e8h,0feh,002h	; 681f  ................
	defb 07fh,078h,0feh,002h,0efh,0e8h,0ffh,003h,0cfh,0c8h,0ffh,003h,0ffh,0f8h,009h,001h	; 682f  .x..............
	defb 0ffh,0ffh,0f9h,0f9h,0bdh,0bdh,09fh,09fh,09fh,09fh,0bdh,0bdh,0f9h,0f9h,0ffh,0ffh	; 683f  ................
	defb 0ffh,042h,009h,002h,0ffh,03fh,0ffh,0c0h,0feh,03eh,07fh,040h,0efh,02fh,07fh,040h	; 684f  .B...?...>.@./.@
	defb 0e7h,027h,0ffh,0c0h,0e7h,027h,0ffh,0c0h,0efh,02fh,07fh,040h,0feh,03eh,07fh,040h	; 685f  .'...'.../.@.>.@
	defb 0ffh,03fh,0ffh,0c0h,0ffh,010h,0ffh,080h,009h,002h,0ffh,00fh,0ffh,0f0h,0ffh,00fh	; 686f  .?..............
	defb 09fh,090h,0fbh,00bh,0dfh,0d0h,0f9h,009h,0ffh,0f0h,0f9h,009h,0ffh,0f0h,0fbh,00bh	; 687f  ................
	defb 0dfh,0d0h,0ffh,00fh,09fh,090h,0ffh,00fh,0ffh,0f0h,0ffh,004h,0ffh,020h,009h,002h	; 688f  ............. ..
	defb 0ffh,003h,0ffh,0fch,0ffh,003h,0e7h,0e4h,0feh,002h,0f7h,0f4h,0feh,002h,07fh,07ch	; 689f  ...............|
	defb 0feh,002h,07fh,07ch,0feh,002h,0f7h,0f4h,0ffh,003h,0e7h,0e4h,0ffh,003h,0ffh,0fch	; 68af  ...|............
	defb 0ffh,001h,0ffh,008h,00bh,002h,0ffh,0ffh,0ffh,0c0h,0fch,0fch,07fh,040h,0beh,0beh	; 68bf  .............@..
	defb 07fh,040h,09fh,09fh,07fh,040h,08fh,08fh,0ffh,0c0h,08fh,08fh,0ffh,0c0h,09fh,09fh	; 68cf  .@...@..........
	defb 07fh,040h,0beh,0beh,07fh,040h,0fch,0fch,07fh,040h,0ffh,0ffh,0ffh,0c0h,0ffh,021h	; 68df  .@...@...@.....!
	defb 0ffh,000h,00bh,002h,0ffh,03fh,0ffh,0f0h,0ffh,03fh,01fh,010h,0efh,02fh,09fh,090h	; 68ef  .....?...?.../..
	defb 0e7h,027h,0dfh,0d0h,0e3h,023h,0ffh,0f0h,0e3h,023h,0ffh,0f0h,0e7h,027h,0dfh,0d0h	; 68ff  .'...#...#...'..
	defb 0efh,02fh,09fh,090h,0ffh,03fh,01fh,010h,0ffh,03fh,0ffh,0f0h,0ffh,008h,0ffh,040h	; 690f  ./...?...?.....@
	defb 00bh,002h,0ffh,00fh,0ffh,0fch,0ffh,00fh,0c7h,0c4h,0fbh,00bh,0e7h,0e4h,0f9h,009h	; 691f  ................
	defb 0f7h,0f4h,0f8h,008h,0ffh,0fch,0f8h,008h,0ffh,0fch,0f9h,009h,0f7h,0f4h,0fbh,00bh	; 692f  ................
	defb 0e7h,0e4h,0ffh,00fh,0c7h,0c4h,0ffh,00fh,0ffh,0fch,0ffh,002h,0ffh,010h,00bh,002h	; 693f  ................
	defb 0ffh,003h,0ffh,0ffh,0ffh,003h,0f1h,0f1h,0feh,002h,0f9h,0f9h,0feh,002h,07dh,07dh	; 694f  ..............}}
	defb 0feh,002h,03fh,03fh,0feh,002h,03fh,03fh,0feh,002h,07dh,07dh,0feh,002h,0f9h,0f9h	; 695f  ..??..??..}}....
	defb 0ffh,003h,0f1h,0f1h,0ffh,003h,0ffh,0ffh,0ffh,000h,0ffh,084h,00ch,002h,0ffh,0ffh	; 696f  ................
	defb 0ffh,0e0h,0fch,0fch,03fh,020h,0beh,0beh,03fh,020h,09fh,09fh,03fh,020h,08fh,08fh	; 697f  ....? ..? ..? ..
	defb 0bfh,0a0h,087h,087h,0ffh,0e0h,08fh,08fh,0bfh,0a0h,09fh,09fh,03fh,020h,0beh,0beh	; 698f  ............? ..
	defb 03fh,020h,0fch,0fch,03fh,020h,0ffh,0ffh,0ffh,0e0h,0ffh,020h,0ffh,080h,00ch,002h	; 699f  ? ..? ..... ....
	defb 0ffh,00fh,0ffh,0feh,0ffh,00fh,0c3h,0c2h,0fbh,00bh,0e3h,0e2h,0f9h,009h,0f3h,0f2h	; 69af  ................
	defb 0f8h,008h,0fbh,0fah,0f8h,008h,07fh,07eh,0f8h,008h,0fbh,0fah,0f9h,009h,0f3h,0f2h	; 69bf  .......~........
	defb 0fbh,00bh,0e3h,0e2h,0ffh,00fh,0c3h,0c2h,0ffh,00fh,0ffh,0feh,0ffh,002h,0ffh,008h	; 69cf  ................
	defb 00eh,002h,0ffh,0ffh,0ffh,0f8h,0feh,0feh,00fh,008h,0bfh,0bfh,00fh,008h,09fh,09fh	; 69df  ................
	defb 08fh,088h,08fh,08fh,0cfh,0c8h,087h,087h,0efh,0e8h,083h,083h,0ffh,0f8h,087h,087h	; 69ef  ................
	defb 0efh,0e8h,08fh,08fh,0cfh,0c8h,09fh,09fh,08fh,088h,0bfh,0bfh,00fh,008h,0feh,0feh	; 69ff  ................
	defb 00fh,008h,0ffh,0ffh,0ffh,0f8h,0ffh,020h,0ffh,020h,00eh,003h,0ffh,00fh,0ffh,0ffh	; 6a0f  ....... . ......
	defb 0ffh,080h,0ffh,00fh,0e0h,0e0h,0ffh,080h,0fbh,00bh,0f0h,0f0h,0ffh,080h,0f9h,009h	; 6a1f  ................
	defb 0f8h,0f8h,0ffh,080h,0f8h,008h,0fch,0fch,0ffh,080h,0f8h,008h,07eh,07eh,0ffh,080h	; 6a2f  ............~~..
	defb 0f8h,008h,03fh,03fh,0ffh,080h,0f8h,008h,07eh,07eh,0ffh,080h,0f8h,008h,0fch,0fch	; 6a3f  ..??....~~......
	defb 0ffh,080h,0f9h,009h,0f8h,0f8h,0ffh,080h,0fbh,00bh,0f0h,0f0h,0ffh,080h,0ffh,00fh	; 6a4f  ................
	defb 0e0h,0e0h,0ffh,080h,0ffh,00fh,0ffh,0ffh,0ffh,080h,0ffh,002h,0ffh,002h,0ffh,000h	; 6a5f  ................
	defb 013h,003h,0ffh,0ffh,0ffh,0ffh,0ffh,080h,0ffh,0ffh,080h,080h,0ffh,080h,0bfh,0bfh	; 6a6f  ................
	defb 0c0h,0c0h,0ffh,080h,09fh,09fh,0e0h,0e0h,0ffh,080h,08fh,08fh,0f0h,0f0h,0ffh,080h	; 6a7f  ................
	defb 087h,087h,0f8h,0f8h,0ffh,080h,083h,083h,0fch,0fch,0ffh,080h,081h,081h,0feh,0feh	; 6a8f  ................
	defb 0ffh,080h,080h,080h,0ffh,0ffh,0ffh,080h,081h,081h,0feh,0feh,0ffh,080h,083h,083h	; 6a9f  ................
	defb 0fch,0fch,0ffh,080h,087h,087h,0f8h,0f8h,0ffh,080h,08fh,08fh,0f0h,0f0h,0ffh,080h	; 6aaf  ................
	defb 09fh,09fh,0e0h,0e0h,0ffh,080h,0bfh,0bfh,0c0h,0c0h,0ffh,080h,0ffh,0ffh,080h,080h	; 6abf  ................
	defb 0ffh,080h,0ffh,0ffh,0ffh,0ffh,0ffh,080h,0ffh,030h,0ffh,006h,0ffh,000h,0ffh,030h	; 6acf  .........0.....0
	defb 0ffh,006h,0ffh,000h,01ah,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0f0h,0f0h	; 6adf  ................
	defb 003h,002h,0bfh,0bfh,0f8h,0f8h,003h,002h,09fh,09fh,0fch,0fch,003h,002h,08fh,08fh	; 6aef  ................
	defb 0feh,0feh,003h,002h,087h,087h,0ffh,0ffh,003h,002h,083h,083h,0ffh,0ffh,083h,082h	; 6aff  ................
	defb 081h,081h,0ffh,0ffh,0c3h,0c2h,080h,080h,0ffh,0ffh,0e3h,0e2h,080h,080h,07fh,07fh	; 6b0f  ................
	defb 0f3h,0f2h,080h,080h,03fh,03fh,0fbh,0fah,080h,080h,01fh,01fh,0ffh,0feh,080h,080h	; 6b1f  ....??..........
	defb 03fh,03fh,0fbh,0fah,080h,080h,07fh,07fh,0f3h,0f2h,080h,080h,0ffh,0ffh,0e3h,0e2h	; 6b2f  ??..............
	defb 081h,081h,0ffh,0ffh,0c3h,0c2h,083h,083h,0ffh,0ffh,083h,082h,087h,087h,0ffh,0ffh	; 6b3f  ................
	defb 003h,002h,08fh,08fh,0feh,0feh,003h,002h,09fh,09fh,0fch,0fch,003h,002h,0bfh,0bfh	; 6b4f  ................
	defb 0f8h,0f8h,003h,002h,0ffh,0ffh,0f0h,0f0h,003h,002h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 6b5f  ................
	defb 0efh,028h,0ffh,000h,0efh,028h,0efh,028h,0ffh,000h,0efh,028h,0ffh,038h,0ffh,000h	; 6b6f  .(...(.(...(.8..
	defb 0ffh,038h,021h,004h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0ffh,0ffh,0ffh,0ffh	; 6b7f  .8!.............
	defb 000h,000h,007h,004h,0bfh,0bfh,0ffh,0ffh,080h,080h,007h,004h,09fh,09fh,0ffh,0ffh	; 6b8f  ................
	defb 0c0h,0c0h,007h,004h,08fh,08fh,0ffh,0ffh,0e0h,0e0h,007h,004h,087h,087h,0ffh,0ffh	; 6b9f  ................
	defb 0f0h,0f0h,007h,004h,083h,083h,0ffh,0ffh,0f8h,0f8h,007h,004h,081h,081h,0ffh,0ffh	; 6baf  ................
	defb 0fch,0fch,007h,004h,080h,080h,0ffh,0ffh,0feh,0feh,007h,004h,080h,080h,07fh,07fh	; 6bbf  ................
	defb 0ffh,0ffh,007h,004h,080h,080h,03fh,03fh,0ffh,0ffh,087h,084h,080h,080h,01fh,01fh	; 6bcf  ......??........
	defb 0ffh,0ffh,0c7h,0c4h,080h,080h,00fh,00fh,0ffh,0ffh,0e7h,0e4h,080h,080h,007h,007h	; 6bdf  ................
	defb 0ffh,0ffh,0f7h,0f4h,080h,080h,003h,003h,0ffh,0ffh,0ffh,0fch,080h,080h,003h,003h	; 6bef  ................
	defb 0ffh,0ffh,0ffh,0fch,080h,080h,007h,007h,0ffh,0ffh,0f7h,0f4h,080h,080h,00fh,00fh	; 6bff  ................
	defb 0ffh,0ffh,0e7h,0e4h,080h,080h,01fh,01fh,0ffh,0ffh,0c7h,0c4h,080h,080h,03fh,03fh	; 6c0f  ..............??
	defb 0ffh,0ffh,087h,084h,080h,080h,07fh,07fh,0ffh,0ffh,007h,004h,080h,080h,0ffh,0ffh	; 6c1f  ................
	defb 0feh,0feh,007h,004h,081h,081h,0ffh,0ffh,0fch,0fch,007h,004h,083h,083h,0ffh,0ffh	; 6c2f  ................
	defb 0f8h,0f8h,007h,004h,087h,087h,0ffh,0ffh,0f0h,0f0h,007h,004h,08fh,08fh,0ffh,0ffh	; 6c3f  ................
	defb 0e0h,0e0h,007h,004h,09fh,09fh,0ffh,0ffh,0c0h,0c0h,007h,004h,0bfh,0bfh,0ffh,0ffh	; 6c4f  ................
	defb 080h,080h,007h,004h,0ffh,0ffh,0ffh,0ffh,000h,000h,007h,004h,0ffh,0ffh,0ffh,0ffh	; 6c5f  ................
	defb 0ffh,0ffh,0ffh,0fch,0f3h,012h,0ffh,000h,0ffh,001h,03fh,020h,0f3h,012h,0ffh,000h	; 6c6f  ..........? ....
	defb 0ffh,001h,03fh,020h,0ffh,01eh,0ffh,000h,0ffh,001h,0ffh,0e0h	; 6c7f  ..? ........

; ----------------------------------------------------------------------
; DATOS carteles_3: El cartel de las curvas, tipo 3
;   0x6c8b..0x72fd  (1650 bytes)
DATA_carteles_3:
	defb 008h,001h,0ffh,0ffh,081h,081h,0cbh,0cbh,0a5h,0a5h,0cbh,0cbh,081h,081h,0ffh,0ffh	; 6c8b  ................
	defb 0ffh,024h,008h,002h,0ffh,03fh,0ffh,0c0h,0e0h,020h,07fh,040h,0f2h,032h,0ffh,0c0h	; 6c9b  .$...?... .@.2..
	defb 0e9h,029h,07fh,040h,0f2h,032h,0ffh,0c0h,0e0h,020h,07fh,040h,0ffh,03fh,0ffh,0c0h	; 6cab  .).@.2... .@.?..
	defb 0ffh,009h,0ffh,000h,008h,002h,0ffh,00fh,0ffh,0f0h,0f8h,008h,01fh,010h,0fch,00ch	; 6cbb  ................
	defb 0bfh,0b0h,0fah,00ah,05fh,050h,0fch,00ch,0bfh,0b0h,0f8h,008h,01fh,010h,0ffh,00fh	; 6ccb  ...._P..........
	defb 0ffh,0f0h,0ffh,002h,0ffh,040h,008h,002h,0ffh,003h,0ffh,0fch,0feh,002h,007h,004h	; 6cdb  .....@..........
	defb 0ffh,003h,02fh,02ch,0feh,002h,097h,094h,0ffh,003h,02fh,02ch,0feh,002h,007h,004h	; 6ceb  ../,....../,....
	defb 0ffh,003h,0ffh,0fch,0ffh,000h,0ffh,090h,00ah,002h,0ffh,0ffh,0ffh,0c0h,080h,080h	; 6cfb  ................
	defb 07fh,040h,098h,098h,07fh,040h,09bh,09bh,07fh,040h,0b3h,0b3h,07fh,040h,0b6h,0b6h	; 6d0b  .@...@...@...@..
	defb 07fh,040h,086h,086h,07fh,040h,080h,080h,07fh,040h,0ffh,0ffh,0ffh,0c0h,0ffh,021h	; 6d1b  .@...@...@.....!
	defb 0ffh,000h,00ah,002h,0ffh,03fh,0ffh,0f0h,0e0h,020h,01fh,010h,0e6h,026h,01fh,010h	; 6d2b  .....?... ...&..
	defb 0e6h,026h,0dfh,0d0h,0ech,02ch,0dfh,0d0h,0edh,02dh,09fh,090h,0e1h,021h,09fh,090h	; 6d3b  .&...,...-...!..
	defb 0e0h,020h,01fh,010h,0ffh,03fh,0ffh,0f0h,0ffh,008h,0ffh,040h,00ah,002h,0ffh,00fh	; 6d4b  . ...?.....@....
	defb 0ffh,0fch,0f8h,008h,007h,004h,0f9h,009h,087h,084h,0f9h,009h,0b7h,0b4h,0fbh,00bh	; 6d5b  ................
	defb 037h,034h,0fbh,00bh,067h,064h,0f8h,008h,067h,064h,0f8h,008h,007h,004h,0ffh,00fh	; 6d6b  74..gd..gd......
	defb 0ffh,0fch,0ffh,002h,0ffh,010h,00ah,002h,0ffh,003h,0ffh,0ffh,0feh,002h,001h,001h	; 6d7b  ................
	defb 0feh,002h,061h,061h,0feh,002h,06dh,06dh,0feh,002h,0cdh,0cdh,0feh,002h,0d9h,0d9h	; 6d8b  ..aa..mm........
	defb 0feh,002h,019h,019h,0feh,002h,001h,001h,0ffh,003h,0ffh,0ffh,0ffh,000h,0ffh,084h	; 6d9b  ................
	defb 00ch,002h,0ffh,0ffh,0ffh,0f0h,080h,080h,01fh,010h,09ch,09ch,01fh,010h,095h,095h	; 6dab  ................
	defb 0dfh,0d0h,0a9h,0a9h,0dfh,0d0h,0d3h,0d3h,09fh,090h,0f7h,0f7h,01fh,010h,087h,087h	; 6dbb  ................
	defb 01fh,010h,087h,087h,01fh,010h,080h,080h,01fh,010h,0ffh,0ffh,0ffh,0f0h,0ffh,030h	; 6dcb  ...............0
	defb 0ffh,0c0h,00ch,002h,0ffh,03fh,0ffh,0fch,0e0h,020h,007h,004h,0e7h,027h,007h,004h	; 6ddb  .....?... ...'..
	defb 0e5h,025h,077h,074h,0eah,02ah,077h,074h,0f4h,034h,0e7h,0e4h,0fdh,03dh,0c7h,0c4h	; 6deb  .%wt.*wt.4...=..
	defb 0e1h,021h,0c7h,0c4h,0e1h,021h,0c7h,0c4h,0e0h,020h,007h,004h,0ffh,03fh,0ffh,0fch	; 6dfb  .!...!... ...?..
	defb 0ffh,00ch,0ffh,030h,00ch,002h,0ffh,00fh,0ffh,0ffh,0f8h,008h,001h,001h,0f9h,009h	; 6e0b  ...0............
	defb 0c1h,0c1h,0f9h,009h,05dh,05dh,0fah,00ah,09dh,09dh,0fdh,00dh,039h,039h,0ffh,00fh	; 6e1b  ....]]......99..
	defb 071h,071h,0f8h,008h,071h,071h,0f8h,008h,071h,071h,0f8h,008h,001h,001h,0ffh,00fh	; 6e2b  qq..qq..qq......
	defb 0ffh,0ffh,0ffh,003h,0ffh,00ch,00ch,003h,0ffh,003h,0ffh,0ffh,0ffh,0c0h,0feh,002h	; 6e3b  ................
	defb 000h,000h,07fh,040h,0feh,002h,070h,070h,07fh,040h,0feh,002h,057h,057h,07fh,040h	; 6e4b  ...@..pp.@..WW.@
	defb 0feh,002h,0a7h,0a7h,07fh,040h,0ffh,003h,04eh,04eh,07fh,040h,0ffh,003h,0dch,0dch	; 6e5b  .....@..NN.@....
	defb 07fh,040h,0feh,002h,01ch,01ch,07fh,040h,0feh,002h,01ch,01ch,07fh,040h,0feh,002h	; 6e6b  .@.....@.....@..
	defb 000h,000h,07fh,040h,0ffh,003h,0ffh,0ffh,0ffh,0c0h,0ffh,000h,0ffh,0c3h,0ffh,000h	; 6e7b  ...@............
	defb 00fh,002h,0ffh,0ffh,0ffh,0fch,080h,080h,007h,004h,09eh,09eh,007h,004h,096h,096h	; 6e8b  ................
	defb 007h,004h,09ah,09ah,0f7h,0f4h,0b4h,0b4h,0f7h,0f4h,0e8h,0e8h,0f7h,0f4h,0d9h,0d9h	; 6e9b  ................
	defb 0e7h,0e4h,0fbh,0fbh,0c7h,0c4h,083h,083h,0c7h,0c4h,083h,083h,0c7h,0c4h,080h,080h	; 6eab  ................
	defb 007h,004h,0ffh,0ffh,0ffh,0fch,0ffh,018h,0ffh,060h,0ffh,018h,0ffh,060h,00fh,003h	; 6ebb  .........`...`..
	defb 0ffh,00fh,0ffh,0ffh,0ffh,0c0h,0f8h,008h,000h,000h,07fh,040h,0f9h,009h,0e0h,0e0h	; 6ecb  ...........@....
	defb 07fh,040h,0f9h,009h,060h,060h,07fh,040h,0f9h,009h,0afh,0afh,07fh,040h,0fbh,00bh	; 6edb  .@..``.@.....@..
	defb 04fh,04fh,07fh,040h,0feh,00eh,08fh,08fh,07fh,040h,0fdh,00dh,09eh,09eh,07fh,040h	; 6eeb  OO.@.....@.....@
	defb 0ffh,00fh,0bch,0bch,07fh,040h,0f8h,008h,03ch,03ch,07fh,040h,0f8h,008h,03ch,03ch	; 6efb  .....@..<<.@..<<
	defb 07fh,040h,0f8h,008h,000h,000h,07fh,040h,0ffh,00fh,0ffh,0ffh,0ffh,0c0h,0ffh,001h	; 6f0b  .@.....@........
	defb 0ffh,086h,0ffh,000h,0ffh,001h,0ffh,086h,0ffh,000h,012h,003h,0ffh,0ffh,0ffh,0ffh	; 6f1b  ................
	defb 0ffh,080h,080h,080h,000h,000h,0ffh,080h,087h,087h,0c0h,0c0h,0ffh,080h,086h,086h	; 6f2b  ................
	defb 0c0h,0c0h,0ffh,080h,085h,085h,040h,040h,0ffh,080h,086h,086h,0beh,0beh,0ffh,080h	; 6f3b  ......@@........
	defb 08dh,08dh,03eh,03eh,0ffh,080h,09bh,09bh,03eh,03eh,0ffh,080h,0b6h,0b6h,03ch,03ch	; 6f4b  ..>>....>>....<<
	defb 0ffh,080h,0aah,0aah,078h,078h,0ffh,080h,0beh,0beh,0f8h,0f8h,0ffh,080h,081h,081h	; 6f5b  ....xx..........
	defb 0f0h,0f0h,0ffh,080h,081h,081h,0f0h,0f0h,0ffh,080h,081h,081h,0f0h,0f0h,0ffh,080h	; 6f6b  ................
	defb 080h,080h,000h,000h,0ffh,080h,0ffh,0ffh,0ffh,0ffh,0ffh,080h,0f7h,014h,0f7h,014h	; 6f7b  ................
	defb 0ffh,000h,0ffh,01ch,0ffh,01ch,0ffh,000h,012h,003h,0ffh,00fh,0ffh,0ffh,0ffh,0f8h	; 6f8b  ................
	defb 0f8h,008h,000h,000h,00fh,008h,0f8h,008h,07ch,07ch,00fh,008h,0f8h,008h,06ch,06ch	; 6f9b  ........||....ll
	defb 00fh,008h,0f8h,008h,054h,054h,00fh,008h,0f8h,008h,06bh,06bh,0efh,0e8h,0f8h,008h	; 6fab  ....TT....kk....
	defb 0d3h,0d3h,0efh,0e8h,0f9h,009h,0b3h,0b3h,0efh,0e8h,0fbh,00bh,063h,063h,0cfh,0c8h	; 6fbb  ............cc..
	defb 0fah,00ah,0a7h,0a7h,08fh,088h,0fbh,00bh,0efh,0efh,08fh,088h,0f8h,008h,01fh,01fh	; 6fcb  ................
	defb 00fh,008h,0f8h,008h,01fh,01fh,00fh,008h,0f8h,008h,01fh,01fh,00fh,008h,0f8h,008h	; 6fdb  ................
	defb 000h,000h,00fh,008h,0ffh,00fh,0ffh,0ffh,0ffh,0f8h,0ffh,001h,07fh,041h,07fh,040h	; 6feb  .............A.@
	defb 0ffh,001h,0ffh,0c1h,0ffh,0c0h,017h,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,080h,080h	; 6ffb  ................
	defb 000h,000h,003h,002h,080h,080h,000h,000h,003h,002h,080h,080h,03fh,03fh,003h,002h	; 700b  ............??..
	defb 080h,080h,035h,035h,003h,002h,080h,080h,02bh,02bh,003h,002h,080h,080h,056h,056h	; 701b  ..55....++....VV
	defb 003h,002h,080h,080h,0a8h,0a8h,003h,002h,080h,080h,0d1h,0d1h,0fbh,0fah,081h,081h	; 702b  ................
	defb 0b1h,0b1h,0fbh,0fah,083h,083h,061h,061h,0fbh,0fah,086h,086h,0a3h,0a3h,0f3h,0f2h	; 703b  ......aa........
	defb 08dh,08dh,067h,067h,0c3h,0c2h,08fh,08fh,0e7h,0e7h,083h,082h,080h,080h,00fh,00fh	; 704b  ..gg............
	defb 083h,082h,080h,080h,01fh,01fh,003h,002h,080h,080h,03fh,03fh,003h,002h,080h,080h	; 705b  ..........??....
	defb 07fh,07fh,003h,002h,080h,080h,07fh,07fh,003h,002h,080h,080h,000h,000h,003h,002h	; 706b  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0f9h,009h,0ffh,000h,09fh,090h,0ffh,00fh,0ffh,000h	; 707b  ................
	defb 0ffh,0f0h,01eh,004h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,080h,080h,000h,000h	; 708b  ................
	defb 000h,000h,00fh,008h,080h,080h,007h,007h,0fch,0fch,00fh,008h,080h,080h,00dh,00dh	; 709b  ................
	defb 054h,054h,00fh,008h,080h,080h,00ah,00ah,0ach,0ach,00fh,008h,080h,080h,00dh,00dh	; 70ab  TT..............
	defb 058h,058h,00fh,008h,080h,080h,01ah,01ah,0b0h,0b0h,00fh,008h,080h,080h,015h,015h	; 70bb  XX..............
	defb 060h,060h,00fh,008h,080h,080h,02bh,02bh,080h,080h,00fh,008h,080h,080h,0d6h,0d6h	; 70cb  ``....++........
	defb 000h,000h,00fh,008h,083h,083h,0ach,0ach,03fh,03fh,0cfh,0c8h,085h,085h,054h,054h	; 70db  ........??....TT
	defb 03fh,03fh,0cfh,0c8h,08ah,08ah,0ach,0ach,07fh,07fh,0cfh,0c8h,08dh,08dh,058h,058h	; 70eb  ??............XX
	defb 07fh,07fh,08fh,088h,09ah,09ah,0a8h,0a8h,0ffh,0ffh,08fh,088h,095h,095h,050h,050h	; 70fb  ..............PP
	defb 0ffh,0ffh,00fh,008h,09fh,09fh,0f1h,0f1h,0fch,0fch,00fh,008h,080h,080h,007h,007h	; 710b  ................
	defb 0f0h,0f0h,00fh,008h,080h,080h,01fh,01fh,0e0h,0e0h,00fh,008h,080h,080h,03fh,03fh	; 711b  ..............??
	defb 0e0h,0e0h,00fh,008h,080h,080h,03fh,03fh,0c0h,0c0h,00fh,008h,080h,080h,07fh,07fh	; 712b  ......??........
	defb 0c0h,0c0h,00fh,008h,080h,080h,0ffh,0ffh,0c0h,0c0h,00fh,008h,080h,080h,0ffh,0ffh	; 713b  ................
	defb 080h,080h,00fh,008h,080h,080h,0ffh,0ffh,080h,080h,00fh,008h,080h,080h,0ffh,0ffh	; 714b  ................
	defb 080h,080h,00fh,008h,080h,080h,000h,000h,000h,000h,00fh,008h,0ffh,0ffh,0ffh,0ffh	; 715b  ................
	defb 0ffh,0ffh,0ffh,0f8h,0feh,002h,03fh,020h,0e3h,022h,0ffh,000h,0ffh,003h,0ffh,0e0h	; 716b  ......? ."......
	defb 0ffh,03eh,0ffh,000h,026h,005h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h	; 717b  .>..&...........
	defb 080h,080h,000h,000h,000h,000h,000h,000h,00fh,008h,080h,080h,000h,000h,000h,000h	; 718b  ................
	defb 000h,000h,00fh,008h,080h,080h,000h,000h,000h,000h,000h,000h,00fh,008h,080h,080h	; 719b  ................
	defb 000h,000h,07fh,07fh,0f8h,0f8h,00fh,008h,080h,080h,000h,000h,06ah,06ah,0a8h,0a8h	; 71ab  ............jj..
	defb 00fh,008h,080h,080h,000h,000h,0d5h,0d5h,050h,050h,00fh,008h,080h,080h,000h,000h	; 71bb  ........PP......
	defb 0aah,0aah,0b0h,0b0h,00fh,008h,080h,080h,000h,000h,0d5h,0d5h,060h,060h,00fh,008h	; 71cb  ............``..
	defb 080h,080h,001h,001h,0aah,0aah,0a0h,0a0h,00fh,008h,080h,080h,001h,001h,055h,055h	; 71db  ..............UU
	defb 0c0h,0c0h,00fh,008h,080h,080h,001h,001h,0abh,0abh,000h,000h,00fh,008h,080h,080h	; 71eb  ................
	defb 003h,003h,05ch,05ch,000h,000h,00fh,008h,080h,080h,01eh,01eh,0b0h,0b0h,000h,000h	; 71fb  ..\\............
	defb 00fh,008h,080h,080h,075h,075h,061h,061h,0ffh,0ffh,0cfh,0c8h,080h,080h,0aah,0aah	; 720b  ....uuaa........
	defb 0a1h,0a1h,0ffh,0ffh,0cfh,0c8h,081h,081h,055h,055h,063h,063h,0ffh,0ffh,08fh,088h	; 721b  ........UUcc....
	defb 082h,082h,0aah,0aah,0c3h,0c3h,0ffh,0ffh,08fh,088h,083h,083h,055h,055h,043h,043h	; 722b  ............UUCC
	defb 0ffh,0ffh,00fh,008h,086h,086h,0aah,0aah,0c7h,0c7h,0ffh,0ffh,00fh,008h,085h,085h	; 723b  ................
	defb 055h,055h,087h,087h,0feh,0feh,00fh,008h,086h,086h,0aah,0aah,087h,087h,0f8h,0f8h	; 724b  UU..............
	defb 00fh,008h,087h,087h,0ffh,0ffh,08fh,08fh,0e0h,0e0h,00fh,008h,080h,080h,000h,000h	; 725b  ................
	defb 07fh,07fh,080h,080h,00fh,008h,080h,080h,001h,001h,0ffh,0ffh,000h,000h,00fh,008h	; 726b  ................
	defb 080h,080h,003h,003h,0ffh,0ffh,000h,000h,00fh,008h,080h,080h,007h,007h,0ffh,0ffh	; 727b  ................
	defb 000h,000h,00fh,008h,080h,080h,00fh,00fh,0feh,0feh,000h,000h,00fh,008h,080h,080h	; 728b  ................
	defb 00fh,00fh,0feh,0feh,000h,000h,00fh,008h,080h,080h,01fh,01fh,0feh,0feh,000h,000h	; 729b  ................
	defb 00fh,008h,080h,080h,01fh,01fh,0fch,0fch,000h,000h,00fh,008h,080h,080h,01fh,01fh	; 72ab  ................
	defb 0fch,0fch,000h,000h,00fh,008h,080h,080h,01fh,01fh,0fch,0fch,000h,000h,00fh,008h	; 72bb  ................
	defb 080h,080h,000h,000h,000h,000h,000h,000h,00fh,008h,080h,080h,000h,000h,000h,000h	; 72cb  ................
	defb 000h,000h,00fh,008h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0ffh,001h	; 72db  ................
	defb 01fh,010h,0ffh,000h,0e3h,022h,0ffh,000h,0ffh,001h,0ffh,0f0h,0ffh,000h,0ffh,03eh	; 72eb  .....".........>
	defb 0ffh,000h	; 72fb

; ----------------------------------------------------------------------
; DATOS carteles_4: SPARK PLUGS, bujias, tipo 4
;   0x72fd..0x78f7  (1530 bytes)
DATA_carteles_4:
	defb 00ah,002h,0ffh,0ffh,0ffh,0c0h,0d5h,0d5h,07fh,040h,0aah,0aah,0ffh,0c0h,080h,080h	; 72fd  .........@......
	defb 07fh,040h,0d5h,0d5h,07fh,040h,0aah,0aah,0ffh,0c0h,080h,080h,07fh,040h,080h,080h	; 730d  .@...@.......@..
	defb 07fh,040h,0ffh,0ffh,0ffh,0c0h,0ffh,021h,0ffh,000h,00ah,002h,0ffh,03fh,0ffh,0f0h	; 731d  .@.....!.....?..
	defb 0f5h,035h,05fh,050h,0eah,02ah,0bfh,0b0h,0e0h,020h,01fh,010h,0f5h,035h,05fh,050h	; 732d  .5_P.*... ...5_P
	defb 0eah,02ah,0bfh,0b0h,0e0h,020h,01fh,010h,0e0h,020h,01fh,010h,0ffh,03fh,0ffh,0f0h	; 733d  .*... ... ...?..
	defb 0ffh,008h,0ffh,040h,00ah,002h,0ffh,00fh,0ffh,0fch,0fdh,00dh,057h,054h,0fah,00ah	; 734d  ...@........WT..
	defb 0afh,0ach,0f8h,008h,007h,004h,0fdh,00dh,057h,054h,0fah,00ah,0afh,0ach,0f8h,008h	; 735d  ........WT......
	defb 007h,004h,0f8h,008h,007h,004h,0ffh,00fh,0ffh,0fch,0ffh,002h,0ffh,010h,00ah,002h	; 736d  ................
	defb 0ffh,003h,0ffh,0ffh,0ffh,003h,055h,055h,0feh,002h,0abh,0abh,0feh,002h,001h,001h	; 737d  ......UU........
	defb 0ffh,003h,055h,055h,0feh,002h,0abh,0abh,0feh,002h,001h,001h,0feh,002h,001h,001h	; 738d  ..UU............
	defb 0ffh,003h,0ffh,0ffh,0ffh,000h,0ffh,084h,00ch,002h,0ffh,0ffh,0ffh,0f0h,080h,080h	; 739d  ................
	defb 01fh,010h,095h,095h,03fh,030h,0a9h,0a9h,05fh,050h,080h,080h,01fh,010h,080h,080h	; 73ad  ....?0.._P......
	defb 01fh,010h,0aah,0aah,0bfh,0b0h,080h,080h,01fh,010h,0aah,0aah,0bfh,0b0h,080h,080h	; 73bd  ................
	defb 01fh,010h,0ffh,0ffh,0ffh,0f0h,0ffh,030h,0ffh,0c0h,00ch,002h,0ffh,03fh,0ffh,0fch	; 73cd  .......0.....?..
	defb 0e0h,020h,007h,004h,0e5h,025h,04fh,04ch,0eah,02ah,057h,054h,0e0h,020h,007h,004h	; 73dd  . ...%OL.*WT. ..
	defb 0e0h,020h,007h,004h,0eah,02ah,0afh,0ach,0e0h,020h,007h,004h,0eah,02ah,0afh,0ach	; 73ed  . ...*... ...*..
	defb 0e0h,020h,007h,004h,0ffh,03fh,0ffh,0fch,0ffh,00ch,0ffh,030h,00ch,002h,0ffh,00fh	; 73fd  . ...?.....0....
	defb 0ffh,0ffh,0f8h,008h,001h,001h,0f9h,009h,053h,053h,0fah,00ah,095h,095h,0f8h,008h	; 740d  ........SS......
	defb 001h,001h,0f8h,008h,001h,001h,0fah,00ah,0abh,0abh,0f8h,008h,001h,001h,0fah,00ah	; 741d  ................
	defb 0abh,0abh,0f8h,008h,001h,001h,0ffh,00fh,0ffh,0ffh,0ffh,003h,0ffh,00ch,00ch,003h	; 742d  ................
	defb 0ffh,003h,0ffh,0ffh,0ffh,0c0h,0feh,002h,000h,000h,07fh,040h,0feh,002h,054h,054h	; 743d  ...........@..TT
	defb 0ffh,0c0h,0feh,002h,0a5h,0a5h,07fh,040h,0feh,002h,000h,000h,07fh,040h,0feh,002h	; 744d  .......@.....@..
	defb 000h,000h,07fh,040h,0feh,002h,0aah,0aah,0ffh,0c0h,0feh,002h,000h,000h,07fh,040h	; 745d  ...@...........@
	defb 0feh,002h,0aah,0aah,0ffh,0c0h,0feh,002h,000h,000h,07fh,040h,0ffh,003h,0ffh,0ffh	; 746d  ...........@....
	defb 0ffh,0c0h,0ffh,000h,0ffh,0c3h,0ffh,000h,00fh,002h,0ffh,0ffh,0ffh,0fch,080h,080h	; 747d  ................
	defb 007h,004h,081h,081h,007h,004h,0afh,0afh,0d7h,0d4h,081h,081h,007h,004h,080h,080h	; 748d  ................
	defb 007h,004h,0aah,0aah,0a7h,0a4h,0aah,0aah,0a7h,0a4h,080h,080h,007h,004h,0aah,0aah	; 749d  ................
	defb 0a7h,0a4h,0aah,0aah,0a7h,0a4h,080h,080h,007h,004h,0ffh,0ffh,0ffh,0fch,0ffh,018h	; 74ad  ................
	defb 0ffh,060h,0ffh,018h,0ffh,060h,00fh,003h,0ffh,00fh,0ffh,0ffh,0ffh,0c0h,0f8h,008h	; 74bd  .`...`..........
	defb 000h,000h,07fh,040h,0f8h,008h,010h,010h,07fh,040h,0fah,00ah,0fdh,0fdh,07fh,040h	; 74cd  ...@.....@.....@
	defb 0f8h,008h,010h,010h,07fh,040h,0f8h,008h,000h,000h,07fh,040h,0fah,00ah,0aah,0aah	; 74dd  .....@.....@....
	defb 07fh,040h,0fah,00ah,0aah,0aah,07fh,040h,0f8h,008h,000h,000h,07fh,040h,0fah,00ah	; 74ed  .@.....@.....@..
	defb 0aah,0aah,07fh,040h,0fah,00ah,0aah,0aah,07fh,040h,0f8h,008h,000h,000h,07fh,040h	; 74fd  ...@.....@.....@
	defb 0ffh,00fh,0ffh,0ffh,0ffh,0c0h,0ffh,001h,0ffh,086h,0ffh,000h,0ffh,001h,0ffh,086h	; 750d  ................
	defb 0ffh,000h,012h,003h,0ffh,0ffh,0ffh,0ffh,0ffh,080h,080h,080h,000h,000h,0ffh,080h	; 751d  ................
	defb 080h,080h,060h,060h,0ffh,080h,08fh,08fh,0feh,0feh,0ffh,080h,097h,097h,0fah,0fah	; 752d  ..``............
	defb 0ffh,080h,080h,080h,060h,060h,0ffh,080h,080h,080h,000h,000h,0ffh,080h,0adh,0adh	; 753d  ....``..........
	defb 0b6h,0b6h,0ffh,080h,0adh,0adh,0b6h,0b6h,0ffh,080h,0a9h,0a9h,0b6h,0b6h,0ffh,080h	; 754d  ................
	defb 080h,080h,000h,000h,0ffh,080h,0b4h,0b4h,0dah,0dah,0ffh,080h,0b4h,0b4h,0dah,0dah	; 755d  ................
	defb 0ffh,080h,0a6h,0a6h,0dah,0dah,0ffh,080h,080h,080h,000h,000h,0ffh,080h,0ffh,0ffh	; 756d  ................
	defb 0ffh,0ffh,0ffh,080h,0f7h,014h,0f7h,014h,0ffh,000h,0ffh,01ch,0ffh,01ch,0ffh,000h	; 757d  ................
	defb 012h,003h,0ffh,00fh,0ffh,0ffh,0ffh,0f8h,0f8h,008h,000h,000h,00fh,008h,0f8h,008h	; 758d  ................
	defb 006h,006h,00fh,008h,0f8h,008h,0ffh,0ffh,0efh,0e8h,0f9h,009h,07fh,07fh,0afh,0a8h	; 759d  ................
	defb 0f8h,008h,006h,006h,00fh,008h,0f8h,008h,000h,000h,00fh,008h,0fah,00ah,0dbh,0dbh	; 75ad  ................
	defb 06fh,068h,0fah,00ah,0dbh,0dbh,06fh,068h,0fah,00ah,09bh,09bh,06fh,068h,0f8h,008h	; 75bd  oh....oh....oh..
	defb 000h,000h,00fh,008h,0fbh,00bh,04dh,04dh,0afh,0a8h,0fbh,00bh,04dh,04dh,0afh,0a8h	; 75cd  ......MM....MM..
	defb 0fah,00ah,06dh,06dh,0afh,0a8h,0f8h,008h,000h,000h,00fh,008h,0ffh,00fh,0ffh,0ffh	; 75dd  ..mm............
	defb 0ffh,0f8h,0ffh,001h,07fh,041h,07fh,040h,0ffh,001h,0ffh,0c1h,0ffh,0c0h,017h,003h	; 75ed  .....A.@........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,080h,080h,000h,000h,007h,006h,080h,080h,018h,018h	; 75fd  ................
	defb 007h,006h,080h,080h,018h,018h,007h,006h,082h,082h,0bah,0bah,0b7h,0b6h,081h,081h	; 760d  ................
	defb 05dh,05dh,057h,056h,080h,080h,018h,018h,007h,006h,080h,080h,018h,018h,007h,006h	; 761d  ]]WV............
	defb 080h,080h,000h,000h,007h,006h,0b6h,0b6h,026h,026h,057h,056h,0a5h,0a5h,055h,055h	; 762d  ........&&WV..UU
	defb 067h,066h,096h,096h,076h,076h,057h,056h,0b4h,0b4h,055h,055h,057h,056h,080h,080h	; 763d  gf..vvWV..UUWV..
	defb 000h,000h,007h,006h,0b2h,0b2h,029h,029h,037h,036h,0aah,0aah,02ah,02ah,0a7h,0a6h	; 764d  ......))76..**..
	defb 0b2h,0b2h,02ah,02ah,097h,096h,0a3h,0a3h,091h,091h,037h,036h,080h,080h,000h,000h	; 765d  ..**......76....
	defb 007h,006h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0f9h,009h	; 766d  ................
	defb 0ffh,000h,09fh,090h,0ffh,00fh,0ffh,000h,0ffh,0f0h,01eh,004h,0ffh,0ffh,0ffh,0ffh	; 767d  ................
	defb 0ffh,0ffh,0ffh,0f0h,080h,080h,000h,000h,000h,000h,01fh,010h,0bfh,0bfh,0ffh,0ffh	; 768d  ................
	defb 0ffh,0ffh,0ffh,0f0h,0a0h,0a0h,000h,000h,000h,000h,03fh,030h,0a0h,0a0h,000h,000h	; 769d  ..........?0....
	defb 0e0h,0e0h,03fh,030h,0a0h,0a0h,000h,000h,0a0h,0a0h,03fh,030h,0a0h,0a0h,0abh,0abh	; 76ad  ..?0......?0....
	defb 0f4h,0f4h,03fh,030h,0abh,0abh,054h,054h,0abh,0abh,0bfh,0b0h,0abh,0abh,057h,057h	; 76bd  ..?0..TT......WW
	defb 0beh,0beh,0bfh,0b0h,0a0h,0a0h,0abh,0abh,0f4h,0f4h,03fh,030h,0a0h,0a0h,000h,000h	; 76cd  ..........?0....
	defb 0e0h,0e0h,03fh,030h,0a0h,0a0h,000h,000h,0e0h,0e0h,03fh,030h,0a0h,0a0h,000h,000h	; 76dd  ..?0......?0....
	defb 000h,000h,03fh,030h,0a0h,0a0h,000h,000h,000h,000h,03fh,030h,0a6h,0a6h,0c6h,0c6h	; 76ed  ..?0......?0....
	defb 072h,072h,0bfh,0b0h,0a8h,0a8h,0a9h,0a9h,04ah,04ah,0bfh,0b0h,0aeh,0aeh,0cfh,0cfh	; 76fd  rr......JJ......
	defb 073h,073h,03fh,030h,0a2h,0a2h,089h,089h,04ah,04ah,0bfh,0b0h,0ach,0ach,089h,089h	; 770d  ss?0....JJ......
	defb 04ah,04ah,0bfh,0b0h,0a0h,0a0h,000h,000h,000h,000h,03fh,030h,0ach,0ach,089h,089h	; 771d  JJ........?0....
	defb 033h,033h,0bfh,0b0h,0aah,0aah,089h,089h,042h,042h,03fh,030h,0ach,0ach,089h,089h	; 772d  33......BB?0....
	defb 05bh,05bh,0bfh,0b0h,0a8h,0a8h,089h,089h,048h,048h,0bfh,0b0h,0a8h,0a8h,0e6h,0e6h	; 773d  [[......HH......
	defb 03bh,03bh,0bfh,0b0h,0a0h,0a0h,000h,000h,000h,000h,03fh,030h,0bfh,0bfh,0ffh,0ffh	; 774d  ;;........?0....
	defb 0ffh,0ffh,0ffh,0f0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0feh,002h,03fh,020h	; 775d  ..............? 
	defb 0e3h,022h,0ffh,000h,0ffh,003h,0ffh,0e0h,0ffh,03eh,0ffh,000h,026h,005h,0ffh,0ffh	; 776d  .".......>..&...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0c0h,0c0h,000h,000h,000h,000h,000h,000h	; 777d  ................
	defb 01fh,018h,0bfh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0a0h,0a0h,000h,000h	; 778d  ................
	defb 000h,000h,000h,000h,03fh,038h,0a0h,0a0h,000h,000h,01eh,01eh,000h,000h,03fh,038h	; 779d  ....?8........?8
	defb 0a0h,0a0h,000h,000h,012h,012h,000h,000h,03fh,038h,0a0h,0a0h,000h,000h,012h,012h	; 77ad  ........?8......
	defb 000h,000h,03fh,038h,0a0h,0a0h,000h,000h,012h,012h,000h,000h,03fh,038h,0a0h,0a0h	; 77bd  ..?8........?8..
	defb 02ah,02ah,0ffh,0ffh,050h,050h,03fh,038h,0adh,0adh,0d5h,0d5h,01ah,01ah,0afh,0afh	; 77cd  **..PP?8........
	defb 0bfh,0b8h,0aah,0aah,06ah,06ah,016h,016h,0aah,0aah,0bfh,0b8h,0adh,0adh,0ffh,0ffh	; 77dd  ....jj..........
	defb 0fbh,0fbh,0feh,0feh,0bfh,0b8h,0a0h,0a0h,02ah,02ah,0ffh,0ffh,050h,050h,03fh,038h	; 77ed  ........**..PP?8
	defb 0a0h,0a0h,000h,000h,01eh,01eh,000h,000h,03fh,038h,0a0h,0a0h,000h,000h,01eh,01eh	; 77fd  ........?8......
	defb 000h,000h,03fh,038h,0a0h,0a0h,000h,000h,01eh,01eh,000h,000h,03fh,038h,0a0h,0a0h	; 780d  ..?8........?8..
	defb 000h,000h,01eh,01eh,000h,000h,03fh,038h,0a0h,0a0h,000h,000h,000h,000h,000h,000h	; 781d  ......?8........
	defb 03fh,038h,0a0h,0a0h,000h,000h,000h,000h,000h,000h,03fh,038h,0a7h,0a7h,0bch,0bch	; 782d  ?8........?8....
	defb 073h,073h,0cdh,0cdh,0bfh,0b8h,0ach,0ach,036h,036h,0dbh,0dbh,06dh,06dh,0bfh,0b8h	; 783d  ss......66..mm..
	defb 0afh,0afh,036h,036h,0dbh,0dbh,06fh,06fh,03fh,038h,0a7h,0a7h,0bch,0bch,0fbh,0fbh	; 784d  ..66..oo?8......
	defb 0cfh,0cfh,03fh,038h,0a3h,0a3h,0b0h,0b0h,0dbh,0dbh,06dh,06dh,0bfh,0b8h,0afh,0afh	; 785d  ..?8......mm....
	defb 030h,030h,0dbh,0dbh,06dh,06dh,0bfh,0b8h,0a0h,0a0h,000h,000h,000h,000h,000h,000h	; 786d  00..mm..........
	defb 03fh,038h,0afh,0afh,030h,030h,0d9h,0d9h,0c7h,0c7h,0bfh,0b8h,0adh,0adh,0b0h,0b0h	; 787d  ?8..00..........
	defb 0dbh,0dbh,06ch,06ch,03fh,038h,0adh,0adh,0b0h,0b0h,0dbh,0dbh,00fh,00fh,03fh,038h	; 788d  ..ll?8........?8
	defb 0afh,0afh,030h,030h,0dbh,0dbh,0e7h,0e7h,0bfh,0b8h,0ach,0ach,030h,030h,0dbh,0dbh	; 789d  ..00........00..
	defb 063h,063h,0bfh,0b8h,0ach,0ach,03eh,03eh,071h,071h,0cfh,0cfh,03fh,038h,0a0h,0a0h	; 78ad  cc....>>qq..?8..
	defb 000h,000h,000h,000h,000h,000h,03fh,038h,0bfh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 78bd  ......?8........
	defb 0ffh,0f8h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0ffh,0ffh,0ffh,0ffh	; 78cd  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0f8h,0ffh,001h,01fh,010h,0ffh,000h,0e3h,022h,0ffh,000h	; 78dd  ............."..
	defb 0ffh,001h,0ffh,0f0h,0ffh,000h,0ffh,03eh,0ffh,000h	; 78ed  .......>..

; ----------------------------------------------------------------------
; DATOS arboles: El arbol, tipo 5
;   0x78f7..0x8729  (3634 bytes)
DATA_arboles:
	defb 009h,001h,0afh,020h,06fh,060h,0f7h,0f0h,06bh,068h,0fbh,0f8h,0ebh,0e8h,077h,070h	; 78f7  ... o`..kh....wp
	defb 077h,070h,0afh,020h,009h,001h,0ebh,008h,0dbh,018h,0bdh,03ch,0dah,01ah,0beh,03eh	; 7907  wp. .......<...>
	defb 0bah,03ah,0ddh,01ch,0ddh,01ch,0ebh,008h,009h,002h,0fah,002h,0ffh,000h,0f6h,006h	; 7917  .:..............
	defb 0ffh,000h,0efh,00fh,07fh,000h,0f6h,006h,0bfh,080h,0efh,00fh,0bfh,080h,0eeh,00eh	; 7927  ................
	defb 0bfh,080h,0f7h,007h,07fh,000h,0f7h,007h,07fh,000h,0fah,002h,0ffh,000h,009h,002h	; 7937  ................
	defb 0feh,000h,0bfh,080h,0fdh,001h,0bfh,080h,0fbh,003h,0dfh,0c0h,0fdh,001h,0afh,0a0h	; 7947  ................
	defb 0fbh,003h,0efh,0e0h,0fbh,003h,0afh,0a0h,0fdh,001h,0dfh,0c0h,0fdh,001h,0dfh,0c0h	; 7957  ................
	defb 0feh,000h,0bfh,080h,00dh,001h,0afh,020h,0afh,020h,077h,070h,0fbh,0f8h,0bbh,0b8h	; 7967  ....... . wp....
	defb 06bh,068h,0bbh,0b8h,0bbh,0b8h,0f7h,0f0h,0fbh,0f8h,077h,070h,0afh,020h,0afh,020h	; 7977  kh........wp. . 
	defb 00dh,001h,0ebh,008h,0ebh,008h,0ddh,01ch,0beh,03eh,0aeh,02eh,0dah,01ah,0aeh,02eh	; 7987  .........>......
	defb 0aeh,02eh,0bdh,03ch,0beh,03eh,0ddh,01ch,0ebh,008h,0ebh,008h,00dh,002h,0fah,002h	; 7997  ...<.>..........
	defb 0ffh,000h,0fah,002h,0ffh,000h,0f7h,007h,07fh,000h,0efh,00fh,0bfh,080h,0ebh,00bh	; 79a7  ................
	defb 0bfh,080h,0f6h,006h,0bfh,080h,0ebh,00bh,0bfh,080h,0ebh,00bh,0bfh,080h,0efh,00fh	; 79b7  ................
	defb 07fh,000h,0efh,00fh,0bfh,080h,0f7h,007h,07fh,000h,0fah,002h,0ffh,000h,0fah,002h	; 79c7  ................
	defb 0ffh,000h,00dh,002h,0feh,000h,0bfh,080h,0feh,000h,0bfh,080h,0fdh,001h,0dfh,0c0h	; 79d7  ................
	defb 0fbh,003h,0efh,0e0h,0fah,002h,0efh,0e0h,0fdh,001h,0afh,0a0h,0fah,002h,0efh,0e0h	; 79e7  ................
	defb 0fah,002h,0efh,0e0h,0fbh,003h,0dfh,0c0h,0fbh,003h,0efh,0e0h,0fdh,001h,0dfh,0c0h	; 79f7  ................
	defb 0feh,000h,0bfh,080h,0feh,000h,0bfh,080h,011h,001h,0d7h,010h,0d7h,010h,0dbh,018h	; 7a07  ................
	defb 0bdh,03ch,0bdh,03ch,055h,054h,0fdh,0fch,0dah,0dah,07eh,07eh,0d6h,0d6h,0deh,0deh	; 7a17  .<.<UT....~~....
	defb 07ah,07ah,07dh,07ch,07dh,07ch,0bbh,038h,0d7h,010h,0d7h,010h,011h,002h,0f5h,004h	; 7a27  zz}|}|.8........
	defb 0ffh,000h,0f5h,004h,0ffh,000h,0f6h,006h,0ffh,000h,0efh,00fh,07fh,000h,0efh,00fh	; 7a37  ................
	defb 07fh,000h,0d5h,015h,07fh,000h,0bfh,03fh,07fh,000h,0b6h,036h,0bfh,080h,0dfh,01fh	; 7a47  .......?...6....
	defb 0bfh,080h,0b5h,035h,0bfh,080h,0b7h,037h,0bfh,080h,0deh,01eh,0bfh,080h,0dfh,01fh	; 7a57  ...5...7........
	defb 07fh,000h,0dfh,01fh,07fh,000h,0eeh,00eh,0ffh,000h,0f5h,004h,0ffh,000h,0f5h,004h	; 7a67  ................
	defb 0ffh,000h,011h,002h,0fdh,001h,07fh,000h,0fdh,001h,07fh,000h,0fdh,001h,0bfh,080h	; 7a77  ................
	defb 0fbh,003h,0dfh,0c0h,0fbh,003h,0dfh,0c0h,0f5h,005h,05fh,040h,0efh,00fh,0dfh,0c0h	; 7a87  .........._@....
	defb 0edh,00dh,0afh,0a0h,0f7h,007h,0efh,0e0h,0edh,00dh,06fh,060h,0edh,00dh,0efh,0e0h	; 7a97  ..........o`....
	defb 0f7h,007h,0afh,0a0h,0f7h,007h,0dfh,0c0h,0f7h,007h,0dfh,0c0h,0fbh,003h,0bfh,080h	; 7aa7  ................
	defb 0fdh,001h,07fh,000h,0fdh,001h,07fh,000h,011h,002h,0ffh,000h,05fh,040h,0ffh,000h	; 7ab7  ............_@..
	defb 05fh,040h,0ffh,000h,06fh,060h,0feh,000h,0f7h,0f0h,0feh,000h,0f7h,0f0h,0fdh,001h	; 7ac7  _@..o`..........
	defb 057h,050h,0fbh,003h,0f7h,0f0h,0fbh,003h,06bh,068h,0fdh,001h,0fbh,0f8h,0fbh,003h	; 7ad7  WP......kh......
	defb 05bh,058h,0fbh,003h,07bh,078h,0fdh,001h,0ebh,0e8h,0fdh,001h,0f7h,0f0h,0fdh,001h	; 7ae7  [X..{x..........
	defb 0f7h,0f0h,0feh,000h,0efh,0e0h,0ffh,000h,05fh,040h,0ffh,000h,05fh,040h,015h,002h	; 7af7  ........_@.._@..
	defb 0ebh,008h,0ffh,000h,0ebh,008h,0ffh,000h,0ddh,01ch,0ffh,000h,0adh,02ch,0ffh,000h	; 7b07  .............,..
	defb 0aeh,02eh,0ffh,000h,05eh,05eh,0ffh,000h,06bh,06bh,07fh,000h,07fh,07fh,07fh,000h	; 7b17  ....^^..kk......
	defb 0ddh,0ddh,07fh,000h,0dfh,0dfh,0bfh,080h,0eeh,0eeh,0bfh,080h,057h,057h,0bfh,080h	; 7b27  ............WW..
	defb 0edh,0edh,07fh,000h,0dfh,0dfh,07fh,000h,0bdh,0bdh,07fh,000h,0ffh,0ffh,07fh,000h	; 7b37  ................
	defb 07fh,07fh,07fh,000h,07eh,07eh,0ffh,000h,0bdh,03ch,0ffh,000h,0dbh,018h,0ffh,000h	; 7b47  ....~~...<......
	defb 0dbh,018h,0ffh,000h,015h,002h,0fah,002h,0ffh,000h,0fah,002h,0ffh,000h,0f7h,007h	; 7b57  ................
	defb 07fh,000h,0ebh,00bh,07fh,000h,0ebh,00bh,0bfh,080h,0d7h,017h,0bfh,080h,0dah,01ah	; 7b67  ................
	defb 0dfh,0c0h,0dfh,01fh,0dfh,0c0h,0b7h,037h,05fh,040h,0b7h,037h,0efh,0e0h,0bbh,03bh	; 7b77  .......7_@.7...;
	defb 0afh,0a0h,0d5h,015h,0efh,0e0h,0bbh,03bh,05fh,040h,0b7h,037h,0dfh,0c0h,0afh,02fh	; 7b87  .......;_@.7.../
	defb 05fh,040h,0bfh,03fh,0dfh,0c0h,0dfh,01fh,0dfh,0c0h,0dfh,01fh,0bfh,080h,0efh,00fh	; 7b97  _@.?............
	defb 07fh,000h,0f6h,006h,0ffh,000h,0f6h,006h,0ffh,000h,015h,002h,0feh,000h,0bfh,080h	; 7ba7  ................
	defb 0feh,000h,0bfh,080h,0fdh,001h,0dfh,0c0h,0fah,002h,0dfh,0c0h,0fah,002h,0efh,0e0h	; 7bb7  ................
	defb 0f5h,005h,0efh,0e0h,0f6h,006h,0b7h,0b0h,0f7h,007h,0f7h,0f0h,0edh,00dh,0d7h,0d0h	; 7bc7  ................
	defb 0edh,00dh,0fbh,0f8h,0eeh,00eh,0ebh,0e8h,0f5h,005h,07bh,078h,0eeh,00eh,0d7h,0d0h	; 7bd7  ..........{x....
	defb 0edh,00dh,0f7h,0f0h,0ebh,00bh,0d7h,0d0h,0efh,00fh,0f7h,0f0h,0f7h,007h,0f7h,0f0h	; 7be7  ................
	defb 0f7h,007h,0efh,0e0h,0fbh,003h,0dfh,0c0h,0fdh,001h,0bfh,080h,0fdh,001h,0bfh,080h	; 7bf7  ................
	defb 015h,002h,0ffh,000h,0afh,020h,0ffh,000h,0afh,020h,0ffh,000h,077h,070h,0feh,000h	; 7c07  ..... ... ..wp..
	defb 0b7h,0b0h,0feh,000h,0bbh,0b8h,0fdh,001h,07bh,078h,0fdh,001h,0adh,0ach,0fdh,001h	; 7c17  ........{x......
	defb 0fdh,0fch,0fbh,003h,075h,074h,0fbh,003h,07eh,07eh,0fbh,003h,0bah,0bah,0fdh,001h	; 7c27  ....ut..~~......
	defb 05eh,05eh,0fbh,003h,0b5h,0b4h,0fbh,003h,07dh,07ch,0fah,002h,0f5h,0f4h,0fbh,003h	; 7c37  ^^......}|......
	defb 0fdh,0fch,0fdh,001h,0fdh,0fch,0fdh,001h,0fbh,0f8h,0feh,000h,0f7h,0f0h,0ffh,000h	; 7c47  ................
	defb 06fh,060h,0ffh,000h,06fh,060h,019h,002h,0ebh,008h,0ffh,000h,0ebh,008h,0ffh,000h	; 7c57  o`..o`..........
	defb 0edh,00ch,0ffh,000h,0ddh,01ch,0ffh,000h,0deh,01eh,0ffh,000h,0afh,02fh,07fh,000h	; 7c67  ............./..
	defb 0bfh,03fh,07fh,000h,05dh,05dh,07fh,000h,06fh,06fh,0bfh,080h,0bfh,0bfh,0bfh,080h	; 7c77  .?..]]..oo......
	defb 0a5h,0a5h,0bfh,080h,0ffh,0ffh,0dfh,0c0h,05fh,05fh,0dfh,0c0h,0bfh,0bfh,05fh,040h	; 7c87  ........__...._@
	defb 057h,057h,0dfh,0c0h,0adh,0adh,0bfh,080h,0dfh,0dfh,0bfh,080h,0ach,0ach,0bfh,080h	; 7c97  WW..............
	defb 05fh,05fh,0bfh,080h,0bfh,0bfh,0bfh,080h,05fh,05fh,07fh,000h,0beh,03eh,0ffh,000h	; 7ca7  __......__...>..
	defb 0d9h,018h,0ffh,000h,0dbh,018h,0ffh,000h,0d5h,014h,0ffh,000h,019h,002h,0fah,002h	; 7cb7  ................
	defb 0ffh,000h,0fah,002h,0ffh,000h,0fbh,003h,07fh,000h,0f7h,007h,07fh,000h,0f7h,007h	; 7cc7  ................
	defb 0bfh,080h,0ebh,00bh,0dfh,0c0h,0efh,00fh,0dfh,0c0h,0d7h,017h,05fh,040h,0dbh,01bh	; 7cd7  ............_@..
	defb 0efh,0e0h,0afh,02fh,0efh,0e0h,0a9h,029h,06fh,060h,0bfh,03fh,0f7h,0f0h,0d7h,017h	; 7ce7  .../...)o`.?....
	defb 0f7h,0f0h,0afh,02fh,0d7h,0d0h,0d5h,015h,0f7h,0f0h,0abh,02bh,06fh,060h,0b7h,037h	; 7cf7  .../.......+o`.7
	defb 0efh,0e0h,0abh,02bh,02fh,020h,0d7h,017h,0efh,0e0h,0afh,02fh,0efh,0e0h,0d7h,017h	; 7d07  ...+/ ...../....
	defb 0dfh,0c0h,0efh,00fh,0bfh,080h,0f6h,006h,07fh,000h,0f6h,006h,0ffh,000h,0f5h,005h	; 7d17  ................
	defb 07fh,000h,019h,002h,0feh,000h,0bfh,080h,0feh,000h,0bfh,080h,0feh,000h,0dfh,0c0h	; 7d27  ................
	defb 0fdh,001h,0dfh,0c0h,0fdh,001h,0efh,0e0h,0fah,002h,0f7h,0f0h,0fbh,003h,0f7h,0f0h	; 7d37  ................
	defb 0f5h,005h,0d7h,0d0h,0f6h,006h,0fbh,0f8h,0ebh,00bh,0fbh,0f8h,0eah,00ah,05bh,058h	; 7d47  ..............[X
	defb 0efh,00fh,0fdh,0fch,0f5h,005h,0fdh,0fch,0ebh,00bh,0f5h,0f4h,0f5h,005h,07dh,07ch	; 7d57  ..............}|
	defb 0eah,00ah,0dbh,0d8h,0edh,00dh,0fbh,0f8h,0eah,00ah,0cbh,0c8h,0f5h,005h,0fbh,0f8h	; 7d67  ................
	defb 0ebh,00bh,0fbh,0f8h,0f5h,005h,0f7h,0f0h,0fbh,003h,0efh,0e0h,0fdh,001h,09fh,080h	; 7d77  ................
	defb 0fdh,001h,0bfh,080h,0fdh,001h,05fh,040h,019h,002h,0ffh,000h,0afh,020h,0ffh,000h	; 7d87  ......_@..... ..
	defb 0afh,020h,0ffh,000h,0b7h,030h,0ffh,000h,077h,070h,0ffh,000h,07bh,078h,0feh,000h	; 7d97  . ...0..wp..{x..
	defb 0bdh,0bch,0feh,000h,0fdh,0fch,0fdh,001h,075h,074h,0fdh,001h,0beh,0beh,0fah,002h	; 7da7  ........ut......
	defb 0feh,0feh,0fah,002h,096h,096h,0fbh,003h,0ffh,0ffh,0fdh,001h,07fh,07fh,0fah,002h	; 7db7  ................
	defb 0fdh,0fdh,0fdh,001h,05fh,05fh,0fah,002h,0b6h,0b6h,0fbh,003h,07eh,07eh,0fah,002h	; 7dc7  ....__......~~..
	defb 0b2h,0b2h,0fdh,001h,07eh,07eh,0fah,002h,0feh,0feh,0fdh,001h,07dh,07ch,0feh,000h	; 7dd7  ....~~......}|..
	defb 0fbh,0f8h,0ffh,000h,067h,060h,0ffh,000h,06fh,060h,0ffh,000h,057h,050h,01eh,002h	; 7de7  ....g`..o`..WP..
	defb 0f5h,004h,0ffh,000h,0f5h,004h,0ffh,000h,0edh,00ch,0ffh,000h,0eeh,00eh,0ffh,000h	; 7df7  ................
	defb 0dfh,01fh,07fh,000h,0ddh,01dh,07fh,000h,0afh,02fh,07fh,000h,07fh,07fh,07fh,000h	; 7e07  ........./......
	defb 05dh,05dh,0bfh,080h,06fh,06fh,0bfh,080h,02dh,02dh,0dfh,0c0h,0d5h,0d5h,0dfh,0c0h	; 7e17  ]]..oo..--......
	defb 0ceh,0ceh,0efh,0e0h,0f7h,0f7h,0afh,0a0h,0bfh,0bfh,0afh,0a0h,02fh,02fh,0efh,0e0h	; 7e27  ............//..
	defb 0d6h,0d6h,0efh,0e0h,0afh,0afh,0efh,0e0h,0fdh,0fdh,0efh,0e0h,0efh,0efh,0afh,0a0h	; 7e37  ................
	defb 07fh,07fh,0efh,0e0h,06fh,06fh,0dfh,0c0h,0afh,02fh,0dfh,0c0h,0bbh,03bh,0bfh,080h	; 7e47  ....oo.../...;..
	defb 0dfh,01fh,0bfh,080h,0d7h,017h,07fh,000h,0efh,00fh,07fh,000h,0ech,00ch,0ffh,000h	; 7e57  ................
	defb 0adh,00ch,0ffh,000h,0d2h,012h,0ffh,000h,01eh,002h,0fdh,001h,07fh,000h,0fdh,001h	; 7e67  ................
	defb 07fh,000h,0fbh,003h,07fh,000h,0fbh,003h,0bfh,080h,0f7h,007h,0dfh,0c0h,0f7h,007h	; 7e77  ................
	defb 05fh,040h,0ebh,00bh,0dfh,0c0h,0dfh,01fh,0dfh,0c0h,0d7h,017h,06fh,060h,0dbh,01bh	; 7e87  _@..........o`..
	defb 0efh,0e0h,0cbh,00bh,077h,070h,0b5h,035h,077h,070h,0b3h,033h,0bbh,0b8h,0bdh,03dh	; 7e97  ....wp.5wp.3...=
	defb 0ebh,0e8h,0afh,02fh,0ebh,0e8h,0cbh,00bh,0fbh,0f8h,0b5h,035h,0bbh,0b8h,0abh,02bh	; 7ea7  .../.......5...+
	defb 0fbh,0f8h,0bfh,03fh,07bh,078h,0bbh,03bh,0ebh,0e8h,0dfh,01fh,0fbh,0f8h,0dbh,01bh	; 7eb7  ...?{x.;........
	defb 0f7h,0f0h,0ebh,00bh,0f7h,0f0h,0eeh,00eh,0efh,0e0h,0f7h,007h,0efh,0e0h,0f5h,005h	; 7ec7  ................
	defb 0dfh,0c0h,0fbh,003h,0dfh,0c0h,0fbh,003h,03fh,000h,0fbh,003h,07fh,000h,0f4h,004h	; 7ed7  ........?.......
	defb 0bfh,080h,01eh,002h,0ffh,000h,05fh,040h,0ffh,000h,05fh,040h,0feh,000h,0dfh,0c0h	; 7ee7  ......_@.._@....
	defb 0feh,000h,0efh,0e0h,0fdh,001h,0f7h,0f0h,0fdh,001h,0d7h,0d0h,0fah,002h,0f7h,0f0h	; 7ef7  ................
	defb 0f7h,007h,0f7h,0f0h,0f5h,005h,0dbh,0d8h,0f6h,006h,0fbh,0f8h,0f2h,002h,0ddh,0dch	; 7f07  ................
	defb 0edh,00dh,05dh,05ch,0ech,00ch,0eeh,0eeh,0efh,00fh,07ah,07ah,0ebh,00bh,0fah,0fah	; 7f17  ..]\......zz....
	defb 0f2h,002h,0feh,0feh,0edh,00dh,06eh,06eh,0eah,00ah,0feh,0feh,0efh,00fh,0deh,0deh	; 7f27  ......nn........
	defb 0eeh,00eh,0fah,0fah,0f7h,007h,0feh,0feh,0f6h,006h,0fdh,0fch,0fah,002h,0fdh,0fch	; 7f37  ................
	defb 0fbh,003h,0bbh,0b8h,0fdh,001h,0fbh,0f8h,0fdh,001h,077h,070h,0feh,000h,0f7h,0f0h	; 7f47  ..........wp....
	defb 0feh,000h,0cfh,0c0h,0feh,000h,0dfh,0c0h,0fdh,001h,02fh,020h,01eh,003h,0ffh,000h	; 7f57  ........../ ....
	defb 0d7h,010h,0ffh,000h,0ffh,000h,0d7h,010h,0ffh,000h,0ffh,000h,0b7h,030h,0ffh,000h	; 7f67  .............0..
	defb 0ffh,000h,0bbh,038h,0ffh,000h,0ffh,000h,07dh,07ch,0ffh,000h,0ffh,000h,075h,074h	; 7f77  ...8....}|....ut
	defb 0ffh,000h,0feh,000h,0bdh,0bch,0ffh,000h,0fdh,001h,0fdh,0fch,0ffh,000h,0fdh,001h	; 7f87  ................
	defb 076h,076h,0ffh,000h,0fdh,001h,0beh,0beh,0ffh,000h,0fch,000h,0b7h,0b7h,07fh,000h	; 7f97  vv..............
	defb 0fbh,003h,057h,057h,07fh,000h,0fbh,003h,03bh,03bh,0bfh,080h,0fbh,003h,0deh,0deh	; 7fa7  ..WW....;;......
	defb 0bfh,080h,0fah,002h,0feh,0feh,0bfh,080h,0fch,000h,0bfh,0bfh,0bfh,080h,0fbh,003h	; 7fb7  ................
	defb 05bh,05bh,0bfh,080h,0fah,002h,0bfh,0bfh,0bfh,080h,0fbh,003h,0f7h,0f7h,0bfh,080h	; 7fc7  [[..............
	defb 0fbh,003h,0beh,0beh,0bfh,080h,0fdh,001h,0ffh,0ffh,0bfh,080h,0fdh,001h,0bfh,0bfh	; 7fd7  ................
	defb 07fh,000h,0feh,000h,0bfh,0bfh,07fh,000h,0feh,000h,0eeh,0eeh,0ffh,000h,0ffh,000h	; 7fe7  ................
	defb 07eh,07eh,0ffh,000h,0ffh,000h,05dh,05ch,0ffh,000h,0ffh,000h,0bdh,03ch,0ffh,000h	; 7ff7  ~~....]\.....<..
	defb 0ffh,000h,0b3h,030h,0ffh,000h,0ffh,000h,0b7h,030h,0ffh,000h,0ffh,000h,04bh,048h	; 8007  ...0.....0....KH
	defb 0ffh,000h,023h,002h,0fdh,001h,07fh,000h,0fdh,001h,07fh,000h,0fdh,001h,07fh,000h	; 8017  ..#.............
	defb 0fah,002h,0bfh,080h,0fbh,003h,0bfh,080h,0f7h,007h,0dfh,0c0h,0f6h,006h,0dfh,0c0h	; 8027  ................
	defb 0efh,00fh,0efh,0e0h,0ebh,00bh,0efh,0e0h,0eah,00ah,0d7h,0d0h,0d5h,015h,0f7h,0f0h	; 8037  ................
	defb 0d7h,017h,077h,070h,0b6h,036h,0fbh,0f8h,0b7h,037h,0f7h,0f0h,0bah,03ah,0fbh,0f8h	; 8047  ..wp.6...7...:..
	defb 08fh,00fh,0fbh,0f8h,053h,053h,0b7h,0b0h,0dbh,0dbh,0fbh,0f8h,0efh,0efh,0ebh,0e8h	; 8057  ....SS..........
	defb 08fh,08fh,0bbh,0b8h,057h,057h,07bh,078h,053h,053h,0fbh,0f8h,06bh,06bh,0d7h,0d0h	; 8067  ....WW{xSS..kk..
	defb 065h,065h,0fbh,0f8h,08bh,00bh,0d7h,0d0h,0bbh,03bh,0fbh,0f8h,0beh,03eh,0f7h,0f0h	; 8077  ee.......;...>..
	defb 0b3h,033h,0f7h,0f0h,0beh,03eh,0f7h,0f0h,0d7h,017h,0cfh,0c0h,0ebh,00bh,0efh,0e0h	; 8087  .3...>..........
	defb 0f3h,003h,0dfh,0c0h,0fdh,001h,03fh,000h,0fbh,003h,0bfh,080h,0f5h,005h,0bfh,080h	; 8097  ......?.........
	defb 023h,003h,0ffh,000h,0d7h,010h,0ffh,000h,0ffh,000h,0d7h,010h,0ffh,000h,0ffh,000h	; 80a7  #...............
	defb 0d7h,010h,0ffh,000h,0ffh,000h,0abh,028h,0ffh,000h,0ffh,000h,0bbh,038h,0ffh,000h	; 80b7  .......(.....8..
	defb 0ffh,000h,07dh,07ch,0ffh,000h,0ffh,000h,06dh,06ch,0ffh,000h,0feh,000h,0feh,0feh	; 80c7  ..}|....ml......
	defb 0ffh,000h,0feh,000h,0beh,0beh,0ffh,000h,0feh,000h,0adh,0adh,07fh,000h,0fdh,001h	; 80d7  ................
	defb 05fh,05fh,07fh,000h,0fdh,001h,077h,077h,07fh,000h,0fbh,003h,06fh,06fh,0bfh,080h	; 80e7  __....ww....oo..
	defb 0fbh,003h,07fh,07fh,07fh,000h,0fbh,003h,0afh,0afh,0bfh,080h,0f8h,000h,0ffh,0ffh	; 80f7  ................
	defb 0bfh,080h,0f5h,005h,03bh,03bh,07fh,000h,0edh,00dh,0bfh,0bfh,0bfh,080h,0eeh,00eh	; 8107  ....;;..........
	defb 0feh,0feh,0bfh,080h,0e8h,008h,0fbh,0fbh,0bfh,080h,0f5h,005h,077h,077h,0bfh,080h	; 8117  ............ww..
	defb 0f5h,005h,03fh,03fh,0bfh,080h,0f6h,006h,0bdh,0bdh,07fh,000h,0f6h,006h,05fh,05fh	; 8127  ..??..........__
	defb 0bfh,080h,0f8h,000h,0bdh,0bdh,07fh,000h,0fbh,003h,0bfh,0bfh,0bfh,080h,0fbh,003h	; 8137  ................
	defb 0efh,0efh,07fh,000h,0fbh,003h,03fh,03fh,07fh,000h,0fbh,003h,0efh,0efh,07fh,000h	; 8147  ......??........
	defb 0fdh,001h,07ch,07ch,0ffh,000h,0feh,000h,0beh,0beh,0ffh,000h,0ffh,000h,03dh,03ch	; 8157  ..||..........=<
	defb 0ffh,000h,0ffh,000h,0d3h,010h,0ffh,000h,0ffh,000h,0bbh,038h,0ffh,000h,0ffh,000h	; 8167  ...........8....
	defb 05bh,058h,0ffh,000h,02ah,002h,0fdh,001h,07fh,000h,0fdh,001h,07fh,000h,0fdh,001h	; 8177  [X..*...........
	defb 03fh,000h,0fbh,003h,0dfh,0c0h,0f7h,007h,09fh,080h,0f5h,005h,0efh,0e0h,0e9h,009h	; 8187  ?...............
	defb 06fh,060h,0eeh,00eh,077h,070h,0edh,00dh,0f7h,0f0h,0d9h,019h,0b7h,0b0h,0d9h,019h	; 8197  o`..wp..........
	defb 06bh,068h,0dah,01ah,0fbh,0f8h,0b4h,034h,05bh,058h,0bch,03ch,0fdh,0fch,0a2h,022h	; 81a7  kh.....4[X.<..."
	defb 0deh,0deh,0a9h,029h,07eh,07eh,07dh,07dh,07eh,07eh,063h,063h,0feh,0feh,0e0h,0e0h	; 81b7  ...)~~}}~~cc....
	defb 0feh,0feh,0a8h,0a8h,04ah,04ah,0ech,0ech,0feh,0feh,0f5h,0f5h,0beh,0beh,041h,041h	; 81c7  ....JJ........AA
	defb 0f6h,0f6h,0aah,0aah,0ffh,0ffh,0bdh,0bdh,07fh,07fh,0c7h,0c7h,0efh,0efh,0abh,0abh	; 81d7  ................
	defb 0ffh,0ffh,0f2h,0f2h,0ffh,0ffh,0a4h,0a4h,07eh,07eh,0ffh,0ffh,0fdh,0fch,063h,063h	; 81e7  ........~~....cc
	defb 0feh,0feh,06fh,06fh,0fdh,0fch,0bdh,03dh,0fdh,0fch,0bfh,03fh,07bh,078h,0dbh,01bh	; 81f7  ..oo...=...?{x..
	defb 0fbh,0f8h,0ddh,01dh,0fbh,0f8h,0e7h,007h,0f7h,0f0h,0fbh,003h,0efh,0e0h,0fdh,001h	; 8207  ................
	defb 05fh,040h,0fdh,001h,0dfh,0c0h,0fah,002h,0efh,0e0h,0f6h,006h,097h,090h,030h,003h	; 8217  _@............0.
	defb 0ffh,000h,05fh,040h,0ffh,000h,0ffh,000h,05fh,040h,0ffh,000h,0ffh,000h,04fh,040h	; 8227  .._@...._@....O@
	defb 0ffh,000h,0feh,000h,0f7h,0f0h,0ffh,000h,0fdh,001h,0efh,0e0h,0ffh,000h,0fdh,001h	; 8237  ................
	defb 077h,070h,0ffh,000h,0fah,002h,0bbh,0b8h,0ffh,000h,0fah,002h,01bh,018h,0ffh,000h	; 8247  wp..............
	defb 0f6h,006h,04dh,04ch,0ffh,000h,0efh,00fh,04eh,04eh,0ffh,000h,0ech,00ch,03eh,03eh	; 8257  ..ML....NN....>>
	defb 0ffh,000h,0d8h,018h,0fbh,0fbh,07fh,000h,0d8h,018h,0ffh,0ffh,07fh,000h,0dah,01ah	; 8267  ................
	defb 05fh,05fh,07fh,000h,0a1h,021h,06eh,06eh,0bfh,080h,0a4h,024h,0bdh,0bdh,0bfh,080h	; 8277  __...!nn...$....
	defb 0bch,03ch,0b7h,0b7h,0dfh,0c0h,0bdh,03dh,0dfh,0dfh,0efh,0e0h,048h,048h,01ah,01ah	; 8287  .<.....=....HH..
	defb 0dfh,0c0h,0cah,0cah,09fh,09fh,0afh,0a0h,0f2h,0f2h,0b7h,0b7h,077h,070h,0a4h,0a4h	; 8297  ............wp..
	defb 0fbh,0fbh,0efh,0e0h,069h,069h,0ffh,0ffh,0f7h,0f0h,07ah,07ah,07fh,07fh,0f7h,0f0h	; 82a7  ....ii....zz....
	defb 04ch,04ch,06fh,06fh,0f7h,0f0h,041h,041h,0f7h,0f7h,06fh,060h,0a4h,0a4h,06eh,06eh	; 82b7  LLoo..AA..o`..nn
	defb 0f7h,0f0h,064h,064h,0efh,0efh,0f7h,0f0h,061h,061h,017h,017h,0b7h,0b0h,062h,062h	; 82c7  ..dd....aa....bb
	defb 09eh,09eh,0f7h,0f0h,0bah,03ah,02fh,02fh,0afh,0a0h,074h,074h,03fh,03fh,06fh,060h	; 82d7  .....://..tt??o`
	defb 054h,054h,09fh,09fh,0efh,0e0h,069h,069h,007h,007h,0efh,0e0h,05bh,05bh,0cfh,0cfh	; 82e7  TT....ii....[[..
	defb 0efh,0e0h,0a0h,020h,0ffh,0ffh,0dfh,0c0h,0bbh,03bh,0ffh,0ffh,0bfh,080h,0a1h,021h	; 82f7  ... .....;.....!
	defb 0ffh,0ffh,0dfh,0c0h,0dah,01ah,06fh,06fh,05fh,040h,0edh,00dh,07fh,07fh,0bfh,080h	; 8307  ......oo_@......
	defb 0edh,00dh,0d7h,0d7h,0dfh,0c0h,0f7h,007h,0fdh,0fdh,0bfh,080h,0fbh,003h,0feh,0feh	; 8317  ................
	defb 07fh,000h,0fch,000h,09eh,09eh,0ffh,000h,0feh,000h,091h,090h,0ffh,000h,0fdh,001h	; 8327  ................
	defb 06bh,068h,0ffh,000h,0fdh,001h,08bh,088h,0ffh,000h,0fbh,003h,07bh,078h,0ffh,000h	; 8337  kh..........{x..
	defb 03dh,003h,0ffh,000h,0ebh,008h,0ffh,000h,0ffh,000h,0ebh,008h,0ffh,000h,0ffh,000h	; 8347  =...............
	defb 0ebh,008h,0ffh,000h,0ffh,000h,099h,018h,0ffh,000h,0ffh,000h,07eh,07eh,0ffh,000h	; 8357  ............~~..
	defb 0ffh,000h,0ach,02ch,0ffh,000h,0ffh,000h,05dh,05dh,07fh,000h,0feh,000h,07fh,07fh	; 8367  ...,....]]......
	defb 03fh,000h,0fdh,001h,08ah,08ah,0dfh,0c0h,0fah,002h,0bdh,0bdh,0dfh,0c0h,0fah,002h	; 8377  ?...............
	defb 03ah,03ah,0efh,0e0h,0f8h,000h,02dh,02dh,01fh,000h,0f5h,005h,09fh,09fh,0dfh,0c0h	; 8387  ::....--........
	defb 0f4h,004h,04ch,04ch,0efh,0e0h,0e8h,008h,066h,066h,06fh,060h,0efh,00fh,026h,026h	; 8397  ..LL....ffo`..&&
	defb 077h,070h,0ddh,01dh,05fh,05fh,0f7h,0f0h,0d8h,018h,019h,019h,0f7h,0f0h,0d0h,010h	; 83a7  wp..__..........
	defb 0c7h,0c7h,0fbh,0f8h,0b0h,030h,0e7h,0e7h,0fbh,0f8h,0b6h,036h,06fh,06fh,0fbh,0f8h	; 83b7  .....0.....6oo..
	defb 0a1h,021h,037h,037h,0dbh,0d8h,0cch,00ch,0dbh,0dbh,075h,074h,09ch,01ch,0ddh,0ddh	; 83c7  .!77......ut....
	defb 0fbh,0f8h,05dh,05dh,0ebh,0ebh,0dbh,0d8h,08fh,00fh,0bfh,0bfh,0fdh,0fch,095h,015h	; 83d7  ..]]............
	defb 062h,062h,0d5h,0d4h,076h,076h,0dfh,0dfh,0beh,0beh,066h,066h,09fh,09fh,0eeh,0eeh	; 83e7  bb..vv....ff....
	defb 078h,078h,09fh,09fh,0e6h,0e6h,05bh,05bh,019h,019h,0feh,0feh,07eh,07eh,0abh,0abh	; 83f7  xx....[[....~~..
	defb 0ffh,0ffh,05ch,05ch,073h,073h,0ffh,0ffh,085h,005h,0c5h,0c5h,03fh,03fh,08fh,00fh	; 8407  ..\\ss......??..
	defb 0c6h,0c6h,0ffh,0ffh,07eh,07eh,033h,033h,0dbh,0dbh,0c9h,0c9h,0f3h,0f3h,0dfh,0dfh	; 8417  ....~~33........
	defb 0c9h,0c9h,04bh,04bh,0f3h,0f3h,0c2h,0c2h,08fh,08fh,0dfh,0dfh,072h,072h,05bh,05bh	; 8427  ..KK........rr[[
	defb 0bfh,0bfh,0ach,02ch,05eh,05eh,0ffh,0ffh,0a8h,028h,08fh,08fh,0ffh,0ffh,055h,055h	; 8437  ...,^^...(....UU
	defb 04fh,04fh,0fah,0fah,04fh,04fh,06fh,06fh,0f6h,0f6h,0b7h,037h,0e7h,0e7h,0feh,0feh	; 8447  OO..OOoo...7....
	defb 0b4h,034h,0feh,0feh,0deh,0deh,0b3h,033h,0efh,0efh,0fdh,0fch,0d9h,019h,0fbh,0fbh	; 8457  .4.....3........
	defb 0deh,0deh,0eeh,00eh,037h,037h,0fdh,0fch,0edh,00dh,07bh,07bh,0f3h,0f0h,0f5h,005h	; 8467  ....77....{{....
	defb 0edh,0edh,0efh,0e0h,0fbh,003h,0bfh,0bfh,02fh,020h,0fch,000h,0ffh,0ffh,0b7h,0b0h	; 8477  ......../ ......
	defb 0ffh,000h,07fh,07fh,0cfh,0c0h,0ffh,000h,047h,047h,0dfh,0c0h,0ffh,000h,040h,040h	; 8487  ........GG....@@
	defb 0dfh,0c0h,0ffh,000h,047h,047h,05fh,040h,0feh,000h,097h,097h,02fh,020h,0feh,000h	; 8497  ....GG_@..../ ..
	defb 0a7h,0a7h,0afh,0a0h,0fdh,001h,02ch,02ch,097h,090h,0fdh,001h,04ch,04ch,0d7h,0d0h	; 84a7  ......,,....LL..
	defb 04eh,004h,0ffh,000h,0ebh,008h,0ffh,000h,0ffh,000h,0ffh,000h,0ebh,008h,0ffh,000h	; 84b7  N...............
	defb 0ffh,000h,0ffh,000h,0e9h,008h,0ffh,000h,0ffh,000h,0ffh,000h,09eh,01eh,0ffh,000h	; 84c7  ................
	defb 0ffh,000h,0ffh,000h,07ch,07ch,0ffh,000h,0ffh,000h,0ffh,000h,02fh,02fh,03fh,000h	; 84d7  ....||......//?.
	defb 0ffh,000h,0feh,000h,0f7h,0f7h,05fh,040h,0ffh,000h,0feh,000h,05fh,05fh,0bfh,080h	; 84e7  ......_@....__..
	defb 0ffh,000h,0fdh,001h,02fh,02fh,0dfh,0c0h,0ffh,000h,0fch,000h,0adh,0adh,0afh,0a0h	; 84f7  ....//..........
	defb 0ffh,000h,0fbh,003h,0b7h,0b7h,0b7h,0b0h,0ffh,000h,0fbh,003h,033h,033h,077h,070h	; 8507  ............33wp
	defb 0ffh,000h,0fdh,001h,08fh,08fh,0fbh,0f8h,0ffh,000h,0f9h,001h,08fh,08fh,0fbh,0f8h	; 8517  ................
	defb 0ffh,000h,0f7h,007h,0b8h,0b8h,0bdh,0bch,0ffh,000h,0efh,00fh,00bh,00bh,0edh,0ech	; 8527  ................
	defb 0ffh,000h,0eeh,00eh,037h,037h,02bh,028h,0ffh,000h,0f2h,002h,09fh,09fh,0ddh,0dch	; 8537  ....77+(........
	defb 0ffh,000h,0f8h,000h,0dfh,0dfh,07eh,07eh,0ffh,000h,0f4h,004h,0e2h,0e2h,0beh,0beh	; 8547  ......~~........
	defb 0ffh,000h,0f4h,004h,0afh,0afh,07ah,07ah,0ffh,000h,0efh,00fh,00eh,00eh,0beh,0beh	; 8557  ......zz........
	defb 0ffh,000h,0efh,00fh,00bh,00bh,067h,067h,07fh,000h,0f5h,005h,067h,067h,0f7h,0f7h	; 8567  ......gg....gg..
	defb 07fh,000h,0e9h,009h,013h,013h,03fh,03fh,07fh,000h,0ech,00ch,019h,019h,09fh,09fh	; 8577  ......??........
	defb 07fh,000h,0ddh,01dh,0c9h,0c9h,09fh,09fh,07fh,000h,0bfh,03fh,057h,057h,0ffh,0ffh	; 8587  ...........?WW..
	defb 0bfh,080h,0b7h,037h,01eh,01eh,0ffh,0ffh,0bfh,080h,0beh,03eh,006h,006h,07fh,07fh	; 8597  ...7.......>....
	defb 07fh,000h,0d8h,018h,031h,031h,0ffh,0ffh,0bfh,080h,0dch,01ch,039h,039h,0ffh,0ffh	; 85a7  ....11......99..
	defb 0bfh,080h,0bdh,03dh,09bh,09bh,0ffh,0ffh,0dfh,0c0h,0b0h,030h,04dh,04dh,0f7h,0f7h	; 85b7  ...=.......0MM..
	defb 0dfh,0c0h,0b3h,033h,036h,036h,0ddh,0ddh,0dfh,0c0h,0cfh,00fh,037h,037h,07eh,07eh	; 85c7  ...366......77~~
	defb 0dfh,0c0h,0bfh,03fh,07ah,07ah,0f6h,0f6h,0dfh,0c0h,0d0h,010h,0efh,0efh,0ffh,0ffh	; 85d7  ...?zz..........
	defb 0dfh,0c0h,0a0h,020h,067h,067h,07bh,07bh,0dfh,0c0h,044h,044h,058h,058h,0b5h,0b5h	; 85e7  ... gg{{..DDXX..
	defb 06fh,060h,0c4h,0c4h,0b7h,0b7h,0efh,0efh,0afh,0a0h,0f9h,0f9h,0a7h,0a7h,0fbh,0fbh	; 85f7  o`..............
	defb 0efh,0e0h,0a2h,0a2h,027h,027h,0f9h,0f9h,0afh,0a0h,064h,064h,0c6h,0c6h,07fh,07fh	; 8607  ....''....dd....
	defb 0efh,0e0h,06dh,06dh,0aah,0aah,0ffh,0ffh,0efh,0e0h,046h,046h,01ch,01ch,0ffh,0ffh	; 8617  ..mm......FF....
	defb 0efh,0e0h,041h,041h,071h,071h,04fh,04fh,0afh,0a0h,0c2h,0c2h,0f1h,0f1h,0bfh,0bfh	; 8627  ..AAqqOO........
	defb 0efh,0e0h,0a5h,0a5h,009h,009h,0bfh,0bfh,0efh,0e0h,0b2h,0b2h,08ch,08ch,0f6h,0f6h	; 8637  ................
	defb 0dfh,0c0h,072h,072h,07ch,07ch,0f7h,0f7h,0dfh,0c0h,072h,072h,052h,052h,0fch,0fch	; 8647  ..rr||....rrRR..
	defb 0efh,0e0h,0b0h,030h,0a3h,0a3h,0f7h,0f7h,0efh,0e0h,0bch,03ch,096h,096h,0efh,0efh	; 8657  ...0.......<....
	defb 0efh,0e0h,06bh,06bh,017h,017h,0bfh,0bfh,0efh,0e0h,04ah,04ah,023h,023h,0ffh,0ffh	; 8667  ..kk......JJ##..
	defb 0efh,0e0h,0b5h,035h,053h,053h,0feh,0feh,0afh,0a0h,0b3h,033h,0dbh,0dbh,0fdh,0fdh	; 8677  ...5SS.....3....
	defb 0dfh,0c0h,0d3h,013h,0ffh,0ffh,0cbh,0cbh,0dfh,0c0h,0ddh,01dh,0f9h,0f9h,0ffh,0ffh	; 8687  ................
	defb 0dfh,0c0h,0ddh,01dh,03fh,03fh,0b7h,0b7h,0bfh,080h,0ech,00ch,0fbh,0fbh,0ffh,0ffh	; 8697  ....??..........
	defb 05fh,040h,0eeh,00eh,07eh,07eh,0f7h,0f7h,0dfh,0c0h,0f3h,003h,08dh,08dh,0ffh,0ffh	; 86a7  _@..~~..........
	defb 0bfh,080h,0fbh,003h,05eh,05eh,0fdh,0fdh,07fh,000h,0fdh,001h,07bh,07bh,07eh,07eh	; 86b7  ....^^......{{~~
	defb 0ffh,000h,0feh,000h,0efh,0efh,0ceh,0ceh,0ffh,000h,0ffh,000h,03fh,03fh,0edh,0ech	; 86c7  ............??..
	defb 0ffh,000h,0ffh,000h,0bfh,03fh,0f3h,0f0h,0ffh,000h,0ffh,000h,0dfh,01fh,0f7h,0f0h	; 86d7  .....?..........
	defb 0ffh,000h,0ffh,000h,0d1h,011h,0f7h,0f0h,0ffh,000h,0ffh,000h,0d0h,010h,037h,030h	; 86e7  ..............70
	defb 0ffh,000h,0ffh,000h,0d1h,011h,0d7h,0d0h,0ffh,000h,0ffh,000h,0a5h,025h,0cbh,0c8h	; 86f7  .............%..
	defb 0ffh,000h,0ffh,000h,0a9h,029h,0ebh,0e8h,0ffh,000h,0ffh,000h,04bh,04bh,025h,024h	; 8707  .....)......KK%$
	defb 0ffh,000h,0ffh,000h,053h,053h,035h,034h,0ffh,000h,0feh,000h,0a3h,0a3h,0aah,0aah	; 8717  ....SS54........
	defb 0ffh,000h	; 8727

; ----------------------------------------------------------------------
; DATOS carteles_2: La flecha a la izquierda, tipo 2
;   0x8729..0x8be1  (1208 bytes)
DATA_carteles_2:
	defb 007h,001h,0ffh,0feh,09fh,09eh,0bbh,0bah,0f3h,0f2h,0bbh,0bah,09fh,09eh,0ffh,0feh	; 8729  ................
	defb 007h,002h,0ffh,03fh,0ffh,080h,0e7h,027h,0ffh,080h,0eeh,02eh,0ffh,080h,0fch,03ch	; 8739  ...?...'.......<
	defb 0ffh,080h,0eeh,02eh,0ffh,080h,0e7h,027h,0ffh,080h,0ffh,03fh,0ffh,080h,007h,002h	; 8749  .......'...?....
	defb 0ffh,00fh,0ffh,0e0h,0f9h,009h,0ffh,0e0h,0fbh,00bh,0bfh,0a0h,0ffh,00fh,03fh,020h	; 8759  ..............? 
	defb 0fbh,00bh,0bfh,0a0h,0f9h,009h,0ffh,0e0h,0ffh,00fh,0ffh,0e0h,007h,002h,0ffh,003h	; 8769  ................
	defb 0ffh,0f8h,0feh,002h,07fh,078h,0feh,002h,0efh,0e8h,0ffh,003h,0cfh,0c8h,0feh,002h	; 8779  .....x..........
	defb 0efh,0e8h,0feh,002h,07fh,078h,0ffh,003h,0ffh,0f8h,009h,001h,0ffh,0ffh,09fh,09fh	; 8789  .....x..........
	defb 0bdh,0bdh,0f9h,0f9h,0f9h,0f9h,0bdh,0bdh,09fh,09fh,0ffh,0ffh,0ffh,042h,009h,002h	; 8799  .............B..
	defb 0ffh,03fh,0ffh,0c0h,0e7h,027h,0ffh,0c0h,0efh,02fh,07fh,040h,0feh,03eh,07fh,040h	; 87a9  .?...'.../.@.>.@
	defb 0feh,03eh,07fh,040h,0efh,02fh,07fh,040h,0e7h,027h,0ffh,0c0h,0ffh,03fh,0ffh,0c0h	; 87b9  .>.@./.@.'...?..
	defb 0ffh,010h,0ffh,080h,009h,002h,0ffh,00fh,0ffh,0f0h,0f9h,009h,0ffh,0f0h,0fbh,00bh	; 87c9  ................
	defb 0dfh,0d0h,0ffh,00fh,09fh,090h,0ffh,00fh,09fh,090h,0fbh,00bh,0dfh,0d0h,0f9h,009h	; 87d9  ................
	defb 0ffh,0f0h,0ffh,00fh,0ffh,0f0h,0ffh,004h,0ffh,020h,009h,002h,0ffh,003h,0ffh,0fch	; 87e9  ......... ......
	defb 0feh,002h,07fh,07ch,0feh,002h,0f7h,0f4h,0ffh,003h,0e7h,0e4h,0ffh,003h,0e7h,0e4h	; 87f9  ...|............
	defb 0feh,002h,0f7h,0f4h,0feh,002h,07fh,07ch,0ffh,003h,0ffh,0fch,0ffh,001h,0ffh,008h	; 8809  .......|........
	defb 00bh,002h,0ffh,0ffh,0ffh,0c0h,08fh,08fh,0ffh,0c0h,09fh,09fh,07fh,040h,0beh,0beh	; 8819  .............@..
	defb 07fh,040h,0fch,0fch,07fh,040h,0fch,0fch,07fh,040h,0beh,0beh,07fh,040h,09fh,09fh	; 8829  .@...@...@...@..
	defb 07fh,040h,08fh,08fh,0ffh,0c0h,0ffh,0ffh,0ffh,0c0h,0ffh,021h,0ffh,000h,00bh,002h	; 8839  .@.........!....
	defb 0ffh,03fh,0ffh,0f0h,0e3h,023h,0ffh,0f0h,0e7h,027h,0dfh,0d0h,0efh,02fh,09fh,090h	; 8849  .?...#...'.../..
	defb 0ffh,03fh,01fh,010h,0ffh,03fh,01fh,010h,0efh,02fh,09fh,090h,0e7h,027h,0dfh,0d0h	; 8859  .?...?.../...'..
	defb 0e3h,023h,0ffh,0f0h,0ffh,03fh,0ffh,0f0h,0ffh,008h,0ffh,040h,00bh,002h,0ffh,00fh	; 8869  .#...?.....@....
	defb 0ffh,0fch,0f8h,008h,0ffh,0fch,0f9h,009h,0f7h,0f4h,0fbh,00bh,0e7h,0e4h,0ffh,00fh	; 8879  ................
	defb 0c7h,0c4h,0ffh,00fh,0c7h,0c4h,0fbh,00bh,0e7h,0e4h,0f9h,009h,0f7h,0f4h,0f8h,008h	; 8889  ................
	defb 0ffh,0fch,0ffh,00fh,0ffh,0fch,0ffh,002h,0ffh,010h,00bh,002h,0ffh,003h,0ffh,0ffh	; 8899  ................
	defb 0feh,002h,03fh,03fh,0feh,002h,07dh,07dh,0feh,002h,0f9h,0f9h,0ffh,003h,0f1h,0f1h	; 88a9  ..??..}}........
	defb 0ffh,003h,0f1h,0f1h,0feh,002h,0f9h,0f9h,0feh,002h,07dh,07dh,0feh,002h,03fh,03fh	; 88b9  ..........}}..??
	defb 0ffh,003h,0ffh,0ffh,0ffh,000h,0ffh,084h,00ch,002h,0ffh,0ffh,0ffh,0e0h,087h,087h	; 88c9  ................
	defb 0ffh,0e0h,08fh,08fh,0bfh,0a0h,09fh,09fh,03fh,020h,0beh,0beh,03fh,020h,0fch,0fch	; 88d9  ........? ..? ..
	defb 03fh,020h,0beh,0beh,03fh,020h,09fh,09fh,03fh,020h,08fh,08fh,0bfh,0a0h,087h,087h	; 88e9  ? ..? ..? ......
	defb 0ffh,0e0h,0ffh,0ffh,0ffh,0e0h,0ffh,020h,0ffh,080h,00ch,002h,0ffh,00fh,0ffh,0feh	; 88f9  ....... ........
	defb 0f8h,008h,07fh,07eh,0f8h,008h,0fbh,0fah,0f9h,009h,0f3h,0f2h,0fbh,00bh,0e3h,0e2h	; 8909  ...~............
	defb 0ffh,00fh,0c3h,0c2h,0fbh,00bh,0e3h,0e2h,0f9h,009h,0f3h,0f2h,0f8h,008h,0fbh,0fah	; 8919  ................
	defb 0f8h,008h,07fh,07eh,0ffh,00fh,0ffh,0feh,0ffh,002h,0ffh,008h,00eh,002h,0ffh,0ffh	; 8929  ...~............
	defb 0ffh,0f8h,083h,083h,0ffh,0f8h,087h,087h,0efh,0e8h,08fh,08fh,0cfh,0c8h,09fh,09fh	; 8939  ................
	defb 08fh,088h,0bfh,0bfh,00fh,008h,0feh,0feh,00fh,008h,0bfh,0bfh,00fh,008h,09fh,09fh	; 8949  ................
	defb 08fh,088h,08fh,08fh,0cfh,0c8h,087h,087h,0efh,0e8h,083h,083h,0ffh,0f8h,0ffh,0ffh	; 8959  ................
	defb 0ffh,0f8h,0ffh,020h,0ffh,020h,00eh,003h,0ffh,00fh,0ffh,0ffh,0ffh,080h,0f8h,008h	; 8969  ... . ..........
	defb 03fh,03fh,0ffh,080h,0f8h,008h,07eh,07eh,0ffh,080h,0f8h,008h,0fch,0fch,0ffh,080h	; 8979  ??....~~........
	defb 0f9h,009h,0f8h,0f8h,0ffh,080h,0fbh,00bh,0f0h,0f0h,0ffh,080h,0ffh,00fh,0e0h,0e0h	; 8989  ................
	defb 0ffh,080h,0fbh,00bh,0f0h,0f0h,0ffh,080h,0f9h,009h,0f8h,0f8h,0ffh,080h,0f8h,008h	; 8999  ................
	defb 0fch,0fch,0ffh,080h,0f8h,008h,07eh,07eh,0ffh,080h,0f8h,008h,03fh,03fh,0ffh,080h	; 89a9  ......~~....??..
	defb 0ffh,00fh,0ffh,0ffh,0ffh,080h,0ffh,002h,0ffh,002h,0ffh,000h,013h,003h,0ffh,0ffh	; 89b9  ................
	defb 0ffh,0ffh,0ffh,080h,080h,080h,0ffh,0ffh,0ffh,080h,081h,081h,0feh,0feh,0ffh,080h	; 89c9  ................
	defb 083h,083h,0fch,0fch,0ffh,080h,087h,087h,0f8h,0f8h,0ffh,080h,08fh,08fh,0f0h,0f0h	; 89d9  ................
	defb 0ffh,080h,09fh,09fh,0e0h,0e0h,0ffh,080h,0bfh,0bfh,0c0h,0c0h,0ffh,080h,0ffh,0ffh	; 89e9  ................
	defb 080h,080h,0ffh,080h,0bfh,0bfh,0c0h,0c0h,0ffh,080h,09fh,09fh,0e0h,0e0h,0ffh,080h	; 89f9  ................
	defb 08fh,08fh,0f0h,0f0h,0ffh,080h,087h,087h,0f8h,0f8h,0ffh,080h,083h,083h,0fch,0fch	; 8a09  ................
	defb 0ffh,080h,081h,081h,0feh,0feh,0ffh,080h,080h,080h,0ffh,0ffh,0ffh,080h,0ffh,0ffh	; 8a19  ................
	defb 0ffh,0ffh,0ffh,080h,0ffh,030h,0ffh,006h,0ffh,000h,0ffh,030h,0ffh,006h,0ffh,000h	; 8a29  .....0.....0....
	defb 01ah,003h,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,080h,080h,01fh,01fh,0ffh,0feh,080h,080h	; 8a39  ................
	defb 03fh,03fh,0fbh,0fah,080h,080h,07fh,07fh,0f3h,0f2h,080h,080h,0ffh,0ffh,0e3h,0e2h	; 8a49  ??..............
	defb 081h,081h,0ffh,0ffh,0c3h,0c2h,083h,083h,0ffh,0ffh,083h,082h,087h,087h,0ffh,0ffh	; 8a59  ................
	defb 003h,002h,08fh,08fh,0feh,0feh,003h,002h,09fh,09fh,0fch,0fch,003h,002h,0bfh,0bfh	; 8a69  ................
	defb 0f8h,0f8h,003h,002h,0ffh,0ffh,0f0h,0f0h,003h,002h,0bfh,0bfh,0f8h,0f8h,003h,002h	; 8a79  ................
	defb 09fh,09fh,0fch,0fch,003h,002h,08fh,08fh,0feh,0feh,003h,002h,087h,087h,0ffh,0ffh	; 8a89  ................
	defb 003h,002h,083h,083h,0ffh,0ffh,083h,082h,081h,081h,0ffh,0ffh,0c3h,0c2h,080h,080h	; 8a99  ................
	defb 0ffh,0ffh,0e3h,0e2h,080h,080h,07fh,07fh,0f3h,0f2h,080h,080h,03fh,03fh,0fbh,0fah	; 8aa9  ............??..
	defb 080h,080h,01fh,01fh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0efh,028h,0ffh,000h	; 8ab9  .............(..
	defb 0efh,028h,0efh,028h,0ffh,000h,0efh,028h,0ffh,038h,0ffh,000h,0ffh,038h,021h,004h	; 8ac9  .(.(...(.8...8!.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,080h,080h,003h,003h,0ffh,0ffh,0ffh,0fch	; 8ad9  ................
	defb 080h,080h,007h,007h,0ffh,0ffh,0f7h,0f4h,080h,080h,00fh,00fh,0ffh,0ffh,0e7h,0e4h	; 8ae9  ................
	defb 080h,080h,01fh,01fh,0ffh,0ffh,0c7h,0c4h,080h,080h,03fh,03fh,0ffh,0ffh,087h,084h	; 8af9  ..........??....
	defb 080h,080h,07fh,07fh,0ffh,0ffh,007h,004h,080h,080h,0ffh,0ffh,0feh,0feh,007h,004h	; 8b09  ................
	defb 081h,081h,0ffh,0ffh,0fch,0fch,007h,004h,083h,083h,0ffh,0ffh,0f8h,0f8h,007h,004h	; 8b19  ................
	defb 087h,087h,0ffh,0ffh,0f0h,0f0h,007h,004h,08fh,08fh,0ffh,0ffh,0e0h,0e0h,007h,004h	; 8b29  ................
	defb 09fh,09fh,0ffh,0ffh,0c0h,0c0h,007h,004h,0bfh,0bfh,0ffh,0ffh,080h,080h,007h,004h	; 8b39  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,007h,004h,0ffh,0ffh,0ffh,0ffh,000h,000h,007h,004h	; 8b49  ................
	defb 0bfh,0bfh,0ffh,0ffh,080h,080h,007h,004h,09fh,09fh,0ffh,0ffh,0c0h,0c0h,007h,004h	; 8b59  ................
	defb 08fh,08fh,0ffh,0ffh,0e0h,0e0h,007h,004h,087h,087h,0ffh,0ffh,0f0h,0f0h,007h,004h	; 8b69  ................
	defb 083h,083h,0ffh,0ffh,0f8h,0f8h,007h,004h,081h,081h,0ffh,0ffh,0fch,0fch,007h,004h	; 8b79  ................
	defb 080h,080h,0ffh,0ffh,0feh,0feh,007h,004h,080h,080h,07fh,07fh,0ffh,0ffh,007h,004h	; 8b89  ................
	defb 080h,080h,03fh,03fh,0ffh,0ffh,087h,084h,080h,080h,01fh,01fh,0ffh,0ffh,0c7h,0c4h	; 8b99  ..??............
	defb 080h,080h,00fh,00fh,0ffh,0ffh,0e7h,0e4h,080h,080h,007h,007h,0ffh,0ffh,0f7h,0f4h	; 8ba9  ................
	defb 080h,080h,003h,003h,0ffh,0ffh,0ffh,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch	; 8bb9  ................
	defb 0f3h,012h,0ffh,000h,0ffh,001h,03fh,020h,0f3h,012h,0ffh,000h,0ffh,001h,03fh,020h	; 8bc9  ......? ......? 
	defb 0ffh,01eh,0ffh,000h,0ffh,001h,0ffh,0e0h	; 8bd9  ........

; ----------------------------------------------------------------------
; DATOS bajos: 24 HEURES DU MANS, tipo 6
;   0x8be1..0x8f1d  (828 bytes)
DATA_bajos:
	defb 001h,001h,0ffh,0f0h,001h,001h,0ffh,03ch,001h,001h,0ffh,00fh,001h,002h,0ffh,003h	; 8be1  .......<........
	defb 0ffh,0c0h,002h,001h,0ffh,0f8h,0ffh,0f8h,002h,001h,0ffh,03eh,0ffh,03eh,002h,002h	; 8bf1  ...........>.>..
	defb 0ffh,00fh,0ffh,080h,0ffh,00fh,0ffh,080h,002h,002h,0ffh,003h,0ffh,0e0h,0ffh,003h	; 8c01  ................
	defb 0ffh,0e0h,003h,001h,0ffh,0fch,087h,084h,0ffh,0fch,003h,001h,0ffh,03fh,0e1h,021h	; 8c11  .............?.!
	defb 0ffh,03fh,003h,002h,0ffh,00fh,0ffh,0c0h,0f8h,008h,07fh,040h,0ffh,00fh,0ffh,0c0h	; 8c21  .?.........@....
	defb 003h,002h,0ffh,003h,0ffh,0f0h,0feh,002h,01fh,010h,0ffh,003h,0ffh,0f0h,004h,001h	; 8c31  ................
	defb 0ffh,0feh,0d7h,0d6h,0cbh,0cah,0ffh,0feh,004h,002h,0ffh,03fh,0ffh,080h,0f5h,035h	; 8c41  ...........?...5
	defb 0ffh,080h,0f2h,032h,0ffh,080h,0ffh,03fh,0ffh,080h,004h,002h,0ffh,00fh,0ffh,0e0h	; 8c51  ...2...?........
	defb 0fdh,00dh,07fh,060h,0fch,00ch,0bfh,0a0h,0ffh,00fh,0ffh,0e0h,004h,002h,0ffh,003h	; 8c61  ...`............
	defb 0ffh,0f8h,0ffh,003h,05fh,058h,0ffh,003h,02fh,028h,0ffh,003h,0ffh,0f8h,005h,001h	; 8c71  ...._X../(......
	defb 0ffh,0ffh,085h,085h,0abh,0abh,085h,085h,0ffh,0ffh,005h,002h,0ffh,03fh,0ffh,0c0h	; 8c81  .............?..
	defb 0e1h,021h,07fh,040h,0eah,02ah,0ffh,0c0h,0e1h,021h,07fh,040h,0ffh,03fh,0ffh,0c0h	; 8c91  .!.@.*...!.@.?..
	defb 005h,002h,0ffh,00fh,0ffh,0f0h,0f8h,008h,05fh,050h,0fah,00ah,0bfh,0b0h,0f8h,008h	; 8ca1  ........_P......
	defb 05fh,050h,0ffh,00fh,0ffh,0f0h,005h,002h,0ffh,003h,0ffh,0fch,0feh,002h,017h,014h	; 8cb1  _P..............
	defb 0feh,002h,0afh,0ach,0feh,002h,017h,014h,0ffh,003h,0ffh,0fch,006h,002h,0ffh,0ffh	; 8cc1  ................
	defb 0ffh,0f0h,082h,082h,0bfh,0b0h,0a9h,0a9h,05fh,050h,0a8h,0a8h,01fh,010h,082h,082h	; 8cd1  ........_P......
	defb 09fh,090h,0ffh,0ffh,0ffh,0f0h,006h,002h,0ffh,03fh,0ffh,0fch,0e0h,020h,0afh,0ach	; 8ce1  .........?... ..
	defb 0eah,02ah,057h,054h,0eah,02ah,007h,004h,0e0h,020h,0a7h,0a4h,0ffh,03fh,0ffh,0fch	; 8cf1  .*WT.*... ...?..
	defb 006h,002h,0ffh,00fh,0ffh,0ffh,0f8h,008h,02bh,02bh,0fah,00ah,095h,095h,0fah,00ah	; 8d01  ........++......
	defb 081h,081h,0f8h,008h,029h,029h,0ffh,00fh,0ffh,0ffh,006h,003h,0ffh,003h,0ffh,0ffh	; 8d11  ....))..........
	defb 0ffh,0c0h,0feh,002h,00ah,00ah,0ffh,0c0h,0feh,002h,0a5h,0a5h,07fh,040h,0feh,002h	; 8d21  .............@..
	defb 0a0h,0a0h,07fh,040h,0feh,002h,00ah,00ah,07fh,040h,0ffh,003h,0ffh,0ffh,0ffh,0c0h	; 8d31  ...@.....@......
	defb 007h,002h,0ffh,0ffh,0ffh,0ffh,080h,080h,0abh,0abh,0a2h,0a2h,001h,001h,096h,096h	; 8d41  ................
	defb 051h,051h,0b6h,0b6h,001h,001h,080h,080h,0a9h,0a9h,0ffh,0ffh,0ffh,0ffh,007h,003h	; 8d51  QQ..............
	defb 0ffh,00fh,0ffh,0ffh,0ffh,0f0h,0f8h,008h,00ah,00ah,0bfh,0b0h,0fah,00ah,020h,020h	; 8d61  ..............  
	defb 01fh,010h,0f9h,009h,065h,065h,01fh,010h,0fbh,00bh,060h,060h,01fh,010h,0f8h,008h	; 8d71  ....ee....``....
	defb 00ah,00ah,09fh,090h,0ffh,00fh,0ffh,0ffh,0ffh,0f0h,008h,003h,0ffh,0ffh,0ffh,0ffh	; 8d81  ................
	defb 0ffh,0f0h,080h,080h,055h,055h,05fh,050h,0b2h,0b2h,055h,055h,05fh,050h,096h,096h	; 8d91  ....UU_P..UU_P..
	defb 00ah,00ah,01fh,010h,0a6h,0a6h,00ah,00ah,01fh,010h,0b2h,0b2h,055h,055h,01fh,010h	; 8da1  ............UU..
	defb 080h,080h,055h,055h,01fh,010h,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,008h,003h,0ffh,00fh	; 8db1  ..UU............
	defb 0ffh,0ffh,0ffh,0ffh,0f8h,008h,005h,005h,055h,055h,0fbh,00bh,025h,025h,055h,055h	; 8dc1  ........UU..%%UU
	defb 0f9h,009h,060h,060h,0a1h,0a1h,0fah,00ah,060h,060h,0a1h,0a1h,0fbh,00bh,025h,025h	; 8dd1  ..``....``....%%
	defb 051h,051h,0f8h,008h,005h,005h,051h,051h,0ffh,00fh,0ffh,0ffh,0ffh,0ffh,00ah,003h	; 8de1  QQ....QQ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h,080h,02dh,02dh,06dh,06dh,090h,090h,0adh,0adh	; 8df1  ........--mm....
	defb 06dh,06dh,0a9h,0a9h,080h,080h,001h,001h,089h,089h,083h,083h,061h,061h,092h,092h	; 8e01  mm..........aa..
	defb 083h,083h,061h,061h,0a3h,0a3h,080h,080h,001h,001h,0b8h,0b8h,08dh,08dh,0a9h,0a9h	; 8e11  ..aa............
	defb 080h,080h,00dh,00dh,0a9h,0a9h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,00ch,004h,0ffh,0ffh	; 8e21  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,080h,080h,00dh,00dh,0b6h,0b6h,0d9h,0d9h,098h,098h	; 8e31  ................
	defb 06dh,06dh,0b6h,0b6h,0d9h,0d9h,0a4h,0a4h,0adh,0adh,096h,096h,0d9h,0d9h,0a4h,0a4h	; 8e41  mm..............
	defb 0a0h,0a0h,06ch,06ch,001h,001h,089h,089h,020h,020h,06ch,06ch,001h,001h,091h,091h	; 8e51  ..ll....  ll....
	defb 0e0h,0e0h,06ch,06ch,001h,001h,0a0h,0a0h,020h,020h,000h,000h,001h,001h,0bch,0bch	; 8e61  ..ll....  ......
	defb 021h,021h,0b6h,0b6h,0c1h,0c1h,080h,080h,001h,001h,0b6h,0b6h,0c1h,0c1h,080h,080h	; 8e71  !!..............
	defb 001h,001h,0b6h,0b6h,0c1h,0c1h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,00eh,005h	; 8e81  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,080h,080h,005h,005h,06ah,06ah	; 8e91  ..............jj
	defb 0cdh,0cdh,087h,084h,080h,080h,007h,007h,06ah,06ah,0adh,0adh,007h,004h,098h,098h	; 8ea1  ........jj......
	defb 065h,065h,046h,046h,0c8h,0c8h,087h,084h,0a4h,0a4h,065h,065h,062h,062h,0adh,0adh	; 8eb1  eeFF......eebb..
	defb 087h,084h,0a4h,0a4h,0a0h,0a0h,019h,019h,040h,040h,007h,004h,08ch,08ch,0a0h,0a0h	; 8ec1  ........@@......
	defb 015h,015h,040h,040h,007h,004h,099h,099h,020h,020h,014h,014h,0c0h,0c0h,007h,004h	; 8ed1  ..@@....  ......
	defb 091h,091h,0e0h,0e0h,018h,018h,040h,040h,007h,004h,0a0h,0a0h,020h,020h,029h,029h	; 8ee1  ......@@....  ))
	defb 02bh,02bh,007h,004h,0bch,0bch,020h,020h,03ah,03ah,0bah,0bah,007h,004h,080h,080h	; 8ef1  ++....  ::......
	defb 000h,000h,02bh,02bh,0b9h,0b9h,007h,004h,080h,080h,000h,000h,02ah,02ah,0abh,0abh	; 8f01  ..++........**..
	defb 007h,004h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch	; 8f11  ............

; ----------------------------------------------------------------------
; DATOS variables: Las variables de la carrera y del menu
;   0x8f1d..0x8f50  (51 bytes)
DATA_variables:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f1d  ................
	defb 000h,000h,000h,000h,066h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f2d  ....f...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f3d  ................
	defb 000h,000h,000h	; 8f4d

; ----------------------------------------------------------------------
; DATOS nombres_carrera: Que casilla va en cada sitio de la pantalla de la
;   carrera
;   0x8f50..0x9050  (256 bytes)
DATA_nombres_carrera:
	defb 000h,000h,034h,02fh,030h,000h,012h,010h,010h,010h,010h,010h,000h,000h,034h,029h,02dh,025h,000h,000h,000h,02ch,021h,030h,01dh,010h,010h,010h,00eh,010h,000h,000h	; 8f50  ..4/0.........4)-%...,!0........
	defb 000h,033h,023h,02fh,032h,025h,000h,010h,010h,010h,010h,010h,010h,000h,000h,000h,000h,000h,000h,033h,030h,025h,025h,024h,000h,010h,010h,010h,003h,004h,005h,000h	; 8f70  .3#/2%.............30%%$........
	defb 03bh,03ch,03dh,03eh,03fh,040h,041h,042h,043h,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03bh,03ch,03dh,03eh,03fh,040h,041h,042h,043h,03bh,03bh,03bh,03bh,03bh,03bh,03bh	; 8f90  ;<=>?@ABC;;;;;;;;<=>?@ABC;;;;;;;
	defb 044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,051h,051h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h,051h,051h	; 8fb0  DEFGHIJKLMNOPQQQDEFGHIJKLMNOPQQQ
	defb 052h,053h,054h,055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,05eh,052h,052h,052h,052h,053h,054h,055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,05eh,052h,052h,052h	; 8fd0  RSTUVWXYZ[\]^RRRRSTUVWXYZ[\]^RRR
	defb 05fh,060h,061h,062h,062h,063h,064h,065h,066h,067h,068h,069h,060h,061h,062h,063h,05fh,060h,061h,062h,062h,063h,064h,065h,066h,067h,068h,069h,060h,061h,062h,063h	; 8ff0  _`abbcdefghi`abc_`abbcdefghi`abc
	defb 06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,06bh,074h,075h,06eh,076h,077h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h,06bh,074h,075h,06eh,076h,077h	; 9010  jklmnopqrsktunvwjklmnopqrsktunvw
	defb 078h,079h,07ah,07bh,07ch,07dh,07eh,07fh,080h,081h,082h,083h,084h,085h,086h,087h,078h,079h,07ah,07bh,07ch,07dh,07eh,07fh,080h,081h,082h,083h,084h,085h,086h,087h	; 9030  xyz{|}~.........xyz{|}~.........

; ----------------------------------------------------------------------
; DATOS cifras_grandes: Los sprites de las cifras de 16 x 32 del reloj
;   0x9050..0x92d0  (640 bytes)
DATA_cifras_grandes:
	defb 000h,01fh,03fh,03fh,07eh,07ch,07ch,07ch,000h,0f8h,0fch,0fch,07eh,03eh,03eh,03eh	; 9050  ..??~|||....~>>>
	defb 07ch,07ch,07ch,07ch,07ch,07ch,07ch,07ch,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh	; 9060  ||||||||>>>>>>>>
	defb 07ch,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 9070  |||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9080  ................
	defb 000h,003h,007h,01fh,01fh,01fh,01fh,01fh,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 9090  ................
	defb 003h,003h,003h,003h,003h,003h,003h,003h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 90a0  ................
	defb 003h,003h,003h,003h,003h,003h,003h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; 90b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 90c0  ................
	defb 000h,01fh,03fh,07fh,07eh,07ch,07ch,000h,000h,0f8h,0fch,0fch,07eh,03eh,03eh,03eh	; 90d0  ..?.~||.....~>>>
	defb 000h,000h,003h,007h,00fh,01fh,03fh,03eh,03eh,07ch,0fch,0f8h,0e0h,080h,000h,000h	; 90e0  ......?>>|......
	defb 07ch,07ch,07ch,07fh,07fh,07fh,07fh,000h,000h,000h,000h,0feh,0feh,0feh,0feh,000h	; 90f0  |||.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9100  ................
	defb 000h,01fh,03fh,07fh,07eh,07ch,07ch,000h,000h,0f8h,0fch,0fch,07eh,03eh,03eh,03eh	; 9110  ..?.~||.....~>>>
	defb 000h,000h,003h,003h,003h,000h,000h,000h,03eh,03ch,0fch,0f8h,0fch,03ch,03eh,03eh	; 9120  ........><...<>>
	defb 000h,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 9130  .||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9140  ................
	defb 000h,000h,001h,001h,003h,003h,007h,007h,000h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9150  ................
	defb 00fh,00fh,01eh,01eh,03ch,03fh,07fh,07fh,0f8h,0f8h,0f8h,0f8h,0f8h,0feh,0feh,0feh	; 9160  ....<?..........
	defb 07fh,07fh,000h,000h,000h,000h,000h,000h,0feh,0feh,0f8h,0f8h,0f8h,0f8h,0f8h,000h	; 9170  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9180  ................
	defb 000h,07fh,07fh,07fh,07fh,07ch,07ch,07ch,000h,0feh,0feh,0feh,0feh,000h,000h,000h	; 9190  .....|||........
	defb 07ch,07fh,07fh,07fh,07fh,000h,000h,000h,000h,0f8h,0fch,0fch,0feh,03eh,03eh,03eh	; 91a0  |............>>>
	defb 000h,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 91b0  .||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 91c0  ................
	defb 000h,01fh,03fh,07fh,07eh,07ch,07ch,07ch,000h,0f8h,0fch,0fch,07eh,03eh,03eh,000h	; 91d0  ..?.~|||....~>>.
	defb 07ch,07ch,07fh,07fh,07fh,07ch,07ch,07ch,000h,000h,0f8h,0fch,0fch,07eh,03eh,03eh	; 91e0  ||...|||.....~>>
	defb 07ch,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 91f0  |||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9200  ................
	defb 000h,07fh,07fh,07fh,07fh,000h,000h,000h,000h,0feh,0feh,0feh,0feh,03eh,03eh,07eh	; 9210  .............>>~
	defb 000h,000h,003h,007h,00fh,01fh,03fh,03eh,07ch,0fch,0f8h,0f0h,0c0h,080h,000h,000h	; 9220  ......?>|.......
	defb 07ch,07ch,07ch,07ch,07ch,07ch,07ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9230  |||||||.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9240  ................
	defb 000h,01fh,03fh,07fh,07eh,07ch,07ch,07ch,000h,0f8h,0fch,0fch,07eh,03eh,03eh,03eh	; 9250  ..?.~|||....~>>>
	defb 07ch,03ch,03fh,01fh,03fh,03ch,07ch,07ch,03eh,03ch,0fch,0f8h,0fch,03ch,03eh,03eh	; 9260  |<?.?<||><...<>>
	defb 07ch,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 9270  |||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9280  ................
	defb 000h,01fh,03fh,07fh,07eh,07ch,07ch,07ch,000h,0f8h,0fch,0fch,07eh,03eh,03eh,03eh	; 9290  ..?.~|||....~>>>
	defb 07ch,07eh,03fh,03fh,01fh,000h,000h,000h,03eh,03eh,0feh,0feh,0feh,03eh,03eh,03eh	; 92a0  |~??....>>...>>>
	defb 000h,07ch,07ch,07eh,03fh,03fh,01fh,000h,03eh,03eh,03eh,07eh,0fch,0fch,0f8h,000h	; 92b0  .||~??..>>>~....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 92c0  ................

; ----------------------------------------------------------------------
; DATOS cifras: Las cifras de 16 x 16: sprites, y tambien el 3, 2, 1
;   0x92d0..0x9410  (320 bytes)
DATA_cifras:
	defb 000h,01fh,03fh,07eh,07ch,07ch,07ch,07ch,000h,0f8h,0fch,07eh,03eh,03eh,03eh,03eh	; 92d0  ..?~||||...~>>>>
	defb 07ch,07ch,07ch,07ch,07eh,03fh,01fh,000h,03eh,03eh,03eh,03eh,07eh,0fch,0f8h,000h	; 92e0  ||||~?..>>>>~...
	defb 000h,003h,01fh,01fh,01fh,01fh,003h,003h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 92f0  ................
	defb 003h,003h,003h,003h,003h,003h,003h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,000h	; 9300  ................
	defb 000h,01fh,07fh,07eh,07ch,000h,000h,003h,000h,0f8h,0fch,07eh,03eh,03eh,07ch,0f8h	; 9310  ...~|......~>>|.
	defb 00fh,01fh,03eh,07ch,07fh,07fh,07fh,000h,0e0h,080h,000h,000h,0feh,0feh,0feh,000h	; 9320  ..>|............
	defb 000h,01fh,07fh,07eh,07ch,000h,000h,003h,000h,0f8h,0fch,07eh,03eh,03eh,07ch,0f8h	; 9330  ...~|......~>>|.
	defb 003h,000h,000h,07ch,07eh,07fh,01fh,000h,0f8h,07ch,03eh,03eh,07eh,0fch,0f8h,000h	; 9340  ...|~....|>>~...
	defb 000h,000h,001h,003h,007h,007h,00fh,01eh,000h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 9350  ................
	defb 03ch,03fh,07fh,07fh,000h,000h,000h,000h,0f8h,0feh,0feh,0feh,0f8h,0f8h,0f8h,000h	; 9360  <?..............
	defb 000h,07fh,07fh,07fh,07ch,07ch,07fh,07fh,000h,0feh,0feh,0feh,000h,000h,0f8h,0fch	; 9370  ....||..........
	defb 07fh,000h,000h,07ch,07eh,03fh,01fh,000h,0feh,03eh,03eh,03eh,07eh,0fch,0f8h,000h	; 9380  ...|~?...>>>~...
	defb 000h,01fh,03fh,07eh,07ch,07ch,07ch,07fh,000h,0f8h,0fch,07eh,03eh,000h,000h,0f8h	; 9390  ..?~|||....~>...
	defb 07fh,07ch,07ch,07ch,07eh,03fh,01fh,000h,0fch,03eh,01eh,01eh,03eh,0fch,0f8h,000h	; 93a0  .|||~?...>..>...
	defb 000h,07fh,07fh,07fh,000h,000h,000h,003h,000h,0feh,0feh,0feh,03eh,07eh,0fch,0f8h	; 93b0  ............>~..
	defb 00fh,01fh,03fh,03eh,07ch,07ch,07ch,000h,0e0h,080h,000h,000h,000h,000h,000h,000h	; 93c0  ..?>|||.........
	defb 000h,01fh,03fh,07eh,07ch,07ch,07ch,03fh,000h,0f8h,0fch,07eh,03eh,03eh,03eh,0fch	; 93d0  ..?~|||?...~>>>.
	defb 03fh,07ch,07ch,07ch,07eh,03fh,01fh,000h,0fch,03eh,03eh,03eh,07eh,0fch,0f8h,000h	; 93e0  ?|||~?...>>>~...
	defb 000h,01fh,03fh,07eh,07ch,07ch,07eh,03fh,000h,0f8h,0fch,07eh,03eh,03eh,03eh,0feh	; 93f0  ..?~||~?...~>>>.
	defb 01fh,000h,000h,07ch,07eh,03fh,01fh,000h,0feh,03eh,03eh,03eh,07eh,0fch,0f8h,000h	; 9400  ...|~?...>>>~...

; ----------------------------------------------------------------------
; DATOS palanca: Los cinco dibujos de la palanca del cambio, de 16 x 24
;   0x9410..0x9500  (240 bytes)
DATA_palanca:
	defb 000h,000h,07fh,0feh,040h,006h,05fh,0feh,050h,00eh,055h,04eh,055h,04eh,050h,00eh	; 9410  ....@._.P.UNUNP.
	defb 051h,08eh,051h,08eh,051h,08eh,051h,08eh,051h,08eh,051h,08eh,052h,04eh,053h,0ceh	; 9420  Q.Q.Q.Q.Q.Q.RNS.
	defb 054h,06eh,054h,0eeh,057h,0eeh,053h,0ceh,05fh,0feh,07fh,0feh,07fh,0feh,000h,000h	; 9430  TnT.W.S._.......
	defb 000h,000h,07fh,0feh,040h,006h,05fh,0feh,050h,00eh,055h,04eh,055h,04eh,050h,00eh	; 9440  ....@._.P.UNUNP.
	defb 051h,08eh,051h,08eh,051h,08eh,052h,04eh,053h,0ceh,054h,06eh,054h,0eeh,057h,0eeh	; 9450  Q.Q.Q.RNS.TnT.W.
	defb 053h,0ceh,054h,0ceh,056h,0ceh,050h,00eh,05fh,0feh,07fh,0feh,07fh,0feh,000h,000h	; 9460  S.T.V.P._.......
	defb 000h,000h,07fh,0feh,040h,006h,05fh,0feh,050h,00eh,055h,04eh,055h,04eh,050h,00eh	; 9470  ....@._.P.UNUNP.
	defb 051h,08eh,053h,0ceh,055h,0eeh,054h,06eh,056h,06eh,057h,0eeh,053h,0ceh,051h,08eh	; 9480  Q.S.U.TnVnW.S.Q.
	defb 050h,00eh,054h,0ceh,056h,0ceh,050h,00eh,05fh,0feh,07fh,0feh,07fh,0feh,000h,000h	; 9490  P.T.V.P._.......
	defb 000h,000h,07fh,0feh,040h,006h,05fh,0feh,050h,00eh,055h,04eh,057h,04eh,053h,0ceh	; 94a0  ....@._.P.UNWNS.
	defb 054h,06eh,054h,0eeh,057h,0eeh,053h,0ceh,052h,04eh,051h,08eh,051h,08eh,051h,08eh	; 94b0  TnT.W.S.RNQ.Q.Q.
	defb 050h,00eh,054h,0ceh,056h,0ceh,050h,00eh,05fh,0feh,07fh,0feh,07fh,0feh,000h,000h	; 94c0  P.T.V.P._.......
	defb 000h,000h,07fh,0feh,040h,006h,05fh,0feh,053h,0ceh,054h,06eh,054h,0eeh,057h,0eeh	; 94d0  ....@._.S.TnT.W.
	defb 053h,0ceh,052h,04eh,051h,08eh,051h,08eh,051h,08eh,051h,08eh,051h,08eh,051h,08eh	; 94e0  S.RNQ.Q.Q.Q.Q.Q.
	defb 050h,00eh,054h,0ceh,056h,0ceh,050h,00eh,05fh,0feh,07fh,0feh,07fh,0feh,000h,000h	; 94f0  P.T.V.P._.......

; ======================================================================
; CODIGO 0x9500..0x9762  (610 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El final  =====
; ----------------------------------------------------------------------
celebra:		; La gente rodea el coche, sale el piloto y CONGRATULATIONS
	ld hl,00000h		;9500   ; el volante, recto
	ld (08f4ch),hl		;9503   ; guarda el volante, con su fraccion
	ld a,0ffh		;9506   ; sin rivales
	ld (0e540h),a		;9508   ; guarda la lista de rivales a la vista, el mas lejano primero
	call llega_la_gente		;950b   ; la gente
	call sale_piloto		;950e   ; el piloto se asoma
	call espera_100		;9511   ; cien cuadros
	call mapa_final		;9514   ; el mapa final
	ret			;9517
espera_100:		; Cien cuadros
	ld b,064h		;9518
espera_b:		; B cuadros
	call espera_cuadro		;951a   ; hasta que llega la interrupcion del VDP
	djnz espera_b		;951d
	ret			;951f
llega_la_gente:		; Hasta que cada uno esta en su sitio
	call prepara_gente		;9520   ; catorce fichas
llega_la_gente_1:
	call imagen_quieta		;9523   ; la pista
	call mueve_gente		;9526   ; y la gente encima
	push af			;9529
	call pinta_mandos		;952a   ; la palanca y el indicador
	pop af			;952d
	jr nc,llega_la_gente_1		;952e   ; falta alguien?
	ret			;9530
imagen_quieta:		; La pista otra vez, para pintar encima
	ei			;9531
	call espera_cuadro		;9532   ; a cuadro justo
	di			;9535
	call calcula_alturas		;9536   ; las alturas
	call calcula_bordes		;9539   ; los bordes
	call vuelca_imagen		;953c   ; vuelca la imagen anterior
	call colores_del_trompo		;953f   ; el recuadro azul se ensancha con el coche
	call pinta_pista		;9542   ; la carretera
	call mueve_montanias		;9545   ; las montanias
	call pinta_montanias		;9548   ; hasta 16 lineas por encima del horizonte
	call pinta_objetos		;954b   ; los rivales y los carteles
	jp pinta_coche		;954e   ; y el coche
prepara_gente:		; Catorce fichas: X, linea, destino, dibujo y lo que espera
	ld ix,0af73h		;9551   ; las fichas
	ld hl,09832h		;9555   ; los datos de salida
	ld b,00eh		;9558   ; catorce personas
prepara_gente_1:
	ld a,(hl)			;955a   ; su X
	ld (ix+000h),a		;955b   ; guarda su X
	inc hl			;955e
	ld a,(hl)			;955f   ; su linea
	ld (ix+001h),a		;9560   ; guarda su linea
	inc hl			;9563
	ld a,(hl)			;9564   ; adonde va
	ld (ix+002h),a		;9565   ; guarda adonde va
	inc hl			;9568
	ld a,(hl)			;9569   ; su dibujo
	ld (ix+003h),a		;956a   ; guarda su dibujo
	inc hl			;956d
	ld a,(hl)			;956e   ; lo que espera
	ld (ix+004h),a		;956f   ; guarda lo que espera
	inc hl			;9572
	ld (ix+005h),0ffh		;9573   ; aun no ha llegado
	ld de,00006h		;9577   ; la ficha siguiente
	add ix,de		;957a
	djnz prepara_gente_1		;957c
	xor a			;957e
	ld (08f25h),a		;957f   ; guarda 0xFF: el coche esta dando vueltas
	ret			;9582
mueve_gente:		; Cada uno dos puntos hacia su sitio
	ld ix,0afc1h		;9583   ; de atras adelante
	ld b,00eh		;9587   ; catorce
mueve_gente_1:
	push bc			;9589   ; aun espera?
	ld a,(ix+004h)		;958a   ; lo que espera
	or a			;958d
	jr nz,mueve_gente_2		;958e
	call da_un_paso		;9590   ; anda
	call pinta_persona		;9593   ; y se pinta
	inc (ix+004h)		;9596   ; lo que espera, uno mas
mueve_gente_2:
	dec (ix+004h)		;9599   ; lo que espera, uno menos
	ld de,0fffah		;959c
	add ix,de		;959f
	pop bc			;95a1
	djnz mueve_gente_1		;95a2   ; han llegado todos?
	ld b,00eh		;95a4
	xor a			;95a6
	ld ix,0af73h		;95a7   ; los que salen a celebrarlo
	ld de,00006h		;95ab
mueve_gente_3:
	or (ix+005h)		;95ae   ; 0xFF mientras anda
	add ix,de		;95b1
	djnz mueve_gente_3		;95b3
	or a			;95b5
	ret nz			;95b6
	scf			;95b7   ; si: acarreo
	ret			;95b8
da_un_paso:		; Hacia su destino
	ld a,(ix+000h)		;95b9   ; su X
	sub (ix+002h)		;95bc   ; adonde va
	jr nz,da_un_paso_1		;95bf
	ld (ix+005h),a		;95c1   ; ya ha llegado
	ret			;95c4
da_un_paso_1:
	jr nc,da_un_paso_2		;95c5
	inc (ix+000h)		;95c7   ; su X, uno mas
	inc (ix+000h)		;95ca   ; su X, uno mas
	ret			;95cd
da_un_paso_2:
	dec (ix+000h)		;95ce   ; su X, uno menos
	dec (ix+000h)		;95d1   ; su X, uno menos
	ret			;95d4
pinta_persona:		; 48 lineas por 4 bytes; los de la derecha, al reves
	xor a			;95d5
	ld (09881h),a		;95d6   ; guarda si va al reves
	ld a,(ix+003h)		;95d9   ; su dibujo
	cp 008h		;95dc
	jr c,pinta_persona_1		;95de
	ld a,(ix+000h)		;95e0   ; su X
	and 006h		;95e3   ; la postura depende de por donde va
	rra			;95e5
	sub 003h		;95e6
	neg		;95e8
	ld c,a			;95ea
	ld a,0ffh		;95eb
	ld (09881h),a		;95ed   ; guarda si va al reves
	ld a,(ix+003h)		;95f0   ; su dibujo
	sub 008h		;95f3
	add a,c			;95f5
	jr pinta_persona_2		;95f6
pinta_persona_1:
	ld a,(ix+000h)		;95f8   ; su X
	and 006h		;95fb
	rra			;95fd
	add a,(ix+003h)		;95fe   ; su dibujo
pinta_persona_2:
	ld h,a			;9601   ; por 384
	ld l,000h		;9602
	ld e,l			;9604
	ld d,h			;9605
	srl h		;9606
	rr l		;9608
	add hl,de			;960a
	ld de,09883h		;960b   ; ocho dibujos de 48 lineas por 4 bytes
	add hl,de			;960e
	push hl			;960f
	ld a,(ix+000h)		;9610   ; su X
	and 0f8h		;9613
	rrca			;9615
	rrca			;9616
	rrca			;9617
	ld e,a			;9618
	ld a,(ix+001h)		;9619   ; su linea
	and 00fh		;961c
	add a,0f0h		;961e
	ld d,a			;9620
	ld a,(ix+001h)		;9621   ; su linea
	add a,020h		;9624
	and 070h		;9626
	add a,a			;9628
	add a,e			;9629
	ld e,a			;962a
	ld b,030h		;962b
	pop hl			;962d
	ld a,(09881h)		;962e   ; si va al reves
	or a			;9631   ; 48 lineas
	jr nz,pinta_persona_3		;9632
	call pinta_4		;9634   ; de 4
	exx			;9637   ; los otros registros
	ret			;9638
pinta_persona_3:
	call pinta_4_al_reves		;9639   ; de 4 bytes
	exx			;963c   ; los otros registros
	ret			;963d
pinta_4_al_reves:		; De 4 bytes, mirando al otro lado
	defb 0fdh,068h	;ld iyl,b		;963e   ; 48 lineas
	ld (0967fh),sp		;9640
	ld bc,00003h		;9644
	ex de,hl			;9647   ; el ultimo byte de la linea
	add hl,bc			;9648
	ex de,hl			;9649
	ld sp,hl			;964a   ; la pila lee los puntos
	ld h,0e6h		;964b   ; la tabla que da la vuelta a los bits
pinta_4_al_reves_1:
	pop bc			;964d   ; C la mascara y B el dibujo
	ld a,(de)			;964e   ; lo que ya hay
	ld l,c			;964f   ; la mascara...
	and (hl)			;9650   ; ...al reves
	ld l,b			;9651   ; el dibujo...
	or (hl)			;9652   ; ...al reves
	ld (de),a			;9653
	dec e			;9654
	pop bc			;9655   ; C la mascara y B el dibujo
	ld a,(de)			;9656   ; lo que ya hay
	ld l,c			;9657   ; la mascara...
	and (hl)			;9658   ; ...al reves
	ld l,b			;9659   ; el dibujo...
	or (hl)			;965a   ; ...al reves
	ld (de),a			;965b
	dec e			;965c
	pop bc			;965d   ; C la mascara y B el dibujo
	ld a,(de)			;965e   ; lo que ya hay
	ld l,c			;965f   ; la mascara...
	and (hl)			;9660   ; ...al reves
	ld l,b			;9661   ; el dibujo...
	or (hl)			;9662   ; ...al reves
	ld (de),a			;9663
	dec e			;9664
	pop bc			;9665   ; C la mascara y B el dibujo
	ld a,(de)			;9666   ; lo que ya hay
	ld l,c			;9667   ; la mascara...
	and (hl)			;9668   ; ...al reves
	ld l,b			;9669   ; el dibujo...
	or (hl)			;966a   ; ...al reves
	ld (de),a			;966b
	ld a,e			;966c
	add a,003h		;966d
	ld e,a			;966f
	inc d			;9670   ; la linea de debajo
	jp nz,pinta_4_al_reves_2		;9671
	add a,020h		;9674   ; tras 16 lineas, el byte bajo pasa a las 16 siguientes
	ld e,a			;9676
	ld d,0f0h		;9677
pinta_4_al_reves_2:
	defb 0fdh,02dh	;dec iyl		;9679
	jp nz,pinta_4_al_reves_1		;967b
	ld sp,00000h		;967e
	exx			;9681   ; los otros registros
	ret			;9682
sale_piloto:		; Diez pasos
	xor a			;9683
	ld (09882h),a		;9684
	ld b,00ah		;9687
sale_piloto_1:
	push bc			;9689
	call espera_cuadro		;968a   ; cuadro a cuadro
	call imagen_quieta		;968d   ; la pista otra vez
	call mueve_gente		;9690   ; la gente, ya quieta
	call pinta_mandos		;9693   ; la palanca
	call pinta_piloto		;9696   ; y el piloto
	pop bc			;9699
	djnz sale_piloto_1		;969a
	ret			;969c
pinta_piloto:		; De los cuatro dibujos, el que toque
	ld a,(09882h)		;969d
	cp 003h		;96a0   ; cuatro dibujos
	ld a,003h		;96a2   ; el ultimo se repite
	jr nc,pinta_piloto_1		;96a4
	ld a,(09882h)		;96a6
pinta_piloto_1:
	add a,a			;96a9
	add a,083h		;96aa   ; su direccion, por la tabla de 0xA483
	ld l,a			;96ac
	adc a,0a4h		;96ad
	sub l			;96af
	ld h,a			;96b0
	ld a,(hl)			;96b1
	inc hl			;96b2
	ld h,(hl)			;96b3
	ld l,a			;96b4
	ld de,0f88eh		;96b5   ; su sitio: linea 40 de la pista, columna 14
	ld b,014h		;96b8   ; 20 lineas
	call pinta_4		;96ba   ; cuatro bytes de ancho
	exx			;96bd   ; los otros registros
	ld hl,09882h		;96be   ; el siguiente, la proxima vez
	inc (hl)			;96c1
	ret			;96c2
mapa_final:		; La pantalla de CONGRATULATIONS, con los tiempos y los puntos
	call pon_pantalla		;96c3   ; SCREEN 2
	call apaga		;96c6   ; pantalla apagada
	call borra_pantalla		;96c9   ; puntos y colores
	ld a,017h		;96cc   ; negro sobre cian
	ld (03ba6h),a		;96ce   ; guarda el color de las letras
	exx			;96d1   ; los otros registros
	ld b,000h		;96d2
	ld hl,0a70bh		;96d4   ; la imagen, comprimida
	exx			;96d7   ; los otros registros
	ld hl,00000h		;96d8
	call a_vram		;96db   ; 32 columnas
	ld b,020h		;96de
mapa_final_1:
	push bc			;96e0   ; la columna
	push hl			;96e1
	ld b,0c0h		;96e2   ; 192 lineas
mapa_final_2:
	call a_vram		;96e4   ; el sitio en la VRAM
	call byte_del_mapa_final		;96e7   ; un byte de la imagen
	out (098h),a		;96ea   ; a la VRAM
	call linea_de_abajo		;96ec   ; la linea de debajo
	djnz mapa_final_2		;96ef
	pop hl			;96f1
	pop bc			;96f2
	ld a,l			;96f3
	add a,008h		;96f4
	ld l,a			;96f6
	djnz mapa_final_1		;96f7
	ld hl,02000h		;96f9
	ld bc,00300h		;96fc   ; los colores
mapa_final_3:
	call a_vram		;96ff   ; prepara el VDP para escribir en HL
	call byte_del_mapa_final		;9702   ; como 0x0324
	call color_del_spectrum		;9705   ; pasa el atributo de un Spectrum a un color del MSX
	call ocho_iguales		;9708   ; ocho veces A a la VRAM
	ld a,l			;970b
	add a,008h		;970c
	ld l,a			;970e
	adc a,h			;970f
	sub l			;9710
	ld h,a			;9711
	dec bc			;9712
	ld a,b			;9713
	or c			;9714
	jr nz,mapa_final_3		;9715
	call mira_mejor_tiempo		;9717   ; si el tiempo total es menor
	call pinta_tiempos		;971a   ; el mejor tiempo y el de ahora
	call suma_el_tiempo		;971d   ; 10
	call vuelca_sprites		;9720   ; la tabla de sprites
	call enciende		;9723   ; pantalla encendida
	call felicita		;9726   ; CONGRATULATIONS
	jp espera_100		;9729   ; cien cuadros
suma_el_tiempo:		; 10.000 puntos por segundo que haya sobrado, aunque el cartel dice * 1000
	ld hl,08010h		;972c
	ld a,(08f31h)		;972f   ; los segundos
	call dos_cifras_sprite		;9732   ; dos cifras de 16 x 32
	ld hl,08838h		;9735
	ld a,(08f32h)		;9738   ; las decimas
	call cifra_alta_sprite		;973b   ; la mitad alta de A
	ld hl,01230h		;973e
	ld (03b75h),hl		;9741   ; guarda donde se escribe: X, o el byte bajo
	ld a,03eh		;9744   ; un punto
	call letra		;9746   ; una letra de 8 x 8 con su color
	ld hl,09771h		;9749   ; * 1000
	call escribe_en		;974c   ; un texto con su X y su Y delante
	ld a,(08f32h)		;974f   ; cada decima son mil puntos
	and 0f0h		;9752
	ld hl,0e8f2h		;9754
	add a,(hl)			;9757
	daa			;9758   ; en BCD
	ld (hl),a			;9759
	inc hl			;975a
	ld a,(08f31h)		;975b   ; y cada segundo, diez mil
	add a,(hl)			;975e   ; aqui se pierde lo que se lleva la suma de antes
	daa			;975f   ; en BCD
	ld (hl),a			;9760
	ret			;9761

; ----------------------------------------------------------------------
; DATOS escribe_suelto: Codigo que nadie llama: otra copia de la rutina que
;   escribe textos
;   0x9762..0x9771  (15 bytes)
DATA_escribe_suelto:
	defb 0cdh,027h,098h,07eh,0e6h,07fh,0cdh,067h,03bh,0cbh,07eh,023h,028h,0f5h,0c9h	; 9762  .'.~...g;.~#(..

; ----------------------------------------------------------------------
; DATOS por_mil: * 1000
;   0x9771..0x9779  (8 bytes)
DATA_por_mil:
	defb 048h,012h,02ah,020h,031h,030h,030h,0b0h	; 9771  H.* 100.

; ======================================================================
; CODIGO 0x9779..0x9816  (157 bytes)
; ======================================================================


mira_mejor_tiempo:		; Si el tiempo total es menor, es el nuevo
	ld hl,08f40h		;9779   ; el tiempo total de la carrera
	ld de,0403bh		;977c   ; el mejor tiempo de carrera
	push hl			;977f
	push de			;9780
	ld b,003h		;9781
	or a			;9783
mira_mejor_tiempo_1:
	ld a,(de)			;9784   ; los tres bytes, del bajo al alto
	sbc a,(hl)			;9785
	inc de			;9786
	inc hl			;9787
	djnz mira_mejor_tiempo_1		;9788
	pop de			;978a
	pop hl			;978b
	ret c			;978c   ; el de antes es menor: se queda
	ld bc,00003h		;978d   ; si no, este es el nuevo
	ldir		;9790   ; lo copia
	ret			;9792
pinta_tiempos:		; El mejor tiempo y el de ahora
	ld ix,01f72h		;9793   ; los sprites
	ld c,001h		;9797   ; negros
	ld hl,00540h		;9799   ; el punto de las decimas
	ld (03b75h),hl		;979c   ; guarda donde se escribe: X, o el byte bajo
	ld a,03eh		;979f
	call letra		;97a1   ; una letra de 8 x 8 con su color
	ld de,0403bh		;97a4   ; el mejor
	ld hl,02010h		;97a7   ; sus cifras
	call pinta_un_tiempo		;97aa   ; con sprites
	ld hl,00b40h		;97ad   ; el otro punto
	ld (03b75h),hl		;97b0   ; guarda donde se escribe: X, o el byte bajo
	ld a,03eh		;97b3
	call letra		;97b5   ; una letra de 8 x 8 con su color
	ld hl,05010h		;97b8
	ld de,08f40h		;97bb   ; el tiempo de esta carrera
pinta_un_tiempo:		; Con sprites
	inc de			;97be   ; de las centenas a las decimas
	inc de			;97bf
	ld a,(de)			;97c0
	push de			;97c1
	call cifra_baja_sprite		;97c2   ; las centenas
	pop de			;97c5
	dec de			;97c6
	ld a,(de)			;97c7
	push de			;97c8
	call cifra_alta_sprite		;97c9   ; las decenas
	pop de			;97cc
	ld a,(de)			;97cd
	push de			;97ce
	call cifra_baja_sprite		;97cf   ; las unidades
	ld a,l			;97d2
	add a,008h		;97d3   ; hueco para el punto
	ld l,a			;97d5
	pop de			;97d6
	dec de			;97d7
	ld a,(de)			;97d8
	call cifra_alta_sprite		;97d9   ; y las decimas
	call vuelca_sprites		;97dc   ; la tabla de sprites
	ret			;97df
byte_del_mapa_final:		; Como 0x0324, con 0x32 de marca
	exx			;97e0   ; el puntero y la cuenta, en los otros registros
	ld a,b			;97e1   ; queda algo por repetir?
	or a			;97e2
	jr nz,byte_del_mapa_final_1		;97e3
	ld a,(hl)			;97e5
	inc hl			;97e6
	cp 032h		;97e7   ; no es la marca
	jr nz,byte_del_mapa_final_2		;97e9
	ld e,(hl)			;97eb   ; el que se repite
	inc hl			;97ec
	ld b,(hl)			;97ed   ; cuantas veces
	inc hl			;97ee
byte_del_mapa_final_1:
	ld a,e			;97ef
	dec b			;97f0
byte_del_mapa_final_2:
	exx			;97f1   ; los otros registros
	ret			;97f2
felicita:		; CONGRATULATIONS, letra a letra
	call esperas_crecientes		;97f3   ; 253 bytes en 0xFE00
felicita_1:
	call paso_del_felicita		;97f6   ; cinco cuadros
	ld a,(ix-001h)		;97f9   ; la espera de la ultima letra
	or a			;97fc
	jr nz,felicita_1		;97fd
	call paso_del_felicita		;97ff   ; cinco cuadros
	ld b,080h		;9802
	jp espera_b		;9804   ; B cuadros
paso_del_felicita:		; Cinco cuadros, y otro paso
	ld b,005h		;9807
	call espera_b		;9809   ; B cuadros
	ld ix,0fe00h		;980c
	ld hl,09816h		;9810   ; CONGRATULATIONS
	jp rotulo_que_sale		;9813   ; un paso del rotulo en el que cada letra gira hasta quedarse

; ----------------------------------------------------------------------
; DATOS felicidades: CONGRATULATIONS, en letras grandes
;   0x9816..0x9824  (14 bytes)
DATA_felicidades:
	defb 010h,016h,001h,00ah,009h,005h,00ch,000h,00eh,00fh,008h,000h,00eh,007h	; 9816  ..............

; ----------------------------------------------------------------------
; DATOS trozo_de_codigo_1: Restos de otra copia de pon_xy
;   0x9824..0x9832  (14 bytes)
DATA_trozo_de_codigo_1:
	defb 00ah,009h,08dh,07eh,032h,075h,03bh,023h,07eh,032h,076h,03bh,023h,0c9h	; 9824  ...~2u;#~2v;#.

; ----------------------------------------------------------------------
; DATOS gente: Los catorce: X de salida, linea, X de llegada, dibujo y espera
;   0x9832..0x9878  (70 bytes)
DATA_gente:
	defb 000h,030h,058h,000h,001h	; 9832
	defb 0e0h,030h,0a0h,008h,002h	; 9837
	defb 000h,030h,040h,004h,018h	; 983c
	defb 0e0h,030h,0b8h,00ch,018h	; 9841
	defb 000h,030h,028h,000h,02ch	; 9846
	defb 0e0h,030h,0d0h,008h,02ch	; 984b
	defb 000h,020h,04ch,000h,010h	; 9850
	defb 0e0h,020h,0ach,008h,014h	; 9855
	defb 000h,020h,034h,000h,02eh	; 985a
	defb 0e0h,020h,0c4h,008h,032h	; 985f
	defb 000h,010h,028h,000h,02ch	; 9864
	defb 0e0h,010h,0d0h,008h,02ch	; 9869
	defb 000h,010h,010h,000h,044h	; 986e
	defb 0e0h,010h,0e8h,008h,048h	; 9873

; ----------------------------------------------------------------------
; DATOS trozo_de_codigo_2: Restos del final de una interrupcion
;   0x9878..0x9881  (9 bytes)
DATA_trozo_de_codigo_2:
	defb 0f5h,0c5h,0d5h,0d1h,0c1h,0f1h,0fbh,0edh,04dh	; 9878  ........M

; ----------------------------------------------------------------------
; DATOS dos_variables: Si va al reves, y por que dibujo va el piloto
;   0x9881..0x9883  (2 bytes)
DATA_dos_variables:
	defb 000h,000h	; 9881

; ----------------------------------------------------------------------
; DATOS personas: Ocho dibujos de 48 lineas por 4 bytes: cuatro pasos de dos
;   personas
;   0x9883..0xa483  (3072 bytes)
DATA_personas:
	defb 0ffh,000h,0f1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ceh,00eh,0ffh,000h,0ffh,000h	; 9883  ................
	defb 0ffh,000h,0b1h,031h,07fh,000h,0ffh,000h,0ffh,000h,046h,046h,0bfh,080h,0ffh,000h	; 9893  ...1......FF....
	defb 0ffh,000h,045h,045h,07fh,000h,0ffh,000h,0feh,000h,08ah,08ah,0bfh,080h,0ffh,000h	; 98a3  ..EE............
	defb 0feh,000h,082h,082h,0bfh,080h,0ffh,000h,0feh,000h,084h,084h,0bfh,080h,0ffh,000h	; 98b3  ................
	defb 0fdh,001h,00bh,00bh,07fh,000h,0ffh,000h,0fah,002h,032h,032h,0ffh,000h,0ffh,000h	; 98c3  ..........22....
	defb 0e3h,003h,0e5h,0e4h,0ffh,000h,0ffh,000h,0dch,01ch,005h,004h,0ffh,000h,0ffh,000h	; 98d3  ................
	defb 0a0h,020h,002h,002h,0ffh,000h,0ffh,000h,043h,043h,0e1h,0e1h,07fh,000h,0ffh,000h	; 98e3  . ......CC......
	defb 067h,067h,0f0h,0f0h,0a7h,080h,0ffh,000h,0b5h,035h,0e0h,0e0h,09bh,098h,0ffh,000h	; 98f3  gg.......5......
	defb 0b5h,035h,081h,081h,025h,024h,0ffh,000h,0dbh,01bh,087h,087h,0c5h,0c4h,0ffh,000h	; 9903  .5..%$..........
	defb 0dbh,01bh,0c6h,0c6h,01bh,018h,0ffh,000h,0e9h,009h,067h,067h,0e7h,0e0h,0ffh,000h	; 9913  ..........gg....
	defb 0e9h,009h,067h,067h,01fh,000h,0ffh,000h,0f6h,006h,064h,064h,0ffh,000h,0ffh,000h	; 9923  ..gg......dd....
	defb 0f8h,000h,0fdh,0fch,0ffh,000h,0ffh,000h,0feh,000h,0c2h,0c2h,0ffh,000h,0ffh,000h	; 9933  ................
	defb 0fdh,001h,0c1h,0c1h,07fh,000h,0ffh,000h,0fdh,001h,0c0h,0c0h,0bfh,080h,0ffh,000h	; 9943  ................
	defb 0fdh,001h,0c0h,0c0h,05fh,040h,0ffh,000h,0fdh,001h,0e0h,0e0h,02fh,020h,0ffh,000h	; 9953  ...._@....../ ..
	defb 0fdh,001h,0f9h,0f9h,017h,010h,0ffh,000h,0fbh,003h,083h,083h,017h,010h,0ffh,000h	; 9963  ................
	defb 0fbh,003h,006h,006h,017h,010h,0ffh,000h,0fah,002h,00ch,00ch,02bh,028h,0ffh,000h	; 9973  ............+(..
	defb 0f4h,004h,00ch,00ch,005h,004h,0ffh,000h,0ech,00ch,01fh,01fh,08eh,08eh,0ffh,000h	; 9983  ................
	defb 0d6h,016h,026h,026h,071h,070h,0ffh,000h,0bch,03ch,049h,048h,08fh,000h,0ffh,000h	; 9993  ..&&qp...<IH....
	defb 0adh,02dh,0f7h,0f0h,0ffh,000h,0ffh,000h,0dbh,01bh,077h,070h,0ffh,000h,0ffh,000h	; 99a3  .-........wp....
	defb 0d2h,012h,0bbh,0b8h,0ffh,000h,0ffh,000h,0d2h,012h,0bdh,0bch,0ffh,000h,0ffh,000h	; 99b3  ................
	defb 0d5h,014h,05dh,01ch,0ffh,000h,0ffh,000h,0d5h,014h,0e3h,000h,0ffh,000h,0ffh,000h	; 99c3  ..].............
	defb 0d5h,014h,0ffh,000h,0ffh,000h,0ffh,000h,0abh,028h,0ffh,000h,0ffh,000h,0ffh,000h	; 99d3  .........(......
	defb 07ch,07ch,0ffh,000h,0ffh,000h,0ffh,000h,05fh,05fh,07fh,000h,0ffh,000h,0ffh,000h	; 99e3  ||......__......
	defb 04fh,04fh,0bfh,080h,0ffh,000h,0ffh,000h,0b0h,000h,07fh,000h,0ffh,000h,0ffh,000h	; 99f3  OO..............
	defb 0ffh,000h,0fch,000h,07fh,000h,0ffh,000h,0ffh,000h,0f3h,003h,0bfh,080h,0ffh,000h	; 9a03  ................
	defb 0ffh,000h,0ech,00ch,05fh,040h,0ffh,000h,0ffh,000h,0d1h,011h,0afh,0a0h,0ffh,000h	; 9a13  ...._@..........
	defb 0ffh,000h,0d1h,011h,05fh,040h,0ffh,000h,0ffh,000h,0a2h,022h,0afh,0a0h,0ffh,000h	; 9a23  ...._@....."....
	defb 0ffh,000h,0a0h,020h,0afh,0a0h,0ffh,000h,0ffh,000h,0a1h,021h,02fh,020h,0ffh,000h	; 9a33  ... .......!/ ..
	defb 0ffh,000h,042h,042h,0dfh,0c0h,0ffh,000h,0feh,000h,084h,084h,0bfh,080h,0ffh,000h	; 9a43  ..BB............
	defb 0feh,000h,0a9h,0a9h,07fh,000h,0ffh,000h,0fdh,001h,039h,039h,07fh,000h,0ffh,000h	; 9a53  ..........99....
	defb 0fdh,001h,020h,020h,0bfh,080h,0ffh,000h,0feh,000h,0c0h,0c0h,05fh,040h,0ffh,000h	; 9a63  ..  ........_@..
	defb 0ffh,000h,040h,040h,02fh,020h,0ffh,000h,0feh,000h,0c4h,0c4h,02fh,020h,0ffh,000h	; 9a73  ..@@/ ....../ ..
	defb 0feh,000h,09ch,09ch,0dfh,0c0h,0ffh,000h,0fdh,001h,039h,039h,0bfh,080h,0ffh,000h	; 9a83  ..........99....
	defb 0fdh,001h,031h,031h,0bfh,080h,0ffh,000h,0fdh,001h,091h,091h,05fh,040h,0ffh,000h	; 9a93  ..11........_@..
	defb 0feh,000h,0d1h,0d1h,02fh,020h,0ffh,000h,0ffh,000h,069h,069h,02fh,020h,0ffh,000h	; 9aa3  ..../ ....ii/ ..
	defb 0ffh,000h,0b5h,035h,0dfh,0c0h,0ffh,000h,0ffh,000h,0bbh,03bh,03fh,000h,0ffh,000h	; 9ab3  ...5.......;?...
	defb 0ffh,000h,0b9h,039h,07fh,000h,0ffh,000h,0ffh,000h,0b9h,039h,07fh,000h,0ffh,000h	; 9ac3  ...9.......9....
	defb 0ffh,000h,0beh,03eh,0bfh,080h,0ffh,000h,0ffh,000h,0d8h,018h,0bfh,080h,0ffh,000h	; 9ad3  ...>............
	defb 0fdh,000h,0d8h,018h,0bfh,080h,0ffh,000h,0fah,002h,0d8h,018h,05fh,040h,0ffh,000h	; 9ae3  ............_@..
	defb 0fbh,003h,02ch,02ch,02fh,020h,0ffh,000h,0fbh,003h,0c4h,0c4h,02fh,020h,0ffh,000h	; 9af3  ..,,/ ....../ ..
	defb 0fdh,001h,006h,006h,017h,010h,0ffh,000h,0feh,000h,0f2h,0f2h,057h,050h,0ffh,000h	; 9b03  ............WP..
	defb 0ffh,000h,068h,068h,057h,050h,0ffh,000h,0ffh,000h,094h,014h,0c8h,0c8h,0ffh,000h	; 9b13  ..hhWP..........
	defb 0ffh,000h,07ch,07ch,0cbh,0cbh,07fh,000h,0feh,000h,0f1h,0f1h,086h,086h,0ffh,000h	; 9b23  ..||............
	defb 0feh,000h,0e3h,0e3h,08dh,08ch,0ffh,000h,0feh,000h,0d2h,0d2h,073h,070h,0ffh,000h	; 9b33  ............sp..
	defb 0feh,000h,09dh,09ch,08fh,000h,0ffh,000h,0ffh,000h,025h,024h,0ffh,000h,0ffh,000h	; 9b43  ..........%$....
	defb 0ffh,000h,0a5h,024h,0ffh,000h,0ffh,000h,0ffh,000h,0abh,028h,0ffh,000h,0ffh,000h	; 9b53  ...$.......(....
	defb 0ffh,000h,07ch,07ch,0ffh,000h,0ffh,000h,0ffh,000h,05fh,05fh,07fh,000h,0ffh,000h	; 9b63  ..||......__....
	defb 0ffh,000h,04fh,04fh,0bfh,080h,0ffh,000h,0ffh,000h,080h,000h,07fh,000h,0ffh,000h	; 9b73  ..OO............
	defb 0ffh,000h,0ffh,000h,01fh,000h,0ffh,000h,0ffh,000h,0fch,000h,0efh,0e0h,0ffh,000h	; 9b83  ................
	defb 0ffh,000h,0fbh,003h,017h,010h,0ffh,000h,0ffh,000h,0f4h,004h,06bh,068h,0ffh,000h	; 9b93  ............kh..
	defb 0ffh,000h,0f4h,004h,057h,050h,0ffh,000h,0ffh,000h,0e8h,008h,0abh,0a8h,0ffh,000h	; 9ba3  ....WP..........
	defb 0ffh,000h,0e8h,008h,02bh,028h,0ffh,000h,0ffh,000h,0e8h,008h,04bh,048h,0ffh,000h	; 9bb3  ....+(......KH..
	defb 0ffh,000h,0d0h,010h,0b7h,0b0h,0ffh,000h,0ffh,000h,0a1h,021h,02fh,020h,0ffh,000h	; 9bc3  ...........!/ ..
	defb 0feh,000h,022h,022h,05fh,040h,0ffh,000h,0fdh,001h,0c6h,0c6h,05fh,040h,0ffh,000h	; 9bd3  ..""_@......_@..
	defb 0fah,002h,04ch,04ch,02fh,020h,0ffh,000h,0f6h,006h,03ch,03ch,017h,010h,0ffh,000h	; 9be3  ..LL/ ....<<....
	defb 0f6h,006h,07ch,07ch,04ah,048h,07fh,000h,0fah,002h,05eh,05eh,049h,049h,0bfh,080h	; 9bf3  ..||JH....^^II..
	defb 0fbh,003h,05eh,05eh,036h,036h,05fh,040h,0fdh,001h,0aeh,0aeh,03ch,03ch,05fh,040h	; 9c03  ..^^66_@....<<_@
	defb 0fdh,001h,0aeh,0aeh,001h,001h,0bfh,080h,0feh,000h,095h,095h,09eh,09eh,07fh,000h	; 9c13  ................
	defb 0feh,000h,094h,094h,0f1h,0f0h,0ffh,000h,0ffh,000h,06ch,06ch,04fh,040h,0ffh,000h	; 9c23  ..........llO@..
	defb 0ffh,000h,08fh,00fh,0dfh,0c0h,0ffh,000h,0ffh,000h,0dch,01ch,06fh,060h,0ffh,000h	; 9c33  ............o`..
	defb 0ffh,000h,0d8h,018h,057h,050h,0ffh,000h,0ffh,000h,0d8h,018h,04bh,048h,0ffh,000h	; 9c43  ....WP......KH..
	defb 0ffh,000h,0d8h,018h,085h,084h,0ffh,000h,0ffh,000h,0d8h,018h,082h,082h,0ffh,000h	; 9c53  ................
	defb 0ffh,000h,0d8h,018h,0c1h,0c1h,07fh,000h,0ffh,000h,0b0h,030h,0e1h,0e1h,07dh,000h	; 9c63  ...........0..}.
	defb 0ffh,000h,0a1h,021h,0c0h,0c0h,09ah,082h,0ffh,000h,0a3h,023h,086h,086h,066h,066h	; 9c73  ...!.......#..ff
	defb 0ffh,000h,040h,040h,06ch,06ch,01eh,01eh,0f6h,000h,081h,081h,09ch,09ch,005h,004h	; 9c83  ..@@ll..........
	defb 0e9h,009h,002h,002h,064h,064h,01bh,018h,0f6h,006h,074h,074h,09bh,083h,0e7h,0e0h	; 9c93  ....dd....tt....
	defb 0fbh,003h,09dh,09dh,07ch,000h,01fh,000h,0fch,000h,09bh,09bh,07fh,000h,0ffh,000h	; 9ca3  ....|...........
	defb 0fdh,001h,02bh,02bh,0bfh,080h,0ffh,000h,0fdh,001h,023h,023h,0dfh,0c0h,0ffh,000h	; 9cb3  ..++......##....
	defb 0fdh,001h,05dh,041h,0dfh,0c0h,0ffh,000h,0fdh,001h,05eh,040h,03fh,000h,0ffh,000h	; 9cc3  ..]A......^@?...
	defb 0fdh,001h,05fh,040h,0ffh,000h,0ffh,000h,0fah,002h,0bfh,080h,0ffh,000h,0ffh,000h	; 9cd3  .._@............
	defb 0f7h,007h,04fh,040h,0ffh,000h,0ffh,000h,0f5h,005h,0f7h,0f0h,0ffh,000h,0ffh,000h	; 9ce3  ..O@............
	defb 0f4h,004h,0fbh,0f8h,0ffh,000h,0ffh,000h,0f8h,000h,007h,000h,0ffh,000h,0ffh,000h	; 9cf3  ................
	defb 0ffh,000h,0ffh,000h,0c7h,000h,0ffh,000h,0ffh,000h,0ffh,000h,03bh,038h,0ffh,000h	; 9d03  ............;8..
	defb 0ffh,000h,0feh,000h,0c5h,0c4h,0ffh,000h,0ffh,000h,0fdh,001h,01ah,01ah,0ffh,000h	; 9d13  ................
	defb 0ffh,000h,0fdh,001h,015h,014h,0ffh,000h,0ffh,000h,0fah,002h,02ah,02ah,0ffh,000h	; 9d23  ............**..
	defb 0ffh,000h,0fah,002h,00ah,00ah,0ffh,000h,0ffh,000h,0fah,002h,012h,012h,0ffh,000h	; 9d33  ................
	defb 0ffh,000h,0f4h,004h,02dh,02ch,0ffh,000h,0ffh,000h,0e8h,008h,04bh,048h,0ffh,000h	; 9d43  ....-,......KH..
	defb 0ffh,000h,0eah,00ah,097h,090h,0ffh,000h,0ffh,000h,0d1h,011h,097h,090h,0ffh,000h	; 9d53  ................
	defb 0ffh,000h,0d1h,011h,00bh,008h,0ffh,000h,0ffh,000h,0eeh,00eh,005h,004h,0ffh,000h	; 9d63  ................
	defb 0ffh,000h,0f4h,004h,002h,002h,0ffh,000h,0ffh,000h,0ech,00ch,082h,082h,0ffh,000h	; 9d73  ................
	defb 0ffh,000h,0ech,00ch,0cdh,0cch,0ffh,000h,0ffh,000h,0d9h,019h,08dh,08ch,0ffh,000h	; 9d83  ................
	defb 0ffh,000h,0d2h,012h,00bh,008h,0ffh,000h,0ffh,000h,0d7h,017h,0cdh,0cch,0ffh,000h	; 9d93  ................
	defb 0ffh,000h,0d0h,010h,032h,032h,0ffh,000h,0ffh,000h,0efh,00fh,002h,002h,0ffh,000h	; 9da3  ....22..........
	defb 0ffh,000h,0f7h,007h,0fdh,0fch,0ffh,000h,0ffh,000h,0fbh,003h,0d3h,0d0h,0ffh,000h	; 9db3  ................
	defb 0ffh,000h,0fbh,003h,097h,090h,0ffh,000h,0ffh,000h,0fbh,003h,017h,010h,0ffh,000h	; 9dc3  ................
	defb 0ffh,000h,0fbh,003h,00bh,008h,0ffh,000h,0ffh,000h,0fdh,001h,08bh,088h,0ffh,000h	; 9dd3  ................
	defb 0ffh,000h,0fdh,001h,085h,084h,0ffh,000h,0ffh,000h,0fbh,003h,0c5h,0c4h,0ffh,000h	; 9de3  ................
	defb 0ffh,000h,0dbh,003h,0c2h,0c2h,0ffh,000h,0ffh,000h,0aah,022h,0c2h,0c2h,0ffh,000h	; 9df3  ..........."....
	defb 0ffh,000h,0b4h,034h,062h,062h,0ffh,000h,0ffh,000h,0bbh,03bh,031h,031h,07fh,000h	; 9e03  ...4bb.....;11..
	defb 0ffh,000h,0d7h,017h,0cdh,0cdh,06fh,000h,0ffh,000h,0e9h,009h,002h,002h,097h,090h	; 9e13  ......o.........
	defb 0ffh,000h,0f7h,007h,0fdh,0fdh,06fh,060h,0ffh,000h,0efh,00fh,010h,010h,0dfh,0c0h	; 9e23  ......o`........
	defb 0ffh,000h,0edh,00dh,02fh,020h,03fh,000h,0ffh,000h,0edh,00dh,02fh,020h,0ffh,000h	; 9e33  ..../ ?...../ ..
	defb 0ffh,000h,0eah,00ah,05fh,040h,0ffh,000h,0ffh,000h,0f2h,002h,05fh,040h,0ffh,000h	; 9e43  ...._@......_@..
	defb 0ffh,000h,0fah,002h,05fh,040h,0ffh,000h,0ffh,000h,0fah,002h,0bfh,080h,0ffh,000h	; 9e53  ...._@..........
	defb 0ffh,000h,0f7h,007h,04fh,040h,0ffh,000h,0ffh,000h,0f5h,005h,0f7h,0f0h,0ffh,000h	; 9e63  ....O@..........
	defb 0ffh,000h,0f4h,004h,0fbh,0f8h,0ffh,000h,0ffh,000h,0f8h,000h,007h,000h,0ffh,000h	; 9e73  ................
	defb 0ffh,000h,0e1h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0deh,01eh,0ffh,000h,0ffh,000h	; 9e83  ................
	defb 0ffh,000h,0bfh,03fh,07fh,000h,0ffh,000h,0ffh,000h,07ch,07ch,0bfh,080h,0ffh,000h	; 9e93  ...?......||....
	defb 0ffh,000h,07bh,07bh,07fh,000h,0ffh,000h,0ffh,000h,078h,078h,0bfh,080h,0ffh,000h	; 9ea3  ..{{......xx....
	defb 0ffh,000h,074h,074h,05fh,040h,0ffh,000h,0ffh,000h,0a1h,021h,0bfh,080h,0ffh,000h	; 9eb3  ..tt_@.....!....
	defb 0ffh,000h,050h,050h,0bfh,080h,0ffh,000h,0fch,000h,0cbh,0cbh,07fh,000h,0ffh,000h	; 9ec3  ..PP............
	defb 0e3h,003h,084h,084h,0ffh,000h,0ffh,000h,0dch,01ch,0a5h,0a4h,0ffh,000h,0ffh,000h	; 9ed3  ................
	defb 0a9h,029h,042h,042h,0ffh,000h,0ffh,000h,045h,045h,042h,042h,0ffh,000h,0ffh,000h	; 9ee3  .)BB....EEBB....
	defb 067h,067h,046h,046h,0e7h,000h,0ffh,000h,0b7h,037h,066h,066h,0dbh,018h,0ffh,000h	; 9ef3  ggFF.....7ff....
	defb 0b7h,037h,07eh,07eh,025h,024h,0ffh,000h,0dbh,01bh,063h,063h,0c5h,0c4h,0ffh,000h	; 9f03  .7~~%$....cc....
	defb 0dbh,01bh,060h,060h,01bh,018h,0ffh,000h,0e9h,009h,030h,030h,0e7h,0e0h,0ffh,000h	; 9f13  ..``......00....
	defb 0e9h,009h,09fh,09fh,01fh,000h,0ffh,000h,0f6h,006h,08ch,08ch,0ffh,000h,0ffh,000h	; 9f23  ................
	defb 0f9h,001h,0feh,0feh,0ffh,000h,0ffh,000h,0fdh,001h,0fbh,0fbh,07fh,000h,0ffh,000h	; 9f33  ................
	defb 0fdh,001h,07dh,07dh,0bfh,080h,0ffh,000h,0fdh,001h,07eh,07eh,0dfh,0c0h,0ffh,000h	; 9f43  ..}}......~~....
	defb 0fbh,003h,0bfh,0bfh,06fh,060h,0ffh,000h,0fbh,003h,0cfh,0cfh,0b7h,0b0h,0ffh,000h	; 9f53  ....o`..........
	defb 0fbh,003h,0ffh,0ffh,0dbh,0d8h,0ffh,000h,0f7h,007h,0f3h,0f3h,09bh,098h,0ffh,000h	; 9f63  ................
	defb 0f7h,007h,0f7h,0f7h,0dbh,0d8h,0ffh,000h,0f7h,007h,0efh,0efh,0b7h,0b0h,0ffh,000h	; 9f73  ................
	defb 0efh,00fh,0eeh,0eeh,06fh,060h,0ffh,000h,0efh,00fh,0d9h,0d9h,0dfh,0c0h,0ffh,000h	; 9f83  ....o`..........
	defb 0efh,00fh,0f7h,0f7h,0bfh,080h,0ffh,000h,0efh,00fh,08eh,08eh,07fh,000h,0ffh,000h	; 9f93  ................
	defb 0dfh,01fh,099h,098h,0ffh,000h,0ffh,000h,0dfh,01fh,057h,050h,0ffh,000h,0ffh,000h	; 9fa3  ..........WP....
	defb 0beh,03eh,04bh,048h,0ffh,000h,0ffh,000h,0beh,03eh,0a5h,024h,0ffh,000h,0ffh,000h	; 9fb3  .>KH.....>.$....
	defb 0bdh,03ch,0ddh,01ch,0ffh,000h,0ffh,000h,0bdh,03ch,0e3h,000h,0ffh,000h,0ffh,000h	; 9fc3  .<.......<......
	defb 0bdh,03ch,0ffh,000h,0ffh,000h,0ffh,000h,0abh,028h,0ffh,000h,0ffh,000h,0ffh,000h	; 9fd3  .<.......(......
	defb 044h,044h,0ffh,000h,0ffh,000h,0ffh,000h,043h,043h,07fh,000h,0ffh,000h,0ffh,000h	; 9fe3  DD......CC......
	defb 0bfh,03fh,0bfh,080h,0ffh,000h,0ffh,000h,0c0h,000h,07fh,000h,0ffh,000h,0ffh,000h	; 9ff3  .?..............
	defb 0ffh,000h,0f8h,000h,07fh,000h,0ffh,000h,0ffh,000h,0f7h,007h,0bfh,080h,0ffh,000h	; a003  ................
	defb 0ffh,000h,0efh,00fh,0dfh,0c0h,0ffh,000h,0ffh,000h,0dfh,01fh,02fh,020h,0ffh,000h	; a013  ............/ ..
	defb 0ffh,000h,0deh,01eh,0dfh,0c0h,0ffh,000h,0ffh,000h,0deh,01eh,02fh,020h,0ffh,000h	; a023  ............/ ..
	defb 0ffh,000h,0ddh,01dh,017h,010h,0ffh,000h,0ffh,000h,0e8h,008h,06fh,060h,0ffh,000h	; a033  ............o`..
	defb 0ffh,000h,0d4h,014h,02fh,020h,0ffh,000h,0ffh,000h,0d2h,012h,0dfh,0c0h,0ffh,000h	; a043  ..../ ..........
	defb 0ffh,000h,0b1h,031h,03fh,000h,0ffh,000h,0ffh,000h,0b9h,039h,07fh,000h,0ffh,000h	; a053  ...1?......9....
	defb 0ffh,000h,0a0h,020h,0bfh,080h,0ffh,000h,0ffh,000h,060h,060h,0bfh,080h,0ffh,000h	; a063  ... ......``....
	defb 0ffh,000h,064h,064h,0bfh,080h,0ffh,000h,0feh,000h,0ceh,0ceh,0bfh,080h,0ffh,000h	; a073  ..dd............
	defb 0feh,000h,0ech,0ech,0bfh,080h,0ffh,000h,0fdh,001h,090h,090h,0bfh,080h,0ffh,000h	; a083  ................
	defb 0fdh,001h,0a0h,0a0h,0bfh,080h,0ffh,000h,0fdh,001h,091h,091h,05fh,040h,0ffh,000h	; a093  ............_@..
	defb 0feh,000h,0d1h,0d1h,02fh,020h,0ffh,000h,0ffh,000h,069h,069h,02fh,020h,0ffh,000h	; a0a3  ..../ ....ii/ ..
	defb 0ffh,000h,075h,075h,0dfh,0c0h,0ffh,000h,0ffh,000h,07bh,07bh,03fh,000h,0ffh,000h	; a0b3  ..uu......{{?...
	defb 0ffh,000h,079h,079h,07fh,000h,0ffh,000h,0ffh,000h,079h,079h,07fh,000h,0ffh,000h	; a0c3  ..yy......yy....
	defb 0ffh,000h,07fh,07fh,0bfh,080h,0ffh,000h,0ffh,000h,0bdh,03dh,0bfh,080h,0ffh,000h	; a0d3  ...........=....
	defb 0ffh,000h,0bdh,03dh,0bfh,080h,0ffh,000h,0ffh,000h,0bdh,03dh,0dfh,0c0h,0ffh,000h	; a0e3  ...=.......=....
	defb 0ffh,000h,0deh,01eh,0efh,0e0h,0ffh,000h,0ffh,000h,0deh,01eh,0efh,0e0h,0ffh,000h	; a0f3  ................
	defb 0ffh,000h,0c6h,006h,0d7h,0d0h,0ffh,000h,0ffh,000h,0b6h,036h,0d7h,0d0h,0ffh,000h	; a103  ...........6....
	defb 0ffh,000h,04eh,04eh,0d7h,0d0h,0ffh,000h,0ffh,000h,045h,045h,0afh,0a0h,0ffh,000h	; a113  ..NN......EE....
	defb 0ffh,000h,05dh,05dh,0dfh,0c0h,0ffh,000h,0feh,000h,0bbh,0bbh,03fh,000h,0ffh,000h	; a123  ..]]........?...
	defb 0feh,000h,0d6h,0d6h,0ffh,000h,0ffh,000h,0feh,000h,0d6h,0d6h,0ffh,000h,0ffh,000h	; a133  ................
	defb 0feh,000h,0adh,0ach,0ffh,000h,0ffh,000h,0ffh,000h,02dh,02ch,0ffh,000h,0ffh,000h	; a143  ..........-,....
	defb 0ffh,000h,0adh,02ch,0ffh,000h,0ffh,000h,0ffh,000h,0abh,028h,0ffh,000h,0ffh,000h	; a153  ...,.......(....
	defb 0ffh,000h,044h,044h,0ffh,000h,0ffh,000h,0ffh,000h,043h,043h,07fh,000h,0ffh,000h	; a163  ..DD......CC....
	defb 0ffh,000h,07fh,07fh,0bfh,080h,0ffh,000h,0ffh,000h,080h,000h,07fh,000h,0ffh,000h	; a173  ................
	defb 0ffh,000h,0feh,000h,01fh,000h,0ffh,000h,0ffh,000h,0fdh,001h,0efh,0e0h,0ffh,000h	; a183  ................
	defb 0ffh,000h,0fbh,003h,0f7h,0f0h,0ffh,000h,0ffh,000h,0f7h,007h,0cbh,0c8h,0ffh,000h	; a193  ................
	defb 0ffh,000h,0f7h,007h,0b7h,0b0h,0ffh,000h,0ffh,000h,0f7h,007h,08bh,088h,0ffh,000h	; a1a3  ................
	defb 0ffh,000h,0f7h,007h,045h,044h,0ffh,000h,0ffh,000h,0fah,002h,01bh,018h,0ffh,000h	; a1b3  ....ED..........
	defb 0ffh,000h,0fah,002h,00bh,008h,0ffh,000h,0ffh,000h,0c5h,005h,037h,030h,0ffh,000h	; a1c3  ............70..
	defb 0feh,000h,03ch,03ch,0cfh,0c0h,0ffh,000h,0fdh,001h,0c2h,0c2h,05fh,040h,0ffh,000h	; a1d3  ..<<........_@..
	defb 0fah,002h,020h,020h,02fh,020h,0ffh,000h,0f4h,004h,022h,022h,02fh,020h,0ffh,000h	; a1e3  ..  / ....""/ ..
	defb 0f6h,006h,07fh,07fh,02eh,020h,07fh,000h,0fbh,003h,05fh,05fh,02dh,021h,0bfh,080h	; a1f3  ..... ....__-!..
	defb 0fbh,003h,05eh,05eh,062h,062h,05fh,040h,0fdh,001h,0beh,0beh,05ch,05ch,05fh,040h	; a203  ..^^bb_@....\\_@
	defb 0fdh,001h,0bch,0bch,041h,041h,0bfh,080h,0feh,000h,09ch,09ch,07eh,07eh,07fh,000h	; a213  ....AA......~~..
	defb 0feh,000h,09ch,09ch,071h,070h,0ffh,000h,0ffh,000h,06fh,06fh,04fh,040h,0ffh,000h	; a223  ....qp....ooO@..
	defb 0ffh,000h,09fh,01fh,0cfh,0c0h,0ffh,000h,0ffh,000h,0deh,01eh,0efh,0e0h,0ffh,000h	; a233  ................
	defb 0ffh,000h,0ddh,01dh,0f7h,0f0h,0ffh,000h,0ffh,000h,0ddh,01dh,0bbh,0b8h,0ffh,000h	; a243  ................
	defb 0ffh,000h,0bdh,03dh,0bdh,0bch,0ffh,000h,0ffh,000h,0bdh,03dh,0beh,0beh,0ffh,000h	; a253  ...=.......=....
	defb 0ffh,000h,0bdh,03dh,0ffh,0ffh,07fh,000h,0ffh,000h,0bbh,03bh,03fh,03fh,07fh,000h	; a263  ...=.......;??..
	defb 0ffh,000h,07bh,07bh,07fh,07fh,07fh,000h,0ffh,000h,076h,076h,0feh,0feh,0ffh,000h	; a273  ..{{......vv....
	defb 0ffh,000h,076h,076h,0fdh,0fch,0ffh,000h,0feh,000h,0edh,0edh,0fbh,0f8h,0ffh,000h	; a283  ..vv............
	defb 0feh,000h,0deh,0deh,0e7h,0e0h,0ffh,000h,0feh,000h,0dch,0dch,09fh,080h,0ffh,000h	; a293  ................
	defb 0fdh,001h,0bdh,0bdh,07fh,000h,0ffh,000h,0fdh,001h,0b5h,0b5h,07fh,000h,0ffh,000h	; a2a3  ................
	defb 0fdh,001h,064h,064h,0bfh,080h,0ffh,000h,0fbh,003h,06ah,062h,05fh,040h,0ffh,000h	; a2b3  ..dd......jb_@..
	defb 0fbh,003h,05dh,041h,0dfh,0c0h,0ffh,000h,0fbh,003h,05eh,040h,03fh,000h,0ffh,000h	; a2c3  ..]A......^@?...
	defb 0fbh,003h,05fh,040h,0ffh,000h,0ffh,000h,0fah,002h,0bfh,080h,0ffh,000h,0ffh,000h	; a2d3  .._@............
	defb 0f4h,004h,04fh,040h,0ffh,000h,0ffh,000h,0f4h,004h,037h,030h,0ffh,000h,0ffh,000h	; a2e3  ..O@......70....
	defb 0fbh,003h,0fbh,0f8h,0ffh,000h,0ffh,000h,0fch,000h,007h,000h,0ffh,000h,0ffh,000h	; a2f3  ................
	defb 0ffh,000h,0ffh,000h,087h,000h,0ffh,000h,0ffh,000h,0ffh,000h,07bh,078h,0ffh,000h	; a303  ............{x..
	defb 0ffh,000h,0feh,000h,0fdh,0fch,0ffh,000h,0ffh,000h,0fdh,001h,0f2h,0f2h,0ffh,000h	; a313  ................
	defb 0ffh,000h,0fdh,001h,0edh,0ech,0ffh,000h,0ffh,000h,0fdh,001h,0e2h,0e2h,0ffh,000h	; a323  ................
	defb 0ffh,000h,0fdh,001h,0d1h,0d1h,07fh,000h,0ffh,000h,0feh,000h,086h,086h,0ffh,000h	; a333  ................
	defb 0ffh,000h,0fdh,001h,042h,042h,0ffh,000h,0ffh,000h,0fdh,001h,02dh,02ch,0ffh,000h	; a343  ....BB......-,..
	defb 0ffh,000h,0fbh,003h,013h,010h,0ffh,000h,0ffh,000h,0fbh,003h,093h,090h,0ffh,000h	; a353  ................
	defb 0ffh,000h,0fah,002h,00bh,008h,0ffh,000h,0ffh,000h,0f6h,006h,00bh,008h,0ffh,000h	; a363  ................
	defb 0ffh,000h,0f4h,004h,00bh,008h,0ffh,000h,0ffh,000h,0ech,00ch,08bh,088h,0ffh,000h	; a373  ................
	defb 0ffh,000h,0efh,00fh,0cbh,0c8h,0ffh,000h,0ffh,000h,0d3h,013h,08bh,088h,0ffh,000h	; a383  ................
	defb 0ffh,000h,0d7h,017h,013h,010h,0ffh,000h,0ffh,000h,0d7h,017h,0ddh,0dch,0ffh,000h	; a393  ................
	defb 0ffh,000h,0d0h,010h,032h,032h,0ffh,000h,0ffh,000h,0efh,00fh,0c2h,0c2h,0ffh,000h	; a3a3  ....22..........
	defb 0ffh,000h,0f7h,007h,0fdh,0fch,0ffh,000h,0ffh,000h,0fbh,003h,0f3h,0f0h,0ffh,000h	; a3b3  ................
	defb 0ffh,000h,0fbh,003h,0b7h,0b0h,0ffh,000h,0ffh,000h,0fbh,003h,0b7h,0b0h,0ffh,000h	; a3c3  ................
	defb 0ffh,000h,0fbh,003h,0dbh,0d8h,0ffh,000h,0ffh,000h,0fdh,001h,0dbh,0d8h,0ffh,000h	; a3d3  ................
	defb 0ffh,000h,0fdh,001h,0edh,0ech,0ffh,000h,0ffh,000h,0feh,000h,0edh,0ech,0ffh,000h	; a3e3  ................
	defb 0ffh,000h,0feh,000h,0f6h,0f6h,0ffh,000h,0ffh,000h,0ffh,000h,076h,076h,0ffh,000h	; a3f3  ............vv..
	defb 0ffh,000h,0fch,000h,076h,076h,0ffh,000h,0ffh,000h,0fbh,003h,07bh,07bh,07fh,000h	; a403  ....vv......{{..
	defb 0ffh,000h,0f4h,004h,0c7h,0c7h,07fh,000h,0ffh,000h,0f4h,004h,03eh,03eh,0ffh,000h	; a413  ............>>..
	defb 0ffh,000h,0f5h,005h,0fdh,0fch,0ffh,000h,0ffh,000h,0ebh,00bh,0f3h,0f0h,0ffh,000h	; a423  ................
	defb 0ffh,000h,0edh,00dh,0efh,0e0h,0ffh,000h,0ffh,000h,0edh,00dh,0efh,0e0h,0ffh,000h	; a433  ................
	defb 0ffh,000h,0ebh,00bh,0dfh,0c0h,0ffh,000h,0ffh,000h,0f3h,003h,0dfh,0c0h,0ffh,000h	; a443  ................
	defb 0ffh,000h,0f3h,003h,0dfh,0c0h,0ffh,000h,0ffh,000h,0fbh,003h,0bfh,080h,0ffh,000h	; a453  ................
	defb 0ffh,000h,0f4h,004h,04fh,040h,0ffh,000h,0ffh,000h,0f4h,004h,037h,030h,0ffh,000h	; a463  ....O@......70..
	defb 0ffh,000h,0f7h,007h,0fbh,0f8h,0ffh,000h,0ffh,000h,0f8h,000h,007h,000h,0ffh,000h	; a473  ................

; ----------------------------------------------------------------------
; DATOS pilotos: Los cuatro dibujos de lo que asoma por el techo
;   0xa483..0xa48b  (8 bytes)
DATA_pilotos:
	defw 0a48bh,0a52bh,0a5cbh,0a66bh	; a483  -> DATA_piloto 0xa52b 0xa5cb 0xa66b

; ----------------------------------------------------------------------
; DATOS piloto: Lo que asoma por el techo del coche, entre destellos: 20
;   lineas por 4 bytes
;   0xa48b..0xa70b  (640 bytes)
DATA_piloto:
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a48b  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h	; a49b  ................
	defb 0ffh,000h,0ffh,000h,0d7h,010h,0ffh,000h,0ffh,000h,0fbh,000h,0efh,000h,0bfh,000h	; a4ab  ................
	defb 0ffh,000h,0f5h,004h,0d7h,010h,05fh,040h,0ffh,000h,0fah,000h,0eeh,000h,0bfh,000h	; a4bb  ......_@........
	defb 0ffh,000h,0fdh,001h,055h,011h,07fh,000h,0ffh,000h,0feh,000h,092h,092h,0ffh,000h	; a4cb  ....U...........
	defb 0ffh,000h,0ffh,000h,045h,044h,0ffh,000h,0ffh,000h,0e0h,000h,012h,010h,04fh,000h	; a4db  ....ED........O.
	defb 0ffh,000h,0dfh,01fh,0c5h,0c5h,0b7h,0b0h,0ffh,000h,0dah,01ah,0b2h,0b0h,04fh,000h	; a4eb  ..............O.
	defb 0ffh,000h,0b5h,035h,04dh,04ch,0ffh,000h,0ffh,000h,0a8h,028h,09eh,09eh,0ffh,000h	; a4fb  ...5ML.....(....
	defb 0ffh,000h,05fh,05fh,0f1h,0f1h,07fh,000h,0ffh,000h,07ch,07ch,03ch,03ch,0bfh,000h	; a50b  ..__......||<<..
	defb 0feh,000h,0e5h,0e5h,096h,096h,05fh,040h,0feh,000h,0c1h,0c1h,083h,083h,03fh,000h	; a51b  ......_@......?.
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h	; a52b  ................
	defb 0dfh,000h,0d7h,010h,0f7h,000h,0ffh,000h,0afh,020h,0efh,000h,0ebh,008h,0ffh,000h	; a53b  ......... ......
	defb 0d7h,010h,055h,010h,0d7h,010h,0ffh,000h,0eah,000h,082h,082h,0afh,000h,0ffh,000h	; a54b  ..U.............
	defb 0f4h,004h,092h,092h,05fh,040h,0ffh,000h,0fah,002h,010h,010h,0bfh,080h,0ffh,000h	; a55b  ...._@..........
	defb 0f1h,001h,057h,057h,01fh,000h,0ffh,000h,0ech,00ch,05eh,05eh,0efh,0e0h,0ffh,000h	; a56b  ..WW......^^....
	defb 0f1h,001h,0b7h,0b7h,017h,000h,0ffh,000h,094h,000h,07bh,07bh,053h,000h,0ffh,000h	; a57b  ..........{{S...
	defb 06bh,06bh,0fbh,0fbh,0adh,0ach,0ffh,000h,094h,000h,0b2h,0b2h,013h,000h,0ffh,000h	; a58b  kk..............
	defb 0f1h,001h,0c3h,0c3h,01fh,000h,0ffh,000h,0edh,00dh,0f6h,0f6h,06fh,060h,0ffh,000h	; a59b  ............o`..
	defb 0f1h,001h,05fh,05fh,0f3h,0f0h,0ffh,000h,0fbh,003h,0bch,0bch,0bdh,0bch,0ffh,000h	; a5ab  ..__............
	defb 0f5h,005h,0f3h,0f3h,0c6h,0c6h,0ffh,000h,0e1h,001h,0c3h,0c3h,083h,083h,07fh,000h	; a5bb  ................
	defb 0feh,000h,0feh,000h,0ffh,000h,0ffh,000h,0fdh,001h,06dh,001h,07fh,000h,0ffh,000h	; a5cb  ..........m.....
	defb 0deh,000h,0d6h,010h,0f7h,000h,0ffh,000h,0adh,021h,06dh,001h,06bh,008h,0ffh,000h	; a5db  .........!m.k...
	defb 0d6h,010h,0d6h,010h,0d7h,010h,0ffh,000h,0eah,000h,06ch,000h,02fh,000h,0ffh,000h	; a5eb  ..........l./...
	defb 0f4h,004h,092h,092h,05fh,040h,0ffh,000h,0eah,002h,000h,000h,085h,080h,0ffh,000h	; a5fb  ...._@..........
	defb 051h,051h,057h,057h,00ah,00ah,0ffh,000h,0a4h,004h,01ah,01ah,0d5h,0c0h,0ffh,000h	; a60b  QQWW............
	defb 0f9h,001h,075h,075h,03fh,000h,0ffh,000h,0aah,000h,06bh,06bh,015h,000h,0ffh,000h	; a61b  ..uu?.....kk....
	defb 055h,055h,051h,051h,0aah,0aah,0ffh,000h,0a8h,000h,0a2h,0a2h,015h,000h,0ffh,000h	; a62b  UUQQ............
	defb 0f9h,001h,0c7h,0c7h,03fh,000h,0ffh,000h,0a5h,005h,0b2h,0b2h,045h,040h,0ffh,000h	; a63b  ....?.......E@..
	defb 051h,051h,04fh,04fh,0fah,0fah,0ffh,000h,0a3h,003h,0bch,0bch,0bdh,0bch,0ffh,000h	; a64b  QQOO............
	defb 0f5h,005h,0e3h,0e3h,0c6h,0c6h,0ffh,000h,0e1h,001h,0d1h,0d1h,083h,083h,07fh,000h	; a65b  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h	; a66b  ................
	defb 0ffh,000h,0d7h,010h,0ffh,000h,0ffh,000h,0ffh,000h,0efh,000h,0ffh,000h,0ffh,000h	; a67b  ................
	defb 0ffh,000h,0d7h,010h,0dfh,000h,0ffh,000h,0fdh,000h,0efh,000h,0afh,020h,0ffh,000h	; a68b  ............. ..
	defb 0fah,002h,0d7h,000h,01fh,000h,0ffh,000h,0fch,000h,078h,000h,0bfh,080h,0ffh,000h	; a69b  ..........x.....
	defb 0feh,000h,0a7h,087h,07fh,000h,0ffh,000h,0ffh,000h,01ah,01ah,0bfh,080h,0ffh,000h	; a6ab  ................
	defb 0bfh,000h,0b5h,035h,055h,000h,0ffh,000h,0ffh,050h,06bh,06bh,06ah,00ah,0ffh,000h	; a6bb  ...5U....Pkkj...
	defb 0ffh,000h,051h,051h,055h,000h,0ffh,000h,0feh,000h,0a2h,0a2h,08ah,000h,0ffh,000h	; a6cb  ..QQU...........
	defb 0feh,000h,0c2h,0c2h,0f0h,000h,0ffh,000h,0fdh,001h,0a3h,0a3h,00dh,000h,0ffh,000h	; a6db  ................
	defb 0fdh,001h,04fh,04fh,0f2h,0f0h,0ffh,000h,0fbh,003h,0bch,0bch,07dh,07ch,07fh,000h	; a6eb  ..OO........}|..
	defb 0fdh,001h,0e1h,0e1h,086h,086h,0ffh,000h,0fdh,001h,0c1h,0c1h,083h,083h,07fh,000h	; a6fb  ................

; ----------------------------------------------------------------------
; DATOS imagen_final: La pantalla final, comprimida: 6.144 bytes de puntos y
;   768 atributos de Spectrum. 0x32, valor y cuantos
;   0xa70b..0xaf73  (2152 bytes)
DATA_imagen_final:
	defb 032h,000h,012h,032h,001h,006h,032h,000h,028h,032h,001h,004h,032h,000h,02ch,032h	; a70b  2..2..2.(2..2.,2
	defb 001h,008h,032h,000h,058h,070h,0f0h,0c1h,083h,0b7h,0b6h,08dh,08dh,032h,000h,028h	; a71b  ..2.Xp.......2.(
	defb 099h,09bh,09bh,0fbh,0f3h,063h,063h,061h,032h,000h,028h,0f1h,0fbh,09bh,0fbh,0f3h	; a72b  .....cca2.(.....
	defb 09bh,0fbh,0f1h,032h,000h,058h,067h,0efh,0ech,06fh,067h,061h,0efh,0cfh,032h,000h	; a73b  ...2.Xg..oga..2.
	defb 028h,0e6h,0f6h,032h,036h,004h,0f7h,0e3h,032h,000h,028h,0e6h,0f7h,032h,037h,004h	; a74b  (..26...2.(..27.
	defb 0f6h,0e6h,032h,000h,058h,0bfh,0bfh,00ch,00ch,032h,08ch,003h,00ch,032h,000h,028h	; a75b  ..2.X....2...2.(
	defb 06fh,06fh,06ch,06ch,06fh,06fh,0ech,0cch,032h,000h,028h,06ch,06ch,032h,0ech,004h	; a76b  oolloo..2.(ll2..
	defb 0efh,067h,032h,000h,058h,03ch,07dh,061h,06dh,06ch,060h,07dh,03dh,032h,000h,028h	; a77b  .g2.X<}aml`}=2.(
	defb 081h,032h,0c1h,004h,081h,0c1h,0c0h,032h,000h,028h,0cfh,0dfh,0d8h,0deh,0cfh,0c3h	; a78b  .2.....2.(......
	defb 0dfh,09eh,032h,000h,058h,0f7h,0f7h,081h,0e1h,0f1h,031h,0f1h,0e1h,032h,000h,028h	; a79b  ..2.X.....1..2.(
	defb 032h,080h,004h,081h,081h,0fbh,0fbh,032h,000h,028h,007h,007h,006h,006h,007h,007h	; a7ab  2......2.(......
	defb 006h,006h,032h,000h,058h,0e0h,0e0h,032h,080h,006h,032h,000h,028h,01bh,03bh,07bh	; a7bb  ..2.X..2..2.(.;{
	defb 0dbh,0dbh,09bh,07bh,073h,032h,000h,028h,0c7h,0efh,06ch,06ch,0ech,0cch,00fh,007h	; a7cb  ...{s2.(..ll....
	defb 032h,000h,058h,032h,0c0h,006h,0fdh,07dh,032h,000h,028h,0e0h,0f0h,030h,030h,0f0h	; a7db  2.X2...}2.(..00.
	defb 0e0h,032h,000h,02ah,09bh,032h,0dbh,006h,09bh,032h,000h,058h,00dh,01dh,03dh,06dh	; a7eb  .2.*.2...2.X..=m
	defb 0edh,0cdh,0bdh,0b9h,032h,000h,028h,07eh,07eh,032h,018h,006h,032h,000h,028h,037h	; a7fb  ....2.(~~2..2.(7
	defb 0b7h,032h,0f1h,004h,071h,031h,032h,000h,058h,0f0h,0f8h,098h,098h,0f8h,0f0h,080h	; a80b  .2..q12.X.......
	defb 080h,032h,000h,028h,0d8h,0dch,0dfh,0dfh,0dbh,032h,0d8h,003h,032h,000h,028h,0e7h	; a81b  .2.(.....2..2.(.
	defb 0efh,08ch,08fh,087h,081h,08fh,08fh,032h,000h,058h,07eh,07eh,032h,018h,006h,032h	; a82b  .......2.X~~2..2
	defb 000h,028h,067h,0efh,0ech,0edh,06dh,06ch,06fh,067h,032h,000h,028h,080h,080h,000h	; a83b  .(g...mlog2.(...
	defb 000h,032h,080h,003h,032h,000h,059h,0d8h,0dch,0dfh,0dfh,0dbh,032h,0d8h,003h,032h	; a84b  .2..2.Y.....2..2
	defb 000h,028h,080h,080h,000h,080h,080h,000h,080h,080h,032h,000h,088h,067h,0efh,0ech	; a85b  .(........2..g..
	defb 0edh,06dh,06ch,06fh,067h,032h,000h,0b8h,080h,080h,000h,080h,080h,000h,080h,080h	; a86b  .mlog2..........
	defb 032h,000h,0b0h,0ffh,032h,080h,007h,032h,081h,068h,032h,080h,007h,0ffh,032h,000h	; a87b  2...2..2.h2...2.
	defb 048h,0ffh,032h,000h,007h,032h,0ffh,00bh,0f8h,0c2h,015h,00ah,00fh,0f0h,0c2h,085h	; a88b  H.2..2..........
	defb 000h,011h,044h,011h,032h,000h,005h,001h,000h,001h,002h,011h,022h,014h,028h,044h	; a89b  ..D.2.......".(D
	defb 080h,000h,080h,000h,000h,048h,081h,024h,032h,000h,011h,080h,014h,040h,000h,024h	; a8ab  .....H.$2....@.$
	defb 032h,000h,003h,020h,040h,020h,040h,081h,002h,081h,002h,080h,002h,032h,000h,004h	; a8bb  2.. @ @......2..
	defb 045h,0aah,000h,000h,02ah,054h,000h,000h,080h,032h,000h,005h,080h,000h,080h,040h	; a8cb  E...*T...2.....@
	defb 081h,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,032h,0ffh,00ah	; a8db  ..2...2.H.2..2..
	defb 003h,053h,0bch,060h,080h,00ah,055h,0a8h,011h,044h,011h,040h,032h,000h,005h,080h	; a8eb  .S.`..U..D.@2...
	defb 000h,080h,032h,000h,008h,001h,000h,001h,000h,001h,020h,001h,032h,000h,014h,009h	; a8fb  ..2....... .2...
	defb 032h,000h,004h,040h,080h,040h,080h,032h,000h,005h,080h,000h,080h,000h,000h,050h	; a90b  2..@.@.2.......P
	defb 080h,000h,000h,010h,020h,010h,020h,040h,020h,040h,000h,040h,008h,040h,028h,050h	; a91b  .... . @ @.@.@(P
	defb 0a8h,050h,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,032h,0ffh	; a92b  .P.2...2.H.2..2.
	defb 00ah,0f1h,0a8h,054h,03fh,0d5h,0aah,011h,044h,011h,044h,032h,000h,007h,008h,000h	; a93b  ...T?...D.D2....
	defb 028h,050h,020h,050h,0a0h,040h,0a0h,040h,0a0h,040h,000h,040h,032h,000h,004h,080h	; a94b  (P P.@.@.@.@2...
	defb 000h,080h,032h,000h,003h,002h,000h,002h,000h,002h,000h,001h,000h,001h,032h,000h	; a95b  ..2...........2.
	defb 003h,005h,04ah,014h,032h,000h,013h,02ah,055h,00ah,001h,032h,000h,00eh,0ffh,032h	; a96b  ..J.2..*U..2...2
	defb 000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,032h,0ffh,00ah,0f8h,002h,000h	; a97b  ...2.H.2..2.....
	defb 0ffh,055h,0aah,011h,044h,011h,044h,011h,002h,005h,00ah,014h,00ch,018h,030h,010h	; a98b  .U..D.D.......0.
	defb 031h,011h,029h,019h,028h,058h,030h,050h,030h,060h,0a0h,062h,0a0h,052h,034h,042h	; a99b  1.).(X0P0`.b.R4B
	defb 025h,00bh,012h,00eh,01ch,02ch,01ch,024h,006h,0a6h,016h,08bh,013h,00bh,007h,08bh	; a9ab  %....,.$........
	defb 045h,0aeh,055h,08eh,015h,00eh,00dh,01bh,03dh,01bh,05fh,01bh,093h,01bh,01dh,0abh	; a9bb  E.U.....=._.....
	defb 00bh,09bh,007h,047h,003h,023h,003h,007h,087h,047h,0aeh,04ch,02ch,049h,08bh,051h	; a9cb  ...G.#...G.L,I.Q
	defb 092h,051h,0a2h,001h,022h,011h,020h,011h,020h,000h,0ffh,032h,000h,007h,0ffh,032h	; a9db  .Q..". . ..2...2
	defb 000h,048h,0ffh,032h,000h,007h,032h,0ffh,00ah,01fh,0a3h,050h,080h,078h,0aeh,015h	; a9eb  .H.2..2....P.x..
	defb 042h,017h,008h,030h,0d0h,021h,027h,01eh,025h,04ah,048h,0a4h,020h,010h,018h,008h	; a9fb  B..0.!'.%JH. ...
	defb 084h,082h,080h,080h,032h,040h,005h,081h,081h,082h,032h,000h,00dh,080h,080h,0c0h	; aa0b  ....2@....2.....
	defb 0e0h,0e0h,0f0h,0f1h,0f0h,0f1h,0f0h,0e1h,0e0h,032h,0c0h,004h,0e0h,0e0h,0f0h,0f8h	; aa1b  .........2......
	defb 0fch,0fch,07ah,07dh,03fh,03dh,03fh,05dh,05fh,08dh,09eh,0adh,01bh,02dh,04ah,0aeh	; aa2b  ..z}?=?]_....-J.
	defb 04fh,00fh,009h,008h,004h,084h,042h,083h,001h,0ffh,032h,000h,007h,0ffh,032h,000h	; aa3b  O.....B...2...2.
	defb 048h,0ffh,032h,000h,007h,032h,0ffh,00bh,0f8h,0c2h,015h,00ah,004h,0c8h,0b1h,05dh	; aa4b  H.2..2.........]
	defb 0c2h,033h,00dh,0c1h,0f2h,05dh,02ah,032h,000h,00ah,003h,00fh,03fh,07fh,0ffh,0e0h	; aa5b  .3...]*2....?...
	defb 080h,041h,0aah,055h,02ah,015h,00ah,015h,00ah,014h,008h,00eh,01fh,03fh,032h,000h	; aa6b  .A.U*........?2.
	defb 00bh,080h,040h,0a0h,050h,020h,010h,032h,000h,00bh,032h,080h,005h,032h,000h,005h	; aa7b  ..@.P .2..2..2..
	defb 0e0h,0ffh,0fdh,0f3h,0e5h,0c4h,0c4h,0c3h,0ffh,0ffh,032h,000h,007h,0ffh,032h,000h	; aa8b  ..........2...2.
	defb 048h,0ffh,032h,000h,007h,032h,0ffh,00ah,003h,050h,0aah,000h,007h,07ah,0edh,0dah	; aa9b  H.2..2...P...z..
	defb 0d6h,0edh,07ah,0bdh,01eh,08fh,007h,003h,003h,001h,001h,032h,000h,007h,0f0h,0feh	; aaab  ..z........2....
	defb 032h,0ffh,003h,0feh,039h,042h,0a2h,054h,0ach,056h,0aah,005h,003h,001h,003h,00eh	; aabb  2...9B.T.V......
	defb 0fch,0f0h,032h,000h,013h,001h,002h,000h,002h,001h,032h,000h,00fh,0e0h,01fh,007h	; aacb  ..2.......2.....
	defb 083h,0f1h,07fh,032h,0ffh,003h,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h	; aadb  ...2..2...2.H.2.
	defb 007h,032h,0ffh,007h,0feh,0fch,0f9h,0fbh,035h,00eh,002h,081h,0e0h,050h,098h,0ach	; aaeb  .2......5....P..
	defb 098h,0aah,074h,0f3h,0d6h,0f2h,0f4h,0bah,078h,0dch,0feh,0aeh,05ah,05ch,05ch,028h	; aafb  ..t.....x...Z\\(
	defb 029h,02ah,01eh,01fh,01ch,011h,01ch,023h,02ah,04fh,051h,062h,045h,025h,03ah,015h	; ab0b  )*.....#*OQbE%:.
	defb 008h,00ah,004h,002h,002h,001h,032h,000h,006h,007h,00ch,000h,00fh,010h,019h,008h	; ab1b  ......2.........
	defb 009h,004h,003h,003h,007h,00fh,01eh,03fh,07fh,03fh,00fh,007h,003h,004h,00fh,00fh	; ab2b  .......?.?......
	defb 010h,011h,00bh,007h,007h,003h,003h,005h,006h,00fh,0ffh,01fh,03eh,07eh,0fch,032h	; ab3b  ............>~.2
	defb 0ffh,003h,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,0ffh,0feh,0f0h	; ab4b  ..2...2.H.2.....
	defb 0c3h,08ch,010h,020h,061h,0c2h,087h,00ch,010h,022h,055h,0a8h,0c0h,081h,042h,045h	; ab5b  ... a...."U...BE
	defb 04ah,035h,02bh,036h,02ch,058h,070h,090h,0b0h,098h,068h,058h,074h,04eh,080h,080h	; ab6b  J5+6,Xp...hXtN..
	defb 000h,000h,078h,07ch,07eh,0ffh,01fh,087h,0e2h,050h,0a8h,074h,0beh,0beh,04eh,09ch	; ab7b  ..x|~....P.t..N.
	defb 000h,080h,032h,000h,004h,080h,080h,058h,030h,020h,010h,010h,02ch,0c2h,000h,088h	; ab8b  ..2....X0 ..,...
	defb 010h,010h,00ch,087h,083h,081h,000h,002h,001h,0c0h,0a0h,010h,030h,0fah,0f9h,07ch	; ab9b  ............0..|
	defb 0fch,0feh,0fdh,0f8h,0ffh,0feh,0fdh,0ffh,0fdh,0fbh,0fdh,0fah,0f5h,0eah,0f5h,0eah	; abab  ................
	defb 0d5h,0eah,055h,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,0ffh	; abbb  ..U.2...2.H.2...
	defb 0a2h,032h,000h,003h,008h,044h,080h,064h,080h,000h,054h,0a0h,000h,000h,020h,060h	; abcb  .2...D.d..T... `
	defb 0f0h,071h,0d1h,089h,009h,009h,019h,019h,01ch,00ch,00eh,00eh,007h,003h,002h,003h	; abdb  .q..............
	defb 005h,01eh,032h,000h,004h,001h,003h,007h,007h,004h,000h,003h,006h,00dh,01ah,016h	; abeb  ..2.............
	defb 00ch,006h,001h,000h,002h,001h,032h,000h,004h,003h,004h,000h,000h,00dh,03eh,0f8h	; abfb  ......2.......>.
	defb 032h,000h,004h,080h,070h,00fh,080h,070h,00fh,080h,030h,00fh,000h,02ah,055h,032h	; ac0b  2...p..p..0..*U2
	defb 000h,004h,0c0h,078h,0a7h,0aah,025h,03ah,034h,03ah,09ch,09eh,09dh,04eh,0cdh,04eh	; ac1b  ...x..%:4:...N.N
	defb 0cfh,08eh,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,0ffh,0aah	; ac2b  ...2...2.H.2....
	defb 000h,000h,055h,0aah,015h,020h,080h,032h,000h,006h,002h,041h,082h,005h,0c2h,0c4h	; ac3b  ..U.. .2...A....
	defb 062h,064h,066h,025h,0aah,0cfh,0efh,0dch,0b8h,078h,0f0h,0e0h,080h,032h,000h,003h	; ac4b  bdf%.....x...2..
	defb 01fh,032h,0ffh,003h,0f8h,080h,01eh,0e1h,000h,07eh,08dh,012h,02dh,02dh,012h,0cch	; ac5b  .2.......~..--..
	defb 000h,00ah,045h,02ah,032h,000h,004h,080h,0c0h,060h,038h,006h,001h,032h,000h,004h	; ac6b  ..E*2....`8..2..
	defb 004h,002h,0feh,03dh,071h,088h,010h,060h,082h,004h,00ah,014h,0a8h,050h,032h,000h	; ac7b  ...=q..`.....P2.
	defb 003h,007h,0ffh,0fdh,02ah,005h,002h,005h,002h,001h,002h,085h,00bh,097h,054h,00ah	; ac8b  ....*.........T.
	defb 0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,0ffh,02ah,015h,0a8h	; ac9b  .2...2.H.2...*..
	defb 000h,0a0h,041h,000h,000h,002h,032h,000h,004h,008h,014h,028h,015h,02ah,050h,021h	; acab  ..A...2....(.*P!
	defb 040h,003h,046h,027h,091h,021h,0b5h,09ch,0ceh,065h,03bh,00fh,003h,001h,001h,000h	; acbb  @.F'.!...e;.....
	defb 0f0h,0fch,0feh,0ffh,00fh,003h,080h,050h,0a8h,010h,081h,046h,020h,02eh,051h,0a0h	; accb  .......P...F .Q.
	defb 000h,080h,032h,000h,00ah,020h,055h,02ah,081h,000h,040h,000h,000h,020h,020h,041h	; acdb  ..2.. U*..@..  A
	defb 040h,081h,080h,002h,002h,004h,004h,008h,008h,019h,01fh,07ah,0f5h,0eah,0f5h,0eah	; aceb  @..........z....
	defb 075h,0aah,035h,06ah,074h,0ech,07fh,0b1h,063h,0e7h,04fh,0ffh,032h,000h,007h,0ffh	; acfb  u.5jt...c.O.2...
	defb 032h,000h,048h,0ffh,032h,000h,007h,0ffh,0afh,055h,00ah,000h,000h,055h,02ah,054h	; ad0b  2.H.2....U...U*T
	defb 0a8h,014h,0a8h,015h,032h,000h,003h,0a0h,040h,032h,000h,003h,080h,000h,080h,042h	; ad1b  ....2...@2.....B
	defb 0a5h,042h,085h,0c2h,0a1h,092h,0a1h,050h,048h,050h,048h,090h,088h,0d4h,0c8h,0c4h	; ad2b  .B.....PHPH.....
	defb 0e0h,020h,030h,038h,00dh,003h,041h,081h,051h,001h,041h,001h,003h,003h,006h,005h	; ad3b  . 08..A.Q.A.....
	defb 00eh,004h,008h,032h,000h,003h,028h,050h,0a0h,040h,080h,000h,080h,000h,080h,000h	; ad4b  ...2..(P.@......
	defb 080h,032h,000h,005h,001h,002h,004h,018h,022h,0d5h,0aah,055h,0aah,055h,0abh,054h	; ad5b  .2......"..U.U.T
	defb 0a8h,050h,0f1h,01bh,03fh,07fh,0f0h,0e0h,0c1h,083h,007h,00fh,0ffh,032h,000h,007h	; ad6b  .P..?........2..
	defb 0ffh,032h,000h,048h,0ffh,032h,000h,007h,0ffh,0ffh,07fh,0bfh,057h,0afh,078h,0e0h	; ad7b  .2.H.2......W.x.
	defb 000h,02ah,055h,0a0h,032h,000h,005h,005h,02ah,050h,001h,032h,000h,004h,040h,080h	; ad8b  .*U.2...*P.2..@.
	defb 000h,080h,000h,080h,000h,080h,040h,0a0h,040h,0a0h,055h,0aah,054h,028h,054h,028h	; ad9b  ......@.@.U.T(T(
	defb 051h,0a1h,052h,0e2h,0d2h,044h,08ch,098h,090h,020h,020h,040h,080h,001h,032h,000h	; adab  Q.R..D...  @..2.
	defb 008h,032h,001h,003h,003h,003h,006h,006h,007h,00eh,00dh,01ah,034h,06ah,0d4h,028h	; adbb  .2..........4j.(
	defb 054h,089h,025h,081h,051h,081h,029h,083h,04ch,0f0h,030h,073h,032h,0ffh,003h,0dch	; adcb  T.%.Q.).L.0s2...
	defb 0f0h,031h,073h,0f7h,0efh,0efh,0cfh,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh	; addb  .1s.....2...2.H.
	defb 032h,000h,007h,032h,0ffh,006h,07fh,00fh,001h,032h,000h,007h,028h,042h,005h,028h	; adeb  2..2.....2..(B.(
	defb 054h,000h,000h,002h,001h,00ah,054h,020h,032h,000h,003h,005h,00ah,000h,000h,005h	; adfb  T.....T 2.......
	defb 02ah,041h,080h,01eh,021h,05eh,0a1h,04ch,05ah,0b1h,0a1h,001h,001h,012h,008h,008h	; ae0b  *A..!^.LZ.......
	defb 019h,03dh,039h,002h,004h,088h,089h,071h,000h,000h,032h,080h,004h,081h,081h,032h	; ae1b  .=9....q..2....2
	defb 002h,003h,032h,005h,004h,00ah,00ah,015h,069h,082h,082h,01fh,063h,087h,01fh,03eh	; ae2b  ..2.....i...c..>
	defb 07ch,0fch,038h,039h,073h,0e7h,0efh,0f3h,0e7h,06fh,0feh,0feh,0ffh,0f8h,0c1h,0c3h	; ae3b  |.89s....o......
	defb 087h,0ffh,032h,000h,007h,0ffh,032h,000h,048h,0ffh,032h,000h,007h,032h,0ffh,00ah	; ae4b  ..2...2.H.2..2..
	defb 07fh,07fh,03fh,01fh,00fh,08fh,047h,0a1h,041h,021h,011h,021h,051h,0a1h,051h,001h	; ae5b  ..?...G.A!.!Q.Q.
	defb 005h,001h,009h,015h,0a9h,055h,032h,001h,003h,005h,001h,041h,02dh,011h,009h,085h	; ae6b  .....U2....A-...
	defb 049h,0a5h,0a5h,032h,071h,003h,073h,0e1h,0e3h,0e5h,0c3h,0c5h,043h,089h,0a5h,0c9h	; ae7b  I..2q.s.....C...
	defb 021h,04bh,0a5h,0cbh,0c5h,071h,0adh,0b7h,06bh,055h,0abh,0ddh,0b3h,065h,0a3h,04dh	; ae8b  !K...q..kU...e.M
	defb 0dbh,07dh,0fdh,08dh,01dh,03dh,07dh,0f3h,0e7h,007h,00fh,0ffh,03dh,07dh,0fdh,0edh	; ae9b  .}...=}.....=}..
	defb 0f5h,035h,075h,0f5h,0edh,039h,001h,03dh,0fdh,0f9h,0f1h,0e1h,081h,0ffh,032h,000h	; aeab  .5u..9.=......2.
	defb 007h,0ffh,032h,000h,048h,0ffh,032h,001h,076h,0ffh,032h,000h,040h,032h,068h,02eh	; aebb  ..2.H.2.v.2.@2h.
	defb 032h,038h,012h,032h,068h,00eh,038h,032h,030h,010h,038h,032h,068h,00eh,038h,032h	; aecb  28.2h.820.82h.82
	defb 030h,010h,038h,032h,068h,00eh,038h,032h,030h,010h,038h,032h,068h,00eh,038h,032h	; aedb  0.82h.820.82h.82
	defb 030h,004h,032h,038h,008h,032h,030h,004h,038h,032h,068h,00eh,038h,032h,030h,004h	; aeeb  0.28.20.82h.820.
	defb 032h,038h,008h,032h,030h,004h,038h,032h,068h,00eh,038h,032h,030h,004h,032h,038h	; aefb  28.20.82h.820.28
	defb 008h,032h,030h,004h,038h,032h,068h,00eh,038h,032h,030h,004h,032h,038h,00bh,030h	; af0b  .20.82h.820.28.0
	defb 038h,032h,068h,00eh,038h,032h,030h,004h,032h,038h,00bh,030h,038h,032h,068h,00eh	; af1b  82h.820.28.082h.
	defb 038h,032h,030h,004h,032h,038h,00dh,032h,068h,00eh,038h,032h,030h,004h,032h,038h	; af2b  820.28.2h.820.28
	defb 00bh,020h,038h,032h,068h,00eh,038h,032h,030h,005h,032h,038h,009h,020h,020h,038h	; af3b  . 82h.820.28.  8
	defb 032h,068h,00eh,038h,032h,030h,005h,032h,038h,008h,032h,020h,003h,038h,032h,068h	; af4b  2h.820.28.2 .82h
	defb 00eh,038h,032h,030h,005h,032h,020h,003h,032h,038h,003h,032h,020h,005h,038h,032h	; af5b  .820.2 .28.2 .82
	defb 068h,00eh,032h,038h,012h,032h,068h,000h	; af6b  h.28.2h.

; ----------------------------------------------------------------------
; DATOS fichas_gente: Las fichas de la gente mientras anda; la cinta trae las
;   del final
;   0xaf73..0xafc7  (84 bytes)
DATA_fichas_gente:
	defb 028h,006h,059h,0feh,008h,028h	; af73
	defb 001h,051h,006h,004h,0cdh,0b8h	; af79
	defb 01eh,07ah,0cdh,064h,002h,07bh	; af7f
	defb 0cdh,064h,002h,079h,0cdh,064h	; af85
	defb 002h,0cdh,064h,002h,0cdh,064h	; af8b
	defb 002h,0cdh,064h,002h,0cdh,064h	; af91
	defb 002h,0cdh,064h,002h,07bh,0cdh	; af97
	defb 064h,002h,07ah,0cdh,064h,002h	; af9d
	defb 024h,010h,0d7h,0c9h,021h,040h	; afa3
	defb 0e8h,0afh,077h,02ch,020h,0fch	; afa9
	defb 021h,01dh,08fh,011h,01eh,08fh	; afaf
	defb 001h,032h,000h,077h,0edh,0b0h	; afb5
	defb 021h,0e4h,05fh,022h,0f9h,0e8h	; afbb
	defb 021h,0bdh,060h,022h,0fbh,0e8h	; afc1

; ======================================================================
; CODIGO 0xafc7..0xb02a  (99 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El motor de sonido  =====
; ----------------------------------------------------------------------
empieza_musica:		; Prepara los tres canales con la musica A
	ld hl,0b638h		;afc7   ; que no suene a medias
	ld (hl),000h		;afca
	inc hl			;afcc
	ld (hl),000h		;afcd
	ld c,a			;afcf   ; por 7
	add a,a			;afd0
	add a,c			;afd1
	add a,a			;afd2
	add a,c			;afd3
	ld c,a			;afd4
	ld b,000h		;afd5
	ld hl,0b7e0h		;afd7   ; las musicas
	add hl,bc			;afda
	ld a,(hl)			;afdb   ; su compas
	ld (0b0c6h),a		;afdc   ; guarda cada cuantas imagenes hay nota
	inc hl			;afdf
	ld ix,0b02ah		;afe0   ; los tres canales
	ld c,025h		;afe4   ; 37 bytes cada uno
	ld a,003h		;afe6
empieza_musica_1:
	ld e,(hl)			;afe8   ; la lista de patrones de este canal
	inc hl			;afe9
	ld d,(hl)			;afea
	inc hl			;afeb
	push hl			;afec
	ld (ix+020h),000h		;afed   ; el transporte de este patron: 0
	ld (ix+021h),000h		;aff1   ; las veces que falta el patron: 0
	ld (ix+010h),001h		;aff5   ; lo que queda de la nota: 1
	ld (ix+000h),b		;aff9   ; guarda marcas del canal
	ld (ix+01dh),b		;affc   ; guarda si hay vibrato
	ld (ix+01fh),b		;afff   ; guarda si cede ante los efectos
	ld (ix+003h),e		;b002   ; guarda la lista de patrones
	ld (ix+004h),d		;b005   ; guarda la lista, byte alto
	ex de,hl			;b008
	ld e,(hl)			;b009
	inc hl			;b00a
	ld d,(hl)			;b00b
	ld (ix+005h),002h		;b00c   ; por donde va la lista: 2
	ld (ix+006h),b		;b010   ; guarda por donde va la lista, byte alto
	pop hl			;b013
	ld (ix+001h),e		;b014   ; guarda por donde va el patron
	ld (ix+002h),d		;b017   ; guarda por donde va el patron, byte alto
	add ix,bc		;b01a
	dec a			;b01c
	jr nz,empieza_musica_1		;b01d
	ld (0b33eh),a		;b01f   ; guarda el transporte de toda la musica
	inc a			;b022   ; ya puede sonar
	ld (0b099h),a		;b023   ; guarda imagenes que faltan para la nota siguiente
	ld (0b638h),a		;b026   ; guarda hay musica
	ret			;b029

; ----------------------------------------------------------------------
; DATOS canales: Las tres fichas de 37 bytes, una por canal
;   0xb02a..0xb099  (111 bytes)
DATA_canales:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,009h	; b02a  .....................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,012h	; b04f  .....................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,024h	; b074  ....................................$

; ----------------------------------------------------------------------
; DATOS compas: Las imagenes que faltan para la nota siguiente
;   0xb099..0xb09a  (1 bytes)
DATA_compas:
	defb 000h	; b099

; ======================================================================
; CODIGO 0xb09a..0xb183  (233 bytes)
; ======================================================================


toca:		; Una vez por cuadro: la nota, el efecto y los registros del PSG
	call lleva_efecto		;b09a   ; primero, el efecto
	ld a,(0b638h)		;b09d   ; hay musica
	and a			;b0a0
	jp z,toca_2		;b0a1   ; no hay musica
	ld a,000h		;b0a4
	ld (0b0f2h),a		;b0a6   ; guarda el periodo del ruido que sale
	ld hl,0b099h		;b0a9   ; imagenes que faltan para la nota siguiente
	dec (hl)			;b0ac   ; cada cuantas veces hay nota
	jr nz,toca_1		;b0ad   ; no toca nota nueva
	ld b,(hl)			;b0af
	ld ix,0b02ah		;b0b0   ; la partitura de los tres canales
	call lee_partitura		;b0b4   ; lo siguiente de un canal
	ld ix,0b04fh		;b0b7
	call lee_partitura		;b0bb   ; lo siguiente de un canal
	ld ix,0b074h		;b0be
	call lee_partitura		;b0c2   ; lo siguiente de un canal
	ld a,001h		;b0c5
	ld (0b099h),a		;b0c7   ; guarda imagenes que faltan para la nota siguiente
toca_1:
	ld ix,0b02ah		;b0ca   ; el tono y el volumen de cada canal
	call sonido_del_canal		;b0ce   ; su tono en HL y su volumen en A
	ld (0b41ch),hl		;b0d1   ; guarda periodo del canal A
	ld (0b424h),a		;b0d4   ; guarda volumen del canal A
	ld ix,0b04fh		;b0d7
	call sonido_del_canal		;b0db   ; su tono en HL y su volumen en A
	ld (0b41eh),hl		;b0de   ; guarda periodo del canal B
	ld (0b425h),a		;b0e1   ; guarda volumen del canal B
	ld ix,0b074h		;b0e4
	call sonido_del_canal		;b0e8   ; su tono en HL y su volumen en A
	ld (0b420h),hl		;b0eb   ; guarda periodo del canal C
	ld (0b426h),a		;b0ee   ; guarda volumen del canal C
	ld a,000h		;b0f1
	ld (0b422h),a		;b0f3   ; guarda periodo del ruido
toca_2:
	ld a,(0b639h)		;b0f6   ; el efecto, si lo hay, tapa los canales A y C
	and a			;b0f9
	jr z,toca_3		;b0fa
	ld hl,(0b429h)		;b0fc   ; periodo del efecto en el canal A
	ld (0b41ch),hl		;b0ff   ; guarda periodo del canal A
	ld hl,(0b42dh)		;b102   ; periodo del efecto en el canal C
	ld (0b420h),hl		;b105   ; guarda periodo del canal C
	ld a,(0b42fh)		;b108   ; ruido del efecto
	ld (0b422h),a		;b10b   ; guarda periodo del ruido
	ld a,(0b423h)		;b10e   ; el mezclador
	or 02dh		;b111
	ld hl,0b430h		;b113   ; mezclador del efecto
	and (hl)			;b116
	ld (0b423h),a		;b117   ; guarda el mezclador
	ld a,(0b431h)		;b11a   ; volumen del efecto en A
	ld (0b424h),a		;b11d   ; guarda volumen del canal A
	ld a,(0b433h)		;b120   ; volumen del efecto en C
	ld (0b426h),a		;b123   ; guarda volumen del canal C
toca_3:
	ld a,(0b638h)		;b126   ; ni musica ni efecto: el PSG no se toca
	ld hl,0b639h		;b129   ; hay efecto
	or (hl)			;b12c
	ret z			;b12d
	ld hl,0b427h		;b12e
	ld a,0ffh		;b131
	ld bc,00ba0h		;b133   ; once registros, del 10 al 0
toca_4:
	out (c),b		;b136   ; elige el registro
	inc c			;b138
	outd		;b139   ; su valor, de atras adelante
	dec c			;b13b   ; el registro anterior
	cp b			;b13c   ; hasta pasar del 0
	jr nz,toca_4		;b13d
	ret			;b13f
al_psg:		; El registro D, con E
	ld c,0a0h		;b140   ; el registro
	out (c),d		;b142
	nop			;b144
	inc c			;b145   ; su valor
	out (c),e		;b146
	ret			;b148
calla_psg:		; Los registros, a cero, y los canales cerrados
	ld bc,0060dh		;b149
calla_psg_1:
	ld a,c			;b14c
	out (0a0h),a		;b14d   ; elige el registro del PSG
	dec c			;b14f
	sub a			;b150
	out (0a1h),a		;b151   ; su valor
	djnz calla_psg_1		;b153
	ld a,c			;b155
	out (0a0h),a		;b156   ; elige el registro del PSG
	nop			;b158
	ld a,0bfh		;b159
	out (0a1h),a		;b15b   ; su valor
	ret			;b15d
para_todo:		; Sin musica y sin efecto
	push af			;b15e   ; las guarda todas: se llama desde el menu y la carrera
	push bc			;b15f
	push de			;b160
	push hl			;b161
	push ix		;b162
	call para_de_golpe		;b164   ; fuera musica y efecto
	pop ix		;b167
	pop hl			;b169
	pop de			;b16a
	pop bc			;b16b
	pop af			;b16c
	ret			;b16d
para_de_golpe:		; Lo mismo, sin guardar registros
	xor a			;b16e   ; ni musica
	ld (0b638h),a		;b16f   ; guarda hay musica
	ld (0b639h),a		;b172   ; ni efecto
	call calla_psg		;b175   ; el PSG, callado
	xor a			;b178
	ld (0b424h),a		;b179   ; guarda volumen del canal A
	ld (0b425h),a		;b17c   ; guarda volumen del canal B
	ld (0b426h),a		;b17f   ; guarda volumen del canal C
	ret			;b182

; ----------------------------------------------------------------------
; DATOS ordenes: Lo que hay que sumar para llegar a la rutina de cada orden,
;   de la 0x80 a la 0x91
;   0xb183..0xb195  (18 bytes)
DATA_ordenes:
	defb 09fh,087h,08bh,090h,04eh,07dh,078h,00fh,067h,05fh,024h,00eh,036h,08ch,004h,099h	; b183  ....N}x.g_$.6...
	defb 09eh,0a3h	; b193

; ======================================================================
; CODIGO 0xb195..0xb41c  (647 bytes)
; ======================================================================


orden_fin:		; 0x8E: se acabo la musica
	pop hl			;b195
	jp para_todo		;b196   ; sin musica y sin efecto
orden_otro_patron:		; 0x87: el patron siguiente
	jp otro_patron		;b199   ; pasa al patron siguiente de la lista
orden_tono:		; 0x8A: el canal, con tono
	ld a,(ix+024h)		;b19c   ; los bits de su canal en el mezclador
	ld c,a			;b19f
	and 007h		;b1a0
	ld hl,0b3e7h		;b1a2   ; el mezclador que toca
	xor (hl)			;b1a5
	and c			;b1a6
	xor (hl)			;b1a7
	ld (hl),a			;b1a8
	ld a,001h		;b1a9
	ld (ix+01eh),a		;b1ab   ; guarda si el canal lleva ruido
	jp lee_partitura_1		;b1ae
orden_ruido:		; 0x8B: el canal, con ruido
	ld a,(ix+024h)		;b1b1   ; los bits de su canal en el mezclador
	ld c,a			;b1b4
	and 038h		;b1b5
	ld hl,0b3e7h		;b1b7   ; el mezclador que toca
	xor (hl)			;b1ba
	and c			;b1bb
	xor (hl)			;b1bc
	ld (hl),a			;b1bd
	xor a			;b1be
	ld (ix+01eh),a		;b1bf   ; guarda si el canal lleva ruido
	jp lee_partitura_1		;b1c2
orden_los_dos:		; 0x8C: tono y ruido
	ld hl,0b3e7h		;b1c5   ; el mezclador que toca
	ld a,(ix+024h)		;b1c8   ; los bits de su canal en el mezclador
	cpl			;b1cb
	and (hl)			;b1cc
	ld (hl),a			;b1cd
	ld a,001h		;b1ce
	ld (ix+01eh),a		;b1d0   ; guarda si el canal lleva ruido
	jr lee_partitura_1		;b1d3
orden_desliza:		; 0x84: el tono se va corriendo
	ld a,(de)			;b1d5
	inc de			;b1d6
	ld (ix+007h),b		;b1d7   ; guarda lo que se ha corrido el tono
	ld (ix+008h),b		;b1da   ; guarda lo que se ha corrido, byte alto
	ld (ix+00dh),a		;b1dd   ; guarda lo que se corre el tono cada vez
	set 2,(ix+000h)		;b1e0   ; pone el bit 2 de: marcas del canal
	ld a,(de)			;b1e4
	ld (ix+00eh),a		;b1e5   ; guarda cuanto tarda en correrse
	inc de			;b1e8
	jr lee_partitura_1		;b1e9
orden_transporte:		; 0x89: suma a todas las notas
	ld a,(de)			;b1eb
	inc de			;b1ec
	ld (sonido_del_canal_2+1),a		;b1ed   ; guarda el transporte de toda la musica
	jr lee_partitura_1		;b1f0
orden_vibrato:		; 0x88: cuanto y como de deprisa
	ld a,(de)			;b1f2
	ld (ix+01bh),a		;b1f3   ; guarda el paso del vibrato
	inc de			;b1f6
	ld a,(de)			;b1f7
	ld (ix+01ah),a		;b1f8   ; guarda la anchura del vibrato
	inc de			;b1fb
	ld (ix+01ch),a		;b1fc   ; guarda por donde va el vibrato
	jr lee_partitura_1		;b1ff
orden_sube:		; 0x86: la nota sube medio tono cada vez
	set 7,(ix+000h)		;b201   ; pone el bit 7 de: marcas del canal
orden_baja:		; 0x85: la nota baja medio tono cada vez
	set 3,(ix+000h)		;b205   ; pone el bit 3 de: marcas del canal
	jr lee_partitura_1		;b209
orden_sin_vibrato:		; 0x81
	ld (ix+01dh),b		;b20b   ; guarda si hay vibrato
	jr lee_partitura_1		;b20e
orden_con_vibrato:		; 0x82
	ld (ix+01dh),040h		;b210   ; si hay vibrato: 64
	jr lee_partitura_1		;b214
orden_vibrato_medio:		; 0x83: a mitad de ritmo
	ld (ix+01dh),0c0h		;b216   ; si hay vibrato: 192
	jr lee_partitura_1		;b21a
orden_marca:		; 0x8D
	set 1,(ix+000h)		;b21c   ; pone el bit 1 de: marcas del canal
	jr lee_partitura_1		;b220
orden_silencio:		; 0x80: silencio lo que dure la nota
	ld (ix+013h),b		;b222   ; guarda el volumen
	res 5,(ix+000h)		;b225   ; quita el bit 5 de: marcas del canal
	jr lee_partitura_3		;b229
orden_sigue:		; 0x8F: la nota anterior sigue
	res 5,(ix+000h)		;b22b   ; quita el bit 5 de: marcas del canal
	jr lee_partitura_3		;b22f
orden_cede:		; 0x90: el canal cede ante los efectos
	ld (ix+01fh),0ffh		;b231   ; si cede ante los efectos: 255
	jr lee_partitura_1		;b235
orden_no_cede:		; 0x91
	ld (ix+01fh),b		;b237   ; guarda si cede ante los efectos
	jr lee_partitura_1		;b23a
lee_partitura:		; Lo siguiente de un canal, si ha acabado su nota
	dec (ix+010h)		;b23c   ; lo que queda de la nota
	jr nz,lee_partitura_5		;b23f   ; no ha acabado
	ld (ix+000h),b		;b241   ; guarda marcas del canal
	ld e,(ix+001h)		;b244   ; por donde va
	ld d,(ix+002h)		;b247   ; por donde va el patron, byte alto
lee_partitura_1:
	ld a,(de)			;b24a   ; una nota o una orden
	inc de			;b24b
	and a			;b24c
	jp m,lee_partitura_7		;b24d
	add a,(ix+020h)		;b250   ; la nota, con el transporte de su patron
	ld (ix+012h),a		;b253   ; guarda la nota
	bit 0,(ix+01eh)		;b256   ; mira el bit 0 de: si el canal lleva ruido
	jr z,lee_partitura_2		;b25a
	ld (0b0a5h),a		;b25c   ; guarda el periodo del ruido
lee_partitura_2:
	ld l,(ix+009h)		;b25f   ; el arpegio
	ld h,(ix+00ah)		;b262   ; el arpegio, byte alto
	ld (ix+00bh),l		;b265   ; guarda por donde va el arpegio
	ld (ix+00ch),h		;b268   ; guarda por donde va el arpegio, byte alto
	ld l,(ix+014h)		;b26b   ; la envolvente
	ld (ix+016h),l		;b26e   ; guarda por donde va la envolvente
	ld h,(ix+015h)		;b271   ; la envolvente, byte alto
	ld (ix+017h),h		;b274   ; guarda por donde va la envolvente, byte alto
	ld a,(hl)			;b277
	ld (ix+018h),a		;b278   ; guarda el volumen de este paso
	ld (ix+013h),a		;b27b   ; guarda el volumen
	ld a,(ix+00fh)		;b27e   ; el ritmo de la envolvente
	ld (ix+019h),a		;b281   ; guarda lo que queda de este paso
	set 5,(ix+000h)		;b284   ; pone el bit 5 de: marcas del canal
lee_partitura_3:
	ld a,(ix+011h)		;b288   ; lo que duran las notas
	ld (ix+010h),a		;b28b   ; guarda lo que queda de la nota
	ld (ix+002h),d		;b28e   ; guarda por donde va el patron, byte alto
	ld (ix+001h),e		;b291   ; guarda por donde va el patron
	ld a,(ix+01fh)		;b294   ; si cede ante los efectos
	and a			;b297
	jr z,lee_partitura_4		;b298
	ld a,(0b639h)		;b29a   ; hay efecto
	and a			;b29d
	jr nz,lee_partitura_4		;b29e
	ld (ix+01fh),0ffh		;b2a0   ; si cede ante los efectos: 255
lee_partitura_4:
	ret			;b2a4
lee_partitura_5:
	ld a,(ix+000h)		;b2a5   ; nota que sube o baja sola
	bit 3,a		;b2a8
	ret z			;b2aa
	rla			;b2ab
	jr nc,lee_partitura_6		;b2ac
	inc (ix+012h)		;b2ae   ; la nota, uno mas
	ret			;b2b1
lee_partitura_6:
	dec (ix+012h)		;b2b2   ; la nota, uno menos
	ret			;b2b5
lee_partitura_7:
	cp 0b8h		;b2b6   ; las ordenes sueltas, de la 0x80 a la 0x91
	jr c,lee_partitura_11		;b2b8
	add a,020h		;b2ba   ; 0xE0-0xFF: duracion
	jr c,lee_partitura_9		;b2bc
	add a,010h		;b2be   ; 0xD0-0xDF: envolvente
	jr c,lee_partitura_10		;b2c0
	add a,010h		;b2c2   ; 0xB8-0xBF: compas
	jr nc,lee_partitura_8		;b2c4
	ld c,a			;b2c6
	ld hl,0b4f5h		;b2c7   ; 0xC0-0xCF: arpegio
	add hl,bc			;b2ca
	ld c,(hl)			;b2cb
	add hl,bc			;b2cc
	ld (ix+00bh),l		;b2cd   ; guarda por donde va el arpegio
	ld (ix+009h),l		;b2d0   ; guarda el arpegio
	ld (ix+00ch),h		;b2d3   ; guarda por donde va el arpegio, byte alto
	ld (ix+00ah),h		;b2d6   ; guarda el arpegio, byte alto
	jp lee_partitura_1		;b2d9
lee_partitura_8:
	add a,009h		;b2dc
	ld (0b0c6h),a		;b2de   ; guarda cada cuantas imagenes hay nota
	jp lee_partitura_1		;b2e1
lee_partitura_9:
	inc a			;b2e4
	ld (ix+011h),a		;b2e5   ; guarda lo que duran las notas
	jp lee_partitura_1		;b2e8
lee_partitura_10:
	ld hl,0b52ah		;b2eb   ; las direcciones de las envolventes
	add a,a			;b2ee
	ld c,a			;b2ef
	add hl,bc			;b2f0
	ld a,(hl)			;b2f1
	inc hl			;b2f2
	ld h,(hl)			;b2f3
	ld l,a			;b2f4
	ld (ix+014h),l		;b2f5   ; guarda la envolvente
	ld (ix+015h),h		;b2f8   ; guarda la envolvente, byte alto
	dec hl			;b2fb
	ld a,(hl)			;b2fc
	ld (ix+00fh),a		;b2fd   ; guarda el ritmo de la envolvente
	jp lee_partitura_1		;b300
lee_partitura_11:
	ld hl,0b103h		;b303   ; las ordenes, por su tabla
	ld c,a			;b306
	add hl,bc			;b307
	ld c,(hl)			;b308
	add hl,bc			;b309
	jp (hl)			;b30a
sonido_del_canal:		; Su tono en HL y su volumen en A
	ld c,(ix+000h)		;b30b   ; marcas del canal
	bit 5,c		;b30e
	jr z,sonido_del_canal_2		;b310   ; la envolvente
	ld a,(ix+019h)		;b312   ; lo que queda de este paso
	sub 001h		;b315
	ld (ix+019h),a		;b317   ; guarda lo que queda de este paso
	jr nc,sonido_del_canal_1		;b31a
	ld a,(ix+00fh)		;b31c   ; el ritmo de la envolvente
	ld (ix+019h),a		;b31f   ; guarda lo que queda de este paso
	ld l,(ix+016h)		;b322   ; por donde va la envolvente
	ld h,(ix+017h)		;b325   ; por donde va la envolvente, byte alto
	inc hl			;b328
	ld a,(hl)			;b329
	and a			;b32a
	jp m,sonido_del_canal_1		;b32b
	ld (ix+016h),l		;b32e   ; guarda por donde va la envolvente
	ld (ix+017h),h		;b331   ; guarda por donde va la envolvente, byte alto
	ld (ix+018h),a		;b334   ; guarda el volumen de este paso
sonido_del_canal_1:
	ld a,(ix+018h)		;b337   ; el volumen de este paso
	ld (ix+013h),a		;b33a   ; guarda el volumen
sonido_del_canal_2:
	ld a,000h		;b33d   ; suma el arpegio
	add a,(ix+012h)		;b33f   ; la nota
	ld b,a			;b342
	ld l,(ix+00bh)		;b343   ; por donde va el arpegio
	ld h,(ix+00ch)		;b346   ; por donde va el arpegio, byte alto
	ld a,(hl)			;b349
	inc hl			;b34a
	and a			;b34b
	jp p,sonido_del_canal_3		;b34c
	ld l,(ix+009h)		;b34f   ; el arpegio
	ld h,(ix+00ah)		;b352   ; el arpegio, byte alto
	and 07fh		;b355
sonido_del_canal_3:
	ld (ix+00bh),l		;b357   ; guarda por donde va el arpegio
	ld (ix+00ch),h		;b35a   ; guarda por donde va el arpegio, byte alto
	add a,b			;b35d
	ld hl,0b435h		;b35e   ; la tabla de los tonos
	ld d,000h		;b361
	add a,a			;b363
	ld e,a			;b364
	add hl,de			;b365
	ld e,(hl)			;b366
	inc hl			;b367   ; con vibrato?
	ld d,(hl)			;b368
	ld l,(ix+01dh)		;b369   ; si hay vibrato
	bit 6,l		;b36c
	jr z,sonido_del_canal_11		;b36e
	ld h,a			;b370
	ld b,(ix+01ah)		;b371   ; la anchura del vibrato
	sla b		;b374
	bit 7,l		;b376
	ld a,(ix+01ch)		;b378   ; por donde va el vibrato
	jr z,sonido_del_canal_4		;b37b
	bit 0,c		;b37d
	jr nz,sonido_del_canal_7		;b37f
sonido_del_canal_4:
	bit 5,l		;b381
	jr nz,sonido_del_canal_5		;b383
	sub (ix+01bh)		;b385   ; el paso del vibrato
	jr nc,sonido_del_canal_6		;b388
	set 5,(ix+01dh)		;b38a   ; pone el bit 5 de: si hay vibrato
	sub a			;b38e
	jr sonido_del_canal_6		;b38f
sonido_del_canal_5:
	add a,(ix+01bh)		;b391   ; el paso del vibrato
	cp b			;b394
	jr c,sonido_del_canal_6		;b395
	res 5,(ix+01dh)		;b397   ; quita el bit 5 de: si hay vibrato
	ld a,b			;b39b
sonido_del_canal_6:
	ld (ix+01ch),a		;b39c   ; guarda por donde va el vibrato
sonido_del_canal_7:
	ex de,hl			;b39f   ; el centro del vibrato
	srl b		;b3a0   ; la mitad de su anchura
	sub b			;b3a2   ; lo que toca ahora
	ld e,a			;b3a3
	ld a,d			;b3a4
	ld d,000h		;b3a5   ; con signo
	jr nc,sonido_del_canal_8		;b3a7
	dec d			;b3a9   ; negativo
sonido_del_canal_8:
	add a,0a0h		;b3aa   ; cada octava por debajo dobla el vibrato
	jr c,sonido_del_canal_10		;b3ac
sonido_del_canal_9:
	sla e		;b3ae   ; el doble
	rl d		;b3b0
	add a,018h		;b3b2   ; una octava mas
	jr nc,sonido_del_canal_9		;b3b4   ; hasta la suya
sonido_del_canal_10:
	add hl,de			;b3b6
	ex de,hl			;b3b7
sonido_del_canal_11:
	ld a,c			;b3b8   ; con desliz?
	xor 001h		;b3b9
	ld (ix+000h),a		;b3bb   ; guarda marcas del canal
	bit 2,c		;b3be
	jr z,sonido_del_canal_14		;b3c0
	ld b,(ix+00eh)		;b3c2   ; cuanto tarda en correrse
	djnz sonido_del_canal_13		;b3c5
	ld c,(ix+00dh)		;b3c7   ; lo que se corre el tono cada vez
	bit 7,c		;b3ca
	jr z,sonido_del_canal_12		;b3cc
	dec b			;b3ce
sonido_del_canal_12:
	ld l,(ix+007h)		;b3cf   ; lo que se ha corrido el tono
	ld h,(ix+008h)		;b3d2   ; lo que se ha corrido, byte alto
	add hl,bc			;b3d5
	ld (ix+007h),l		;b3d6   ; guarda lo que se ha corrido el tono
	ld (ix+008h),h		;b3d9   ; guarda lo que se ha corrido, byte alto
	add hl,de			;b3dc
	ex de,hl			;b3dd
	jr sonido_del_canal_14		;b3de
sonido_del_canal_13:
	ld (ix+00eh),b		;b3e0   ; guarda cuanto tarda en correrse
sonido_del_canal_14:
	cpl			;b3e3   ; con ruido?
	and 003h		;b3e4
	ld a,0b8h		;b3e6
	jr nz,sonido_del_canal_15		;b3e8
	ld a,(0b0a5h)		;b3ea   ; el periodo del ruido
	xor 008h		;b3ed
	ld (0b0f2h),a		;b3ef   ; guarda el periodo del ruido que sale
	ld a,007h		;b3f2
sonido_del_canal_15:
	ld hl,0b423h		;b3f4   ; cambia solo los dos bits de su canal
	xor (hl)			;b3f7
	and (ix+024h)		;b3f8   ; los bits de su canal en el mezclador
	xor (hl)			;b3fb
	ld (hl),a			;b3fc
	ld a,(ix+01fh)		;b3fd   ; si cede ante los efectos
	and a			;b400
	jp p,sonido_del_canal_16		;b401
	and 07fh		;b404
	ld (ix+01fh),a		;b406   ; guarda si cede ante los efectos
	ld a,(ix+024h)		;b409   ; los bits de su canal en el mezclador
	and 038h		;b40c
	xor 0ffh		;b40e
	and (hl)			;b410
	ld (hl),a			;b411
	ld a,041h		;b412
	ld (0b0f2h),a		;b414   ; guarda el periodo del ruido que sale
sonido_del_canal_16:
	ex de,hl			;b417
	ld a,(ix+013h)		;b418   ; el volumen
	ret			;b41b

; ----------------------------------------------------------------------
; DATOS al_registro: Lo que ira a los registros del 0 al 10 del PSG
;   0xb41c..0xb429  (13 bytes)
DATA_al_registro:
	defb 000h,000h,000h,000h,000h,000h,000h,0bfh,00fh,00fh,00fh,000h,000h	; b41c  .............

; ----------------------------------------------------------------------
; DATOS del_efecto: Los registros del efecto
;   0xb429..0xb435  (12 bytes)
DATA_del_efecto:
	defb 000h,000h,000h,000h,000h,000h,000h,0bfh,010h,000h,010h,000h	; b429  ............

; ----------------------------------------------------------------------
; DATOS tonos: El periodo de las 96 notas, en ocho octavas
;   0xb435..0xb4f5  (192 bytes)
DATA_tonos:
	defw 00ef8h,00e10h,00d60h,00c80h,00bd8h,00b28h,00a88h,009f0h,00960h,008e0h,00858h,007e0h	; b435
	defw 0077ch,00708h,006b0h,00640h,005ech,00594h,00544h,004f8h,004b0h,00470h,0042ch,003f0h	; b44d
	defw 003beh,00384h,00358h,00320h,002f6h,002cah,002a2h,0027ch,00258h,00238h,00216h,001f8h	; b465
	defw 001dfh,001c2h,001ach,00190h,0017bh,00165h,00151h,0013eh,0012ch,0011ch,0010bh,000fch	; b47d
	defw 000efh,000e1h,000d6h,000c8h,000bdh,000b2h,000a8h,0009fh,00096h,0008eh,00085h,0007eh	; b495
	defw 00077h,00070h,0006bh,00064h,0005eh,00059h,00054h,0004fh,0004bh,00047h,00042h,0003fh	; b4ad
	defw 0003bh,00038h,00035h,00032h,0002fh,0002ch,0002ah,00027h,00025h,00023h,00021h,0001fh	; b4c5
	defw 0001dh,0001ch,0001ah,00019h,00017h,00016h,00015h,00013h,00012h,00011h,00010h,0000fh	; b4dd

; ----------------------------------------------------------------------
; DATOS arpegios: Donde empieza cada arpegio, y los arpegios: lo que se suma a
;   la nota en cada paso
;   0xb4f5..0xb52a  (53 bytes)
DATA_arpegios:
	defb 007h,007h,009h,01ch,02ah,02bh,02dh,080h,000h,005h,087h,013h,012h,011h,010h,00fh	; b4f5  ....*+-.........
	defb 00eh,00dh,00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h,080h,00ch	; b505  ................
	defb 00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,08ch	; b515  ................
	defb 000h,005h,088h,018h,080h	; b525

; ----------------------------------------------------------------------
; DATOS envolventes: Las direcciones de las envolventes, y las envolventes de
;   volumen: ritmo, valores y 0x87
;   0xb52a..0xb5c3  (153 bytes)
DATA_envolventes:
	defb 041h,0b5h,04dh,0b5h,058h,0b5h,063h,0b5h,06dh,0b5h,080h,0b5h,08ah,0b5h,095h,0b5h	; b52a  A.M.X.c.m.......
	defb 0a1h,0b5h,0abh,0b5h,0b5h,0b5h,000h,00ch,00dh,00eh,00dh,00ch,00bh,00ah,009h,008h	; b53a  ................
	defb 006h,087h,001h,00fh,00fh,00eh,00dh,00ch,00bh,009h,008h,005h,087h,001h,00ch,00eh	; b54a  ................
	defb 00dh,00ah,009h,008h,006h,005h,006h,087h,002h,00fh,00eh,00dh,00ch,00ah,009h,008h	; b55a  ................
	defb 007h,087h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh,00eh,00dh,00ch,00bh	; b56a  ................
	defb 00ah,009h,008h,007h,087h,001h,00fh,00eh,00dh,00ch,00bh,00ah,009h,008h,087h,000h	; b57a  ................
	defb 00fh,00eh,00dh,00bh,00ah,009h,008h,006h,005h,087h,001h,00ch,00eh,00fh,00fh,00eh	; b58a  ................
	defb 00dh,00ch,00bh,00ah,009h,087h,000h,00ch,00dh,00ch,00bh,00ah,009h,008h,000h,087h	; b59a  ................
	defb 001h,00ch,00dh,00eh,00fh,00eh,00dh,00bh,00ah,087h,002h,00fh,00eh,00ch,00bh,00ah	; b5aa  ................
	defb 009h,008h,005h,004h,003h,002h,001h,000h,087h	; b5ba  .........

; ======================================================================
; CODIGO 0xb5c3..0xb638  (117 bytes)
; ======================================================================


otro_patron:		; Pasa al patron siguiente de la lista
	ld c,(ix+005h)		;b5c3   ; por donde va la lista
	ld b,(ix+006h)		;b5c6   ; por donde va la lista, byte alto
otro_patron_1:
	ld l,(ix+003h)		;b5c9   ; la lista de patrones
	ld h,(ix+004h)		;b5cc   ; la lista, byte alto
	add hl,bc			;b5cf   ; se repite?
	ld a,(ix+021h)		;b5d0   ; las veces que falta el patron
	dec a			;b5d3
	jp m,otro_patron_2		;b5d4
	ld (ix+021h),a		;b5d7   ; guarda las veces que falta el patron
	ld e,(ix+022h)		;b5da   ; el patron que se repite
	ld d,(ix+023h)		;b5dd   ; el patron que se repite, byte alto
	jr nz,otro_patron_4		;b5e0
	inc bc			;b5e2
	inc bc			;b5e3
	jr otro_patron_1		;b5e4
otro_patron_2:
	ld (ix+020h),000h		;b5e6   ; una palabra 0: al principio de la lista
otro_patron_3:
	ld a,(hl)			;b5ea
	inc hl			;b5eb
	ld d,(hl)			;b5ec
	ld e,a			;b5ed
	or d			;b5ee
	jr nz,otro_patron_5		;b5ef
	ld l,(ix+003h)		;b5f1   ; la lista de patrones
	ld h,(ix+004h)		;b5f4   ; la lista, byte alto
	ld bc,00002h		;b5f7
	ld e,(hl)			;b5fa
	inc hl			;b5fb
	ld d,(hl)			;b5fc
otro_patron_4:
	ld (ix+005h),c		;b5fd   ; guarda por donde va la lista
	ld (ix+006h),b		;b600   ; guarda por donde va la lista, byte alto
	ld b,000h		;b603
	jp lee_partitura_1		;b605
otro_patron_5:
	dec de			;b608   ; una palabra 1: cambia el transporte
	ld a,d			;b609
	or e			;b60a
	jr nz,otro_patron_6		;b60b
	inc hl			;b60d
	ld a,(hl)			;b60e
	ld (ix+020h),a		;b60f   ; guarda el transporte de este patron
	inc hl			;b612
	inc bc			;b613
	inc bc			;b614
	inc bc			;b615
	inc de			;b616
	jr otro_patron_3		;b617
otro_patron_6:
	dec de			;b619   ; una palabra 2: repite el patron que sigue
	ld a,d			;b61a
	or e			;b61b
	inc de			;b61c
	inc de			;b61d
	jr nz,otro_patron_7		;b61e
	inc hl			;b620
	ld a,(hl)			;b621
	ld (ix+021h),a		;b622   ; guarda las veces que falta el patron
	inc hl			;b625
	ld e,(hl)			;b626
	ld (ix+022h),e		;b627   ; guarda el patron que se repite
	inc hl			;b62a
	ld d,(hl)			;b62b
	ld (ix+023h),d		;b62c   ; guarda el patron que se repite, byte alto
	inc bc			;b62f
	inc bc			;b630
	inc bc			;b631
	jr otro_patron_4		;b632
otro_patron_7:
	inc bc			;b634
	inc bc			;b635
	jr otro_patron_4		;b636

; ----------------------------------------------------------------------
; DATOS en_marcha: Hay musica, y hay efecto
;   0xb638..0xb63a  (2 bytes)
DATA_en_marcha:
	defb 000h,000h	; b638

; ======================================================================
; CODIGO 0xb63a..0xb729  (239 bytes)
; ======================================================================


empieza_efecto:		; Copia la ficha del efecto A y lo dispara
	ld hl,0b639h		;b63a   ; que no suene a medias
	ld (hl),000h		;b63d
	ld hl,0b729h		;b63f   ; los siete efectos
	add a,a			;b642   ; por dos
	add a,l			;b643
	ld l,a			;b644
	jr nc,empieza_efecto_1		;b645
	inc h			;b647
empieza_efecto_1:
	ld e,(hl)			;b648
	inc hl			;b649
	ld d,(hl)			;b64a
	ld b,011h		;b64b   ; 17 bytes
	ld hl,0b7aeh		;b64d   ; repeticiones del efecto
empieza_efecto_2:
	ld a,(de)			;b650
	ld (hl),a			;b651
	inc hl			;b652
	inc de			;b653
	djnz empieza_efecto_2		;b654
	ld a,(0b7afh)		;b656   ; lo que dura un tramo del efecto
	ld (0b7bfh),a		;b659   ; guarda lo que queda del tramo
	ld hl,(0b7b0h)		;b65c   ; periodo de partida en A
	ld (0b429h),hl		;b65f   ; guarda periodo del efecto en el canal A
	ld de,(0b7b2h)		;b662   ; periodo de partida en C
	ld (0b42dh),de		;b666   ; guarda periodo del efecto en el canal C
	ld a,l			;b66a
	ld (0b42fh),a		;b66b   ; guarda ruido del efecto
	ld a,(0b7b5h)		;b66e   ; el mezclador del efecto
	ld (0b430h),a		;b671   ; guarda mezclador del efecto
	ld a,(0b7b4h)		;b674   ; periodo de la envolvente
	ld e,a			;b677
	ld d,00ch		;b678
	call al_psg		;b67a   ; el registro D
	ld a,(0b7beh)		;b67d   ; la forma de la envolvente
	ld e,a			;b680
	ld d,00dh		;b681
	call al_psg		;b683   ; el registro D
	ld hl,0b639h		;b686   ; hay efecto
	inc (hl)			;b689
	ret			;b68a
lleva_efecto:		; Un cuadro del efecto
	call azar_del_sonido		;b68b   ; un numero al azar
	ld a,(0b639h)		;b68e   ; hay efecto
	and a			;b691
	ret z			;b692
	ld a,(0b7aeh)		;b693   ; repeticiones del efecto
	and a			;b696   ; se han acabado las repeticiones?
	jr nz,lleva_efecto_1		;b697
	ld (0b639h),a		;b699   ; guarda hay efecto
	jp calla_psg		;b69c   ; los registros
lleva_efecto_1:
	dec a			;b69f
	ld (0b7aeh),a		;b6a0   ; guarda repeticiones del efecto
	ld a,(0b7bfh)		;b6a3   ; lo que queda del tramo
	and a			;b6a6
	jr nz,lleva_efecto_3		;b6a7   ; quedan tramos?
	ld a,(0b7bch)		;b6a9   ; tramos que quedan
	and a			;b6ac
	ret z			;b6ad
	dec a			;b6ae
	ld (0b7bch),a		;b6af   ; guarda tramos que quedan
	ld a,(0b7afh)		;b6b2   ; lo que dura un tramo del efecto
	ld (0b7bfh),a		;b6b5   ; guarda lo que queda del tramo
	ld a,(0b7bdh)		;b6b8   ; si el tramo siguiente empieza en un tono al azar
	and a			;b6bb   ; con un tono al azar?
	jr z,lleva_efecto_2		;b6bc
	ld a,(0b7dch)		;b6be   ; el numero al azar del sonido
lleva_efecto_2:
	ld b,a			;b6c1
	ld a,(0b7b0h)		;b6c2   ; periodo de partida en A
	add a,b			;b6c5
	ld (0b429h),a		;b6c6   ; guarda periodo del efecto en el canal A
	ld a,(0b7b1h)		;b6c9   ; periodo de partida en A, byte alto
	add a,b			;b6cc
	and 00fh		;b6cd
	ld (0b42ah),a		;b6cf
	ld hl,(0b7b2h)		;b6d2   ; periodo de partida en C
	ld (0b42dh),hl		;b6d5   ; guarda periodo del efecto en el canal C
lleva_efecto_3:
	ld hl,0b7bfh		;b6d8   ; mueve el tono de A
	dec (hl)			;b6db
	ld a,(0b7bah)		;b6dc   ; hacia donde cambia el de A
	and a			;b6df
	jr z,lleva_efecto_5		;b6e0
	jp p,lleva_efecto_4		;b6e2
	ld hl,(0b429h)		;b6e5   ; periodo del efecto en el canal A
	ld de,(0b7b6h)		;b6e8   ; cuanto cambia el periodo en A
	add hl,de			;b6ec
	ld (0b429h),hl		;b6ed   ; guarda periodo del efecto en el canal A
	jr lleva_efecto_5		;b6f0
lleva_efecto_4:
	ld hl,(0b429h)		;b6f2   ; periodo del efecto en el canal A
	ld de,(0b7b6h)		;b6f5   ; cuanto cambia el periodo en A
	and a			;b6f9
	sbc hl,de		;b6fa
	ld (0b429h),hl		;b6fc   ; guarda periodo del efecto en el canal A
lleva_efecto_5:
	ld a,(0b7bbh)		;b6ff   ; mueve el tono de C
	and a			;b702
	jr z,lleva_efecto_7		;b703
	jp p,lleva_efecto_6		;b705
	ld hl,(0b42dh)		;b708   ; periodo del efecto en el canal C
	ld de,(0b7b8h)		;b70b   ; cuanto cambia el periodo en C
	add hl,de			;b70f
	ld (0b42dh),hl		;b710   ; guarda periodo del efecto en el canal C
	jr lleva_efecto_7		;b713
lleva_efecto_6:
	ld hl,(0b42dh)		;b715   ; periodo del efecto en el canal C
	ld de,(0b7b8h)		;b718   ; cuanto cambia el periodo en C
	and a			;b71c
	sbc hl,de		;b71d
	ld (0b42dh),hl		;b71f   ; guarda periodo del efecto en el canal C
lleva_efecto_7:
	ld a,(0b429h)		;b722   ; el ruido sigue al tono de A
	ld (0b42fh),a		;b725   ; guarda ruido del efecto
	ret			;b728

; ----------------------------------------------------------------------
; DATOS efectos: Las direcciones de los siete efectos
;   0xb729..0xb737  (14 bytes)
DATA_efectos:
	defw 0b737h,0b748h,0b759h,0b76ah,0b77bh,0b78ch,0b79dh	; b729

; ----------------------------------------------------------------------
; DATOS fichas_efectos: Siete efectos de 17 bytes: repeticiones, tramo, tonos,
;   envolvente, mezclador, cambios y forma
;   0xb737..0xb7ae  (119 bytes)
DATA_fichas_efectos:
	defb 007h,003h,020h,000h,017h,001h,01eh,0fah,020h,000h,010h,002h,0ffh,001h,00ah,000h,000h	; b737  .. ..... ........
	defb 006h,00fh,0ffh,0ffh,0e0h,0ffh,019h,0f2h,030h,000h,02dh,000h,0ffh,0ffh,001h,000h,000h	; b748  ........0.-......
	defb 023h,0ffh,000h,004h,020h,004h,064h,0fah,022h,000h,022h,000h,0ffh,0ffh,002h,000h,000h	; b759  #... .d."."......
	defb 005h,00ah,040h,005h,080h,001h,064h,0fah,010h,000h,0e0h,000h,0ffh,0ffh,000h,000h,000h	; b76a  ..@...d..........
	defb 011h,003h,008h,000h,017h,000h,01eh,0fah,012h,006h,010h,000h,0ffh,0ffh,00ah,000h,000h	; b77b  .................
	defb 00fh,0ffh,084h,001h,015h,002h,014h,0f2h,045h,003h,080h,001h,0ffh,0ffh,0ffh,014h,000h	; b78c  ........E........
	defb 01eh,0ffh,012h,000h,005h,000h,014h,0f3h,001h,008h,000h,008h,001h,001h,0ffh,000h,000h	; b79d  .................

; ----------------------------------------------------------------------
; DATOS efecto: El efecto que suena
;   0xb7ae..0xb7c1  (19 bytes)
DATA_efecto:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7ae  ................
	defb 000h,000h,000h	; b7be

; ======================================================================
; CODIGO 0xb7c1..0xb7dc  (27 bytes)
; ======================================================================


azar_del_sonido:		; Un numero al azar, con un registro de 32 bits
	ld a,(0b7dch)		;b7c1   ; el numero al azar del sonido
	and 048h		;b7c4
	adc a,038h		;b7c6
	sla a		;b7c8
	sla a		;b7ca
	ld hl,0b7dfh		;b7cc   ; el numero al azar del sonido, el ultimo byte
	rl (hl)		;b7cf
	dec hl			;b7d1
	rl (hl)		;b7d2
	dec hl			;b7d4
	rl (hl)		;b7d5
	dec hl			;b7d7
	rl (hl)		;b7d8
	ld a,(hl)			;b7da
	ret			;b7db

; ----------------------------------------------------------------------
; DATOS semilla_del_sonido: Los 32 bits
;   0xb7dc..0xb7e0  (4 bytes)
DATA_semilla_del_sonido:
	defb 0ffh,080h,01bh,034h	; b7dc

; ----------------------------------------------------------------------
; DATOS musicas: Las cinco musicas: el compas y las listas de los tres canales
;   0xb7e0..0xb803  (35 bytes)
DATA_musicas:
	defb 005h,003h,0b8h,02ah,0b8h,059h,0b8h	; b7e0
	defb 005h,0e1h,0b9h,0f2h,0b9h,000h,0bah	; b7e7
	defb 005h,055h,0bah,059h,0bah,05dh,0bah	; b7ee
	defb 005h,0b7h,0bah,0bdh,0bah,0c1h,0bah	; b7f5
	defb 005h,0dfh,0bah,0e5h,0bah,0eeh,0bah	; b7fc

; ----------------------------------------------------------------------
; DATOS partituras: Las listas de patrones y los patrones
;   0xb803..0xbb08  (773 bytes)
DATA_partituras:
	defb 0d4h,0b8h,0d4h,0b8h,0e9h,0b8h,022h,0b9h,022h,0b9h,062h,0b9h,069h,0b9h,062h,0b9h	; b803  ......".".b.i.b.
	defb 069h,0b9h,022h,0b9h,022h,0b9h,062h,0b9h,069h,0b9h,062h,0b9h,069h,0b9h,098h,0b9h	; b813  i.".".b.i.b.i...
	defb 002h,000h,003h,0ceh,0b9h,000h,000h,098h,0b8h,002h,000h,00bh,098h,0b8h,046h,0b9h	; b823  ..............F.
	defb 001h,000h,0feh,046h,0b9h,046h,0b9h,001h,000h,0feh,046h,0b9h,002h,000h,004h,098h	; b833  ...F.F....F.....
	defb 0b8h,046h,0b9h,001h,000h,0feh,046h,0b9h,046h,0b9h,001h,000h,0feh,046h,0b9h,002h	; b843  .F....F.F....F..
	defb 000h,003h,098h,0b8h,000h,000h,079h,0b8h,002h,000h,02fh,079h,0b8h,002h,000h,010h	; b853  ......y.../y....
	defb 06fh,0b9h,002h,000h,010h,079h,0b8h,002h,000h,010h,06fh,0b9h,002h,000h,00ch,079h	; b863  o....y....o....y
	defb 0b8h,000h,000h,0ffh,080h,087h,0d0h,0c1h,08ah,081h,091h,0e3h,038h,0d3h,08ch,0c2h	; b873  ............8...
	defb 0e1h,013h,0d0h,0c1h,08ah,0e1h,038h,038h,08ch,0d3h,0c2h,0e1h,011h,013h,0d0h,0c1h	; b883  ......88........
	defb 08ah,0e0h,038h,038h,087h,0d1h,08ah,088h,002h,002h,082h,0c3h,090h,0e1h,014h,014h	; b893  ..88............
	defb 012h,0e3h,014h,0d2h,0c4h,081h,0e1h,031h,036h,038h,0e3h,03ah,0e1h,038h,0e3h,036h	; b8a3  .......168.:.8.6
	defb 0d1h,0c3h,082h,0e1h,00dh,00fh,012h,014h,014h,012h,0e3h,014h,0d2h,0c4h,081h,0e1h	; b8b3  ................
	defb 036h,038h,03ah,0e3h,03bh,0e1h,03ah,0e3h,033h,0d1h,0c3h,082h,0e1h,020h,01eh,01bh	; b8c3  68:.;.:.3.... ..
	defb 087h,08ah,0d4h,088h,002h,004h,082h,0c0h,091h,0ffh,038h,08fh,0d5h,0efh,03bh,03ah	; b8d3  ..........8...;:
	defb 0d4h,0ffh,033h,08fh,080h,087h,0d6h,081h,0efh,080h,0ffh,080h,080h,0e0h,014h,016h	; b8e3  ..3.............
	defb 019h,01bh,01eh,020h,01bh,01eh,020h,022h,025h,027h,02ah,02ch,027h,02ah,02ch,02eh	; b8f3  ... .. "%'*,'*,.
	defb 031h,033h,036h,038h,033h,036h,038h,03ah,03dh,03fh,042h,044h,03fh,042h,044h,046h	; b903  1368368:=?BD?BDF
	defb 049h,04bh,04eh,050h,04bh,04eh,050h,052h,055h,057h,05ah,05ch,057h,05ah,087h,0d7h	; b913  IKNPKNPRUWZ\WZ..
	defb 088h,002h,003h,081h,0c0h,0e5h,03fh,082h,03fh,0ffh,084h,001h,078h,03fh,0e7h,080h	; b923  ......?.?...x?..
	defb 081h,0e1h,03dh,03bh,03dh,03fh,082h,0e3h,03bh,0e5h,03ah,038h,0f7h,033h,0e3h,08fh	; b933  ..=;=?..;.:8.3..
	defb 0f7h,080h,087h,0e1h,016h,016h,014h,0e7h,016h,0e3h,014h,0e7h,080h,0e1h,00fh,012h	; b943  ................
	defb 014h,016h,016h,014h,0e7h,016h,0e3h,014h,0e7h,080h,0e1h,020h,01eh,01bh,087h,0d4h	; b953  ........... ....
	defb 0c5h,081h,0ffh,03ah,080h,087h,0d4h,0c1h,0ffh,038h,080h,087h,0c2h,0d3h,08ch,0e1h	; b963  ...:.....8......
	defb 011h,0c0h,0d8h,08bh,0e0h,041h,041h,0d3h,08ch,0c2h,0e1h,018h,0c0h,0d8h,08bh,0e0h	; b973  .....AA.........
	defb 041h,041h,041h,041h,0c2h,0d3h,08ch,0e1h,011h,0d3h,08ch,0c2h,0e1h,018h,0c0h,0d8h	; b983  AAAA............
	defb 08bh,0e0h,041h,041h,087h,081h,0c0h,0d6h,0e0h,05ah,057h,05ch,05ah,057h,055h,052h	; b993  ..AA.....ZW\ZWUR
	defb 050h,04eh,04bh,050h,04eh,04bh,049h,046h,044h,042h,03fh,044h,042h,03fh,03dh,03ah	; b9a3  PNKPNKIFDB?DB?=:
	defb 038h,036h,033h,038h,036h,033h,031h,02eh,02ch,02ah,027h,02ch,02ah,027h,025h,022h	; b9b3  8638631.,*',*'%"
	defb 020h,01eh,01bh,020h,01eh,01bh,019h,016h,014h,0efh,080h,0e1h,080h,0c4h,03bh,03ah	; b9c3   .. ..........;:
	defb 03bh,0e3h,038h,0e1h,03bh,0e3h,03ah,0e1h,03bh,03ah,03bh,0e7h,03dh,087h,004h,0bah	; b9d3  ;.8.;.:.;:;.=...
	defb 002h,000h,003h,004h,0bah,001h,000h,003h,002h,000h,004h,004h,0bah,000h,000h,03fh	; b9e3  ...............?
	defb 0bah,03fh,0bah,001h,000h,003h,002h,000h,002h,03fh,0bah,000h,000h,016h,0bah,000h	; b9f3  .?.......?......
	defb 000h,0d0h,08ah,088h,002h,002h,082h,0c3h,090h,0e1h,017h,017h,015h,017h,01ah,019h	; ba03  ................
	defb 017h,015h,087h,0c2h,0d3h,08ch,0e1h,011h,0c0h,0d8h,08bh,0e0h,041h,041h,0d3h,08ch	; ba13  ............AA..
	defb 0c2h,0e1h,015h,0c0h,0d8h,08bh,0e0h,041h,041h,041h,041h,0c2h,0d3h,08ch,0e1h,011h	; ba23  .......AAAA.....
	defb 0d3h,08ch,0c2h,0e1h,015h,0c0h,0d8h,08bh,0e0h,041h,041h,087h,0d5h,0c6h,081h,091h	; ba33  .........AA.....
	defb 0e1h,02fh,02fh,02dh,02fh,080h,02ah,02ch,02dh,02fh,02fh,02dh,02fh,080h,02fh,032h	; ba43  .//-/.*,-//-/./2
	defb 031h,087h,066h,0bah,000h,000h,068h,0bah,000h,000h,09fh,0bah,002h,000h,003h,09fh	; ba53  1.f...h.........
	defb 0bah,000h,000h,0e0h,080h,081h,0c0h,0d6h,0e0h,05ah,057h,05ch,05ah,057h,055h,052h	; ba63  .........ZW\ZWUR
	defb 050h,04eh,04bh,050h,04eh,04bh,049h,046h,044h,042h,03fh,044h,042h,03fh,03dh,03ah	; ba73  PNKPNKIFDB?DB?=:
	defb 038h,036h,033h,038h,036h,033h,031h,02eh,02ch,02ah,027h,02ch,02ah,027h,025h,022h	; ba83  8638631.,*',*'%"
	defb 020h,01eh,01bh,020h,01eh,01bh,019h,016h,014h,0e0h,080h,08eh,0d1h,08ah,088h,002h	; ba93   .. ............
	defb 002h,082h,0c3h,090h,0e1h,014h,014h,012h,0e7h,014h,0ebh,080h,0e1h,00dh,00fh,012h	; baa3  ................
	defb 087h,0e0h,080h,087h,0b4h,0bah,0cah,0bah,000h,000h,0b4h,0bah,000h,000h,0b4h,0bah	; bab3  ................
	defb 001h,000h,005h,0cah,0bah,000h,000h,0d6h,0c4h,081h,08ah,091h,0e0h,038h,02eh,031h	; bac3  .............8.1
	defb 033h,038h,033h,036h,044h,03ah,03dh,03fh,044h,03fh,042h,08eh,0b4h,0bah,0f7h,0bah	; bad3  3836D:=?D?B.....
	defb 000h,000h,0b4h,0bah,001h,000h,007h,0f7h,0bah,000h,000h,0b4h,0bah,001h,000h,003h	; bae3  ................
	defb 0f7h,0bah,000h,000h,0d1h,0c0h,082h,088h,002h,002h,08ah,091h,0e5h,026h,026h,084h	; baf3  .............&&.
	defb 0ffh,01eh,0efh,026h,08eh	; bb03

; ----------------------------------------------------------------------
; DATOS letras: Lo que se copia a 0xE100: las letras del marcador y del menu,
;   a partir del espacio, y las casillas de las nubes
;   0xbb08..0xc008  (1280 bytes)
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bb08  ........
	defb 03ch,024h,024h,024h,024h,03ch,024h,03ch	; bb10  <$$$$<$<
	defb 07fh,049h,0c9h,093h,0feh,000h,000h,000h	; bb18  .I......
	defb 007h,005h,004h,005h,005h,005h,005h,007h	; bb20  ........
	defb 0ffh,0a3h,02dh,0adh,0a3h,0afh,0a9h,0f9h	; bb28  ..-.....
	defb 0f8h,068h,068h,008h,068h,068h,068h,0f8h	; bb30  .hh.hhh.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bb38  ........
	defb 03ch,024h,064h,04ch,078h,000h,000h,000h	; bb40  <$dLx...
	defb 03ch,064h,04ch,048h,048h,04ch,064h,03ch	; bb48  <dLHHLd<
	defb 03ch,026h,032h,012h,012h,032h,026h,03ch	; bb50  <&2..2&<
	defb 0ffh,0a5h,0c3h,0a5h,0a5h,0c3h,0a5h,0ffh	; bb58  ........
	defb 03ch,024h,0e7h,081h,081h,0e7h,024h,03ch	; bb60  <$....$<
	defb 000h,000h,000h,01eh,012h,032h,026h,03ch	; bb68  .....2&<
	defb 000h,000h,0ffh,081h,081h,0ffh,000h,000h	; bb70  ........
	defb 000h,000h,000h,000h,03ch,024h,03ch,000h	; bb78  ....<$<.
	defb 000h,00fh,019h,033h,066h,0cch,098h,0f0h	; bb80  ...3f...
	defb 07eh,0c3h,099h,091h,089h,099h,0c3h,07eh	; bb88  ~......~
	defb 03ch,064h,044h,064h,024h,066h,042h,07eh	; bb90  <dDd$fB~
	defb 07eh,0c3h,0b9h,0f9h,0c3h,09fh,081h,0ffh	; bb98  ~.......
	defb 07eh,0c3h,099h,0e3h,0f9h,099h,0c3h,07eh	; bba0  ~......~
	defb 03eh,062h,0cah,09bh,081h,081h,0f3h,01eh	; bba8  >b......
	defb 0ffh,081h,09fh,083h,0f9h,099h,0c3h,07eh	; bbb0  .......~
	defb 07eh,0c2h,09eh,083h,099h,099h,0c3h,07eh	; bbb8  ~......~
	defb 0ffh,081h,099h,0f3h,066h,0cch,098h,0f0h	; bbc0  ....f...
	defb 07eh,0c3h,099h,0c3h,099h,099h,0c3h,07eh	; bbc8  ~......~
	defb 07eh,0c3h,099h,099h,0c1h,079h,043h,07eh	; bbd0  ~....yC~
	defb 000h,078h,048h,048h,078h,048h,048h,078h	; bbd8  .xHHxHHx
	defb 03ch,024h,024h,03ch,024h,064h,04ch,078h	; bbe0  <$$<$dLx
	defb 03ch,024h,024h,03ch,024h,064h,04ch,078h	; bbe8  <$$<$dLx
	defb 000h,000h,07eh,042h,042h,07eh,000h,000h	; bbf0  ..~BB~..
	defb 000h,000h,07eh,07eh,07eh,07eh,000h,000h	; bbf8  ..~~~~..
	defb 07eh,0c3h,099h,0f3h,026h,03ch,024h,03ch	; bc00  ~...&<$<
	defb 000h,03ch,04ah,056h,05eh,040h,03ch,000h	; bc08  .<JV^@<.
	defb 07eh,0c3h,099h,099h,081h,099h,099h,0ffh	; bc10  ~.......
	defb 0feh,083h,099h,083h,099h,099h,083h,0ffh	; bc18  ........
	defb 07eh,0c3h,099h,09fh,09fh,099h,0c3h,07eh	; bc20  ~......~
	defb 0fch,086h,093h,099h,099h,093h,086h,0fch	; bc28  ........
	defb 0ffh,081h,09fh,082h,09eh,09fh,081h,0ffh	; bc30  ........
	defb 0ffh,081h,09fh,082h,09eh,090h,090h,0f0h	; bc38  ........
	defb 07eh,0c3h,099h,09fh,091h,099h,0c3h,07eh	; bc40  ~......~
	defb 0ffh,099h,099h,081h,099h,099h,099h,0ffh	; bc48  ........
	defb 07eh,042h,066h,024h,024h,066h,042h,07eh	; bc50  ~Bf$$fB~
	defb 0ffh,081h,0f3h,012h,0f2h,092h,0c6h,0feh	; bc58  ........
	defb 0ffh,099h,093h,086h,086h,093h,099h,0ffh	; bc60  ........
	defb 0f0h,090h,090h,090h,090h,09fh,081h,0ffh	; bc68  ........
	defb 0e7h,0bdh,099h,081h,099h,099h,099h,0ffh	; bc70  ........
	defb 0ffh,099h,089h,081h,091h,099h,099h,0ffh	; bc78  ........
	defb 07eh,0c3h,099h,099h,099h,099h,0c3h,07eh	; bc80  ~......~
	defb 0feh,083h,099h,099h,083h,09eh,090h,0f0h	; bc88  ........
	defb 07eh,0c3h,099h,089h,091h,099h,0c3h,07eh	; bc90  ~......~
	defb 0feh,083h,099h,099h,083h,093h,099h,0ffh	; bc98  ........
	defb 07eh,0c2h,09eh,0c3h,0f9h,099h,0c3h,07eh	; bca0  ~......~
	defb 0ffh,081h,0e7h,024h,024h,024h,024h,03ch	; bca8  ...$$$$<
	defb 0ffh,099h,099h,099h,099h,099h,0c3h,07eh	; bcb0  .......~
	defb 0e7h,0bdh,099h,0dbh,05ah,066h,024h,03ch	; bcb8  ....Zf$<
	defb 0ffh,099h,099h,099h,081h,099h,0bdh,0e7h	; bcc0  ........
	defb 0e7h,0bdh,0dbh,066h,066h,0dbh,0bdh,0e7h	; bcc8  ...ff...
	defb 0ffh,099h,099h,081h,0e7h,024h,024h,03ch	; bcd0  .....$$<
	defb 0ffh,081h,0f1h,033h,066h,0cfh,081h,0ffh	; bcd8  ...3f...
	defb 000h,0aah,000h,000h,000h,000h,055h,000h	; bce0  ......U.
	defb 000h,0aah,000h,000h,000h,00fh,03fh,07fh	; bce8  ......?.
	defb 000h,0aah,000h,000h,0ffh,0ffh,0fah,0d0h	; bcf0  ........
	defb 000h,0aah,000h,000h,0f8h,05eh,0abh,007h	; bcf8  .....^..
	defb 000h,0aah,000h,000h,000h,000h,0f0h,0fch	; bd00  ........
	defb 000h,0aah,000h,000h,000h,000h,003h,006h	; bd08  ........
	defb 000h,0aah,000h,000h,01fh,0ffh,0d5h,08ah	; bd10  ........
	defb 000h,0aah,000h,000h,000h,0c1h,0f7h,0beh	; bd18  ........
	defb 000h,0aah,000h,000h,000h,0f8h,0feh,0abh	; bd20  ........
	defb 001h,007h,0cfh,01fh,01fh,09fh,00fh,0f1h	; bd28  ........
	defb 0eeh,0dfh,0ffh,0dfh,0ffh,0f7h,0fdh,0ffh	; bd30  ........
	defb 0a8h,040h,0a1h,0f8h,0feh,0ffh,0efh,0ffh	; bd38  .@......
	defb 002h,005h,002h,051h,0aah,0fdh,0f5h,0ffh	; bd40  ...Q....
	defb 0aeh,043h,092h,001h,003h,041h,003h,081h	; bd48  .C...A..
	defb 0fdh,0eah,0ddh,0fah,0edh,0fah,0ech,0feh	; bd50  ........
	defb 051h,020h,040h,0a0h,010h,0a8h,040h,0a8h	; bd58  Q @...@.
	defb 075h,0e8h,075h,0fah,07fh,0bfh,07fh,03fh	; bd60  u.u....?
	defb 005h,00bh,005h,0abh,05fh,0ffh,0feh,0f5h	; bd68  ...._...
	defb 0e0h,0bch,0ffh,0fdh,06ah,0fch,0fah,0bdh	; bd70  ....j...
	defb 000h,0fch,0ffh,002h,0a8h,044h,0a0h,015h	; bd78  .....D..
	defb 000h,060h,0f8h,0ffh,037h,01fh,0feh,0ffh	; bd80  .`..7...
	defb 000h,000h,03fh,080h,0c0h,0bfh,000h,07fh	; bd88  ..?.....
	defb 000h,000h,0ffh,000h,000h,0ffh,000h,0ffh	; bd90  ........
	defb 000h,0ffh,0ffh,000h,0ffh,0ffh,0ffh,000h	; bd98  ........
	defb 01fh,0e7h,0f8h,000h,0ffh,0ffh,0ffh,000h	; bda0  ........
	defb 0fdh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,000h	; bda8  ........
	defb 07bh,0feh,087h,001h,0f8h,0ffh,0ffh,000h	; bdb0  {.......
	defb 013h,082h,067h,0ffh,0f9h,000h,0ffh,000h	; bdb8  ..g.....
	defb 0fbh,0feh,0b5h,0efh,0fdh,07fh,0ffh,000h	; bdc0  ........
	defb 0d4h,0fah,0bfh,07fh,0f3h,080h,0ffh,000h	; bdc8  ........
	defb 057h,0ffh,0fbh,06fh,0feh,078h,0ffh,000h	; bdd0  W..o.x..
	defb 0ffh,0feh,0f8h,0e0h,007h,0ffh,0ffh,000h	; bdd8  ........
	defb 0f7h,03eh,007h,000h,0fch,0ffh,0ffh,000h	; bde0  .>......
	defb 0afh,0fdh,0dfh,0f8h,001h,0ffh,0ffh,000h	; bde8  ........
	defb 0bfh,0fch,001h,000h,0ffh,0ffh,0ffh,000h	; bdf0  ........
	defb 0c0h,01fh,0ffh,000h,0ffh,0ffh,0ffh,000h	; bdf8  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,007h	; be00  ........
	defb 000h,000h,000h,000h,00fh,0ffh,0ffh,0ffh	; be08  ........
	defb 000h,000h,000h,000h,0e0h,0ffh,0f8h,080h	; be10  ........
	defb 000h,000h,000h,003h,00fh,007h,001h,000h	; be18  ........
	defb 000h,000h,00fh,0ffh,0ffh,0ffh,0ffh,003h	; be20  ........
	defb 000h,000h,0fch,0ffh,0ffh,0ffh,0ffh,0ffh	; be28  ........
	defb 000h,000h,000h,0f0h,0ffh,0ffh,0f0h,080h	; be30  ........
	defb 000h,000h,0f8h,01ch,000h,0e1h,007h,000h	; be38  ........
	defb 00fh,07fh,0ffh,0ffh,03fh,001h,0c0h,07ch	; be40  ....?..|
	defb 0e0h,0ffh,0ffh,0ffh,0ffh,0f0h,000h,000h	; be48  ........
	defb 000h,080h,0feh,0ffh,0fch,000h,000h,000h	; be50  ........
	defb 000h,000h,0c0h,0f8h,0f1h,000h,000h,000h	; be58  ........
	defb 000h,000h,03fh,0ffh,0ffh,03fh,000h,000h	; be60  ..?..?..
	defb 000h,000h,007h,080h,0f8h,0ffh,0f8h,000h	; be68  ........
	defb 000h,078h,0e0h,003h,03fh,000h,01eh,0fch	; be70  .x..?...
	defb 000h,000h,000h,0feh,0ffh,07fh,000h,000h	; be78  ........
	defb 000h,000h,000h,000h,0f8h,0f0h,000h,000h	; be80  ........
	defb 000h,003h,0ffh,003h,000h,078h,007h,000h	; be88  .....x..
	defb 000h,0ffh,0ffh,0f8h,000h,000h,080h,000h	; be90  ........
	defb 000h,000h,0f8h,001h,003h,03eh,000h,000h	; be98  .....>..
	defb 000h,000h,038h,0fch,0f1h,000h,000h,000h	; bea0  ..8.....
	defb 000h,003h,007h,080h,0f8h,0ffh,0f8h,000h	; bea8  ........
	defb 000h,080h,0f0h,003h,03fh,000h,000h,00fh	; beb0  ....?...
	defb 000h,00eh,07ch,000h,0f9h,0f0h,000h,000h	; beb8  ..|.....
	defb 000h,003h,0ffh,003h,080h,0f0h,03eh,000h	; bec0  ......>.
	defb 000h,000h,03fh,000h,000h,07fh,003h,000h	; bec8  ..?.....
	defb 000h,07fh,0fch,000h,000h,000h,0f8h,003h	; bed0  ........
	defb 000h,0c0h,000h,000h,0ffh,01fh,000h,0f8h	; bed8  ........
	defb 000h,000h,007h,000h,0c0h,0f8h,001h,000h	; bee0  ........
	defb 000h,000h,0c3h,07fh,000h,007h,0e0h,000h	; bee8  ........
	defb 000h,000h,0f8h,081h,000h,0fch,07fh,000h	; bef0  ........
	defb 000h,000h,01fh,0c0h,000h,00ch,0c3h,000h	; bef8  ........
	defb 000h,000h,0e0h,000h,003h,03eh,000h,000h	; bf00  .....>..
	defb 000h,07eh,000h,003h,0e0h,07eh,000h,003h	; bf08  .~...~..
	defb 003h,000h,03eh,0f0h,000h,00eh,000h,0ffh	; bf10  ..>.....
	defb 0f0h,03eh,000h,003h,0e0h,07eh,000h,0e1h	; bf18  .>...~..
	defb 000h,000h,03eh,0f0h,000h,00eh,000h,0f8h	; bf20  ..>.....
	defb 000h,000h,0c3h,07fh,000h,007h,000h,03eh	; bf28  .......>
	defb 000h,000h,0f8h,080h,000h,0fch,07fh,000h	; bf30  ........
	defb 000h,03eh,0c0h,007h,000h,000h,0c0h,00fh	; bf38  .>......
	defb 000h,001h,000h,0c0h,00fh,07eh,000h,080h	; bf40  .....~..
	defb 0c0h,00fh,000h,001h,000h,0c0h,00fh,07eh	; bf48  .......~
	defb 000h,080h,000h,000h,000h,000h,000h,000h	; bf50  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf58  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf60  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf68  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf70  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf78  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf80  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf88  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf90  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bf98  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfa0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfa8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfb0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfb8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfc0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfc8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfd0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfd8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfe0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bfe8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bff8  ........
	defb 021h,071h,0c6h,036h,000h,023h,000h,080h	; c000  !q.6.#..

; ----------------------------------------------------------------------
; DATOS bits_al_reves: Se copia a 0xE600: cada byte con los bits al reves,
;   para dar la vuelta a los dibujos
;   0xc008..0xc108  (256 bytes)
DATA_bits_al_reves:
	defb 000h,080h,040h,0c0h,020h,0a0h,060h,0e0h,010h,090h,050h,0d0h,030h,0b0h,070h,0f0h	; c008  ..@. .`...P.0.p.
	defb 008h,088h,048h,0c8h,028h,0a8h,068h,0e8h,018h,098h,058h,0d8h,038h,0b8h,078h,0f8h	; c018  ..H.(.h...X.8.x.
	defb 004h,084h,044h,0c4h,024h,0a4h,064h,0e4h,014h,094h,054h,0d4h,034h,0b4h,074h,0f4h	; c028  ..D.$.d...T.4.t.
	defb 00ch,08ch,04ch,0cch,02ch,0ach,06ch,0ech,01ch,09ch,05ch,0dch,03ch,0bch,07ch,0fch	; c038  ..L.,.l...\.<.|.
	defb 002h,082h,042h,0c2h,022h,0a2h,062h,0e2h,012h,092h,052h,0d2h,032h,0b2h,072h,0f2h	; c048  ..B.".b...R.2.r.
	defb 00ah,08ah,04ah,0cah,02ah,0aah,06ah,0eah,01ah,09ah,05ah,0dah,03ah,0bah,07ah,0fah	; c058  ..J.*.j...Z.:.z.
	defb 006h,086h,046h,0c6h,026h,0a6h,066h,0e6h,016h,096h,056h,0d6h,036h,0b6h,076h,0f6h	; c068  ..F.&.f...V.6.v.
	defb 00eh,08eh,04eh,0ceh,02eh,0aeh,06eh,0eeh,01eh,09eh,05eh,0deh,03eh,0beh,07eh,0feh	; c078  ..N...n...^.>.~.
	defb 001h,081h,041h,0c1h,021h,0a1h,061h,0e1h,011h,091h,051h,0d1h,031h,0b1h,071h,0f1h	; c088  ..A.!.a...Q.1.q.
	defb 009h,089h,049h,0c9h,029h,0a9h,069h,0e9h,019h,099h,059h,0d9h,039h,0b9h,079h,0f9h	; c098  ..I.).i...Y.9.y.
	defb 005h,085h,045h,0c5h,025h,0a5h,065h,0e5h,015h,095h,055h,0d5h,035h,0b5h,075h,0f5h	; c0a8  ..E.%.e...U.5.u.
	defb 00dh,08dh,04dh,0cdh,02dh,0adh,06dh,0edh,01dh,09dh,05dh,0ddh,03dh,0bdh,07dh,0fdh	; c0b8  ..M.-.m...].=.}.
	defb 003h,083h,043h,0c3h,023h,0a3h,063h,0e3h,013h,093h,053h,0d3h,033h,0b3h,073h,0f3h	; c0c8  ..C.#.c...S.3.s.
	defb 00bh,08bh,04bh,0cbh,02bh,0abh,06bh,0ebh,01bh,09bh,05bh,0dbh,03bh,0bbh,07bh,0fbh	; c0d8  ..K.+.k...[.;.{.
	defb 007h,087h,047h,0c7h,027h,0a7h,067h,0e7h,017h,097h,057h,0d7h,037h,0b7h,077h,0f7h	; c0e8  ..G.'.g...W.7.w.
	defb 00fh,08fh,04fh,0cfh,02fh,0afh,06fh,0efh,01fh,09fh,05fh,0dfh,03fh,0bfh,07fh,0ffh	; c0f8  ..O./.o..._.?...

; ----------------------------------------------------------------------
; DATOS montanias: Se copia a 0xE700: las montanias, 16 lineas de 16 bytes que
;   se repiten
;   0xc108..0xc208  (256 bytes)
DATA_montanias:
	defb 000h,000h,063h,000h,000h,0e0h,00bh,000h,007h,000h,000h,061h,000h,060h,01ch,070h	; c108  ..c........a.`.p
	defb 000h,000h,095h,080h,0f0h,0eeh,034h,0e0h,03ah,0feh,000h,097h,0b8h,0f0h,026h,070h	; c118  ......4.:.....&p
	defb 028h,0f9h,00bh,0d1h,058h,0eeh,0c2h,0f5h,0d1h,0ebh,0c1h,00bh,0dfh,05ch,0cfh,068h	; c128  (...X........\.h
	defb 047h,057h,0a5h,02ah,02ch,0efh,0a1h,0feh,072h,0c7h,077h,0a5h,02eh,02fh,0abh,047h	; c138  GW.*,...r.w../.G
	defb 082h,0a7h,09ah,074h,055h,0f1h,042h,0ffh,0f1h,082h,0afh,09ah,074h,055h,046h,082h	; c148  ...tU.B.....tUF.
	defb 097h,042h,0ech,0aah,03ah,0e8h,0a7h,0dfh,0eah,097h,042h,0ech,0aah,00ah,0a7h,097h	; c158  .B..:.....B.....
	defb 02bh,083h,05ch,05ch,02dh,012h,072h,067h,0e7h,02bh,083h,05ch,05ch,025h,072h,02bh	; c168  +.\\-.rg.+.\\%r+
	defb 017h,0a4h,0b9h,02ch,09eh,008h,0adh,0d3h,0c7h,017h,0a4h,0b9h,02ch,08eh,0adh,017h	; c178  ...,........,...
	defb 04bh,0cah,0f0h,0f4h,035h,01dh,0f6h,08fh,08ah,04bh,0cah,0f0h,0f4h,025h,0f6h,04bh	; c188  K...5....K...%.K
	defb 01dh,084h,0b1h,06dh,04bh,0e8h,0bdh,0b9h,0d7h,01dh,084h,0b1h,06dh,04bh,0bdh,01dh	; c198  ...mK.......mK..
	defb 0abh,0afh,07ch,0a4h,0ffh,0fdh,07eh,07fh,08bh,0abh,0afh,07ch,0a4h,0ffh,07eh,0abh	; c1a8  ..|...~....|..~.
	defb 0ffh,057h,083h,0dbh,0feh,007h,0e4h,0c3h,057h,0ffh,057h,083h,0dbh,0feh,0e4h,0ffh	; c1b8  .W......W.W.....
	defb 083h,0ffh,054h,03eh,000h,02ah,013h,089h,0bah,083h,0ffh,054h,03eh,000h,013h,083h	; c1c8  ..T>.*.....T>...
	defb 00ah,00fh,0bah,080h,051h,05dh,058h,05dh,0f7h,00ah,00fh,0bah,080h,051h,058h,00ah	; c1d8  ....Q]X].....QX.
	defb 055h,057h,05dh,0d2h,0aah,0eah,07ch,0bah,0eah,055h,057h,05dh,0d2h,0aah,07ch,055h	; c1e8  UW]...|..UW]..|U
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c1f8  ................

; ----------------------------------------------------------------------
; DATOS arcenes: Se copia a 0xE800: mascaras y puntos del borde de la
;   carretera
;   0xc208..0xc248  (64 bytes)
DATA_arcenes:
	defb 000h,0ffh,000h,0ffh,080h,07fh,080h,07fh,0c0h,03fh,0c0h,03fh,0e0h,01fh,0e0h,01fh	; c208  .........?.?....
	defb 0f0h,00fh,0f0h,00fh,0f8h,007h,0f8h,007h,0fch,003h,0fch,003h,0feh,001h,0feh,001h	; c218  ................
	defb 000h,081h,000h,0ffh,080h,040h,080h,07fh,0c0h,020h,040h,03fh,0e0h,010h,020h,01fh	; c228  .....@... @?.. .
	defb 0f0h,008h,010h,00fh,0f8h,004h,008h,007h,0fch,002h,004h,003h,0feh,001h,002h,001h	; c238  ................

; ----------------------------------------------------------------------
; DATOS variables_e8: Se copia a 0xE840: variables de la carrera, que se
;   borran al empezar
;   0xc248..0xc308  (192 bytes)
DATA_variables_e8:
	defb 060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c248  `...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c258  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c268  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,060h,000h,000h,000h,000h,000h,000h,000h	; c278  ........`.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,000h	; c288  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c298  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0edh,000h,000h,000h,000h,000h,0f0h,000h,000h	; c2e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c2f8  ................

; ----------------------------------------------------------------------
; DATOS rumbos: Se copia a 0xE900: hacia donde se va la carretera, segun la
;   curva acumulada
;   0xc308..0xc408  (256 bytes)
DATA_rumbos:
	defw 00000h,0ec22h,0f653h,0f9b9h,0fb6ch,0fc72h,0fd21h,0fd9eh	; c308
	defw 0fdfdh,0fe46h,0fe81h,0feb1h,0fedah,0fefdh,0ff1ah,0ff34h	; c318
	defw 0ff4bh,0ff5fh,0ff71h,0ff82h,0ff91h,0ff9eh,0ffaah,0ffb6h	; c328
	defw 0ffc0h,0ffcah,0ffd3h,0ffdch,0ffe4h,0ffech,0fff3h,0fffah	; c338
	defw 00000h,00006h,0000ch,00012h,00017h,0001ch,00021h,00026h	; c348
	defw 0002ah,0002fh,00033h,00037h,0003ch,00040h,00043h,00047h	; c358
	defw 0004bh,0004fh,00052h,00056h,00059h,0005dh,00060h,00063h	; c368
	defw 00067h,0006ah,0006dh,00070h,00073h,00077h,0007ah,0007dh	; c378
	defw 00080h,00083h,00086h,00089h,0008dh,00090h,00093h,00096h	; c388
	defw 00099h,0009dh,000a0h,000a3h,000a7h,000aah,000aeh,000b1h	; c398
	defw 000b5h,000b9h,000bdh,000c0h,000c4h,000c9h,000cdh,000d1h	; c3a8
	defw 000d6h,000dah,000dfh,000e4h,000e9h,000eeh,000f4h,000fah	; c3b8
	defw 00100h,00106h,0010dh,00114h,0011ch,00124h,0012dh,00136h	; c3c8
	defw 00140h,0014ah,00156h,00162h,0016fh,0017eh,0018fh,001a1h	; c3d8
	defw 001b5h,001cch,001e6h,00203h,00226h,0024fh,0027fh,002bah	; c3e8
	defw 00303h,00362h,003dfh,0048eh,00594h,00747h,00aadh,014deh	; c3f8

; ----------------------------------------------------------------------
; DATOS estrecha: Se copia a 0xEA00: cuanto se cierra la carretera en cada
;   tramo, para ocho fracciones. En los diez bytes libres de cada fila van los
;   rivales
;   0xc408..0xc508  (256 bytes)
DATA_estrecha:
	defb 038h,022h,016h,011h,00ch,00ah,00ah,005h,007h,002h,005h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c408  8"..............................
	defb 030h,024h,018h,011h,00fh,00ah,007h,007h,005h,005h,005h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c428  0$..............................
	defb 02ch,027h,018h,011h,00fh,00ah,00ah,007h,005h,005h,005h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c448  ,'..............................
	defb 024h,029h,01bh,013h,00ch,00ch,007h,007h,007h,005h,005h,002h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c468  $)..............................
	defb 01fh,029h,01dh,013h,00fh,00ah,00ah,007h,005h,007h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c488  .)..............................
	defb 018h,02eh,01dh,013h,00fh,00ch,00ah,007h,005h,005h,005h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c4a8  ................................
	defb 011h,030h,01dh,016h,00fh,00ch,00ah,007h,007h,005h,005h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c4c8  .0..............................
	defb 00ah,033h,01fh,016h,011h,00ch,00ah,007h,007h,005h,005h,002h,005h,002h,002h,002h,002h,002h,002h,002h,002h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c4e8  .3..............................

; ----------------------------------------------------------------------
; DATOS cerca: Se copia a 0xEB00: el factor de perspectiva de cada tramo, para
;   ocho fracciones
;   0xc508..0xc608  (256 bytes)
DATA_cerca:
	defb 0f6h,0c5h,09dh,090h,078h,06ch,079h,045h,06eh,029h,056h,05eh,034h,036h,039h,03dh,041h,045h,04ah,04fh,056h,05eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c508  ....xlyEn)V^469=AEJOV^..........
	defb 0d6h,0cbh,0a8h,08dh,08ch,06ch,05bh,064h,04ah,04fh,056h,02fh,062h,036h,039h,03dh,041h,045h,04ah,04fh,056h,05eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c528  .....l[dJOV/b69=AEJOV^..........
	defb 0c1h,0d3h,0a6h,08ah,089h,06ah,076h,064h,04ah,04fh,056h,02fh,062h,036h,039h,03dh,041h,045h,04ah,04fh,056h,05eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c548  .....jvdJOV/b69=AEJOV^..........
	defb 0a1h,0d7h,0b1h,09bh,072h,081h,058h,061h,06ah,04fh,056h,02fh,031h,067h,039h,03dh,041h,045h,04ah,04fh,056h,05eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c568  ....r.XajOV/1g9=AEJOV^..........
	defb 08bh,0d2h,0bbh,098h,086h,067h,072h,061h,047h,072h,02bh,05ah,031h,034h,036h,039h,03dh,041h,045h,04ah,04fh,056h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c588  .....graGr+Z1469=AEJOV..........
	defb 06bh,0e3h,0b8h,095h,083h,07dh,072h,061h,047h,04ch,052h,05ah,031h,034h,036h,039h,03dh,041h,045h,04ah,04fh,056h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c5a8  k....}raGLRZ1469=AEJOV..........
	defb 04bh,0e7h,0b3h,0a2h,081h,07ah,06fh,05eh,067h,04ch,052h,02dh,05eh,034h,036h,039h,03dh,041h,045h,04ah,04fh,056h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c5c8  K....zo^gLR-^469=AEJOV..........
	defb 02bh,0eah,0bch,09fh,093h,07ah,06fh,05eh,067h,04ch,052h,02dh,05eh,034h,036h,039h,03dh,041h,045h,04ah,04fh,056h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c5e8  +....zo^gLR-^469=AEJOV..........

; ----------------------------------------------------------------------
; DATOS suelo: Se copia a 0xEC00: la linea del suelo de cada tramo en llano,
;   para ocho fracciones
;   0xc608..0xc708  (256 bytes)
DATA_suelo:
	defb 060h,049h,03bh,032h,02bh,026h,022h,01eh,01ch,019h,018h,016h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c608  `I;2+&".........................
	defb 060h,04ch,03dh,033h,02ch,026h,022h,01fh,01ch,01ah,018h,016h,015h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c628  `L=3,&".........................
	defb 060h,04eh,03eh,034h,02dh,027h,023h,01fh,01ch,01ah,018h,016h,015h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c648  `N>4-'#.........................
	defb 060h,051h,040h,035h,02dh,028h,023h,020h,01dh,01ah,018h,016h,015h,014h,012h,011h,010h,00fh,00eh,00dh,00ch,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c668  `Q@5-(# ........................
	defb 060h,053h,042h,036h,02eh,028h,024h,020h,01dh,01bh,018h,017h,015h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c688  `SB6.($ ........................
	defb 060h,056h,043h,037h,02fh,029h,024h,020h,01dh,01bh,019h,017h,015h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c6a8  `VC7/)$ ........................
	defb 060h,059h,045h,039h,030h,02ah,025h,021h,01eh,01bh,019h,017h,016h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c6c8  `YE90*%!........................
	defb 060h,05ch,047h,03ah,031h,02ah,025h,021h,01eh,01bh,019h,017h,016h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c6e8  `\G:1*%!........................

; ----------------------------------------------------------------------
; DATOS relleno: Restos: ceros y 0xFF en bloques de 16
;   0xc708..0xc800  (248 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c708  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c718  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c728  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c738  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c748  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c758  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c768  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h,000h,000h,000h,000h,000h,000h,000h	; c778  ........@.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c788  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c798  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c7a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c7b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c7c8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; c7d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c7e8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; c7f8  ........
