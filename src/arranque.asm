; ==========================================================================
; WEC LE MANS - MSX (Imagine Software) - el arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0f000


; ======================================================================
; CODIGO 0xf000..0xf00e  (14 bytes)
; ======================================================================


ultimo_trozo:		; Copia lo que falta del juego y entra
	ld hl,0925dh		;f000   ; lo que viene detras del cargador
	ld de,08000h		;f003   ; a 0x8000: por delante de donde esta, asi que se puede copiar hacia arriba
	ld bc,04800h		;f006   ; 18 KB, hasta 0xC7FF
	ldir		;f009   ; lo copia
	jp 0003bh		;f00b   ; BIOS INITIO - Initialises the device | la entrada del juego

; ----------------------------------------------------------------------
; DATOS relleno: Restos: ceros y 0xFF en bloques de 16
;   0xf00e..0xf0a4  (150 bytes)
DATA_relleno:
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f00e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f01e  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f02e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f03e  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f04e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f05e  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f06e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f07e  ................
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f08e  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,01bh	; f09e
