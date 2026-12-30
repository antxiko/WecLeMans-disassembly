; ==========================================================================
; WEC LE MANS - MSX (Imagine Software) - el cargador del tercer fichero
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09200


; ======================================================================
; CODIGO 0x9200..0x923f  (63 bytes)
; ======================================================================


carga:		; Busca RAM para 0x0000-0x7FFF, copia su trozo y vuelve al BASIC
	di			;9200   ; fuera la BIOS: sin interrupciones
	in a,(0a8h)		;9201   ; las ranuras que hay ahora
	ld (09251h),a		;9203   ; para volver a ponerlas, en el ld a de 0x9250
	ld b,a			;9206   ; una copia que no se usa
	and 0f0h		;9207   ; las paginas 2 y 3, donde esta el BASIC, no se tocan
	ld c,a			;9209
	dec c			;920a   ; empieza en la ranura 0
	ld hl,00000h		;920b   ; una direccion de la pagina 0
busca_pagina_0:		; Prueba ranura a ranura
	inc c			;920e   ; la siguiente
	ld a,c			;920f
	out (0a8h),a		;9210   ; pone esa ranura en la pagina 0
	ld a,(hl)			;9212   ; lee
	inc (hl)			;9213   ; suma uno
	cp (hl)			;9214   ; ha cambiado?
	ld (hl),a			;9215   ; lo deja como estaba
	jr z,busca_pagina_0		;9216   ; si no ha cambiado es ROM, o no hay nada: otra
	ld hl,04000h		;9218   ; y ahora la pagina 1
	ld a,c			;921b   ; la ranura que ya ha salido para la 0
	jr busca_pagina_1_1		;921c   ; la prueba tal cual
busca_pagina_1:		; Lo mismo con los bits de la pagina 1
	ld a,c			;921e
	add a,004h		;921f
	ld c,a			;9221
busca_pagina_1_1:
	out (0a8h),a		;9222   ; las ranuras de las cuatro paginas
	ld a,(hl)			;9224
	inc (hl)			;9225
	cp (hl)			;9226
	ld (hl),a			;9227
	jr z,busca_pagina_1		;9228   ; si: lo mismo con los bits de la pagina 1
	ld a,c			;922a   ; las dos ranuras encontradas
	ld (09258h),a		;922b   ; en el ld a de 0x9257: asi las pone 0x9256
	call ranuras_del_juego		;922e   ; pone la RAM en las paginas 0 y 1
	ld hl,0da5dh		;9231   ; los ultimos bytes de este fichero
	ld de,0f000h		;9234   ; a 0xF000: lo que hay aqui se va a pisar
	ld bc,00100h		;9237   ; 256 bytes
	ldir		;923a   ; lo copia
	jp 0f000h		;923c   ; y salta alli

; ----------------------------------------------------------------------
; DATOS copia_suelta: Codigo por el que no se pasa en este trozo: es la copia
;   de 16 KB a 0x4000 del segundo cargador
;   0x923f..0x924f  (16 bytes)
DATA_copia_suelta:
	defb 021h,05dh,092h,011h,000h,040h,001h,000h,040h,0edh,0b0h,0cdh,04fh,092h,0fbh,0c9h	; 923f  !]...@..@...O...

; ----------------------------------------------------------------------
; DATOS ranuras_del_basic_suelta: Tampoco se usa aqui: ya no se vuelve al
;   BASIC
;   0x924f..0x9256  (7 bytes)
DATA_ranuras_del_basic_suelta:
	defb 0f5h,03eh,000h,0d3h,0a8h,0f1h,0c9h	; 924f

; ======================================================================
; CODIGO 0x9256..0x925d  (7 bytes)
; ======================================================================


ranuras_del_juego:		; Pone la RAM en las paginas 0 y 1
	push af			;9256
	ld a,000h		;9257   ; el numero lo ha escrito 0x922B
	out (0a8h),a		;9259   ; las ranuras de las cuatro paginas
	pop af			;925b
	ret			;925c
