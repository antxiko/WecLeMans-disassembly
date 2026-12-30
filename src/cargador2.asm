; ==========================================================================
; WEC LE MANS - MSX (Imagine Software) - el cargador del segundo fichero
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x09200


; ======================================================================
; CODIGO 0x9200..0x9241  (65 bytes)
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
	ld hl,0925dh		;9231   ; lo que viene detras de este cargador
	ld de,04000h		;9234   ; a 0x4000-0x7FFF
	ld bc,04000h		;9237   ; 16 KB
	ldir		;923a   ; lo copia
	call ranuras_del_basic		;923c   ; vuelve la BIOS
	ei			;923f
	ret			;9240   ; sigue el programa en BASIC, que carga lo siguiente

; ----------------------------------------------------------------------
; DATOS copia_suelta: Codigo por el que no se pasa en este trozo: copiaria 256
;   bytes de 0xD25D a 0xF000 y saltaria alli
;   0x9241..0x924f  (14 bytes)
DATA_copia_suelta:
	defb 021h,05dh,0d2h,011h,000h,0f0h,001h,000h,001h,0edh,0b0h,0c3h,000h,0f0h	; 9241  !]............

; ======================================================================
; CODIGO 0x924f..0x925d  (14 bytes)
; ======================================================================


ranuras_del_basic:		; Pone las ranuras que habia, con la BIOS
	push af			;924f
	ld a,000h		;9250   ; el numero lo ha escrito 0x9203
	out (0a8h),a		;9252   ; las ranuras de las cuatro paginas
	pop af			;9254
	ret			;9255
ranuras_del_juego:		; Pone la RAM en las paginas 0 y 1
	push af			;9256
	ld a,000h		;9257   ; el numero lo ha escrito 0x922B
	out (0a8h),a		;9259   ; las ranuras de las cuatro paginas
	pop af			;925b
	ret			;925c
